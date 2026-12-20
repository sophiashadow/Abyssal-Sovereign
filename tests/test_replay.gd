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
