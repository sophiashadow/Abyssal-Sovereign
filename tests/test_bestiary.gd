extends TestCase
## M6.2 The Inhabitants: 76 monster archetypes across 10 families, 15 named bosses/guardians,
## tactical AI behaviors (kiting, ambush, support ward/rally, protect_ally, telegraph_slam,
## pull_chain, drain_resource, lay_hazard, exploit_status), and 8 elite mutations.


func test_bestiary_scale_families_and_bosses() -> void:
	var d := db()
	var mids := d.ids("monsters")
	ok(mids.size() >= 70, "expanded bestiary has >= 70 archetypes (got %d)" % mids.size())
	var bosses := 0
	for mid in mids:
		var md := d.get_def("monsters", mid)
		var tags: Array = md.get("tags", [])
		if tags.has("boss") or tags.has("guardian"):
			bosses += 1
	ok(bosses >= 12, "at least 12 named bosses/guardians present (got %d)" % bosses)


func test_tactical_ai_behaviors_and_counterplay() -> void:
	# 1. Telegraph slam warns on turn 1 and lands only if player stays in range.
	var w2 := TestHelpers.ascii_world([
		"#########",
		"#@..g...#",
		"#.......#",
		"#########",
	], {"g": "gate_warden"}, "human", "fallen_knight", 41)
	var wd2 := TestHelpers.monster(w2, "gate_warden")
	wd2.awake = true
	wd2.flags["telegraph_x"] = 1
	wd2.flags["telegraph_y"] = 1
	var hp_evade := w2.player.hp
	w2._monster_turn(wd2)
	eq(w2.player.hp, hp_evade, "evading out of telegraphed slam avoids damage")

	# 2. Protect ally reduces physical damage while protector stands adjacent.
	var wp := TestHelpers.ascii_world([
		"#######",
		"#@sb..#",
		"#######",
	], {"s": "catalogued_dead", "b": "iron_bulwark"}, "human", "fallen_knight", 42)
	var skel := TestHelpers.monster(wp, "catalogued_dead")
	var sh0 := skel.hp
	wp.apply_damage(skel, 5, "test", "physical")
	eq(skel.hp, sh0 - 3, "adjacent protect_ally shields 2 physical damage")

	# 3. Kiting ranged unit retreats when player closes to distance <= 2.
	var wk := TestHelpers.ascii_world([
		"#########",
		"#..@a...#",
		"#########",
	], {"a": "ossuary_arbalest"}, "human", "fallen_knight", 43)
	var arb := TestHelpers.monster(wk, "ossuary_arbalest")
	arb.awake = true
	arb.flags["spec_cd"] = 5
	var moved_away := false
	for _i in 10:
		arb.pos = Vector2i(4, 1)
		wk._monster_turn(arb)
		if arb.pos.x > 4:
			moved_away = true
			break
	ok(moved_away, "kite_ranged retreats from adjacent melee")

	# 4. Ambusher deals bonus damage and bleeding on first hit.
	var wa := TestHelpers.ascii_world([
		"#######",
		"#@t...#",
		"#######",
	], {"t": "heresy_tracker"}, "human", "fallen_knight", 44)
	var trk := TestHelpers.monster(wa, "heresy_tracker")
	trk.awake = true
	wa._attack(trk, wa.player)
	ok(trk.flags.has("ambush_spent"), "ambusher spends first-strike ambush")

	# 5. Drain resource lowers player resource.
	var wr := TestHelpers.ascii_world([
		"#######",
		"#@...v#",
		"#######",
	], {"v": "void_moth"}, "human", "occultist", 45)
	var moth := TestHelpers.monster(wr, "void_moth")
	moth.awake = true
	wr.player.resource = 8
	var drained := false
	for _i in 15:
		moth.flags["spec_cd"] = 0
		wr._try_monster_special(wr.current_floor(), moth)
		if wr.player.resource < 8:
			drained = true
			break
	ok(drained, "drain_resource reduces player class resource")

	# 6. Support ward braces an injured ally.
	var ws := TestHelpers.ascii_world([
		"#######",
		"#@.sc.#",
		"#######",
	], {"s": "catalogued_dead", "c": "inquisition_cantor"}, "human", "fallen_knight", 46)
	var ally := TestHelpers.monster(ws, "catalogued_dead")
	var cantor := TestHelpers.monster(ws, "inquisition_cantor")
	ally.hp = 4
	cantor.awake = true
	var warded := false
	for _i in 15:
		cantor.flags["spec_cd"] = 0
		ws._try_monster_special(ws.current_floor(), cantor)
		if ally.has_status("braced"):
			warded = true
			break
	ok(warded, "support_ward grants Braced to injured ally")


