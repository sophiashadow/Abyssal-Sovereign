extends TestCase
## Unit tests for distinct boss Phase 2 mechanics, systemic elemental/tile combos,
## adaptive ward telemetry, and Explain tooltips for the new state badges.


func _events_of_type(w: World, ev_type: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ev in w.events:
		if String(ev.get("kind", "")) == ev_type:
			out.append(ev)
	return out


func _spawn_boss_world(boss_id: String, seed_val: int) -> Dictionary:
	var w := TestHelpers.ascii_world([
		"###########",
		"#.........#",
		"#...@...b.#",
		"#.........#",
		"#.........#",
		"###########",
	], {"b": boss_id}, "human", "fallen_knight", seed_val)
	w.depth = 3
	var m := w.current_floor()
	var b := TestHelpers.monster(w, boss_id)
	b.unique = true
	b.awake = true
	b.hp = maxi(1, b.stat("max_hp") / 2)
	w.update_fov()
	w.events.clear()
	return {"world": w, "floor": m, "boss": b}


func test_distinct_boss_phase2_mechanics() -> void:
	# Choir Cantor Prime: Blinding Choir -> SOLAR_GLARE ring + exposure + perception_fog
	var c := _spawn_boss_world("choir_cantor_prime", 101)
	var cw: World = c["world"]
	var cm: FloorMap = c["floor"]
	var cb: Actor = c["boss"]
	var cb_origin := cb.pos
	cw._monster_turn(cb)
	ok(cb.flags.has("phase2"), "choir cantor enters phase2")
	eq(cm.get_tile(cb_origin + Vector2i(-1, 0)), Tiles.SOLAR_GLARE, "choir cantor lays SOLAR_GLARE")
	ok(cw.player.has_status("exposure"), "choir cantor applies exposure")
	ok(cw.player.has_status("perception_fog"), "choir cantor applies perception_fog")
	eq(_events_of_type(cw, "boss_phase2").size(), 1, "choir cantor emits boss_phase2 event")

	# Master Smelter Prosay: Slag Breach -> ASH_EMBER ring + deferred telegraph slam
	var s := _spawn_boss_world("master_smelter_prosay", 102)
	var sw: World = s["world"]
	var sm: FloorMap = s["floor"]
	var sb: Actor = s["boss"]
	var sb_origin := sb.pos
	var hp_before := sw.player.hp
	sw._monster_turn(sb)
	ok(sb.flags.has("phase2"), "smelter enters phase2")
	eq(sm.get_tile(sb_origin + Vector2i(1, 0)), Tiles.ASH_EMBER, "smelter lays ASH_EMBER")
	ok(sb.flags.has("telegraph_x") and sb.flags.has("telegraph_y"), "smelter keeps telegraph armed for next turn")
	eq(sw.player.hp, hp_before, "smelter does not resolve telegraph on entry turn")
	eq(_events_of_type(sw, "telegraph").size(), 1, "smelter emits telegraph event")

	# Iron Auditor: Audit Lockdown -> pinned + sundered on player, braced on boss
	var a := _spawn_boss_world("iron_auditor", 103)
	var aw: World = a["world"]
	var ab: Actor = a["boss"]
	aw._monster_turn(ab)
	ok(aw.player.has_status("pinned"), "iron auditor pins player")
	ok(aw.player.has_status("sundered"), "iron auditor sunders player")
	ok(ab.has_status("braced"), "iron auditor braces self")

	# Binder Malakor: Unwritten Seam -> MIASMA ring + drains player resource
	var b := _spawn_boss_world("binder_malakor", 104)
	var bw: World = b["world"]
	var bm: FloorMap = b["floor"]
	var bb: Actor = b["boss"]
	var bb_origin := bb.pos
	bw.player.resource = 5
	bw._monster_turn(bb)
	eq(bm.get_tile(bb_origin + Vector2i(0, 1)), Tiles.MIASMA, "malakor lays MIASMA")
	eq(bw.player.resource, 2, "malakor drains 3 resource")

	# Decreer Octavius: False Decree -> subjugation +2 + iron_skin + event
	var d := _spawn_boss_world("decreer_octavius", 105)
	var dw: World = d["world"]
	var db: Actor = d["boss"]
	dw.subjugation = 0
	dw._monster_turn(db)
	eq(dw.subjugation, mini(dw.chain_limit(), 2), "octavius surges subjugation by 2")
	ok(db.has_status("iron_skin"), "octavius gains iron_skin")
	eq(_events_of_type(dw, "subjugation").size(), 1, "octavius emits subjugation event")

	# Preliator Sentinel: The Final Audit -> SOLAR_GLARE cross + perception_fog + deferred telegraph
	var p := _spawn_boss_world("preliator_sentinel", 106)
	var pw: World = p["world"]
	var pm: FloorMap = p["floor"]
	var pb: Actor = p["boss"]
	var pb_origin := pb.pos
	pw._monster_turn(pb)
	eq(pm.get_tile(pb_origin + Vector2i(0, 2)), Tiles.SOLAR_GLARE, "sentinel lays SOLAR_GLARE cross at range 2")
	ok(pw.player.has_status("perception_fog"), "sentinel applies perception_fog")
	ok(pb.flags.has("telegraph_x") and pb.flags.has("telegraph_y"), "sentinel arms deferred telegraph slam")

	# Jailer of the Seventh: Rime Lockdown -> RIME_ICE ring + chilled
	var j := _spawn_boss_world("jailer_of_the_seventh", 107)
	var jw: World = j["world"]
	var jm: FloorMap = j["floor"]
	var jb: Actor = j["boss"]
	var jb_origin := jb.pos
	jw._monster_turn(jb)
	eq(jm.get_tile(jb_origin + Vector2i(-1, 0)), Tiles.RIME_ICE, "jailer lays RIME_ICE")
	ok(jw.player.has_status("chilled"), "jailer chills player")


func test_elemental_and_tile_combos_and_events() -> void:
	var w := TestHelpers.ascii_world([
		"#########",
		"#@..g...#",
		"#########",
	], {"g": "catalogued_dead"}, "human", "fallen_knight", 201)
	var m := w.current_floor()
	var g := TestHelpers.monster(w, "catalogued_dead")

	# radiant + hexed -> seal_break (+4, clears hexed)
	w.events.clear()
	w.apply_status(g, "hexed")
	var d_seal := w._apply_damage_combos(g, 3, "radiant")
	eq(d_seal, 7, "seal_break adds +4 damage")
	ok(not g.has_status("hexed"), "seal_break clears hexed")
	eq(String(_events_of_type(w, "combo")[0]["combo"]), "seal_break", "emits seal_break combo event")

	# void + exposure -> void_eclipse (+4)
	w.events.clear()
	w.apply_status(g, "exposure")
	eq(w._apply_damage_combos(g, 3, "void"), 7, "void_eclipse adds +4 damage")
	eq(String(_events_of_type(w, "combo")[0]["combo"]), "void_eclipse", "emits void_eclipse combo event")
	w._remove_status(g, "exposure")

	# fire + MIASMA -> miasma_ignition (+5, ASH_EMBER)
	w.events.clear()
	m.set_tile(g.pos, Tiles.MIASMA)
	eq(w._apply_damage_combos(g, 2, "fire"), 7, "miasma_ignition adds +5 damage")
	eq(m.get_tile(g.pos), Tiles.ASH_EMBER, "miasma_ignition turns MIASMA to ASH_EMBER")
	eq(String(_events_of_type(w, "combo")[0]["combo"]), "miasma_ignition", "emits miasma_ignition combo event")

	# cold + ASH_EMBER -> quench_steam (FLOOR + perception_fog)
	w.events.clear()
	m.set_tile(g.pos, Tiles.ASH_EMBER)
	w._apply_damage_combos(g, 2, "cold")
	eq(m.get_tile(g.pos), Tiles.FLOOR, "quench_steam clears ASH_EMBER to FLOOR")
	ok(g.has_status("perception_fog"), "quench_steam applies perception_fog")
	eq(String(_events_of_type(w, "combo")[0]["combo"]), "quench_steam", "emits quench_steam combo event")

	# physical + RIME_ICE (amount > 1) -> ice_shatter (+3, WATER_SHALLOW)
	w.events.clear()
	m.set_tile(g.pos, Tiles.RIME_ICE)
	eq(w._apply_damage_combos(g, 2, "physical"), 5, "ice_shatter adds +3 damage when amount > 1")
	eq(m.get_tile(g.pos), Tiles.WATER_SHALLOW, "ice_shatter converts RIME_ICE to WATER_SHALLOW")
	eq(String(_events_of_type(w, "combo")[0]["combo"]), "ice_shatter", "emits ice_shatter combo event")

	# radiant + WATER_SHALLOW -> water_glare (exposure)
	w.events.clear()
	m.set_tile(g.pos, Tiles.WATER_SHALLOW)
	w._apply_damage_combos(g, 2, "radiant")
	ok(g.has_status("exposure"), "water_glare applies exposure on WATER_SHALLOW")
	eq(String(_events_of_type(w, "combo")[0]["combo"]), "water_glare", "emits water_glare combo event")


func test_adaptive_ward_event_and_explain_badges() -> void:
	var c := _spawn_boss_world("marshal_krell", 301)
	var w: World = c["world"]
	var boss: Actor = c["boss"]
	w.events.clear()
	for _i in 3:
		w.apply_damage(boss, 2, "test", "fire")
	eq(String(boss.flags.get("adapted_type", "")), "fire", "adaptive ward records adapted_type flag")
	var ward_ev := false
	for ev in _events_of_type(w, "combo"):
		if String(ev.get("combo", "")) == "ward_adapt":
			ward_ev = true
			break
	ok(ward_ev, "adaptive ward emits ward_adapt combo event")

	boss.flags["phase2"] = 1
	boss.flags["telegraph_x"] = w.player.pos.x
	boss.flags["telegraph_y"] = w.player.pos.y
	var info := Explain.tile(w, w.db, boss.pos)
	ok(String(info.get("title", "")).contains("[Phase II]"), "Explain title shows Phase II badge")
	ok(String(info.get("meta", "")).contains("Adapted vs Fire"), "Explain meta shows adaptive ward type")
	ok(String(info.get("meta", "")).contains("WINDING UP SLAM"), "Explain meta warns of telegraphed slam")
