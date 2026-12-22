extends TestCase
## Automated verification for T3.2 covenants, T3.3 rival delvers, T4.1 echoes,
## and T4.3 oath-burning desperation escape + Auditor-Hunter (SAVE_VERSION := 15).


func test_t32_covenants_curse_bargain_and_taboo() -> void:
	var w := World.new_run(db(), 3201, "human", "fallen_knight", "Covenant")
	var def_before := w.player.stat("defense")
	var mgt_before := w.player.stat("might")
	ok(w.player_take_covenant("iron_debt"), "swears iron_debt covenant")
	ok(not w.player_take_covenant("iron_debt"), "cannot swear same covenant twice")
	eq(w.player.stat("defense"), def_before + 2, "iron_debt adds +2 defense")
	eq(w.player.stat("might"), mgt_before + 1, "iron_debt adds +1 might")

	# Curse-lock bargain locks equipped weapon and grants oath_lock bonuses
	var wep := w.player.equipped("weapon")
	if wep == null:
		wep = w._new_item("notched_longsword")
		w.player.equipment["weapon"] = wep
	var will_before := w.player.stat("will")
	ok(w.player_take_curse_bargain("weapon"), "curse-lock bargain accepted")
	eq(wep.buc, "cursed", "bargain curses equipped weapon")
	eq(w.player.stat("will"), will_before + 2, "oath_lock adds +2 will")

	# Save/load preserves covenants cleanly
	var errs: PackedStringArray = []
	var reloaded := World.from_dict(db(), w.to_dict(), errs)
	eq(errs.size(), 0, "v15 save round-trip clean: %s" % ", ".join(errs))
	eq(reloaded.player.stat("defense"), def_before + 2, "covenant defense survives reload")

	# Breaking iron_debt taboo (healing item) removes boon and raises Subjugation
	var subj_before := w.subjugation
	var salve := w._new_item("healing_salve")
	w.player.inventory.append(salve)
	w.player.hp = maxi(1, w.player.hp - 2)
	w.player_use(w.player.inventory.size() - 1)
	ok(not (w.covenants_state["active"] as Array).has("iron_debt"), "taboo removes iron_debt")
	ok((w.covenants_state["broken"] as Array).has("iron_debt"), "taboo records iron_debt as broken")
	ok(w.subjugation >= subj_before + 1, "breaking taboo raises Subjugation")
	eq(w.player.stat("defense"), def_before, "iron_debt bonus removed after break")


func test_t33_rivals_advance_deterministically_without_touching_world_rng() -> void:
	var a := World.new_run(db(), 3301, "human", "fallen_knight", "RivalA")
	var b := World.new_run(db(), 3301, "human", "fallen_knight", "RivalB")
	eq(JSON.stringify(a.rivals_state), JSON.stringify(b.rivals_state), "rival init is deterministic")
	var rng_before := a.rng.get_state_string()
	a.turns = Rivals.RIVAL_INTERVAL
	var moved := Rivals.advance_if_due(a)
	eq(moved, 2, "both rivals advance on coarse tick")
	eq(a.rng.get_state_string(), rng_before, "rivals never consume main World RNG")
	for rv in a.rivals_state["rivals"]:
		ok(String(rv["floor_id"]) != "sealed_stair", "rivals never enter sealed_stair")
	var traces: Dictionary = a.rivals_state["traces"]
	ok(not traces.is_empty(), "advancing rivals records floor traces")
	var tfid := String(traces.keys()[0])
	var fm := FloorMap.new()
	fm.floor_id = tfid
	fm.setup(8, 8)
	fm.rooms.append(Rect2i(1, 1, 5, 5))
	for y in range(1, 6):
		for x in range(1, 6):
			fm.set_tile(Vector2i(x, y), Tiles.FLOOR)
	ok(Rivals.stamp_trace_on_floor(a, fm), "stamps rival_trace feature on floor")
	ok(Ecology.label(fm.features[0]).find("footprints") >= 0, "Ecology labels rival footprint")

	# Fallback scan works when m.rooms is empty (e.g. after save reload).
	var fm_no_rooms := FloorMap.new()
	fm_no_rooms.floor_id = tfid
	fm_no_rooms.setup(6, 6)
	fm_no_rooms.set_tile(Vector2i(4, 3), Tiles.FLOOR)
	ok(Rivals.stamp_trace_on_floor(a, fm_no_rooms), "stamps rival_trace via floor fallback when rooms empty")
	eq(int(fm_no_rooms.features[0]["x"]), 4, "fallback placed trace on valid floor x")
	eq(int(fm_no_rooms.features[0]["y"]), 3, "fallback placed trace on valid floor y")


func test_t41_echoes_parse_and_cap_to_floor_budget() -> void:
	eq(Echoes.parse_morgue_text("").size(), 0, "blank morgue returns empty")
	var sample := """=== ABYSSAL SOVEREIGN — MORGUE FILE ===
Outcome:   Loss: Catalogued
Cause:     Slain by ghoul in Ossuary Warrens

OldHero, Human Fallen Knight — Level 20 (Exile)
Turns: 1200   Seed: 99   Depth: Sphere 1 (Ossuary Warrens)
"""
	var info := Echoes.parse_morgue_text(sample)
	eq(String(info.get("name", "")), "OldHero", "parses hero name")
	eq(int(info.get("level", 0)), 20, "parses hero level")
	eq(int(info.get("depth", 0)), 1, "parses death depth")

	var w := World.new_run(db(), 4101, "human", "fallen_knight", "EchoHost")
	var echo := w.spawn_echo_from_morgue(sample)
	ok(echo != null, "spawns echo on matching depth")
	ok(echo.stat("max_hp") <= 12 + 1 * 8, "caps Lv 20 echo HP to Sphere 1 budget")
	ok(echo.tags.has("echo"), "marks echo tag")

	w.depth = 3
	ok(w.spawn_echo_from_morgue(sample) == null, "does not spawn Sphere 1 echo on Sphere 3")


func test_t43_oath_burn_desperation_escape_and_auditor_hunter() -> void:
	var w := World.new_run(db(), 4301, "human", "fallen_knight", "Desperate")
	ok(not w.player_burn_oath(), "refuses oath burn above 35% HP")
	var max_before := int(w.player.base["max_hp"])
	var pos_before := w.player.pos
	w.player.hp = 1
	ok(w.player_burn_oath(), "oath burn succeeds at low HP")
	ok(w.oath_burn_used, "marks oath_burn_used")
	ok(w.auditor_active and not w.auditor_slain, "activates Auditor-Hunter")
	ok(w.player.pos != pos_before, "blinks player to safe distant tile")
	ok(w.player.has_status("veiled"), "grants veiled status")
	eq(int(w.player.base["max_hp"]), maxi(4, max_before - 2), "applies -2 max HP scar when no contract active")
	ok(not w.player_burn_oath(), "cannot burn oath twice")

	var hunter: Actor = null
	for a in w.current_floor().actors:
		if a.tags.has("auditor_hunter"):
			hunter = a
			break
	ok(hunter != null, "Auditor-Hunter spawned on current floor")
	w._kill_monster(hunter)
	ok(w.auditor_slain and not w.auditor_active, "slaying Auditor-Hunter ends the hunt")