func test_all_eight_elite_mutations_apply_cleanly() -> void:
	var w := World.new_run(db(), 123, "human", "fallen_knight", "El")
	for kind in ["cinder", "rime", "void", "iron", "radiant", "swift", "vampiric", "warded"]:
		var mon := w._new_monster("catalogued_dead", Vector2i(2, 2))
		w._apply_elite(mon, kind)
		ok(mon.is_elite, "elite '%s' sets is_elite" % kind)
		ok(mon.tags.has("elite"), "elite '%s' tagged" % kind)


func test_enemy_intelligence_phase2_and_adaptive_ward() -> void:
	# 1. Ranged enemy steps laterally around a pillar to open a firing lane.
	var wl := TestHelpers.ascii_world([
		"#########",
		"#@.#.a..#",
		"#.......#",
		"#########",
	], {"a": "ossuary_arbalest"}, "human", "fallen_knight", 51)
	var arb := TestHelpers.monster(wl, "ossuary_arbalest")
	arb.awake = true
	arb.flags["spec_cd"] = 0
	wl._monster_turn(arb)
	eq(arb.pos.y, 2, "ranged enemy sidesteps pillar to open firing lane")

	# 2. Support enemy prioritizes injured boss and cleanses a debuff.
	var ws := TestHelpers.ascii_world([
		"#########",
		"#@...ksc#",
		"#########",
	], {"k": "marshal_krell", "s": "catalogued_dead", "c": "inquisition_cantor"}, "human", "fallen_knight", 52)
	var boss := TestHelpers.monster(ws, "marshal_krell")
	var cantor := TestHelpers.monster(ws, "inquisition_cantor")
	boss.hp = 10
	ws.apply_status(boss, "sundered")
	cantor.awake = true
	var boss_warded := false
	for _i in 15:
		cantor.flags["spec_cd"] = 0
		ws._try_monster_special(ws.current_floor(), cantor)
		if boss.has_status("braced"):
			boss_warded = true
			break
	ok(boss_warded, "support prioritizes injured boss")
	ok(not boss.has_status("sundered"), "support cleansed sundered from boss")

	# 3. Boss enters Phase 2 at <= 50% HP (depth >= 3 only; D1-D2 bosses exempt).
	ws.depth = 2
	boss.hp = boss.stat("max_hp") / 2
	boss.awake = true
	ws._monster_turn(boss)
	ok(not boss.flags.has("phase2"), "no phase2 below depth 3")
	ws.depth = 3
	boss.hp = boss.stat("max_hp") / 2
	ws.apply_status(boss, "sundered")
	var spd0 := boss.stat("speed")
	boss.awake = true
	ws._monster_turn(boss)
	ok(boss.flags.has("phase2"), "boss triggers phase2 below 50% HP")
	ok(boss.stat("speed") > spd0, "phase2 increases boss speed")
	ok(not boss.has_status("sundered"), "phase2 cleanses sundered")

	# 4. Adaptive ward: 3 consecutive hits of same damage type increase resist by 25%.
	ws._remove_status(boss, "braced")
	var r0 := boss.resist("physical")
	for _h in 3:
		ws.apply_damage(boss, 2, "test", "physical")
	eq(boss.resist("physical"), r0 + 25, "boss adapts +25% physical resist after 3 consecutive physical hits")
	for _h in 6:
		ws.apply_damage(boss, 2, "test", "physical")
	eq(boss.resist("physical"), mini(75, r0 + 50), "adaptive ward stops after two adaptations (no hard immunity)")

	# 4b. Adaptive ward does not trigger at depth 2 (early-boss spike guard).
	ws.depth = 2
	var r2 := boss.resist("fire")
	for _h in 3:
		ws.apply_damage(boss, 2, "test", "fire")
	eq(boss.resist("fire"), r2, "no adaptive ward below depth 3")
	ws.depth = 3

	# 5. Elite secondary synergy.
	var e_cinder := ws._new_monster("catalogued_dead", Vector2i(2, 1))
	ws._apply_elite(e_cinder, "cinder")
	ok(e_cinder.specials.has("cinder_bolt") and e_cinder.specials.has("lay_hazard"), "cinder elite combines bolt + lay_hazard")


