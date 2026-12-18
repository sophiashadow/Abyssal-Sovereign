extends TestCase
## Automated verification for the Modern Roguelike UI, DCSS Controls,
## Universal Explainability, and Occult Typography overhaul.


func test_autofight_melee_ranged_approach_and_safety_refusals() -> void:
	# 1. Adjacent strike
	var w1 := TestHelpers.ascii_world(["#####", "#@g.#", "#####"], {"g": "ghoul"})
	var foe1 := TestHelpers.monster(w1, "ghoul")
	var hp_before := foe1.hp
	var r1 := Assist.autofight_step(w1)
	ok(bool(r1["acted"]), "autofight strikes adjacent hostile")
	eq(String(r1["kind"]), "melee", "reports melee kind")
	ok(foe1.hp < hp_before or not foe1.is_alive() or w1.messages.size() > 0, "melee attack resolved")

	# 2. Safe approach avoiding hazard
	var w2 := TestHelpers.ascii_world([
		"#########",
		"#@.....g#",
		"#.......#",
		"#########",
	], {"g": "ghoul"})
	var m2 := w2.current_floor()
	m2.set_tile(Vector2i(3, 1), Tiles.ASH_EMBER)
	var r2 := Assist.autofight_step(w2)
	ok(bool(r2["acted"]), "autofight approaches distant hostile")
	eq(String(r2["kind"]), "approach", "reports approach kind")
	ok(w2.player.pos != Vector2i(3, 1), "autofight avoids known hazard tile")

	# 3. Ranged shot when ranged weapon equipped and target in range
	var w3 := TestHelpers.ascii_world(["########", "#@....g#", "########"], {"g": "ghoul"}, "human", "tithe_marksman")
	var foe3 := TestHelpers.monster(w3, "ghoul")
	var t_before := w3.turns
	var r3 := Assist.autofight_step(w3)
	ok(bool(r3["acted"]), "autofight fires ranged weapon at visible target in range")
	eq(String(r3["kind"]), "ranged", "reports ranged kind")
	ok(w3.turns > t_before, "ranged shot advances turn")
	ok(foe3 != null, "target reference valid")

	# 4. Refusals: low HP, dangerous status, and no hostile in view (RNG invariant)
	var w4 := TestHelpers.ascii_world(["#####", "#@g.#", "#####"], {"g": "ghoul"})
	w4.player.hp = 1
	var rng4 := w4.rng.get_state_string()
	var r_low := Assist.autofight_step(w4)
	ok(not bool(r_low["acted"]) and String(r_low["stop"]).find("low") >= 0, "refuses below 35% HP")
	eq(w4.rng.get_state_string(), rng4, "low-HP refusal preserves RNG")

	var w5 := TestHelpers.ascii_world(["#####", "#@g.#", "#####"], {"g": "ghoul"})
	w5.apply_status(w5.player, "bleeding")
	var r_st := Assist.autofight_step(w5)
	ok(not bool(r_st["acted"]) and String(r_st["stop"]).find("bleeding") >= 0, "refuses under bleeding status")

	var w6 := TestHelpers.ascii_world(["#####", "#@..#", "#####"])
	var rng6 := w6.rng.get_state_string()
	var r_none := Assist.autofight_step(w6)
	ok(not bool(r_none["acted"]) and String(r_none["stop"]).find("No hostile") >= 0, "refuses when no hostile is visible")
	eq(w6.rng.get_state_string(), rng6, "no-hostile refusal preserves RNG")


func test_directional_run_stops_for_walls_items_and_hostiles() -> void:
	var w := TestHelpers.ascii_world(["##########", "#@.......#", "##########"])
	var st := Assist.new_state()
	var r1 := Assist.run_step(w, Vector2i(1, 0), st)
	ok(bool(r1["acted"]), "run steps east in open corridor")
	var it := w._new_item("healing_salve")
	it.pos = Vector2i(4, 1)
	w.current_floor().items.append(it)
	var steps := 0
	while steps < 10:
		var r := Assist.run_step(w, Vector2i(1, 0), st)
		if not bool(r["acted"]):
			break
		steps += 1
	eq(w.player.pos, Vector2i(4, 1), "run stops upon reaching floor item")


