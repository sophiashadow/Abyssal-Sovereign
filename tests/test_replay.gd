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