func test_turtling_detection_matches_wait_stamp() -> void:
	var w := TestHelpers.ascii_world([
		"#########",
		"#@......#",
		"#########",
	], {}, "human", "fallen_knight", 61)
	ok(not w._player_is_turtling(), "not turtling before any wait")
	w.player_wait()
	ok(w._player_is_turtling(), "turtling right after player_wait (wait_turn == turns)")
	w.turns += 1
	ok(not w._player_is_turtling(), "wait stamp expires once turns advance")


func test_fast_monster_flanks_on_equal_distance_tie() -> void:
	# Plain step_down from (3,2) picks (2,2) (first downhill tile in DIRS_8
	# order). With an ally at (2,3), the fast rat must prefer (2,1):
	# equal distance to the player, greater spread from its ally.
	var w := TestHelpers.ascii_world([
		"#####",
		"#@..#",
		"#..r#",
		"#.g.#",
		"#####",
	], {"r": "warren_rat", "g": "ghoul"}, "human", "fallen_knight", 62)
	var rat := TestHelpers.monster(w, "warren_rat")
	rat.awake = true
	rat.flags["spec_cd"] = 5
	w.update_fov()
	w._monster_turn(rat)
	eq(rat.pos, Vector2i(2, 1), "fast monster flanks instead of queueing behind its ally")


func test_squad_pick_complements_first_role() -> void:
	var table := [
		{"id": "ossuary_arbalest", "weight": 5},
		{"id": "iron_bulwark", "weight": 1},
		{"id": "inquisition_cantor", "weight": 1},
		{"id": "ghoul", "weight": 5},
	]
	var roles := {"ossuary_arbalest": "ranged", "iron_bulwark": "frontline", "inquisition_cantor": "support", "ghoul": "melee"}
	var rng := Rng.new(7)
	eq(DungeonGen._squad_pick(table, roles, ["ranged"], rng), "iron_bulwark", "ranged first pick is screened by a frontline")
	eq(DungeonGen._squad_pick(table, roles, ["support"], rng), "iron_bulwark", "support first pick gets a frontline guard")
	eq(DungeonGen._squad_pick(table, roles, ["frontline"], rng), "ossuary_arbalest", "frontline first pick gains ranged backup")
	var one_role := [{"id": "ghoul", "weight": 1}, {"id": "warren_rat", "weight": 1}]
	var roles2 := {"ghoul": "melee", "warren_rat": "melee"}
	ok(roles2.has(DungeonGen._squad_pick(one_role, roles2, ["melee"], rng)), "single-role tables fall back to the full table")