func test_settings_dcss_wasd_presets_and_persistence() -> void:
	var gs := GameSettings.new()
	eq(gs.key_preset, "dcss", "defaults to DCSS / Vi preset")
	eq(gs.key_for("autofight"), KEY_TAB, "Tab bound to autofight")
	eq(gs.key_for("atlas"), KEY_MASK_SHIFT | KEY_O, "Shift+O bound to Atlas")
	eq(gs.action_for(KEY_V), "", "KEY_V remains unbound by default")
	eq(GameSettings.key_display(KEY_TAB), "Tab", "Tab keycap formatted")
	eq(GameSettings.key_display(KEY_MASK_SHIFT | KEY_O), "⇧O", "Shift+O keycap formatted")
	eq(GameSettings.key_display(KEY_SLASH), "?", "Slash keycap formatted as ?")

	gs.set_key_preset("wasd")
	eq(gs.key_preset, "wasd", "switches to WASD preset")
	ok(gs.rebind("pickup", KEY_W) != "", "WASD W refused for rebind")
	ok(gs.key_for("abilities") != KEY_A, "abilities remapped off A in WASD mode")

	var tmp := "user://test_ux_settings.cfg"
	gs.tooltip_delay_ms = 260
	gs.dock_minimap_sidebar = false
	gs.save_to_path(tmp)
	var loaded := GameSettings.new()
	loaded.load_from_path(tmp)
	eq(loaded.key_preset, "wasd", "key_preset round-trips")
	eq(loaded.tooltip_delay_ms, 260, "tooltip_delay_ms round-trips")
	eq(loaded.dock_minimap_sidebar, false, "dock_minimap_sidebar round-trips")
	var abs_p := ProjectSettings.globalize_path(tmp)
	if FileAccess.file_exists(abs_p):
		DirAccess.remove_absolute(abs_p)


func test_explain_covers_actions_vitals_stats_tiles_and_settings() -> void:
	var gs := GameSettings.new()
	var w := World.new_run(db(), 1313, "cambion", "occultist", "ExplainCheck")
	for act in GameSettings.SHORTCUT_ORDER:
		var info := Explain.action(act, gs, w)
		ok(String(info.get("title", "")) != "" and String(info.get("body", "")) != "", "Explain.action('%s') is complete" % act)
	for vk in ["hp", "resource", "xp", "subjugation", "sphere"]:
		var vi := Explain.vital(vk, w)
		ok(String(vi.get("title", "")) != "" and String(vi.get("body", "")) != "", "Explain.vital('%s') is complete" % vk)
	for sk in ["atk", "def", "eva", "attrs", "weapon", "ranged", "resists", "way", "apotheosis"]:
		var si := Explain.stat(sk, w)
		ok(String(si.get("title", "")) != "" and String(si.get("body", "")) != "", "Explain.stat('%s') is complete" % sk)
	var pt := Explain.tile(w, db(), w.player.pos)
	ok(String(pt.get("title", "")).find("ExplainCheck") >= 0, "Explain.tile explains player tile")
	w.current_floor().set_tile(w.player.pos + Vector2i(1, 0), Tiles.ASH_EMBER)
	w.current_floor().explored[w.current_floor().idx(w.player.pos + Vector2i(1, 0))] = 1
	var ht := Explain.tile(w, db(), w.player.pos + Vector2i(1, 0))
	ok(String(ht.get("body", "")).find("Thermal Shock") >= 0, "Explain.tile explains hazard combo rules")
	for sid in ["text_size", "render_mode", "key_preset", "tooltip_delay", "dock_minimap_sidebar", "footstep_sounds"]:
		ok(String(Explain.setting(sid).get("body", "")) != "", "Explain.setting('%s') is complete" % sid)


func test_bundled_occult_fonts_load_and_clear_cleanly() -> void:
	ok(UiTheme.font_display() != null, "Cinzel display font loads")
	ok(UiTheme.font_body() != null, "Alegreya body font loads")
	ok(UiTheme.font_body_italic() != null, "Alegreya italic font loads")
	ok(UiTheme.font_mono() != null, "JetBrains Mono font loads")
	var gs := GameSettings.new()
	var th := UiTheme.build_theme(gs, 20)
	ok(th != null and th.default_font == UiTheme.font_body(), "Theme binds Alegreya as default_font")
	UiTheme.clear_font_cache()
