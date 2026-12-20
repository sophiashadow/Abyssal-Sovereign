extends TestCase
## Automated verification for T4.4 "Witness the Labyrinth" post-death epilogue.


func test_witness_epilogue_is_immutable_and_resolves_aftermath() -> void:
	var w := TestHelpers.ascii_world([
		"#######",
		"#@..g.#",
		"#######",
	], {"g": "ghoul"}, "human", "fallen_knight")
	var g := TestHelpers.monster(w, "ghoul")
	g.hp = 2
	g.statuses.append({"id": "burning", "turns": 5})
	w.current_floor().features.append({
		"kind": "emitter", "sub": "cinder", "name": "cinder jet", "damage": "1d4+2",
		"damage_type": "fire", "status": "burning", "radius": 0,
		"x": 5, "y": 1, "revealed": true, "used": false, "is_ticking": true, "ticks_remaining": 2,
	})
	# Only runs on DEAD
	eq(w.witness_epilogue(15).size(), 0, "epilogue returns empty while PLAYING")
	w.state = World.State.WON
	eq(w.witness_epilogue(15).size(), 0, "epilogue returns empty on WON")

	w.state = World.State.DEAD
	w.death_cause = "ghoul"
	var hash_before := Replay.world_hash(w)
	var morgue_before := Morgue.format(w, db())
	var rng_before := w.rng.get_state_string()

	var lines := w.witness_epilogue(15)
	ok(not lines.is_empty(), "epilogue returns aftermath lines on DEAD")
	eq(Replay.world_hash(w), hash_before, "epilogue never mutates original dead World")
	eq(Morgue.format(w, db()), morgue_before, "epilogue never alters Morgue output")
	eq(w.rng.get_state_string(), rng_before, "epilogue never consumes original World RNG")
	ok(g.hp == 2 and g.is_alive(), "original monster state untouched")
	var joined := "\n".join(lines).to_lower()
	ok(joined.find("burn") >= 0 or joined.find("discharg") >= 0 or joined.find("cinder") >= 0, "aftermath reflects live hazards/statuses: %s" % joined)
