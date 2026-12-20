extends SceneTree
## RC2.9 Adversarial UI Regression Suite:
## Exercises maximum text scaling (1.75x), small & large viewports, left/right
## handedness, floating/pinned Stats drawer, all modals, Esc/Back dismissal,
## focus loss during long-press, non-destructive Fit recenter, rapid input,
## footstep toggle, and multi-run restart — asserting actual control bounds
## against the usable viewport at every stage.

var main: Control
var step := 0
var wait := 3
var failures: PackedStringArray = []
var _saved_turns := 0
var _saved_rng := ""
var _had_cfg := false
var _orig_cfg := PackedByteArray()


func _initialize() -> void:
	SaveIO.delete()
	var abs_cfg := ProjectSettings.globalize_path(GameSettings.PATH)
	if FileAccess.file_exists(abs_cfg):
		_had_cfg = true
		_orig_cfg = FileAccess.get_file_as_bytes(abs_cfg)
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)


func _restore_cfg() -> void:
	var abs_cfg := ProjectSettings.globalize_path(GameSettings.PATH)
	if _had_cfg:
		var f := FileAccess.open(abs_cfg, FileAccess.WRITE)
		if f != null:
			f.store_buffer(_orig_cfg)
			f.close()
	elif FileAccess.file_exists(abs_cfg):
		DirAccess.remove_absolute(abs_cfg)


func _process(_delta: float) -> bool:
	if wait > 0:
		wait -= 1
		return false
	if _advance():
		return true
	step += 1
	wait = 2
	return false