func test_ai_boss_no_flee_support_protect_and_flank_orbit() -> void:
	# 1. Boss/unique at low HP never picks GOAL_FLEE.
	var wb := TestHelpers.ascii_world([
		"#########",
		"#@...k..#",
		"#.......#",
		"#########",
	], {"k": "marshal_krell"}, "human", "fallen_knight", 71)
	var boss := TestHelpers.monster(wb, "marshal_krell")
	boss.hp = 1
	boss.awake = true
	wb.update_fov()
	ok(wb._monster_ai_goal(boss, true) != World.GOAL_FLEE, "boss never chooses GOAL_FLEE at low HP")

	# 2. Non-support monster does not choose GOAL_PROTECT; support monster does.
	var wp := TestHelpers.ascii_world([
		"#########",
		"#@...gsc#",
		"#.......#",
		"#########",
	], {"g": "ghoul", "s": "catalogued_dead", "c": "inquisition_cantor"}, "human", "fallen_knight", 72)
	var injured := TestHelpers.monster(wp, "catalogued_dead")
	injured.hp = 1
	var ghoul := TestHelpers.monster(wp, "ghoul")
	var cantor := TestHelpers.monster(wp, "inquisition_cantor")
	wp.update_fov()
	ok(wp._monster_ai_goal(ghoul, true) != World.GOAL_PROTECT, "non-support ghoul does not pick GOAL_PROTECT")
	ghoul.hp = 0
	wp.current_floor().actors.erase(ghoul)
	eq(wp._monster_ai_goal(cantor, true), World.GOAL_PROTECT, "support cantor picks GOAL_PROTECT for injured ally")

	# 3. _ai_flank_step keeps qd <= dist (orbits/closes, never walks away).
	var wf := TestHelpers.ascii_world([
		"###########",
		"#@........#",
		"#...g.....#",
		"#.....r...#",
		"#.........#",
		"###########",
	], {"g": "ghoul", "r": "warren_rat"}, "human", "fallen_knight", 73)
	var rat := TestHelpers.monster(wf, "warren_rat")
	var dist_before := Grid.chebyshev(rat.pos, wf.player.pos)
	var step := wf._ai_flank_step(rat, wf.current_floor())
	ok(Grid.chebyshev(step, wf.player.pos) <= dist_before, "flank step keeps distance <= current (%d -> %d)" % [dist_before, Grid.chebyshev(step, wf.player.pos)])


func test_dist_map_invalidated_on_door_lever_and_sealed_unlock() -> void:
	# 1. Secret door opening invalidates _player_dist_pos.
	var ws := TestHelpers.ascii_world([
		"#######",
		"#@.#..#",
		"#..#..#",
		"#######",
	], {}, "human", "fallen_knight", 81)
	var ms := ws.current_floor()
	var sdoor := Vector2i(3, 1)
	ms.features.append({"x": sdoor.x, "y": sdoor.y, "kind": "secret_door", "sub": "", "revealed": true, "used": false})
	var _d0 := ws.player_distance_map()
	eq(ws._player_dist_pos, ws.player.pos, "distance map cached at player pos")
	ws._open_secret_door(sdoor)
	ok(ws._player_dist_pos != ws.player.pos, "secret door open invalidates _player_dist_pos")

	# 2. Override lever toggle invalidates _player_dist_pos.
	var wl := TestHelpers.ascii_world([
		"#######",
		"#@.#..#",
		"#..#..#",
		"#######",
	], {}, "human", "fallen_knight", 82)
	var ml := wl.current_floor()
	var lpos := Vector2i(2, 1)
	var gpos := Vector2i(3, 1)
	ml.features.append({"x": lpos.x, "y": lpos.y, "kind": "override_lever", "sub": "", "link_id": "p1", "revealed": true, "used": false})
	ml.features.append({"x": gpos.x, "y": gpos.y, "kind": "portcullis", "sub": "", "link_id": "p1", "open": false, "revealed": true, "used": false})
	var _dl := wl.player_distance_map()
	eq(wl._player_dist_pos, wl.player.pos, "distance map cached before lever toggle")
	ok(wl.player_interact(lpos), "override lever toggled")
	ok(wl._player_dist_pos != wl.player.pos, "override lever invalidates _player_dist_pos")

	# 3. Guardian death unlocking DOOR_SEALED invalidates _player_dist_pos.
	var wd := TestHelpers.ascii_world([
		"#######",
		"#@.g#.#",
		"#######",
	], {"g": "ghoul"}, "human", "fallen_knight", 83)
	var md := wd.current_floor()
	var guard := TestHelpers.monster(wd, "ghoul")
	guard.tags.append("guardian")
	md.exit_pos = Vector2i(4, 1)
	md.set_tile(md.exit_pos, Tiles.DOOR_SEALED)
	var _dd := wd.player_distance_map()
	eq(wd._player_dist_pos, wd.player.pos, "distance map cached before sealed door unlock")
	wd._kill_monster(guard)
	ok(wd._player_dist_pos != wd.player.pos, "sealed door unlock invalidates _player_dist_pos")
	eq(md.get_tile(md.exit_pos), Tiles.DOOR_OPEN, "sealed door opened")
