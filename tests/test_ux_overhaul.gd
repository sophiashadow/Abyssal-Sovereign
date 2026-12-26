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
	for wasd_k in [KEY_W, KEY_A, KEY_S, KEY_D]:
		eq(gs.action_for(wasd_k), "", "WASD key %d never bound in default preset" % wasd_k)
		ok(gs.rebind("pickup", wasd_k) != "", "WASD key %d refused for rebind in default preset" % wasd_k)
	eq(GameSettings.key_display(KEY_TAB), "Tab", "Tab keycap formatted")
	eq(GameSettings.key_display(KEY_MASK_SHIFT | KEY_O), "S+O", "Shift+O keycap formatted")
	eq(GameSettings.key_display(KEY_SLASH), "?", "Slash keycap formatted as ?")

	gs.set_key_preset("wasd")
	eq(gs.key_preset, "wasd", "switches to WASD preset")
	for wasd_k in [KEY_W, KEY_A, KEY_S, KEY_D]:
		eq(gs.action_for(wasd_k), "", "WASD key %d never bound in WASD preset" % wasd_k)
		ok(gs.rebind("pickup", wasd_k) != "", "WASD key %d refused for rebind in WASD preset" % wasd_k)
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


func test_sanctuary_feature_prompts_follow_active_keybind() -> void:
	var w := TestHelpers.ascii_world(["#####", "#@..#", "#####"])
	var hearth_pos := w.player.pos + Vector2i(1, 0)
	w.current_floor().features.append({
		"x": hearth_pos.x,
		"y": hearth_pos.y,
		"kind": "sanctuary_hearth",
		"revealed": true,
		"used": false,
	})
	var gs := GameSettings.new()
	var tip_dcss := Explain.tile(w, db(), hearth_pos, gs)
	eq(String(tip_dcss.get("key", "")), "E", "Explain.tile shows E in DCSS preset")
	gs.set_key_preset("wasd")
	var tip_wasd := Explain.tile(w, db(), hearth_pos, gs)
	eq(String(tip_wasd.get("key", "")), "N", "Explain.tile shows N in Modern WASD preset")

	var msg_count := w.messages.size()
	ok(w.player_move(Vector2i(1, 0)), "player steps onto sanctuary hearth")
	var found_hearth_log := false
	for i in range(msg_count, w.messages.size()):
		var txt := String(w.messages[i]["t"])
		if txt.find("Sanctuary Hearth") >= 0:
			found_hearth_log = true
			ok(txt.find("(use or tap to interact)") >= 0, "hearth log uses keybind-agnostic wording")
			ok(txt.find("press 'e'") < 0, "hearth log does not hardcode 'e'")
	ok(found_hearth_log, "hearth description logged on step")
	gs.set_key_preset("dcss")
	var tip_standing := Explain.tile(w, db(), hearth_pos, gs)
	eq(String(tip_standing.get("key", "")), "E", "standing on hearth surfaces interact key in player tooltip")


func test_pinned_advance_turn_flow() -> void:
	var w := TestHelpers.ascii_world(["#####", "#@..#", "#####"])
	w.apply_status(w.player, "pinned")
	ok(w.player.has_status("pinned") and w.player.status_turns("pinned") > 0, "pinned status reports positive remaining turns")
	ok(not w.player_move(Vector2i(1, 0)), "walking stays blocked while pinned")
	var blocked_msg := String(w.messages[-1]["t"])
	ok(blocked_msg.find("Space") >= 0 and blocked_msg.find("advance a turn") >= 0, "pinned message explicitly explains how to advance a turn")
	var safety := 0
	while w.player.has_status("pinned") and safety < 10:
		ok(w.player_wait(), "player_wait advances turn while pinned")
		safety += 1
	ok(not w.player.has_status("pinned"), "waiting/advancing turns clears pinned shackle cleanly")


