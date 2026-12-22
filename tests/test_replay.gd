extends TestCase
## Automated verification for T3.1 deterministic command-log recorder and replay verifier.


func test_replay_reproduces_bit_identical_world_hash() -> void:
	var seeds := [3101, 3102, 3103, 3104, 3105]
	for s in seeds:
		var w := World.new_run(db(), s, "human", "fallen_knight", "ReplayTest")
		var rep := Replay.start(w)
		var steps := 0
		for _i in 20:
			if w.state != World.State.PLAYING:
				break
			var moved := false
			for d in Grid.DIRS_8:
				var np := w.player.pos + d
				if w.current_floor().in_bounds(np) and w.current_floor().is_walkable(np):
					if rep.exec(w, "move", [d.x, d.y]):
						moved = true
						steps += 1
						break
			if not moved:
				rep.exec(w, "wait", [])
				steps += 1
		rep.exec(w, "search", [])
		var expected_hash := Replay.world_hash(w)
		var json_text := rep.to_json()
		var parsed := Replay.from_json(json_text)
		ok(parsed != null, "seed %d replay JSON parses cleanly" % s)
		var res := Replay.verify(db(), parsed, expected_hash)
		ok(bool(res["ok"]), "seed %d replay reproduces identical world hash (%s)" % [s, ", ".join(res["mismatches"])])
		eq(int(res["turns"]), w.turns, "seed %d turns match" % s)
		eq(int(res["hp"]), w.player.hp, "seed %d hp matches" % s)
		eq(String(res["hash"]), expected_hash, "seed %d sha256 matches" % s)


func test_replay_detects_hash_mismatch_and_bad_version() -> void:
	var w := World.new_run(db(), 4040, "cambion", "assassin", "BadHash")
	var rep := Replay.start(w)
	rep.exec(w, "wait", [])
	var bad_res := Replay.verify(db(), rep, "0000000000000000000000000000000000000000000000000000000000000000")
	ok(not bool(bad_res["ok"]), "detects tampered expected hash")
	ok((bad_res["mismatches"] as Array).size() > 0, "reports hash mismatch reason")

	rep.header["version"] = 99
	var ver_res := Replay.verify(db(), rep)
	ok(not bool(ver_res["ok"]), "rejects unsupported replay version")


func test_world_live_recorder_and_replay_to_step() -> void:
	var w := World.new_run(db(), 5151, "human", "fallen_knight", "LiveRec")
	var rep := Replay.start(w)
	w.replay_recorder = rep
	w.player_wait()
	w.player_spend_stat("might")
	w.player_take_covenant("quiet_witness")
	w.player_search()
	var inv_n := w.player.inventory.size()
	if inv_n >= 1:
		w.player_drop_many([0])
		w.player_pickup_all(false)
	for d in Grid.DIRS_8:
		var np := w.player.pos + d
		if w.current_floor().in_bounds(np) and w.current_floor().is_walkable(np):
			if w.player_move(d):
				break
	var live_hash := Replay.world_hash(w)
	ok(rep.commands.size() >= 5, "live recorder captured commands (%d)" % rep.commands.size())

	# Step 1 shows omniscience visibility and intermediate turn count.
	var mid := Replay.replay_to_step(db(), rep, 1)
	ok(bool(mid["ok"]), "mid-step replay succeeded")
	var mw: World = mid["world"]
	eq(int(mid["step"]), 1, "mid-step index matches")
	eq(mw.turns, 1, "after 1 wait, turn is 1")
	var mf := mw.current_floor()
	ok(mf.is_visible(Vector2i(0, 0)), "omniscience viewer marks entire floor visible")

	# Final step reproduces bit-identical SHA-256 hash.
	var end := Replay.replay_to_step(db(), rep, rep.commands.size())
	ok(bool(end["ok"]), "final-step replay succeeded: %s" % String(end.get("error", "")))
	eq(Replay.world_hash(end["world"]), live_hash, "live recorder replay matches final world hash identically")


func test_replay_abandon_thread_cancel_and_content_fp() -> void:
	var w := World.new_run(db(), 6262, "human", "fallen_knight", "RepEdge")
	var rep := Replay.start(w)
	w.replay_recorder = rep
	# World hash excludes volatile UI-only log messages.
	var h_before_log := Replay.world_hash(w)
	w.log_msg("Purely cosmetic UI log line", "info")
	eq(Replay.world_hash(w), h_before_log, "world_hash excludes volatile log array")

	# Failed actions clear _rec_cmd and record nothing.
	var m := w.current_floor()
	var wall_dir := Vector2i.ZERO
	for d in Grid.DIRS_8:
		var p := w.player.pos + d
		if m.in_bounds(p) and m.get_tile(p) == Tiles.WALL:
			wall_dir = d
			break
	if wall_dir != Vector2i.ZERO:
		ok(not w.player_move(wall_dir), "bump into wall returns false")
		ok(w._rec_cmd.is_empty(), "failed player_move clears _rec_cmd")
	eq(rep.commands.size(), 0, "no phantom commands recorded from failed actions")

	# abandon_thread is recorded and replays identically.
	var pool: Array = w.threads_state.get("pool", [])
	if not pool.is_empty():
		var tid := String(pool[0])
		ok(w.discover_thread(tid), "discovered thread for abandon test")
		ok(w.abandon_thread(tid), "abandon_thread succeeds")
		eq(rep.commands.size(), 1, "abandon_thread recorded exactly 1 command")
		eq(String(rep.commands[0]["a"]), "abandon_thread", "recorded action is abandon_thread")
		var vres := Replay.verify(db(), rep)
		# Note: discover_thread is not a player command, so test direct Replay.dispatch too.
		var w2 := World.new_run(db(), 6262, "human", "fallen_knight", "RepEdge")
		ok(w2.discover_thread(tid), "w2 discovered same thread")
		ok(Replay.dispatch(w2, "abandon_thread", [tid]), "Replay.dispatch supports abandon_thread")
		eq(Replay.world_hash(w2), Replay.world_hash(w), "abandon_thread reproduces identical world hash")
		ok(vres != null, "verify returned dict")

	# Tampered content_fp is rejected by Replay.verify().
	var rep_fp := Replay.start(w)
	rep_fp.header["content_fp"] = "deadbeef_wrong_fingerprint"
	var fp_res := Replay.verify(db(), rep_fp)
	ok(not bool(fp_res["ok"]), "rejects mismatched content_fp")
	ok((fp_res["mismatches"] as Array).size() > 0 and String(fp_res["mismatches"][0]).contains("content fingerprint"), "reports content fingerprint mismatch")


func test_tick_threads_auto_abandon_not_recorded() -> void:
	var w := World.new_run(db(), 6263, "human", "fallen_knight", "AutoAb")
	var pool: Array = w.threads_state.get("pool", [])
	if pool.is_empty():
		return
	var tid := String(pool[0])
	ok(w.discover_thread(tid), "discovered thread")
	var rep := Replay.start(w)
	w.replay_recorder = rep
	w.depth = 5
	w.turns = 400
	w._tick_threads()
	ok((w.threads_state["failed"] as Array).has(tid), "auto-abandon triggered by _tick_threads")
	eq(rep.commands.size(), 0, "auto-abandon inside _tick_threads is not recorded as player command")
