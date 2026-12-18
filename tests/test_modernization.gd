extends TestCase
## Automated verification for the Quality & Modernization pass:
## - Atomic GameSettings persistence & minimap_enabled toggle
## - AssetRegistry AtlasTexture memoization & cache clear
## - VfxLayer directional slashes, crit cross-slash + ring, & idle fast-path
## - MapView minimap toggle, hover tracking, & RNG/turn invariance
## - UiTheme, TitleBackdrop, tile-targeted talent aim, & look cursor controls


func test_settings_atomic_save_and_minimap_toggle() -> void:
	var gs := GameSettings.new()
	ok(gs.minimap_enabled, "minimap_enabled defaults to true")
	gs.minimap_enabled = false
	var tmp_path := "user://test_modernization_settings.cfg"
	var abs_path := ProjectSettings.globalize_path(tmp_path)
	var abs_tmp := abs_path + ".tmp"
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)
	if FileAccess.file_exists(abs_tmp):
		DirAccess.remove_absolute(abs_tmp)
	gs.save_to_path(tmp_path)
	ok(FileAccess.file_exists(abs_path), "settings file written cleanly")
	ok(not FileAccess.file_exists(abs_tmp), "atomic save leaves no .tmp file behind")

	var loaded := GameSettings.new()
	loaded.load_from_path(tmp_path)
	eq(loaded.minimap_enabled, false, "minimap_enabled=false round-trips through settings")

	# Corrupt value fallback keeps valid boolean default.
	var f := FileAccess.open(abs_path, FileAccess.WRITE)
	if f != null:
		f.store_string("[display]\nminimap_enabled=\"corrupt\"\n")
		f.close()
	var recovered := GameSettings.new()
	recovered.load_from_path(tmp_path)
	eq(recovered.minimap_enabled, true, "corrupt minimap_enabled falls back safely to default true")
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)


func test_asset_registry_atlas_texture_cache() -> void:
	var reg := AssetRegistry.new()
	var entry := reg.emblem_region("title_crest")
	ok(not entry.is_empty(), "title_crest emblem entry exists")
	var t1 := reg.make_atlas_texture(entry)
	var t2 := reg.make_atlas_texture(entry)
	ok(t1 != null, "make_atlas_texture produces AtlasTexture")
	ok(t1 == t2, "make_atlas_texture memoizes identical region requests")
	reg.clear_cache()
	var entry2 := reg.emblem_region("title_crest")
	var t3 := reg.make_atlas_texture(entry2)
	ok(t3 != null and t3 != t1, "clear_cache resets AtlasTexture cache")
	reg.clear_cache()


func test_vfx_directional_slash_and_crit() -> void:
	var vfx := VfxLayer.new()
	eq(vfx.step(0.016), false, "idle VfxLayer returns false")
	vfx.consume_events([
		{"serial": 1, "kind": "melee_hit", "actor_id": 7, "from": Vector2i(3, 3), "to": Vector2i(4, 4), "amount": 9, "dmg_type": "physical", "crit": true, "is_player": true}
	], 0, false)
	eq(vfx.slashes.size(), 1, "melee_hit spawns 1 directional slash")
	eq(Vector2i(vfx.slashes[0]["from"]), Vector2i(3, 3), "slash records attacker origin")
	eq(Vector2i(vfx.slashes[0]["to"]), Vector2i(4, 4), "slash records target tile")
	eq(bool(vfx.slashes[0]["crit"]), true, "slash records crit flag")
	ok(vfx.rings.size() >= 1, "critical hit spawns impact ring")
	eq(vfx.step(1.0), true, "final expiration frame returns true for cleanup redraw")
	ok(not vfx.has_active(), "effects clear cleanly")
	eq(vfx.step(0.016), false, "returns false again when idle")


func test_map_view_minimap_and_hover_rng_invariance() -> void:
	var w := World.new_run(db(), 9091, "human", "occultist", "MapCheck")
	var rng_before := w.rng.get_state_string()
	var turns_before := w.turns
	var reg := AssetRegistry.new()
	var mv := MapView.new()
	mv.world = w
	mv.registry = reg
	mv.size = Vector2(640, 480)
	eq(mv.minimap_enabled, true, "MapView minimap_enabled defaults true")
	mv.minimap_enabled = false
	eq(mv.minimap_enabled, false, "MapView minimap_enabled can be toggled")
	var tpos := mv.screen_to_tile(Vector2(320, 240))
	ok(tpos is Vector2i, "screen_to_tile returns Vector2i")
	mv.cancel_press()
	eq(w.rng.get_state_string(), rng_before, "MapView operations leave World RNG invariant")
	eq(w.turns, turns_before, "MapView operations spend zero turns")
	reg.clear_cache()
	mv.free()


func test_keyboard_tile_talent_aim_and_look_cursor() -> void:
	var gs := GameSettings.new()
	var th := UiTheme.build_theme(gs, 20)
	ok(th != null and th.default_font_size == 20, "UiTheme builds valid Godot Theme")
	var bd := TitleBackdrop.new()
	bd.reduced_motion = true
	ok(not bd.is_processing(), "TitleBackdrop stops per-frame process when reduced_motion is true")
	bd.free()

	var main: Control = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.db = db()
	main.settings = gs
	main.world = World.new_run(db(), 9191, "cambion", "occultist", "CursorCheck")
	# Learn veil_step (tile-targeted occultist talent) so it appears in learned_active_talents.
	main.world.player.talents["veil_step"] = 1
	main.screen = main.Screen.GAME
	var mv := MapView.new()
	mv.world = main.world
	mv.registry = main.registry
	main.add_child(mv)
	main.map = mv
	var lbl := Label.new()
	main.add_child(lbl)
	main.look_label = lbl

	main._activate_talent("veil_step")
	ok(not main.aim_mode.is_empty(), "tile-targeted talent enters aim_mode instead of blind-casting")
	eq(String(main.aim_mode.get("tid", "")), "veil_step", "aim_mode targets veil_step")
	var aim_start: Vector2i = main.aim_mode.get("target", Vector2i.ZERO)
	var ev_aim := InputEventKey.new()
	ev_aim.keycode = KEY_RIGHT
	ev_aim.pressed = true
	main._unhandled_input(ev_aim)
	eq(Vector2i(main.aim_mode.get("target", Vector2i.ZERO)), aim_start + Vector2i(1, 0), "directional key steps aim cursor right")
	main._cancel_aim()
	ok(main.aim_mode.is_empty(), "aim_mode cancels cleanly")

	main._toggle_look()
	ok(main.look_mode, "look_mode activates")
	var start_marker: Vector2i = main.map.marker
	var ev := InputEventKey.new()
	ev.keycode = KEY_RIGHT
	ev.pressed = true
	main._unhandled_input(ev)
	ok(main.look_mode, "directional key in look_mode keeps look_mode active")
	eq(main.map.marker, start_marker + Vector2i(1, 0), "directional key steps look cursor right")
	main._toggle_look()
	ok(not main.look_mode, "look_mode toggles off cleanly")
	eq(main.map.marker, Vector2i(-1, -1), "look_mode exit clears map marker")
	main.registry.clear_cache()
	main.free()
	UiTheme.clear_font_cache()