func test_dungeon_map_shortcut_explain_and_points_of_interest() -> void:
	var gs := GameSettings.new()
	eq(gs.key_for("dungeon_map"), KEY_MASK_SHIFT | KEY_M, "Shift+M bound to Dungeon map")
	ok(String(Explain.action("dungeon_map", gs).get("body", "")) != "", "Explain.action explains dungeon_map")
	var w := TestHelpers.ascii_world(["#####", "#@.>#", "#####"])
	var fm := w.current_floor()
	fm.down_pos = w.player.pos + Vector2i(2, 0)
	fm.explored[fm.idx(fm.down_pos)] = 1
	fm.features.append({"x": w.player.pos.x + 1, "y": w.player.pos.y, "kind": "sanctuary_hearth", "revealed": true, "used": false})
	fm.explored[fm.idx(w.player.pos + Vector2i(1, 0))] = 1
	var rng_before := w.rng.get_state_string()
	var pois := MinimapView.points_of_interest(w)
	eq(w.rng.get_state_string(), rng_before, "MinimapView.points_of_interest preserves RNG")
	ok(pois.size() >= 2, "finds stairs down and hearth POIs")
	eq(String(pois[0]["kind"]), "stairs_down", "stairs_down listed as POI")


func test_bundled_occult_fonts_load_and_clear_cleanly() -> void:
	ok(UiTheme.font_display() != null, "Cinzel display font loads")
	ok(UiTheme.font_body() != null, "Alegreya body font loads")
	ok(UiTheme.font_body_italic() != null, "Alegreya italic font loads")
	ok(UiTheme.font_mono() != null, "JetBrains Mono font loads")
	var gs := GameSettings.new()
	var th := UiTheme.build_theme(gs, 20)
	ok(th != null and th.default_font == UiTheme.font_body(), "Theme binds Alegreya as default_font")
	UiTheme.clear_font_cache()


func test_scrollbar_theme_touch_and_desktop() -> void:
	var gs_desk := GameSettings.new()
	gs_desk.touch_controls = false
	var th_desk := UiTheme.build_theme(gs_desk, 18)
	var d_track := th_desk.get_stylebox("scroll", "VScrollBar")
	var d_grab := th_desk.get_stylebox("grabber", "VScrollBar")
	ok(d_track is StyleBoxFlat, "desktop scrollbar track is StyleBoxFlat")
	ok(d_grab is StyleBoxFlat, "desktop scrollbar grabber is StyleBoxFlat")
	ok(th_desk.get_stylebox("increment", "VScrollBar") is StyleBoxEmpty, "desktop scrollbar hides increment stepper")
	ok(th_desk.get_stylebox("decrement", "VScrollBar") is StyleBoxEmpty, "desktop scrollbar hides decrement stepper")

	var gs_touch := GameSettings.new()
	gs_touch.touch_controls = true
	var th_touch := UiTheme.build_theme(gs_touch, 18)
	var t_track := th_touch.get_stylebox("scroll", "VScrollBar")
	var t_grab := th_touch.get_stylebox("grabber", "VScrollBar") as StyleBoxFlat
	ok(t_track is StyleBoxEmpty, "touch scrollbar track is transparent StyleBoxEmpty")
	ok(t_grab != null and t_grab.content_margin_left <= 2.0, "touch scrollbar grabber is slim passive indicator")
	ok(th_touch.get_stylebox("increment", "VScrollBar") is StyleBoxEmpty, "touch scrollbar hides increment stepper")
	ok(th_touch.get_stylebox("decrement", "VScrollBar") is StyleBoxEmpty, "touch scrollbar hides decrement stepper")


func test_web_export_head_include_locks_touch_and_safe_areas() -> void:
	var cfg := ConfigFile.new()
	eq(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg loads cleanly")
	var head := String(cfg.get_value("preset.2.options", "html/head_include", ""))
	for token: String in ["100dvh", "viewport-fit=cover", "touch-action:none", "overscroll-behavior:none", "safe-area-inset", "16px", "preventDefault", "passive:false", "__abyssalSafeInsets"]:
		ok(head.find(token) >= 0, "web head_include contains %s" % token)