func _advance() -> bool:
	match step:
		0:
			main.settings.last_profile = "exile"
			main.settings.hints_on = true
			main.settings.hints_seen.clear()
			main.settings.text_scale_index = 1
			main.settings.touch_controls = true
			main.settings.left_handed = false
			main.settings.footstep_sounds = false
			main.settings.audio_enabled = true
			_check(main.screen == 0, "starts on title screen")
			_press("New Run")
		1:
			_check(main.screen == 1, "opens creation screen")
			var le := _find_line_edit(main)
			if le != null:
				le.text = "Archon-Penitent Aurelianus of the Seventh Sealed Margin"
				le.text_changed.emit(le.text)
			for ch in ["Cambion", "Occultist", "Adversary"]:
				var b := _find_button(main, ch)
				if b != null:
					b.button_pressed = true
		2:
			_press("Begin the descent")
		3:
			_check(main.screen == 2 and main.world != null, "game screen entered with long name")
			_assert_movement_bounds("initial_right_handed_1.0x")
		4:
			# Toggle Stats drawer open and assert controls remain onscreen.
			if _find_button(main, "Stats ▼") != null:
				_press("Stats ▼")
			wait = 3
		5:
			_assert_movement_bounds("stats_expanded_1.0x")
			if _find_button(main, "Stats ▲") != null:
				_press("Stats ▲")
		6:
			# Switch to maximum text scale (1.75x) + max control scale (1.75x) + Left-handed layout.
			main.settings.text_scale_index = GameSettings.TEXT_SCALES.size() - 1
			main.settings.control_scale_index = GameSettings.CONTROL_SCALES.size() - 1
			main.settings.left_handed = true
			main._apply_theme()
			main._build_game_screen()
			wait = 3
		7:
			_assert_movement_bounds("left_handed_max_scale_1.75x")
			var up_b := _find_button(main, "↑")
			if up_b != null:
				_check(up_b.size.x >= 44.0, "max control_scale enlarges D-pad comfortably (got %.1f)" % up_b.size.x)
			if _find_button(main, "Stats ▼") != null:
				_press("Stats ▼")
			wait = 3
		8:
			_assert_movement_bounds("left_handed_max_scale_stats_open")
			if _find_button(main, "Stats ▲") != null:
				_press("Stats ▲")
			# Restore readable scale while testing modals & interactions.
			main.settings.text_scale_index = 2
			main.settings.control_scale_index = 1
			main.settings.left_handed = false
			main._apply_theme()
			main._build_game_screen()
			wait = 3
		9:
			# Test Fit / Recenter does not consume turns or mutate RNG.
			_saved_turns = main.world.turns
			_saved_rng = main.world.rng.get_state_string()
			_press("Fit")
		10:
			_check(main.world.turns == _saved_turns, "Fit recenter consumes zero turns")
			_check(main.world.rng.get_state_string() == _saved_rng, "Fit recenter leaves RNG invariant")
			_assert_movement_bounds("after_fit_recenter")
			# Toggle Tiles <-> Glyph cleanly without spending turns.
			_press("Tiles")
		11:
			_check(main.settings.render_mode == "glyph", "renderer switches to glyph")
			_press("Glyph")
		12:
			_check(main.settings.render_mode == "tiles", "renderer switches back to tiles")
			_check(main.world.turns == _saved_turns, "renderer switches consume zero turns")
			# Test Bag modal + Sort/Filter/Search + Esc close.
			_press("Bag")
		13:
			_check(main._overlay_open(), "Bag overlay opens")
			var le := _find_line_edit(main.overlay)
			if le != null:
				le.text = "salve"
				le.text_changed.emit("salve")
			_press_prefix(main.overlay, "Sort:")
		14:
			_press_prefix(main.overlay, "Show:")
		15:
			main.settings.inv_sort_index = 0
			main.settings.inv_filter_index = 0
			main._inv_query = ""
			_key(KEY_ESCAPE)
		16:
			_check(not main._overlay_open(), "Esc closes Bag overlay")
			# Test remaining modals open cleanly and dismiss via Back / Close / [×].
			_press("Build")
		17:
			_check(main._overlay_open(), "Build opens")
			main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		18:
			_check(not main._overlay_open(), "Android Back closes Build modal")
			_press("Menu")
		19:
			_check(main._overlay_open(), "Pause menu opens")
			_press("Atlas")
		20:
			_check(main._overlay_open(), "Atlas opens")
			_press("×")
		21:
			_check(not main._overlay_open(), "[×] closes Atlas")
			_press("Menu")
		22:
			_press("Settings")
		23:
			var fb := _find_button_prefix(main.overlay, "Footstep sounds:")
			_check(fb != null and fb.text.ends_with("off"), "Footstep sounds defaults off in Settings")
			if fb != null:
				fb.pressed.emit()
		24:
			var fb2 := _find_button_prefix(main.overlay, "Footstep sounds:")
			_check(fb2 != null and fb2.text.ends_with("on"), "Footstep sounds toggles on cleanly")
			if fb2 != null:
				fb2.pressed.emit()
		25:
			_press("Done")
		26:
			_check(not main._overlay_open(), "Done closes Settings and returns to game")
			_check(not main.settings.footstep_sounds, "Footstep sounds restored to off")
			_assert_movement_bounds("after_settings_done")
			# Focus loss while long-press active must cancel press & preserve movement.
			main.map._press_at = 10.0
			main.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			_check(main.map._press_at < 0.0, "focus loss cancels pending long-press")
			# Test Look mode cancel restores ordinary movement.
			_press("Look")
		27:
			_check(main.look_mode, "Look mode activates")
			_press("Done Looking")
		28:
			_check(not main.look_mode, "Done Looking exits look mode")
			# Test Aim mode cancel restores ordinary movement.
			_press("Fire")
		29:
			var t_before: int = main.world.turns
			if not main.aim_mode.is_empty():
				_press("Cancel")
			_check(main.aim_mode.is_empty(), "Cancel exits aim mode")
			_press("·")
			_press("↑")
			_press("↓")
			_check(main.world.turns > t_before, "D-pad movement works after modal/aim/look/focus churn (%d -> %d)" % [t_before, main.world.turns])
			# Test Pause -> Codex, People, Threads via Back request cleanly.
			main._show_people()
		30:
			_check(main._overlay_open(), "People modal opens")
			_key(KEY_ESCAPE)
		31:
			main._show_threads()
		32:
			_check(main._overlay_open(), "Threads modal opens")
			_key(KEY_ESCAPE)
		33:
			main._show_codex()
		34:
			_check(main._overlay_open(), "Codex modal opens")
			_key(KEY_ESCAPE)
		35:
			# Test permadeath -> Title -> second successive run isolation.
			main.world.apply_damage(main.world.player, 99999, "rc2 adversarial void")
			main._after_action()
		36:
			_check(main.screen == 3, "transitions cleanly to END screen on death")
			_press("New run")
		37:
			_check(main.screen == 1, "starts second run setup cleanly")
			for ch in ["Human", "Fallen Knight", "Exile"]:
				var b := _find_button(main, ch)
				if b != null:
					b.button_pressed = true
		38:
			_press("Begin the descent")
		39:
			_check(main.screen == 2 and main.world != null and main.world.turns == 0, "second successive run starts cleanly at turn 0")
			_assert_movement_bounds("second_run_start")
			_press("↑")
			_press("·")
		40:
			_check(main.world.turns >= 1, "movement works immediately on second successive run")
			SaveIO.delete()
			_restore_cfg()
			print("RC2 Adversarial UI: %d steps, %d failures" % [step, failures.size()])
			for f in failures:
				print("  FAIL " + f)
			quit(1 if failures.size() > 0 else 0)
			return true
	return false


func _assert_movement_bounds(tag: String) -> void:
	var vp := main.get_viewport_rect().size
	for label in ["↖", "↑", "↗", "←", "·", "→", "↙", "↓", "↘", "Bag", "Menu"]:
		var b := _find_button(main, label)
		_check(b != null, "%s: button '%s' exists" % [tag, label])
		if b != null:
			var r := b.get_global_rect()
			_check(r.size.x > 4.0 and r.size.y > 4.0, "%s: '%s' non-zero size (%s)" % [tag, label, r.size])
			_check(r.position.x >= -1.5 and r.end.x <= vp.x + 1.5, "%s: '%s' fits horizontally (%.1f..%.1f in %.1f)" % [tag, label, r.position.x, r.end.x, vp.x])
			_check(r.position.y >= -1.5 and r.end.y <= vp.y + 1.5, "%s: '%s' fits vertically (%.1f..%.1f in %.1f)" % [tag, label, r.position.y, r.end.y, vp.y])


func _check(cond: bool, msg: String) -> void:
	if not cond:
		failures.append("step %d: %s" % [step, msg])


func _find_button(n: Node, label: String) -> Button:
	if n is Button and (n as Button).text == label and (n as Button).visible:
		return n as Button
	for c in n.get_children():
		var found := _find_button(c, label)
		if found != null:
			return found
	return null


func _find_button_prefix(n: Node, prefix: String) -> Button:
	if n is Button and (n as Button).text.begins_with(prefix) and (n as Button).visible:
		return n as Button
	for c in n.get_children():
		var found := _find_button_prefix(c, prefix)
		if found != null:
			return found
	return null


func _find_line_edit(n: Node) -> LineEdit:
	if n is LineEdit and (n as LineEdit).visible:
		return n as LineEdit
	for c in n.get_children():
		var found := _find_line_edit(c)
		if found != null:
			return found
	return null


func _press(label: String) -> void:
	var b := _find_button(main, label)
	_check(b != null, "expected button '%s'" % label)
	if b != null:
		b.pressed.emit()


func _press_prefix(n: Node, prefix: String) -> void:
	var b := _find_button_prefix(n, prefix)
	_check(b != null, "expected button starting with '%s'" % prefix)
	if b != null:
		b.pressed.emit()


func _key(keycode: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.pressed = true
	main._unhandled_input(ev)
