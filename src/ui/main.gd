extends Control
## Application shell: screens (title, creation, game, overlays), input, and
## autosave. Holds no rules: every game effect is a call on World. Screens
## are built in code so text and tile scaling apply everywhere uniformly.

const AUTOSAVE_EVERY_TURNS := 20
const LOG_LINES := 7
const APP_VERSION := "1.0.0-rc.7"

enum Screen { TITLE, CREATE, GAME, END, ERROR }

var db: ContentDB
var settings := GameSettings.new()
var registry := AssetRegistry.new()
var frames := NarrativeFrames.new()
var codex := Codex.new()
var audio: AudioManager
var tooltip: TooltipLayer
var world: World
var screen: Screen = Screen.TITLE

# Game screen widgets
var map: MapView
var _minimap: MinimapView
var hud: RichTextLabel
var _hud_header: RichTextLabel
var _hud_compact: Label
var _hud_drawer: Control
var _stats_btn: Button
var _hud_stats_expanded: bool = false
var _hp_bar: ProgressBar
var _hp_bar_lbl: Label
var _res_bar: ProgressBar
var _res_bar_lbl: Label
var _xp_bar: ProgressBar
var _xp_bar_lbl: Label
var _subj_bar: ProgressBar
var _subj_bar_lbl: Label
var _stats_grid: HFlowContainer
var _threats_box: VBoxContainer
var _sphere_icon: TextureRect
var _render_btn: Button
var _banner: PanelContainer
var _banner_ttl: float = 0.0
var _seen_spheres: Dictionary = {}
var _seen_bosses: Dictionary = {}
var log_view: RichTextLabel
var _log_filter_bar: HBoxContainer
var look_label: Label
var _look_icon: TextureRect
var _status_strip: HFlowContainer
var _quick_talents_box: HFlowContainer
var _mode_bar: HBoxContainer
var _action_btns: Dictionary = {}
var overlay: Control
var _overlay_close_cb: Callable = Callable()
var _overlay_hint_lbl: Label
var _overlay_hotkeys: Dictionary = {}
var _inv_drop_mode: bool = false
var _drop_selected: Dictionary = {}
var _menu_back: Callable = Callable()
var _log_seen := -1
var _last_depth := -1
var _last_floor_id := ""
var _last_save_turn := 0
var _last_sphere_icon_depth := -1
var _settings_scroll_y: int = 0
var _settings_scroll: ScrollContainer
var _settings_tab: String = "all"
var _codex_tab: String = "overview"
var _last_replay: Replay = null
var _last_replay_hash: String = ""
var _replay_step: int = 0
var _replay_world: World = null
var _replay_step_idx: int = -1
var _replay_last_cmd: Dictionary = {}
var _replay_err: String = ""
var _replay_playing: bool = false
var _replay_timer: Timer = null
var _hover_active: bool = false
var _last_hover_tile := Vector2i(-1, -1)
var _last_layout_vp := Vector2.ZERO
var _last_layout_portrait := false
var _last_layout_narrow := false

# Interaction state
var look_mode := false
var aim_mode: Dictionary = {}
var travel: Array[Vector2i] = []
var _travel_seen := {}
var _travel_clock := 0.0
## Safe auto-explore or floor-to-floor travel (see Assist); {} when idle.
var auto: Dictionary = {}
var _auto_clock := 0.0
## Command waiting for its new key while the Controls screen is open.
var _capture_action := ""
var _controls_note := ""
var _inv_query := ""
var _in_rest := false

# Character creation choices
var _pick_species := ""
var _pick_class := ""
var _pick_profile := ""


func _ready() -> void:
	get_tree().set_auto_accept_quit(false)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(_on_viewport_resized)
	settings.load_from_disk()
	audio = AudioManager.new()
	add_child(audio)
	tooltip = TooltipLayer.new()
	tooltip.delay_sec = float(settings.tooltip_delay_ms) / 1000.0
	add_child(tooltip)
	_sync_audio_settings()
	codex = CodexIO.load_codex()
	if settings.load_mods:
		db = ContentDB.load_default_safe(ContentDB.discover_packs())
	else:
		db = ContentDB.load_default()
	frames.load_default()
	_apply_theme()
	if not db.is_valid():
		_show_error("The content pack failed validation:", db.errors)
		return
	_show_title()


func _overlay_open() -> bool:
	if overlay != null and not is_instance_valid(overlay):
		overlay = null
	return overlay != null


func _on_viewport_resized() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var portrait := vp.y > vp.x
	var is_narrow := vp.x <= 768.0
	if portrait == _last_layout_portrait and is_narrow == _last_layout_narrow and vp.distance_to(_last_layout_vp) < 24.0:
		return
	_last_layout_vp = vp
	_last_layout_portrait = portrait
	_last_layout_narrow = is_narrow
	if screen == Screen.GAME and world != null and world.state == World.State.PLAYING:
		_close_overlay()
		_build_game_screen()
	elif screen == Screen.TITLE and not _menu_back.is_valid():
		_show_title()
	elif screen == Screen.CREATE:
		_show_create()
	elif screen == Screen.END and world != null:
		_show_end()


func _exit_tree() -> void:
	if registry != null:
		registry.clear_cache()
	UiTheme.clear_font_cache()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST:
			_autosave()
			get_tree().quit()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if map != null:
				map.cancel_press()
			travel.clear()
			_stop_auto()
			_autosave()
			if audio != null:
				audio.set_paused(true)
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			if map != null:
				map.cancel_press()
			if audio != null:
				audio.set_paused(false)
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if _capture_action != "":
				_finish_capture(KEY_ESCAPE)
			elif screen == Screen.GAME:
				if _overlay_open():
					_dismiss_overlay()
				elif not aim_mode.is_empty():
					_cancel_aim()
				elif look_mode or not travel.is_empty() or not auto.is_empty():
					travel.clear()
					_stop_auto()
					if look_mode:
						_toggle_look()
				else:
					_show_pause()
			elif screen == Screen.CREATE or screen == Screen.END:
				_show_title()
			elif screen == Screen.TITLE and _menu_back.is_valid():
				var cb := _menu_back
				_menu_back = Callable()
				cb.call()


# ================================================================ theme and widgets

func _fs(mult: float = 1.0) -> int:
	return int(round(20.0 * settings.text_scale() * mult))


func _apply_theme() -> void:
	theme = UiTheme.build_theme(settings, _fs())
	if tooltip != null:
		tooltip.delay_sec = float(settings.tooltip_delay_ms) / 1000.0


func _bind_explain(ctrl: Control, provider: Variant, focus_cb: Callable = Callable()) -> void:
	if ctrl == null or tooltip == null:
		return
	tooltip.bind(ctrl, provider, focus_cb)


func _overlay_bind(ctrl: Control, provider: Variant) -> void:
	_bind_explain(ctrl, provider, func(info: Dictionary) -> void:
		if _overlay_hint_lbl != null and is_instance_valid(_overlay_hint_lbl):
			var txt := Explain.format_inline(info)
			_overlay_hint_lbl.text = txt
			_overlay_hint_lbl.visible = txt != "")


func _reg_hotkey(idx: int, btn: Button) -> void:
	if settings.touch_controls or idx < 0 or idx >= 16 or btn == null:
		return
	_overlay_hotkeys[KEY_A + idx] = btn
	UiTheme.attach_keycap(btn, String.chr(97 + idx), clampi(_fs(0.66), 10, 13))


func _make_labeled_bar(fill_col: Color, h: float, font_px: int) -> Dictionary:
	var pb := _make_bar(fill_col, h)
	var lbl := Label.new()
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_mono_label(lbl, clampi(font_px, 10, 15), true)
	lbl.add_theme_color_override("font_color", Palette.IVORY)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	pb.add_child(lbl)
	return {"bar": pb, "label": lbl}


func _make_chip(text: String, col: Color, cb: Callable = Callable(), explain_provider: Variant = null) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0.0, clampf(24.0 * minf(settings.text_scale(), 1.2), 22.0, 30.0))
	var pad_style := UiTheme.box(Color(Palette.VOID, 0.88), Color(col, 0.60), 4, 4, 1, false)
	var hover_style := UiTheme.box(Palette.PORPHYRY, Palette.GOLD, 4, 4, 1, false)
	for st in ["normal", "disabled"]:
		b.add_theme_stylebox_override(st, pad_style)
	b.add_theme_stylebox_override("hover", hover_style)
	b.add_theme_stylebox_override("pressed", hover_style)
	b.add_theme_font_override("font", UiTheme.font_mono())
	b.add_theme_font_size_override("font_size", clampi(_fs(0.68), 11, 14))
	b.add_theme_color_override("font_color", col.lerp(Palette.TEXT, 0.35))
	b.add_theme_color_override("font_hover_color", Palette.FALSE_SUN)
	b.pressed.connect(func() -> void:
		if cb.is_valid():
			cb.call()
		elif explain_provider != null:
			var info: Dictionary = explain_provider.call() if explain_provider is Callable else (explain_provider as Dictionary)
			if not info.is_empty():
				_say(Explain.format_inline(info)))
	if explain_provider != null:
		_bind_explain(b, explain_provider)
	return b


func _sprite_rect(entry: Dictionary, px_size: float) -> TextureRect:
	var at := registry.make_atlas_texture(entry) if registry != null else null
	if at == null:
		return null
	var tr := TextureRect.new()
	tr.texture = at
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(px_size, px_size)
	return tr


func _emblem_rect(emblem_id: String, px_size: float) -> TextureRect:
	return _sprite_rect(registry.emblem_region(emblem_id), px_size) if registry != null else null


func _avatar_preview_box(px_size: float) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(px_size, px_size)
	var dummy := Actor.new()
	dummy.species_id = _pick_species
	dummy.class_id = _pick_class
	dummy.mask = "bare_face"
	if registry != null:
		for layer in registry.player_layers(dummy):
			var tr := _sprite_rect(layer, px_size)
			if tr != null:
				tr.set_anchors_preset(Control.PRESET_FULL_RECT)
				box.add_child(tr)
	return box


func _make_bar(fill_col: Color, h: float = 12.0) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.custom_minimum_size.y = h * settings.text_scale()
	var bg := StyleBoxFlat.new()
	bg.bg_color = Palette.VOID
	bg.border_color = Palette.PANEL_EDGE
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(2)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col
	fg.set_corner_radius_all(2)
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", fg)
	return pb


func _safe_margins() -> Vector4:
	var win := DisplayServer.window_get_size()
	var vp := get_viewport_rect().size
	var res := Vector4.ZERO
	var safe := DisplayServer.get_display_safe_area()
	if win.x > 0 and win.y > 0 and vp.x > 0.0 and vp.y > 0.0 and safe.size.x > 0 and safe.size.y > 0 and safe.size.x <= win.x and safe.size.y <= win.y:
		var sx := vp.x / float(win.x)
		var sy := vp.y / float(win.y)
		res = Vector4(
			clampf(float(safe.position.x) * sx, 0.0, vp.x * 0.12),
			clampf(float(safe.position.y) * sy, 0.0, vp.y * 0.12),
			clampf(float(win.x - (safe.position.x + safe.size.x)) * sx, 0.0, vp.x * 0.12),
			clampf(float(win.y - (safe.position.y + safe.size.y)) * sy, 0.0, vp.y * 0.12)
		)
	if OS.has_feature("web") and vp.x > 0.0 and vp.y > 0.0:
		var raw: Variant = JavaScriptBridge.eval("window.__abyssalSafeInsets ? window.__abyssalSafeInsets() : ''", true)
		if raw is String and raw != "":
			var parts := (raw as String).split(",")
			if parts.size() >= 6:
				var iw := maxf(1.0, float(parts[4]))
				var ih := maxf(1.0, float(parts[5]))
				var wsx := vp.x / iw
				var wsy := vp.y / ih
				res.x = maxf(res.x, clampf(float(parts[0]) * wsx, 0.0, vp.x * 0.12))
				res.y = maxf(res.y, clampf(float(parts[1]) * wsy, 0.0, vp.y * 0.12))
				res.z = maxf(res.z, clampf(float(parts[2]) * wsx, 0.0, vp.x * 0.12))
				res.w = maxf(res.w, clampf(float(parts[3]) * wsy, 0.0, vp.y * 0.12))
	return res


func _is_touch_scroll_ui() -> bool:
	var vp := get_viewport_rect().size
	return settings.touch_controls or (vp.y > vp.x and vp.x > 0.0) or (vp.x > 0.0 and vp.x <= 768.0)


func _configure_scroll(sc: ScrollContainer, disable_h: bool = true) -> void:
	if sc == null:
		return
	var touch_ui := _is_touch_scroll_ui()
	if disable_h:
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.scroll_deadzone = 12 if touch_ui else 0
	if touch_ui:
		sc.follow_focus = false
	var vbar := sc.get_v_scroll_bar()
	if vbar != null:
		vbar.mouse_filter = Control.MOUSE_FILTER_IGNORE if touch_ui else Control.MOUSE_FILTER_STOP


func _enable_touch_scroll_passthrough(node: Node) -> void:
	if not settings.touch_controls or node == null:
		return
	if node is Button or node is PanelContainer or node is Label or node is RichTextLabel:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_PASS
	for c in node.get_children():
		_enable_touch_scroll_passthrough(c)


func _box(bg: Color, edge: Color, pad: int = -1) -> StyleBoxFlat:
	return UiTheme.box(bg, edge, pad if pad >= 0 else int(8 * settings.text_scale()), 5, 2, false)


func _compact_btn(b: Button, font_px: int = -1) -> void:
	var edge_col := Palette.RECORD if settings.high_contrast else Palette.PANEL_EDGE
	var panel_bg := Color("#1a141d") if settings.high_contrast else Palette.PANEL
	var normal := _box(panel_bg, edge_col, 4)
	var hover := _box(panel_bg.lightened(0.1), Palette.GOLD, 4)
	var pressed := _box(Palette.PORPHYRY_LIGHT, Palette.FALSE_SUN, 4)
	for st in ["normal", "disabled"]:
		b.add_theme_stylebox_override(st, normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	if font_px > 0:
		b.add_theme_font_size_override("font_size", font_px)


func _btn(text: String, cb: Callable, min_w: float = 0.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, 48.0 * settings.text_scale())
	b.pressed.connect(func() -> void:
		if audio != null:
			audio.play_ui("ui_click")
		cb.call())
	return b


func _label(text: String, color: Color = Palette.TEXT, mult: float = 1.0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_size_override("font_size", _fs(mult))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _clear() -> void:
	if tooltip != null:
		tooltip.hide_now()
	for c in get_children():
		if c != audio and c != tooltip:
			c.queue_free()
	map = null
	_minimap = null
	hud = null
	_hud_header = null
	_hud_compact = null
	_hud_drawer = null
	_stats_btn = null
	_hp_bar = null
	_hp_bar_lbl = null
	_res_bar = null
	_res_bar_lbl = null
	_xp_bar = null
	_xp_bar_lbl = null
	_subj_bar = null
	_subj_bar_lbl = null
	_stats_grid = null
	_threats_box = null
	_sphere_icon = null
	_render_btn = null
	_banner = null
	_banner_ttl = 0.0
	log_view = null
	_log_filter_bar = null
	look_label = null
	_look_icon = null
	_status_strip = null
	_quick_talents_box = null
	_hover_active = false
	_last_hover_tile = Vector2i(-1, -1)
	_mode_bar = null
	_action_btns.clear()
	overlay = null
	_overlay_close_cb = Callable()
	_overlay_hint_lbl = null
	_overlay_hotkeys.clear()
	_inv_drop_mode = false
	_settings_scroll = null
	_last_sphere_icon_depth = -1
	travel.clear()
	look_mode = false
	aim_mode.clear()


func _background() -> void:
	var bg := ColorRect.new()
	bg.color = Palette.VOID
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)


## A centred, scrollable column for menu screens with display safe-area insets.
func _menu_column(max_width: float = 720.0) -> VBoxContainer:
	_background()
	var safe := _safe_margins()
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_configure_scroll(scroll, true)
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_top", maxi(16, int(safe.y) + 8))
	margin.add_theme_constant_override("margin_bottom", maxi(16, int(safe.w) + 8))
	margin.add_theme_constant_override("margin_left", maxi(16, int(safe.x) + 8))
	margin.add_theme_constant_override("margin_right", maxi(16, int(safe.z) + 8))
	center.add_child(margin)
	var avail_w := maxf(240.0, get_viewport_rect().size.x - safe.x - safe.z - 32.0)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(minf(max_width * settings.text_scale(), avail_w), 0)
	col.add_theme_constant_override("separation", int(12 * settings.text_scale()))
	margin.add_child(col)
	if settings.touch_controls:
		col.child_entered_tree.connect(func(n: Node) -> void: call_deferred("_enable_touch_scroll_passthrough", n))
	return col


func _subscreen_header(col: VBoxContainer, title_txt: String, title_col: Color, back_cb: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var lbl := _label(title_txt, title_col, 1.3)
	UiTheme.style_title_label(lbl, _fs(1.3))
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lbl)
	if back_cb.is_valid():
		var s := settings.text_scale()
		var x_min := maxf(48.0 if settings.touch_controls else 44.0, 44.0 * s)
		var xbtn := _btn("×", back_cb, x_min)
		xbtn.custom_minimum_size = Vector2(x_min, x_min)
		_bind_explain(xbtn, Explain.make("Close", "Return to the previous screen.", "Esc"))
		row.add_child(xbtn)
	col.add_child(row)


# ================================================================ title

func _show_title() -> void:
	_clear()
	_menu_back = Callable()
	screen = Screen.TITLE
	_sync_audio_context()
	var col := _menu_column(560.0)
	var backdrop := TitleBackdrop.new()
	backdrop.reduced_motion = settings.reduced_motion
	add_child(backdrop)
	move_child(backdrop, maxi(0, get_child_count() - 2))
	var card := PanelContainer.new()
	var title_bg := Color("#16101a", 0.94) if settings.high_contrast else Color(Palette.PANEL, 0.80)
	var title_edge := Palette.FALSE_SUN if settings.high_contrast else Color(Palette.GOLD, 0.42)
	card.add_theme_stylebox_override("panel", UiTheme.box(title_bg, title_edge, int(18 * settings.text_scale()), 6, 1, true))
	col.add_child(card)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", int(10 * settings.text_scale()))
	card.add_child(inner)
	var crest := _emblem_rect("title_crest", 92.0 * settings.text_scale())
	if crest != null:
		var cc := CenterContainer.new()
		cc.add_child(crest)
		inner.add_child(cc)
	var title := _label("ABYSSAL SOVEREIGN", Palette.IVORY, 2.2)
	UiTheme.style_title_label(title, _fs(2.05))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	title.add_theme_constant_override("shadow_offset_y", 2)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(title)
	var sub := _label("A descent beneath Terra Tenebrae", Palette.RECORD, 1.0)
	sub.add_theme_font_override("font", UiTheme.font_body_italic())
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(sub)
	if OS.has_feature("web"):
		var snd := _label("Sound is switched on by your browser after your first click or keypress.", Palette.TEXT_DIM, 0.78)
		snd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inner.add_child(snd)
	var rule := ColorRect.new()
	rule.color = Color(Palette.GOLD, 0.42)
	rule.custom_minimum_size = Vector2(0.0, 1.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(rule)
	var has_save := SaveIO.exists()
	if has_save:
		var cont := _btn("Continue", _continue_run)
		UiTheme.style_primary_button(cont, settings)
		_bind_explain(cont, Explain.make("Continue Saved Run", "Resume your active permadeath descent from the last atomic save."))
		inner.add_child(cont)
		cont.call_deferred("grab_focus")
	var nb := _btn("New Run", _show_create)
	if not has_save:
		UiTheme.style_primary_button(nb, settings)
		nb.call_deferred("grab_focus")
	_bind_explain(nb, Explain.make("Begin a New Descent", "Choose your Origin, Calling, Descent profile, and optional seed."))
	inner.add_child(nb)
	var cb := _btn("Codex", func() -> void: _show_codex(_show_title))
	_bind_explain(cb, Explain.action("codex", settings))
	inner.add_child(cb)
	var sb := _btn("Settings", func() -> void: _show_settings(_show_title))
	_bind_explain(sb, Explain.make("Settings & Controls", "Configure display, fonts, keybindings, DCSS/WASD presets, accessibility, motion, and audio."))
	inner.add_child(sb)
	if not OS.has_feature("web"):
		var qb := _btn("Quit", func() -> void: get_tree().quit())
		_bind_explain(qb, Explain.make("Quit Game", "Exit Abyssal Sovereign cleanly."))
		inner.add_child(qb)
	var mode_tag := "Tiles 32x32" if settings.render_mode == "tiles" else "Classic Glyph"
	var foot := _label("Set in the world of FALSE LIGHT · v%s (%s)" % [APP_VERSION, mode_tag], Palette.TEXT_DIM, 0.78)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(foot)


func _continue_run() -> void:
	var errors: PackedStringArray = []
	var w := SaveIO.load_world(db, errors)
	if w == null:
		_show_error("The saved run could not be loaded:", errors, true)
		return
	_start_game(w)


func _show_error(heading: String, errors: PackedStringArray, offer_discard: bool = false) -> void:
	_clear()
	screen = Screen.ERROR
	var col := _menu_column()
	col.add_child(_label(heading, Palette.ALERT, 1.2))
	for i in mini(errors.size(), 20):
		col.add_child(_label("• " + errors[i], Palette.TEXT_DIM, 0.85))
	if errors.size() > 20:
		col.add_child(_label("(%d more)" % (errors.size() - 20), Palette.TEXT_DIM, 0.85))
	if offer_discard:
		col.add_child(_label("The file is left untouched unless you discard it.", Palette.TEXT_DIM, 0.85))
		col.add_child(_btn("Discard the saved run", func() -> void:
			SaveIO.delete()
			_show_title()))
	if db.is_valid():
		col.add_child(_btn("Back to title", _show_title))


# ================================================================ character creation

func _show_create() -> void:
	_clear()
	_menu_back = Callable()
	screen = Screen.CREATE
	_sync_audio_context()
	if _pick_species == "":
		_pick_species = db.ids("species")[0]
	if _pick_class == "":
		_pick_class = db.ids("classes")[0]
	if _pick_profile == "":
		_pick_profile = Difficulty.normalise(db, settings.last_profile)
	var s := settings.text_scale()
	var col := _menu_column(1080.0)
	col.add_theme_constant_override("separation", int(8 * s))
	var hdr_lbl := _label("Who descends?", Palette.GOLD, 1.4)
	UiTheme.style_title_label(hdr_lbl, _fs(1.4))
	col.add_child(hdr_lbl)

	var build_chip := _label("", Palette.FALSE_SUN, 0.85)
	var update_chip := func() -> void:
		var sp_name := String(db.get_def("species", _pick_species).get("name", _pick_species))
		var cl_name := String(db.get_def("classes", _pick_class).get("name", _pick_class))
		var pf_name := String(db.get_def("difficulty", _pick_profile).get("name", _pick_profile))
		build_chip.text = "%s %s · %s" % [sp_name, cl_name, pf_name]

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	var preview_holder := PanelContainer.new()
	var rebuild_preview := func() -> void:
		for c in preview_holder.get_children():
			c.queue_free()
		preview_holder.add_child(_avatar_preview_box(64.0 * s))
		update_chip.call()
	rebuild_preview.call()
	top_bar.add_child(preview_holder)
	var name_col := VBoxContainer.new()
	name_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_col.add_theme_constant_override("separation", 4)
	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "Name (optional)"
	name_edit.max_length = 24
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_edit.custom_minimum_size.y = 48.0 * s
	name_col.add_child(name_edit)
	name_col.add_child(build_chip)
	top_bar.add_child(name_col)
	col.add_child(top_bar)

	var origin_card := PanelContainer.new()
	UiTheme.style_card(origin_card, settings, Palette.PANEL_EDGE, int(10 * s))
	var origin_vb := VBoxContainer.new()
	origin_vb.add_theme_constant_override("separation", int(6 * s))
	origin_card.add_child(origin_vb)
	origin_vb.add_child(UiTheme.make_section_header("Origin", Palette.GOLD, _fs(1.05)))
	var sp_desc := _label("", Palette.TEXT_DIM, 0.85)
	origin_vb.add_child(_choice_row("species", sp_desc, rebuild_preview))
	origin_vb.add_child(sp_desc)
	col.add_child(origin_card)

	var calling_card := PanelContainer.new()
	UiTheme.style_card(calling_card, settings, Palette.PANEL_EDGE, int(10 * s))
	var calling_vb := VBoxContainer.new()
	calling_vb.add_theme_constant_override("separation", int(6 * s))
	calling_card.add_child(calling_vb)
	calling_vb.add_child(UiTheme.make_section_header("Calling", Palette.GOLD, _fs(1.05)))
	var cl_desc := _label("", Palette.TEXT_DIM, 0.85)
	calling_vb.add_child(_choice_row("classes", cl_desc, rebuild_preview))
	calling_vb.add_child(cl_desc)
	col.add_child(calling_card)

	var descent_card := PanelContainer.new()
	UiTheme.style_card(descent_card, settings, Palette.PANEL_EDGE, int(10 * s))
	var descent_vb := VBoxContainer.new()
	descent_vb.add_theme_constant_override("separation", int(6 * s))
	descent_card.add_child(descent_vb)
	descent_vb.add_child(UiTheme.make_section_header("Descent", Palette.GOLD, _fs(1.05)))
	var pf_desc := _label("", Palette.TEXT_DIM, 0.85)
	descent_vb.add_child(_profile_row(pf_desc, update_chip))
	descent_vb.add_child(pf_desc)
	col.add_child(descent_card)

	var seed_row := HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 8)
	var seed_edit := LineEdit.new()
	seed_edit.placeholder_text = "Seed (blank for random)"
	seed_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_edit.custom_minimum_size.y = 44.0 * s
	seed_row.add_child(seed_edit)
	var daily_btn := _btn("Daily Seed", func() -> void:
		seed_edit.text = Morgue.daily_label(), 126.0 * s)
	_bind_explain(daily_btn, Explain.make("Daily Seed", "Fills today's shared offline daily seed (%s) so friends can race the exact same dungeon." % Morgue.daily_label(), "", "100% deterministic & offline", Palette.GOLD))
	seed_row.add_child(daily_btn)
	col.add_child(seed_row)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var begin := _btn("Begin the descent", func() -> void:
		if audio != null:
			audio.play_ui("ui_confirm")
		var seed_text := seed_edit.text.strip_edges()
		var seed_value := seed_text.to_int() if seed_text.is_valid_int() else (Rng.derive(0, seed_text) if seed_text != "" else randi())
		settings.last_profile = _pick_profile
		settings.save_to_disk()
		_start_game(World.new_run(db, seed_value, _pick_species, _pick_class, name_edit.text, _pick_profile)))
	begin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_primary_button(begin, settings)
	row.add_child(begin)
	row.add_child(_btn("Back", _show_title, 140.0 * s))
	col.add_child(row)
	begin.call_deferred("grab_focus")


func _choice_row(kind: String, desc: Label, on_pick: Callable = Callable()) -> Control:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	var group := ButtonGroup.new()
	for id in db.ids(kind):
		var d := db.get_def(kind, id)
		var cid: String = id
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = group
		b.text = String(d["name"])
		b.custom_minimum_size = Vector2(172.0 * settings.text_scale(), 46.0 * settings.text_scale())
		var current := _pick_species if kind == "species" else _pick_class
		b.button_pressed = cid == current
		_bind_explain(b, func() -> Dictionary: return Explain.choice(kind, cid, db))
		b.toggled.connect(func(on: bool) -> void:
			if not on:
				return
			if kind == "species":
				_pick_species = cid
			else:
				_pick_class = cid
			desc.text = _describe_choice(kind, cid)
			if on_pick.is_valid():
				on_pick.call())
		flow.add_child(b)
	desc.text = _describe_choice(kind, _pick_species if kind == "species" else _pick_class)
	return flow


## Run profile picker (M7.8). Permadeath is the same in every profile.
func _profile_row(desc: Label, on_pick: Callable = Callable()) -> Control:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	var group := ButtonGroup.new()
	for id in Difficulty.ordered(db):
		var pid: String = id
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = group
		b.text = String(db.get_def("difficulty", pid)["name"])
		b.custom_minimum_size = Vector2(172.0 * settings.text_scale(), 44.0 * settings.text_scale())
		b.button_pressed = pid == _pick_profile
		_bind_explain(b, func() -> Dictionary: return Explain.choice("difficulty", pid, db))
		b.toggled.connect(func(on: bool) -> void:
			if on:
				_pick_profile = pid
				desc.text = Difficulty.summary(db, pid)
				if on_pick.is_valid():
					on_pick.call())
		flow.add_child(b)
	desc.text = Difficulty.summary(db, _pick_profile)
	return flow


func _describe_choice(kind: String, id: String) -> String:
	var d := db.get_def(kind, id)
	var parts: PackedStringArray = [String(d["description"])]
	var attrs: Dictionary = d.get("attributes", {})
	var a: PackedStringArray = []
	for k in ContentSchema.ATTRIBUTES:
		if int(attrs.get(k, 0)) != 0:
			a.append("%s %+d" % [k.capitalize(), int(attrs[k])])
	a.append("Health %+d" % int(d.get("hp", 0)))
	parts.append(", ".join(a))
	for t in d.get("traits", []):
		parts.append("%s: %s" % [String(t).capitalize(), Traits.describe(String(t))])
	if kind == "classes":
		var gear_counts := {}
		var gear_order: Array[String] = []
		for g in d.get("starting_equipment", []) + d.get("starting_items", []):
			var gname := String(db.get_def("items", String(g))["name"])
			if not gear_counts.has(gname):
				gear_counts[gname] = 0
				gear_order.append(gname)
			gear_counts[gname] = int(gear_counts[gname]) + 1
		var gear: PackedStringArray = []
		for gn in gear_order:
			var cnt := int(gear_counts[gn])
			gear.append("%d× %s" % [cnt, gn] if cnt > 1 else gn)
		parts.append("Carries: " + ", ".join(gear))
		if String(d.get("signature_tree", "")) != "":
			parts.append("Built around the %s tree." % String(d["signature_tree"]))
	return "\n".join(parts)


# ================================================================ game screen

func _start_game(w: World) -> void:
	world = w
	_menu_back = Callable()
	_hud_stats_expanded = false
	_inv_query = ""
	_drop_selected.clear()
	_settings_scroll_y = 0
	_last_sphere_icon_depth = -1
	_last_depth = world.depth
	_last_floor_id = world.floor_id
	_last_save_turn = world.turns
	_log_seen = -1
	if audio != null:
		audio.reset_event_cursor(world.event_serial)
	SaveIO.save(world)
	_build_game_screen()
	_sync_audio_context()
	_seen_spheres.clear()
	_seen_bosses.clear()
	var sp := clampi(int(world.current_floor_def().get("sphere", 1)), 1, 7)
	_seen_spheres[sp] = true
	if world.turns == 0:
		if settings.echoes_enabled:
			_maybe_spawn_local_echo()
		world.replay_recorder = Replay.start(world)
		var op := frames.opening_frame()
		if not op.is_empty():
			_show_banner("ABYSSAL SOVEREIGN", String(op.get("title", "")), String(op.get("subtitle", "")), "sphere_%d" % sp, Palette.GOLD)
	else:
		var sf := frames.sphere_frame(sp)
		if not sf.is_empty():
			_show_banner("SPHERE %d" % sp, String(sf.get("title", "")), String(sf.get("subtitle", "")), "sphere_%d" % sp, Palette.FALSE_SUN)


func _reset_layout_and_view() -> void:
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x and vp.x > 0.0
	settings.camera_zoom = 1.5 if (OS.has_feature("mobile") or portrait) else 1.25
	settings.save_to_disk()
	_hud_stats_expanded = false
	look_mode = false
	aim_mode.clear()
	travel.clear()
	auto.clear()
	if map != null:
		map.cancel_press()
		map.aim_path = []
		map.marker = Vector2i(-1, -1)
	if screen == Screen.GAME and world != null:
		_close_overlay()
		_build_game_screen()
		_say("View recentered.")


func _dismiss_banner() -> void:
	if _banner != null and is_instance_valid(_banner):
		_banner.queue_free()
	_banner = null
	_banner_ttl = 0.0


func _show_banner(kicker: String, title: String, subtitle: String, emblem_id: String = "", accent: Color = Palette.FALSE_SUN) -> void:
	if not settings.narrative_banners or screen != Screen.GAME:
		return
	_dismiss_banner()
	var s := settings.text_scale()
	var pc := PanelContainer.new()
	pc.z_index = 50
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x and vp.x > 0.0
	var canvas_minimap := map != null and map.minimap_enabled and map.minimap_on_canvas
	if portrait:
		pc.anchor_left = 0.04
		pc.anchor_right = 0.96
		pc.anchor_top = 0.145 if canvas_minimap else 0.115
		pc.anchor_bottom = pc.anchor_top
	else:
		pc.anchor_left = 0.22 if canvas_minimap else 0.02
		pc.anchor_right = 0.68 if not settings.left_handed else 0.97
		pc.anchor_top = 0.015
		pc.anchor_bottom = 0.015
	pc.offset_left = 0.0
	pc.offset_right = 0.0
	pc.offset_top = 0.0
	pc.offset_bottom = 0.0
	pc.grow_vertical = Control.GROW_DIRECTION_END
	pc.mouse_filter = Control.MOUSE_FILTER_STOP
	pc.add_theme_stylebox_override("panel", _box(Color(Palette.PORPHYRY, 0.92), accent))
	pc.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.is_pressed():
			_dismiss_banner())
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", int(10 * s))
	if not emblem_id.is_empty():
		var emb := _emblem_rect(emblem_id, 38.0 * s)
		if emb != null:
			emb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			hb.add_child(emb)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 2)
	var row_top := HBoxContainer.new()
	row_top.add_theme_constant_override("separation", 8)
	var kl := _label(kicker, accent, 0.72)
	kl.autowrap_mode = TextServer.AUTOWRAP_OFF
	kl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_top.add_child(kl)
	var dl := _label("[tap to dismiss]", Palette.TEXT_DIM, 0.68)
	dl.autowrap_mode = TextServer.AUTOWRAP_OFF
	row_top.add_child(dl)
	vb.add_child(row_top)
	var tl := _label(title, Palette.TEXT, 0.95)
	UiTheme.style_title_label(tl, _fs(0.95))
	tl.custom_minimum_size.x = 240.0 * s
	vb.add_child(tl)
	var sl := _label(subtitle, Palette.LORE, 0.80)
	sl.add_theme_font_override("font", UiTheme.font_body_italic())
	sl.custom_minimum_size.x = 240.0 * s
	vb.add_child(sl)
	hb.add_child(vb)
	pc.add_child(hb)
	add_child(pc)
	_banner = pc
	_banner_ttl = 4.5


func _make_dpad(cell: float, sep: int, font_px: int = -1) -> Control:
	var pad := GridContainer.new()
	pad.columns = 3
	pad.add_theme_constant_override("h_separation", sep)
	pad.add_theme_constant_override("v_separation", sep)
	var arrows := ["↖", "↑", "↗", "←", "·", "→", "↙", "↓", "↘"]
	var dnames := ["North-West", "North", "North-East", "West", "Wait", "East", "South-West", "South", "South-East"]
	var dirs := [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i.ZERO,
		Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]
	for i in 9:
		var dir: Vector2i = dirs[i]
		var b := _btn(arrows[i], func() -> void: _act_dir(dir), cell)
		b.custom_minimum_size = Vector2(cell, cell)
		b.focus_mode = Control.FOCUS_NONE
		if dir == Vector2i.ZERO:
			_bind_explain(b, Explain.action("Wait", settings))
		else:
			_bind_explain(b, Explain.make("Move / Attack " + dnames[i], "Step one tile %s, or strike an adjacent hostile." % dnames[i].to_lower(), "", "1 turn"))
		_compact_btn(b, font_px)
		pad.add_child(b)
	return pad


func _make_quick_bar(s: float, include_menu: bool = false, font_px: int = -1, touch_sized: bool = false) -> HBoxContainer:
	var quick := HBoxContainer.new()
	quick.add_theme_constant_override("separation", 4)
	var cs := settings.control_scale()
	var eff := maxf(minf(s, 1.2), cs)
	var min_touch := touch_sized or settings.touch_controls
	var bh := maxf(44.0 if min_touch else 30.0, clampf(34.0 * eff, 30.0, 62.0))
	var min_bw := 44.0 if min_touch else 34.0
	_render_btn = _btn("Tiles" if settings.render_mode == "tiles" else "Glyph", func() -> void:
		settings.render_mode = "glyph" if settings.render_mode == "tiles" else "tiles"
		settings.save_to_disk()
		_sync_map_settings()
		_render_btn.text = "Tiles" if settings.render_mode == "tiles" else "Glyph")
	_render_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_render_btn.focus_mode = Control.FOCUS_NONE
	_render_btn.custom_minimum_size = Vector2(min_bw, bh)
	_bind_explain(_render_btn, func() -> Dictionary: return Explain.action("Tiles", settings))
	_compact_btn(_render_btn, font_px)
	var zm := _btn("Z-", func() -> void:
		var idx := GameSettings.ZOOM_LEVELS.find(settings.camera_zoom)
		if idx < 0:
			idx = 1
		settings.camera_zoom = GameSettings.ZOOM_LEVELS[maxi(0, idx - 1)]
		settings.save_to_disk()
		_sync_map_settings(), min_bw)
	zm.focus_mode = Control.FOCUS_NONE
	zm.custom_minimum_size = Vector2(min_bw, bh)
	_bind_explain(zm, Explain.action("Z-", settings))
	_compact_btn(zm, font_px)
	var fit := _btn("Fit", _reset_layout_and_view, maxf(min_bw, 36.0))
	fit.focus_mode = Control.FOCUS_NONE
	fit.custom_minimum_size = Vector2(maxf(min_bw, 36.0), bh)
	_bind_explain(fit, Explain.action("Fit", settings))
	_compact_btn(fit, font_px)
	var zp := _btn("Z+", func() -> void:
		var idx := GameSettings.ZOOM_LEVELS.find(settings.camera_zoom)
		if idx < 0:
			idx = 1
		settings.camera_zoom = GameSettings.ZOOM_LEVELS[mini(GameSettings.ZOOM_LEVELS.size() - 1, idx + 1)]
		settings.save_to_disk()
		_sync_map_settings(), min_bw)
	zp.focus_mode = Control.FOCUS_NONE
	zp.custom_minimum_size = Vector2(min_bw, bh)
	_bind_explain(zp, Explain.action("Z+", settings))
	_compact_btn(zp, font_px)
	quick.add_child(_render_btn)
	quick.add_child(zm)
	quick.add_child(fit)
	quick.add_child(zp)
	if include_menu:
		var mb := _btn("Menu", _show_pause, 54.0)
		mb.focus_mode = Control.FOCUS_NONE
		mb.custom_minimum_size = Vector2(54.0, bh)
		_bind_explain(mb, Explain.action("Menu", settings))
		_compact_btn(mb, font_px)
		quick.add_child(mb)
		_action_btns["Menu"] = mb
	return quick


func _make_mobile_core_bar(btn_h: float, font_px: int) -> HBoxContainer:
	var bar := HBoxContainer.new()
	bar.name = "MobileCoreBar"
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_theme_constant_override("separation", 4)
	var bh := maxf(44.0, btn_h)
	var core_specs: Array = [
		["Bag", _show_inventory, "inventory"],
		["Get", _act_pickup, "pickup"],
		["Fight", _act_autofight, "autofight"],
		["Act", _show_abilities, "abilities"],
		["Rest", _act_rest, "rest"],
	]
	for spec in core_specs:
		var lbl_txt := String(spec[0])
		var aid := String(spec[2])
		var b := _btn(lbl_txt, spec[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(44.0, bh)
		b.focus_mode = Control.FOCUS_NONE
		_compact_btn(b, font_px)
		if lbl_txt == "Bag":
			UiTheme.style_primary_button(b, settings)
		_bind_explain(b, func() -> Dictionary: return Explain.action(aid, settings, world))
		bar.add_child(b)
		_action_btns[lbl_txt] = b
	return bar


func _make_action_grid(cols: int, btn_h: float, sep: int, include_menu: bool = true, compact: bool = false, font_px: int = -1, show_keycaps: bool = false, exclude_core: bool = false) -> GridContainer:
	var actions := GridContainer.new()
	actions.columns = cols
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_theme_constant_override("h_separation", sep)
	actions.add_theme_constant_override("v_separation", sep)
	var action_specs: Array
	if show_keycaps:
		action_specs = [
			["Fight", _act_autofight, "autofight", ""],
			["Fire", _act_fire, "fire", ""],
			["Act", _show_abilities, "abilities", ""],
			["Auto", _act_explore, "explore", ""],
			["Rest", _act_rest, "rest", ""],
			["Get", _act_pickup, "pickup", ""],
			["Bag", _show_inventory, "inventory", ""],
			["Quick", _act_quickuse, "quickuse", ""],
			["Drop", _act_drop, "drop", ""],
			["Build", _show_build, "build", ""],
			["Use", _act_interact, "interact", ""],
			["Stairs", _act_stairs, "Stairs", ">"],
			["Srch", _act_search, "search", ""],
			["Look", _toggle_look, "look", ""],
			["Wait", func() -> void: _act_dir(Vector2i.ZERO), "Wait", "Spc"],
		]
		if world.player.has_trait("mask_stances"):
			action_specs.insert(6, ["Mask", _show_masks, "masks", ""])
	else:
		action_specs = [
			["Get", _act_pickup, "pickup", ""], ["Bag", _show_inventory, "inventory", ""],
			["Build", _show_build, "build", ""], ["Act", _show_abilities, "abilities", ""],
			["Fire", _act_fire, "fire", ""], ["Stairs", _act_stairs, "Stairs", ">"],
			["Rest", _act_rest, "rest", ""], ["Auto", _act_explore, "explore", ""],
			["Srch", _act_search, "search", ""], ["Use", _act_interact, "interact", ""],
			["Look", _toggle_look, "look", ""],
		]
		if world.player.has_trait("mask_stances"):
			action_specs.insert(5, ["Mask", _show_masks, "masks", ""])
		if include_menu:
			action_specs.append(["Menu", _show_pause, "Menu", "Esc"])
	if exclude_core:
		var core_labels: Array = ["Bag", "Get", "Fight", "Act", "Rest"]
		var filtered: Array = []
		for spec in action_specs:
			if not core_labels.has(String(spec[0])):
				filtered.append(spec)
		action_specs = filtered
	var badge_px := clampi((font_px if font_px > 0 else _fs(0.76)) - 2, 10, 13)
	for spec in action_specs:
		var lbl_txt := String(spec[0])
		var aid := String(spec[2])
		var fixed_key := String(spec[3])
		var b := _btn(lbl_txt, spec[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0.0, btn_h)
		b.focus_mode = Control.FOCUS_NONE
		if compact:
			_compact_btn(b, font_px)
		if show_keycaps:
			var ktxt := fixed_key if fixed_key != "" else GameSettings.key_display(settings.key_for(aid))
			UiTheme.attach_keycap(b, ktxt, badge_px)
		_bind_explain(b, func() -> Dictionary: return Explain.action(aid, settings, world))
		actions.add_child(b)
		_action_btns[lbl_txt] = b
	return actions


func _make_sheet_strip(btn_h: float, sep: int, font_px: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", sep)
	grid.add_theme_constant_override("v_separation", sep)
	var specs: Array = [
		["Atlas", _show_atlas, "atlas", ""],
		["Threads", _show_threads, "threads", ""],
		["People", _show_people, "people", ""],
		["Codex", _show_codex, "codex", ""],
		["Help", _show_help, "help", ""],
		["Menu", _show_pause, "Menu", "Esc"],
	]
	var badge_px := clampi(font_px - 2, 10, 12)
	for sp in specs:
		var lbl_txt := String(sp[0])
		var aid := String(sp[2])
		var fixed_key := String(sp[3])
		var b := _btn(lbl_txt, sp[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0.0, btn_h)
		b.focus_mode = Control.FOCUS_NONE
		_compact_btn(b, font_px)
		var ktxt := fixed_key if fixed_key != "" else GameSettings.key_display(settings.key_for(aid))
		UiTheme.attach_keycap(b, ktxt, badge_px)
		_bind_explain(b, func() -> Dictionary: return Explain.action(aid, settings, world))
		grid.add_child(b)
		_action_btns[lbl_txt] = b
	return grid


func _refresh_log_filter_bar() -> void:
	if _log_filter_bar == null or not is_instance_valid(_log_filter_bar):
		return
	for c in _log_filter_bar.get_children():
		c.queue_free()
	var lfs := clampi(_fs(0.70), 11, 14)
	var title := _label("Log", Palette.GOLD, 0.72)
	UiTheme.style_title_label(title, clampi(_fs(0.74), 12, 15))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_log_filter_bar.add_child(title)
	for i in GameSettings.LOG_FILTERS.size():
		var idx: int = i
		var fname := String(GameSettings.LOG_FILTERS[i]["name"])
		var active := settings.log_filter_index == idx
		var b := _make_chip(fname, Palette.FALSE_SUN if active else Palette.TEXT_DIM, func() -> void:
			settings.log_filter_index = idx
			settings.save_to_disk()
			_log_seen = -1
			_refresh(), Explain.action("logfilter", settings))
		b.add_theme_font_size_override("font_size", lfs)
		b.custom_minimum_size.y = 22.0
		_log_filter_bar.add_child(b)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_log_filter_bar.add_child(sp)
	if not settings.touch_controls:
		var hk := _label(GameSettings.key_display(settings.key_for("logfilter")) + " filter  ·  ? help", Palette.TEXT_DIM, 0.66)
		UiTheme.style_mono_label(hk, clampi(_fs(0.64), 10, 12))
		hk.autowrap_mode = TextServer.AUTOWRAP_OFF
		_log_filter_bar.add_child(hk)


func _toggle_stats_drawer() -> void:
	_hud_stats_expanded = not _hud_stats_expanded
	if _hud_drawer != null:
		_hud_drawer.visible = _hud_stats_expanded
	if _stats_btn != null:
		_stats_btn.text = "Stats ▲" if _hud_stats_expanded else "Stats ▼"


func _build_game_screen() -> void:
	_clear()
	_log_seen = -1
	screen = Screen.GAME
	_background()
	var s := settings.text_scale()
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x and vp.x > 0.0
	var is_narrow := vp.x > 0.0 and vp.x <= 768.0
	var is_mobile_ui := portrait or settings.touch_controls or is_narrow
	var is_desktop := not is_mobile_ui
	_last_layout_vp = vp
	_last_layout_portrait = portrait
	_last_layout_narrow = is_narrow
	var safe := _safe_margins()
	var frame := MarginContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.add_theme_constant_override("margin_left", int(safe.x))
	frame.add_theme_constant_override("margin_top", int(safe.y))
	frame.add_theme_constant_override("margin_right", int(safe.z))
	frame.add_theme_constant_override("margin_bottom", int(safe.w))
	add_child(frame)

	map = MapView.new()
	map.world = world
	map.registry = registry
	map.zoom_changed.connect(func(z: float) -> void:
		settings.camera_zoom = z
		settings.save_to_disk())
	map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map.tile_tapped.connect(_on_tile_tapped)
	map.tile_inspected.connect(_on_tile_inspected)
	map.tile_hovered.connect(_on_tile_hovered)

	var log_panel := PanelContainer.new()
	log_panel.clip_contents = true
	var log_fs := mini(_fs(0.84), 22 if portrait else 26)
	var log_h := clampf(float(log_fs) * 1.32 * 3.0 + 10.0, 76.0, 118.0) if portrait else clampf(float(log_fs) * 1.35 * LOG_LINES + 28.0, 134.0, 224.0)
	log_panel.custom_minimum_size.y = log_h
	var log_box := VBoxContainer.new()
	log_box.add_theme_constant_override("separation", 3)
	log_panel.add_child(log_box)
	if is_desktop:
		_log_filter_bar = HBoxContainer.new()
		_log_filter_bar.add_theme_constant_override("separation", 5)
		log_box.add_child(_log_filter_bar)
		_refresh_log_filter_bar()
	var look_row := HBoxContainer.new()
	look_row.add_theme_constant_override("separation", 6)
	_look_icon = TextureRect.new()
	_look_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_look_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_look_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_look_icon.custom_minimum_size = Vector2(22.0 * minf(s, 1.2), 22.0 * minf(s, 1.2))
	_look_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_look_icon.visible = false
	look_row.add_child(_look_icon)
	look_label = _label("", Palette.FALSE_SUN, 0.84)
	look_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	look_label.max_lines_visible = 2 if portrait else 4
	look_label.visible = false
	look_row.add_child(look_label)
	log_box.add_child(look_row)
	_mode_bar = HBoxContainer.new()
	_mode_bar.add_theme_constant_override("separation", 6)
	_mode_bar.visible = false
	log_box.add_child(_mode_bar)
	log_view = RichTextLabel.new()
	log_view.bbcode_enabled = true
	log_view.scroll_following = true
	log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_view.add_theme_font_size_override("normal_font_size", log_fs)
	log_view.mouse_filter = Control.MOUSE_FILTER_PASS
	log_box.add_child(log_view)

	_sphere_icon = _emblem_rect("sphere_%d" % clampi(world.depth, 1, 7), (32.0 if portrait else 34.0) * minf(s, 1.2))
	var hp_col_init := Palette.color_for_mode(Color("#4e8c78"), "good", settings.color_mode, settings.high_contrast)
	var res_col_init := Color("#744675")
	var subj_col_init := Palette.color_for_mode(Palette.BLOOD.lightened(0.18), "danger", settings.color_mode, settings.high_contrast)
	if is_desktop:
		var bar_fs := clampi(_fs(0.66), 11, 14)
		var hp_pair := _make_labeled_bar(hp_col_init, 17.0, bar_fs)
		_hp_bar = hp_pair["bar"]
		_hp_bar_lbl = hp_pair["label"]
		var res_pair := _make_labeled_bar(res_col_init, 15.0, bar_fs)
		_res_bar = res_pair["bar"]
		_res_bar_lbl = res_pair["label"]
		var xp_pair := _make_labeled_bar(Palette.GOLD.darkened(0.15), 13.0, clampi(bar_fs - 1, 10, 13))
		_xp_bar = xp_pair["bar"]
		_xp_bar_lbl = xp_pair["label"]
		var subj_pair := _make_labeled_bar(subj_col_init, 14.0, clampi(bar_fs - 1, 10, 13))
		_subj_bar = subj_pair["bar"]
		_subj_bar_lbl = subj_pair["label"]
		_bind_explain(_hp_bar, func() -> Dictionary: return Explain.vital("hp", world))
		_bind_explain(_res_bar, func() -> Dictionary: return Explain.vital("resource", world))
		_bind_explain(_xp_bar, func() -> Dictionary: return Explain.vital("xp", world))
		_bind_explain(_subj_bar, func() -> Dictionary: return Explain.vital("subjugation", world))
	else:
		_hp_bar = _make_bar(hp_col_init, 9.0)
		_res_bar = _make_bar(res_col_init, 7.0)
		_subj_bar = _make_bar(subj_col_init, 5.0)
		_hud_compact = _label("", Palette.TEXT, 0.82)
		_hud_compact.autowrap_mode = TextServer.AUTOWRAP_OFF
		_hud_compact.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_hud_compact.add_theme_font_size_override("font_size", clampi(_fs(0.82), 14, 21))
		_hud_compact.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hud = RichTextLabel.new()
		hud.bbcode_enabled = true
		hud.fit_content = true
		hud.scroll_active = false
		hud.add_theme_font_size_override("normal_font_size", _fs(0.83))
		hud.add_theme_font_size_override("bold_font_size", _fs(0.94))

	_status_strip = HFlowContainer.new()
	_status_strip.add_theme_constant_override("h_separation", 4)
	_status_strip.add_theme_constant_override("v_separation", 4)
	_status_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_strip.visible = false

	_quick_talents_box = HFlowContainer.new()
	_quick_talents_box.add_theme_constant_override("h_separation", 4)
	_quick_talents_box.add_theme_constant_override("v_separation", 4)
	_quick_talents_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quick_talents_box.visible = false

	var hud_box := VBoxContainer.new()
	hud_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_box.add_theme_constant_override("separation", 5)
	if is_desktop:
		_stats_grid = HFlowContainer.new()
		_stats_grid.add_theme_constant_override("h_separation", 4)
		_stats_grid.add_theme_constant_override("v_separation", 4)
		_stats_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hud_box.add_child(_stats_grid)
		hud_box.add_child(_status_strip)
		_threats_box = VBoxContainer.new()
		_threats_box.add_theme_constant_override("separation", 3)
		_threats_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_threats_box.visible = false
		hud_box.add_child(_threats_box)
		hud_box.add_child(_quick_talents_box)
	else:
		hud.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hud_box.add_child(hud)
		hud_box.add_child(_status_strip)
		if portrait or not settings.touch_controls:
			hud_box.add_child(_quick_talents_box)

	if portrait:
		var edge_col := Palette.RECORD if settings.high_contrast else Palette.PANEL_EDGE
		var panel_bg := Color("#1a141d") if settings.high_contrast else Palette.PANEL
		var root := VBoxContainer.new()
		root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		root.size_flags_vertical = Control.SIZE_EXPAND_FILL
		root.add_theme_constant_override("separation", 0)
		frame.add_child(root)

		var top_bar := PanelContainer.new()
		top_bar.add_theme_stylebox_override("panel", _box(panel_bg, edge_col, 4))
		var top_vb := VBoxContainer.new()
		top_vb.add_theme_constant_override("separation", 3)
		top_bar.add_child(top_vb)
		var hdr_row := HBoxContainer.new()
		hdr_row.add_theme_constant_override("separation", 6)
		if _sphere_icon != null:
			_sphere_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_bind_explain(_sphere_icon, func() -> Dictionary: return Explain.vital("sphere", world))
			hdr_row.add_child(_sphere_icon)
		var bars_col := VBoxContainer.new()
		bars_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bars_col.add_theme_constant_override("separation", 2)
		var bars := VBoxContainer.new()
		bars.add_theme_constant_override("separation", 2)
		bars.add_child(_hp_bar)
		bars.add_child(_res_bar)
		bars.add_child(_subj_bar)
		bars_col.add_child(bars)
		bars_col.add_child(_hud_compact)
		hdr_row.add_child(bars_col)
		var avail_w := maxf(240.0, vp.x - safe.x - safe.z - 16.0)
		var avail_h := maxf(400.0, vp.y - safe.y - safe.w)
		var cs := settings.control_scale()
		var eff_fs := maxf(s, cs * 0.92)
		var dock_fs := clampi(mini(int(round(20.0 * 0.84 * eff_fs)), int(avail_w / 22.0)), 13, 28)
		var stats_bh := maxf(44.0, clampf(34.0 * maxf(minf(s, 1.2), cs), 32.0, 58.0))
		_stats_btn = _btn("Stats ▲" if _hud_stats_expanded else "Stats ▼", _toggle_stats_drawer, 68.0)
		_stats_btn.custom_minimum_size.y = stats_bh
		_stats_btn.focus_mode = Control.FOCUS_NONE
		_bind_explain(_stats_btn, Explain.action("Stats", settings))
		_compact_btn(_stats_btn, dock_fs)
		hdr_row.add_child(_stats_btn)
		top_vb.add_child(hdr_row)
		top_vb.add_child(_make_quick_bar(s, true, dock_fs, true))
		root.add_child(top_bar)

		root.add_child(map)
		log_panel.add_theme_stylebox_override("panel", _box(panel_bg, edge_col, 4))
		log_panel.size_flags_vertical = Control.SIZE_SHRINK_END
		root.add_child(log_panel)

		var dock := PanelContainer.new()
		dock.add_theme_stylebox_override("panel", _box(panel_bg, edge_col, 4))
		dock.size_flags_vertical = Control.SIZE_SHRINK_END
		var dock_vb := VBoxContainer.new()
		dock_vb.add_theme_constant_override("separation", 4)
		dock.add_child(dock_vb)
		var core_bh := maxf(44.0, clampf(48.0 * maxf(minf(s, 1.15), cs), 44.0, 58.0))
		dock_vb.add_child(_make_mobile_core_bar(core_bh, dock_fs))
		if settings.touch_controls:
			var dock_hb := HBoxContainer.new()
			dock_hb.add_theme_constant_override("separation", 6)
			dock_vb.add_child(dock_hb)
			var base_cell := clampf(avail_w * 0.11, 38.0, 74.0) * cs
			var max_w_cell := floorf((avail_w - 190.0) / 3.0)
			var max_h_cell := floorf((avail_h * 0.28) / 3.0)
			var cell := clampf(base_cell, 36.0, maxf(36.0, minf(84.0, minf(max_w_cell, max_h_cell))))
			var pad := _make_dpad(cell, 3, dock_fs)
			var cols := 4 if (avail_w >= 680.0 and cs < 1.5) else 3
			var btn_h := clampf(38.0 * maxf(minf(s, 1.18), cs), 34.0, maxf(36.0, minf(68.0, floorf(avail_h * 0.085))))
			var act_grid := _make_action_grid(cols, maxf(44.0, btn_h), 3, false, true, dock_fs, false, true)
			if settings.left_handed:
				dock_hb.add_child(pad)
				dock_hb.add_child(act_grid)
			else:
				dock_hb.add_child(act_grid)
				dock_hb.add_child(pad)
		else:
			var p_btn_h := clampf(36.0 * maxf(minf(s, 1.18), cs), 34.0, maxf(36.0, minf(64.0, floorf(avail_h * 0.08))))
			dock_vb.add_child(_make_action_grid(4 if avail_w < 640.0 else 6, maxf(44.0, p_btn_h), 3, false, true, dock_fs, false, true))
		root.add_child(dock)

		var drawer := PanelContainer.new()
		drawer.z_index = 40
		drawer.visible = _hud_stats_expanded
		drawer.mouse_filter = Control.MOUSE_FILTER_STOP
		drawer.add_theme_stylebox_override("panel", _box(Color(Palette.PORPHYRY, 0.96), Palette.FALSE_SUN, 6))
		drawer.anchor_left = 0.0
		drawer.anchor_right = 1.0
		drawer.anchor_top = 0.0
		drawer.anchor_bottom = 0.0
		drawer.offset_left = safe.x + 8.0
		drawer.offset_right = -(safe.z + 8.0)
		var qb_h := maxf(44.0, clampf(34.0 * maxf(minf(s, 1.2), cs), 30.0, 62.0))
		drawer.offset_top = safe.y + clampf(62.0 * minf(s, 1.25) + qb_h + 12.0, 96.0, 172.0)
		drawer.grow_vertical = Control.GROW_DIRECTION_END
		var dscroll := ScrollContainer.new()
		_configure_scroll(dscroll, true)
		dscroll.custom_minimum_size.y = clampf(vp.y * 0.28, 130.0, 240.0)
		dscroll.add_child(hud_box)
		_enable_touch_scroll_passthrough(hud_box)
		drawer.add_child(dscroll)
		_hud_drawer = drawer
		add_child(drawer)

		_sync_map_settings()
		_refresh()
		return

	# Landscape layout (desktop & mobile landscape)
	var root_h := HBoxContainer.new()
	root_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_h.add_theme_constant_override("separation", 0)
	frame.add_child(root_h)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 0)
	left.add_child(map)
	left.add_child(log_panel)

	var side_panel := PanelContainer.new()
	var cs_l := settings.control_scale()
	var side_w := clampf((320.0 if settings.touch_controls else 332.0) * minf(maxf(s, cs_l * 0.95) if settings.touch_controls else s, 1.4 if settings.touch_controls else 1.25), 260.0, vp.x * (0.44 if settings.touch_controls else 0.38))
	side_panel.custom_minimum_size.x = side_w
	var eff_side_fs := maxf(s, cs_l * 0.92) if settings.touch_controls else s
	var side_fs := clampi(mini(int(round(20.0 * 0.80 * eff_side_fs)), int(side_w / 17.0)), 12, 24 if settings.touch_controls else 19)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 4)
	side_panel.add_child(side)

	if is_desktop:
		var id_row := HBoxContainer.new()
		id_row.add_theme_constant_override("separation", 8)
		if _sphere_icon != null:
			_sphere_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_bind_explain(_sphere_icon, func() -> Dictionary: return Explain.vital("sphere", world))
			id_row.add_child(_sphere_icon)
		_hud_header = RichTextLabel.new()
		_hud_header.bbcode_enabled = true
		_hud_header.fit_content = true
		_hud_header.scroll_active = false
		_hud_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_hud_header.add_theme_font_size_override("normal_font_size", clampi(_fs(0.76), 13, 17))
		_hud_header.add_theme_font_size_override("bold_font_size", clampi(_fs(0.88), 15, 20))
		_bind_explain(_hud_header, func() -> Dictionary: return Explain.vital("sphere", world))
		id_row.add_child(_hud_header)
		side.add_child(id_row)

		var vbars := VBoxContainer.new()
		vbars.add_theme_constant_override("separation", 3)
		vbars.add_child(_hp_bar)
		vbars.add_child(_res_bar)
		vbars.add_child(_xp_bar)
		vbars.add_child(_subj_bar)
		side.add_child(vbars)

		var map_hdr := HBoxContainer.new()
		map_hdr.add_theme_constant_override("separation", 4)
		var m_lbl := _label("Floor Map", Palette.GOLD, 0.72)
		UiTheme.style_title_label(m_lbl, clampi(_fs(0.74), 12, 14))
		m_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		map_hdr.add_child(m_lbl)
		var m_exp := _btn("Map ↗", _show_dungeon_map)
		m_exp.focus_mode = Control.FOCUS_NONE
		_compact_btn(m_exp, clampi(_fs(0.68), 10, 12))
		UiTheme.attach_keycap(m_exp, GameSettings.key_display(settings.key_for("dungeon_map")), 10)
		_bind_explain(m_exp, Explain.action("dungeon_map", settings, world))
		map_hdr.add_child(m_exp)
		side.add_child(map_hdr)
		_minimap = MinimapView.new()
		_minimap.world = world
		_minimap.custom_minimum_size = Vector2(0.0, clampf(86.0 * minf(s, 1.15), 76.0, 108.0))
		_minimap.tile_tapped.connect(_on_tile_tapped)
		_minimap.expand_requested.connect(_show_dungeon_map)
		_bind_explain(_minimap, Explain.action("Minimap", settings))
		side.add_child(_minimap)

		var hud_scroll := ScrollContainer.new()
		_configure_scroll(hud_scroll, true)
		hud_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hud_scroll.add_child(hud_box)
		side.add_child(hud_scroll)

		side.add_child(_make_quick_bar(s, false, side_fs))
		var act_bh := clampf(30.0 * minf(s, 1.15), 27.0, 38.0)
		side.add_child(_make_action_grid(3, act_bh, 3, false, true, side_fs, true))
		var sheet_sep := HSeparator.new()
		sheet_sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		side.add_child(sheet_sep)
		var sheet_lbl := _label("Sheets & Menu", Palette.TEXT_DIM, 0.64)
		UiTheme.style_title_label(sheet_lbl, clampi(_fs(0.64), 10, 12))
		side.add_child(sheet_lbl)
		side.add_child(_make_sheet_strip(clampf(25.0 * minf(s, 1.12), 23.0, 32.0), 3, side_fs))
	else:
		var hdr := HBoxContainer.new()
		hdr.add_theme_constant_override("separation", 8)
		if _sphere_icon != null:
			_bind_explain(_sphere_icon, func() -> Dictionary: return Explain.vital("sphere", world))
			hdr.add_child(_sphere_icon)
		var bars := VBoxContainer.new()
		bars.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bars.add_theme_constant_override("separation", 3)
		bars.add_child(_hp_bar)
		bars.add_child(_res_bar)
		bars.add_child(_subj_bar)
		hdr.add_child(bars)
		_stats_btn = _btn("Stats ▲" if _hud_stats_expanded else "Stats ▼", _toggle_stats_drawer, 68.0)
		_stats_btn.custom_minimum_size.y = maxf(44.0, clampf(34.0 * maxf(minf(s, 1.2), cs_l), 32.0, 56.0))
		_stats_btn.focus_mode = Control.FOCUS_NONE
		_bind_explain(_stats_btn, Explain.action("Stats", settings))
		_compact_btn(_stats_btn, side_fs)
		hdr.add_child(_stats_btn)
		var mb_l := _btn("Menu", _show_pause, 54.0)
		mb_l.custom_minimum_size = Vector2(54.0, _stats_btn.custom_minimum_size.y)
		mb_l.focus_mode = Control.FOCUS_NONE
		_bind_explain(mb_l, Explain.action("Menu", settings))
		_compact_btn(mb_l, side_fs)
		hdr.add_child(mb_l)
		_action_btns["Menu"] = mb_l
		side.add_child(hdr)
		var ctrl_scroll := ScrollContainer.new()
		_configure_scroll(ctrl_scroll, true)
		ctrl_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ctrl_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var ctrl_vb := VBoxContainer.new()
		ctrl_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ctrl_vb.add_theme_constant_override("separation", 4)
		ctrl_scroll.add_child(ctrl_vb)
		ctrl_vb.add_child(_hud_compact)
		hud_box.visible = _hud_stats_expanded
		_hud_drawer = hud_box
		ctrl_vb.add_child(hud_box)
		ctrl_vb.add_child(_quick_talents_box)
		ctrl_vb.add_child(_make_quick_bar(s, false, side_fs, true))
		var l_btn_h := clampf(36.0 * maxf(minf(s, 1.15), cs_l), 32.0, 62.0)
		var l_cols := 3
		ctrl_vb.add_child(_make_action_grid(l_cols, maxf(44.0, l_btn_h), 3, false, true, side_fs, false, true))
		_enable_touch_scroll_passthrough(ctrl_vb)
		side.add_child(ctrl_scroll)
		var core_lbh := maxf(44.0, clampf(46.0 * maxf(minf(s, 1.15), cs_l), 44.0, 56.0))
		side.add_child(_make_mobile_core_bar(core_lbh, side_fs))
		if settings.touch_controls:
			var avail_lh := maxf(300.0, vp.y - safe.y - safe.w)
			var base_lcell := clampf(avail_lh * 0.078, 38.0, 68.0) * cs_l
			var max_lw_cell := floorf((side_w - 30.0) / 3.0)
			var max_lh_cell := floorf(avail_lh * 0.145)
			var cell := clampf(base_lcell, 36.0, maxf(36.0, minf(84.0, minf(max_lw_cell, max_lh_cell))))
			var pad_center := CenterContainer.new()
			pad_center.add_child(_make_dpad(cell, 3, side_fs))
			side.add_child(pad_center)

	if settings.left_handed:
		root_h.add_child(side_panel)
		root_h.add_child(left)
	else:
		root_h.add_child(left)
		root_h.add_child(side_panel)
	_sync_map_settings()
	_refresh()


func _key_name(action: String) -> String:
	return GameSettings.key_display(settings.key_for(action))


func _key_help(mask_hint: String) -> String:
	return "Move: arrows, numpad or hjklyubn   Run: Shift+Dir   Wait: . / 5 / Space\nFight: %s   Explore: %s   Rest: %s   Get: %s%s\nBag: %s   Quick-use: %s   Drop: %s   Build: %s   Act: %s (1-6)\nFire: %s   Stairs: > / Enter   Srch: %s   Use: %s   Look: %s\nAtlas: %s   Threads: %s   People: %s   Codex: %s   Help: ?" % [
		_key_name("autofight"), _key_name("explore"), _key_name("rest"), _key_name("pickup"), mask_hint,
		_key_name("inventory"), _key_name("quickuse"), _key_name("drop"), _key_name("build"), _key_name("abilities"),
		_key_name("fire"), _key_name("search"), _key_name("interact"), _key_name("look"),
		_key_name("atlas"), _key_name("threads"), _key_name("people"), _key_name("codex")]


func _sync_audio_context() -> void:
	if audio == null:
		return
	if screen == Screen.TITLE:
		audio.set_ambience_sphere(0)
		audio.play_music_context("main_title")
		return
	if screen == Screen.CREATE:
		audio.set_ambience_sphere(0)
		audio.play_music_context("character_creation")
		return
	if world != null and world.state == World.State.PLAYING:
		var fd := world.current_floor_def()
		var sp := clampi(int(fd.get("sphere", 1)), 1, 7)
		audio.set_ambience_sphere(sp)
		var ctx := "sphere_" + AudioManager.SPHERE_NAMES[sp]
		var fl := world.current_floor()
		if (fl != null and fl.get_tile(world.player.pos) == Tiles.SANCTUARY_FLOOR) or String(fd.get("region_kind", "")) == "sanctuary":
			ctx = "sanctuaries"
		else:
			for foe in world.visible_hostiles():
				if foe.tags.has("boss") or foe.unique:
					ctx = "boss_encounters"
					break
		audio.play_music_context(ctx)
	elif world != null and world.state == World.State.WON:
		audio.set_ambience_sphere(0)
		var vid := String(world.victory_kind().get("id", ""))
		var ctx := "ending_unwritten_door"
		if vid == "by_decree":
			ctx = "ending_apotheosis"
		elif vid == "serpent":
			ctx = "ending_serpents_way"
		elif vid == "return":
			ctx = "ending_way_of_return"
		audio.play_music_context(ctx, 0.8)
	elif world != null and world.state == World.State.DEAD:
		audio.set_ambience_sphere(0)
		audio.play_music_context("death_named_losses", 0.6)
	else:
		audio.set_ambience_sphere(0)
		audio.play_music_context("main_title")


func _sync_audio_settings() -> void:
	if audio != null:
		audio.apply_settings(settings)


func _sync_map_settings() -> void:
	if map == null:
		return
	var vp := get_viewport_rect().size
	var portrait := vp.y > vp.x and vp.x > 0.0
	var dock_side := (not portrait) and (not settings.touch_controls) and settings.dock_minimap_sidebar
	map.tile_px = settings.tile_size()
	map.render_mode = settings.render_mode
	map.integer_scale = settings.integer_scale
	map.camera_zoom = settings.camera_zoom
	map.decorative_lighting = settings.decorative_lighting
	map.minimap_enabled = settings.minimap_enabled
	map.minimap_on_canvas = not dock_side
	map.color_mode = settings.color_mode
	map.high_contrast = settings.high_contrast
	map.vfx.anim_speed = settings.anim_speed
	map.vfx.instant_actions = settings.instant_actions
	map.vfx.reduced_motion = settings.reduced_motion
	map.vfx.screen_shake = settings.screen_shake
	map.vfx.particles_on = settings.particles
	map.vfx.floating_text = settings.floating_text
	map.vfx.flash_intensity = settings.flash_intensity
	map.queue_redraw()
	if _minimap != null and is_instance_valid(_minimap):
		_minimap.visible = settings.minimap_enabled and dock_side
		_minimap.color_mode = settings.color_mode
		_minimap.high_contrast = settings.high_contrast
		_minimap.queue_redraw()


func _refresh() -> void:
	if world == null or map == null:
		return
	_sync_map_settings()
	_maybe_hint()
	_update_hud()
	_sync_mode_bar()
	_refresh_log_filter_bar()
	if world.log_serial != _log_seen:
		_log_seen = world.log_serial
		var lines: PackedStringArray = []
		for msg in Assist.filter_log(world.messages, settings.log_kinds(), 60):
			lines.append("[color=#%s]%s[/color]" % [Palette.log_color(String(msg["k"])).to_html(false), _escape(_format_log_text(String(msg["t"])))])
		log_view.text = "\n".join(lines)


func _format_log_text(t: String) -> String:
	var prompt := "(tap to use)" if settings.touch_controls else "(press %s or tap to use)" % _key_name("interact")
	return t.replace("(use or tap to interact)", prompt).replace("(press 'e' or tap to use)", prompt)


## One-time onboarding hint, posted to the log. Advice only: it needs no input,
## never blocks a command, and stops for good once the player switches it off.
func _maybe_hint() -> void:
	if not settings.hints_on or overlay != null or not auto.is_empty() or world.state != World.State.PLAYING:
		return
	var h := Hints.next(world, settings.hints_seen)
	if h.is_empty():
		return
	settings.hints_seen[String(h["id"])] = true
	settings.save_to_disk()
	world.log_msg("Hint: " + String(h["text"]), "info")


func _escape(t: String) -> String:
	return t.replace("[", "[lb]")


func _update_hud() -> void:
	var p := world.player
	var fd := world.current_floor_def()
	var mx := maxi(1, p.stat("max_hp"))
	if _hp_bar != null:
		_hp_bar.max_value = mx
		_hp_bar.value = p.hp
	if _hp_bar_lbl != null:
		_hp_bar_lbl.text = "HP %d / %d" % [p.hp, mx]
	if _res_bar != null:
		var rmax := maxi(1, p.max_resource())
		_res_bar.max_value = rmax
		_res_bar.value = p.resource
		_res_bar.visible = p.resource_label() != ""
	if _res_bar_lbl != null and p.resource_label() != "":
		_res_bar_lbl.text = "%s %d / %d" % [p.resource_label(), p.resource, p.max_resource()]
	if _xp_bar != null:
		var prev_xp := World.xp_for_level(p.level)
		var next_xp := World.xp_for_level(p.level + 1)
		_xp_bar.max_value = maxi(1, next_xp - prev_xp)
		_xp_bar.value = clampi(p.xp - prev_xp, 0, int(_xp_bar.max_value))
	if _xp_bar_lbl != null:
		_xp_bar_lbl.text = "Lv %d · XP %d/%d" % [p.level, p.xp, World.xp_for_level(p.level + 1)]
	if _subj_bar != null:
		var clim := maxi(1, world.chain_limit())
		_subj_bar.max_value = clim
		_subj_bar.value = world.subjugation
		_subj_bar.visible = world.subjugation > 0
	if _subj_bar_lbl != null:
		_subj_bar_lbl.text = "Subjugation %d / %d" % [world.subjugation, world.chain_limit()]
	if _sphere_icon != null and registry != null and _last_sphere_icon_depth != world.depth:
		_last_sphere_icon_depth = world.depth
		var em := registry.make_atlas_texture(registry.emblem_region("sphere_%d" % clampi(world.depth, 1, 7)))
		if em != null:
			_sphere_icon.texture = em
	var hp_col := Palette.color_for_mode(Color("#4e8c78") if p.hp * 2 > mx else (Palette.FALSE_SUN if p.hp * 4 > mx else Palette.ALERT), "good" if p.hp * 2 > mx else "danger", settings.color_mode, settings.high_contrast)
	var sphere := String(fd.get("sphere", ""))
	var rkind := String(fd.get("region_kind", "spine"))
	var rtag := "" if rkind == "spine" else " [%s]" % rkind.capitalize()
	if _hud_header != null:
		var sp_line := "S%d (%s): %s%s" % [world.depth, sphere, fd.get("name", ""), rtag] if sphere != "" else "D%d: %s%s" % [world.depth, fd.get("name", ""), rtag]
		_hud_header.text = "[b][color=#%s]%s[/color][/b] · [color=#%s][code]Turn %d[/code][/color]\n%s %s\n[color=#%s]%s[/color]" % [
			Palette.IVORY.to_html(false), _escape(p.name),
			Palette.TEXT_DIM.to_html(false), world.turns,
			db.get_def("species", p.species_id)["name"], db.get_def("classes", p.class_id)["name"],
			Palette.GOLD.to_html(false), sp_line,
		]
	if _hud_compact != null:
		var res_part := "  %s %d/%d" % [p.resource_label().left(3), p.resource, p.max_resource()] if p.resource_label() != "" else ""
		var subj_part := "  Subj %d/%d" % [world.subjugation, world.chain_limit()] if world.subjugation > 0 else ""
		var foes_n := world.visible_hostiles().size()
		var foe_part := "  Foes:%d" % foes_n if foes_n > 0 else ""
		_hud_compact.text = "HP %d/%d%s  Lv%d  S%d %s%s%s" % [p.hp, mx, res_part, p.level, world.depth, fd.get("name", sphere), subj_part, foe_part]
		_hud_compact.add_theme_color_override("font_color", hp_col if foes_n == 0 else Palette.TEXT)
	if hud != null:
		var t: PackedStringArray = []
		t.append("[b][color=#%s]%s[/color][/b]" % [Palette.IVORY.to_html(false), _escape(p.name)])
		t.append("%s %s, level %d" % [db.get_def("species", p.species_id)["name"], db.get_def("classes", p.class_id)["name"], p.level])
		t.append("Health [color=#%s]%d / %d[/color]" % [hp_col.to_html(false), p.hp, mx])
		if p.resource_label() != "":
			t.append("%s %d / %d" % [p.resource_label(), p.resource, p.max_resource()])
		t.append("XP %d / %d" % [p.xp, World.xp_for_level(p.level + 1)])
		if p.stat_points > 0 or p.talent_points > 0:
			t.append("[color=#%s]Unspent: %d stat, %d talent (Build)[/color]" % [Palette.FALSE_SUN.to_html(false), p.stat_points, p.talent_points])
		t.append("Sphere %d (%s): %s%s" % [world.depth, sphere, fd.get("name", ""), rtag] if sphere != "" else "Depth %d: %s%s" % [world.depth, fd.get("name", ""), rtag])
		t.append("Attack %+d  Defense %d  Evasion %+d" % [p.stat("accuracy"), p.stat("defense"), p.stat("evasion")])
		var w := p.equipped("weapon")
		t.append("Wielding: %s (%s)" % [world.item_name(w), p.damage_dice()] if w != null else "Wielding: bare hands (1d2)")
		var rw := p.equipped("ranged")
		if rw != null:
			var rwd := rw.def(db)
			t.append("Ranged: %s (%s, rng %d)" % [world.item_name(rw), rwd["damage"], int(rwd["range"])])
		if p.has_trait("mask_stances"):
			var mtag := ""
			if p.mask == Masks.UNION_ID:
				mtag = " [Unified]"
			elif p.mask_seized_turns() > 0:
				mtag = " [Seized %dt]" % p.mask_seized_turns()
			t.append("Mask: [color=%s]%s[/color]%s (risk %d/%d)" % [Masks.color(p.mask), Masks.label(p.mask), mtag, p.mask_risk, World.MASK_RISK_MAX])
		if world.subjugation > 0:
			var clim := world.chain_limit()
			var scol := Palette.ALERT.to_html(false) if world.subjugation >= clim - 1 else Palette.FALSE_SUN.to_html(false)
			t.append("[color=#%s]Subjugation %d/%d[/color]" % [scol, world.subjugation, clim])
		if world.contract != "":
			var cdef: Dictionary = db.get_def("contracts", world.contract)
			t.append("[color=%s]Contract: %s (%d/%d)[/color]" % ["#c77dff", String(cdef.get("name", world.contract)), world.contract_progress, int(cdef.get("floors", 2))])
		if p.has_status("return_oriented"):
			t.append("[color=#7ce8b0]Way: Return[/color]")
		elif p.has_status("serpents_seam"):
			t.append("[color=#c77dff]Way: Serpent[/color]")
		for s in p.statuses:
			var sd := db.get_def("statuses", s["id"])
			t.append("[color=%s]%s (%d)[/color]" % [String(sd.get("color", "#eee5d3")), sd["name"], int(s["turns"])])
		if world.apotheosis >= World.APOTHEOSIS_THRESHOLD:
			t.append("[color=#%s]Apotheosis guard active[/color]" % Palette.FALSE_SUN.to_html(false))
		var foes := world.visible_hostiles()
		if not foes.is_empty():
			t.append("[color=#%s]In view: %d[/color]" % [Palette.ALERT.to_html(false), foes.size()])
		t.append("[color=#%s]Turn %d[/color]" % [Palette.TEXT_DIM.to_html(false), world.turns])
		hud.text = "\n".join(t)
	_update_stats_grid(p)
	_update_status_strip(p)
	_update_threats(p)
	_update_quick_talents(p)
	_update_action_highlights()


func _update_stats_grid(p: Actor) -> void:
	if _stats_grid == null or not is_instance_valid(_stats_grid):
		return
	for c in _stats_grid.get_children():
		c.queue_free()
	if p.stat_points > 0 or p.talent_points > 0:
		_stats_grid.add_child(_make_chip("+%d Stat / +%d Tal" % [p.stat_points, p.talent_points], Palette.FALSE_SUN, _show_build, func() -> Dictionary: return Explain.stat("unspent", world)))
	_stats_grid.add_child(_make_chip("ATK %+d" % p.stat("accuracy"), Palette.FALSE_SUN, Callable(), func() -> Dictionary: return Explain.stat("atk", world)))
	_stats_grid.add_child(_make_chip("DEF %d" % p.stat("defense"), Palette.SILVER, Callable(), func() -> Dictionary: return Explain.stat("def", world)))
	_stats_grid.add_child(_make_chip("EVA %+d" % p.stat("evasion"), Palette.GOOD, Callable(), func() -> Dictionary: return Explain.stat("eva", world)))
	_stats_grid.add_child(_make_chip("M%d A%d W%d" % [p.stat("might"), p.stat("agility"), p.stat("will")], Palette.GOLD, _show_build, func() -> Dictionary: return Explain.stat("attrs", world)))
	var w := p.equipped("weapon")
	var w_lbl := "%s (%s)" % [world.item_name(w).left(16), p.damage_dice()] if w != null else "Unarmed (1d2)"
	_stats_grid.add_child(_make_chip(w_lbl, Palette.IVORY, _show_inventory, func() -> Dictionary: return Explain.stat("weapon", world)))
	var rw := p.equipped("ranged")
	if rw != null:
		var rwd := rw.def(db)
		_stats_grid.add_child(_make_chip("%s (%s)" % [world.item_name(rw).left(16), String(rwd["damage"])], Palette.SILVER, _act_fire, func() -> Dictionary: return Explain.stat("ranged", world)))
	_stats_grid.add_child(_make_chip("Resists", Palette.TEXT_DIM, Callable(), func() -> Dictionary: return Explain.stat("resists", world)))
	if p.has_status("return_oriented"):
		_stats_grid.add_child(_make_chip("Return", Palette.GOOD, Callable(), func() -> Dictionary: return Explain.stat("way", world)))
	elif p.has_status("serpents_seam"):
		_stats_grid.add_child(_make_chip("Serpent", Palette.LUX, Callable(), func() -> Dictionary: return Explain.stat("way", world)))
	if world.apotheosis > 0:
		var acol := Palette.ALERT if world.apotheosis >= World.APOTHEOSIS_THRESHOLD else Palette.FALSE_SUN
		_stats_grid.add_child(_make_chip("Apoth %d" % world.apotheosis, acol, Callable(), func() -> Dictionary: return Explain.stat("apotheosis", world)))


func _update_threats(p: Actor) -> void:
	if _threats_box == null or not is_instance_valid(_threats_box):
		return
	for c in _threats_box.get_children():
		c.queue_free()
	if map != null:
		map.highlight_tile = Vector2i(-1, -1)
	var foes := world.visible_hostiles()
	if foes.is_empty():
		_threats_box.visible = false
		return
	_threats_box.visible = true
	foes.sort_custom(func(a: Actor, b: Actor) -> bool:
		var da := Grid.chebyshev(p.pos, a.pos)
		var db_d := Grid.chebyshev(p.pos, b.pos)
		return da < db_d or (da == db_d and a.hp < b.hp))
	var hdr := _label("Visible Threats (%d)" % foes.size(), Palette.ALERT, 0.72)
	UiTheme.style_title_label(hdr, clampi(_fs(0.72), 11, 14))
	_threats_box.add_child(hdr)
	var sc := minf(settings.text_scale(), 1.15)
	for i in mini(foes.size(), 4):
		var foe: Actor = foes[i]
		var fpos := foe.pos
		var row_btn := Button.new()
		row_btn.focus_mode = Control.FOCUS_NONE
		row_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_btn.custom_minimum_size = Vector2(0.0, 26.0 * sc)
		var tag := " ◆" if foe.tags.has("boss") else (" +" if foe.is_elite else "")
		var sleep := " (unaware)" if not foe.awake else ""
		var hit := Combat.hit_chance(p, foe)
		var hp_mx := maxi(1, foe.stat("max_hp"))
		row_btn.text = "%s%s %d/%d (%d%%)%s" % [foe.name.capitalize().left(14), tag, foe.hp, hp_mx, hit, sleep]
		row_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_compact_btn(row_btn, clampi(_fs(0.68), 11, 14))
		row_btn.add_theme_color_override("font_color", Palette.LUX if foe.tags.has("boss") else (Palette.FALSE_SUN if foe.is_elite else Palette.ALERT.lerp(Palette.TEXT, 0.35)))
		if registry != null:
			var sp := registry.make_atlas_texture(registry.actor_region(foe, db))
			if sp != null:
				row_btn.icon = sp
				row_btn.expand_icon = true
		row_btn.mouse_entered.connect(func() -> void:
			if map != null and is_instance_valid(map):
				map.highlight_tile = fpos
				map.queue_redraw())
		row_btn.mouse_exited.connect(func() -> void:
			if map != null and is_instance_valid(map) and map.highlight_tile == fpos:
				map.highlight_tile = Vector2i(-1, -1)
				map.queue_redraw())
		row_btn.pressed.connect(func() -> void:
			if not aim_mode.is_empty():
				aim_mode["target"] = fpos
				_update_aim_visual()
			else:
				_on_tile_inspected(fpos))
		_bind_explain(row_btn, func() -> Dictionary: return Explain.tile(world, db, fpos, settings))
		_threats_box.add_child(row_btn)


func _update_status_strip(p: Actor) -> void:
	if _status_strip == null or not is_instance_valid(_status_strip):
		return
	for c in _status_strip.get_children():
		c.queue_free()
	var sc := minf(settings.text_scale(), 1.25)
	var pfs := clampi(_fs(0.68), 11, 15)
	if p.has_trait("mask_stances"):
		var m_entry := registry.player_layers(p)[-1] if (registry != null and p.mask != "" and p.mask != "bare_face" and not registry.player_layers(p).is_empty()) else {}
		var m_icon := _sprite_rect(m_entry, 16.0 * sc) if not m_entry.is_empty() else null
		var m_col := Color(Masks.color(p.mask))
		var m_pill := UiTheme.make_status_pill(m_icon, "%s %d/%d" % [Masks.label(p.mask), p.mask_risk, World.MASK_RISK_MAX], m_col, "", pfs)
		var mask_id := p.mask
		var risk_val := p.mask_risk
		_bind_explain(m_pill, func() -> Dictionary:
			return Explain.make("Mask: %s (Risk %d/%d)" % [Masks.label(mask_id), risk_val, World.MASK_RISK_MAX], Masks.summary(mask_id), _key_name("masks"), "Risk 12 triggers Dissolution, Isolation, or Exposure; Bare Face cools risk.", m_col))
		_status_strip.add_child(m_pill)
	if world.contract != "":
		var cdef: Dictionary = db.get_def("contracts", world.contract)
		var c_icon := _sprite_rect(registry.icon_region("contract:" + world.contract), 16.0 * sc) if registry != null else null
		var c_name := String(cdef.get("name", world.contract))
		var c_floors := int(cdef.get("floors", 2))
		var c_pill := UiTheme.make_status_pill(c_icon, "%s %d/%d" % [c_name, world.contract_progress, c_floors], Color("#c77dff"), "", pfs)
		var c_oath := String(cdef.get("oath_text", ""))
		var c_desc := String(cdef.get("description", ""))
		_bind_explain(c_pill, Explain.make("Contract: %s (%d/%d)" % [c_name, world.contract_progress, c_floors], c_desc, "", "Oath: " + c_oath, Color("#c77dff")))
		_status_strip.add_child(c_pill)
	for s in p.statuses:
		var sid := String(s["id"])
		var sd := db.get_def("statuses", sid)
		var s_icon := _sprite_rect(registry.status_region(sid), 16.0 * sc) if registry != null else null
		var s_col := Color(String(sd.get("color", "#eee5d3")))
		var s_name := String(sd.get("name", sid))
		var s_turns := int(s["turns"])
		var s_desc := String(sd.get("description", ""))
		var s_pill := UiTheme.make_status_pill(s_icon, "%s %dt" % [s_name, s_turns], s_col, "", pfs)
		_bind_explain(s_pill, Explain.make("%s (%d turns)" % [s_name, s_turns], s_desc, "", "", s_col))
		_status_strip.add_child(s_pill)
	_status_strip.visible = _status_strip.get_child_count() > 0


func _update_quick_talents(p: Actor) -> void:
	if _quick_talents_box == null or not is_instance_valid(_quick_talents_box):
		return
	for c in _quick_talents_box.get_children():
		c.queue_free()
	var acts := world.learned_active_talents()
	var sc := minf(settings.text_scale(), 1.15)
	var tfs := clampi(_fs(0.70), 11, 15)
	for i in mini(acts.size(), 6):
		var tid: String = acts[i]
		var td := db.get_def("talents", tid)
		var cost := int(td.get("cost", 0))
		var cd := p.cooldown(tid)
		var short_name := String(td["name"])
		var lbl := "[%d] %s%s" % [i + 1, short_name, " (%d)" % cd if cd > 0 else ""]
		var b := _btn(lbl, func() -> void: _activate_talent(tid))
		b.custom_minimum_size = Vector2(0.0, 28.0 * sc)
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = cd > 0 or p.resource < cost
		_bind_explain(b, Explain.make(String(td["name"]), String(td["description"]), str(i + 1), "%d %s · Cooldown %d turns" % [cost, p.resource_label(), int(td.get("cooldown", 0))], Palette.LUX))
		_compact_btn(b, tfs)
		_quick_talents_box.add_child(b)
	_quick_talents_box.visible = _quick_talents_box.get_child_count() > 0


func _set_btn_accent(key: String, active: bool, col: Color = Palette.FALSE_SUN) -> void:
	if not _action_btns.has(key):
		return
	var b := _action_btns[key] as Button
	if b == null or not is_instance_valid(b):
		return
	if active:
		b.add_theme_color_override("font_color", col)
	else:
		b.remove_theme_color_override("font_color")


func _update_action_highlights() -> void:
	if world == null or _action_btns.is_empty():
		return
	var p := world.player
	var fm := world.current_floor()
	var me := p.pos
	var has_loot := fm != null and not fm.items_at(me).is_empty()
	var has_use := false
	if fm != null:
		if Ecology.is_interactive(fm.revealed_feature_at(me)):
			has_use = true
		else:
			for d in Grid.DIRS_8:
				if Ecology.is_interactive(fm.revealed_feature_at(me + d)):
					has_use = true
					break
	var tile_here := fm.get_tile(me) if fm != null else -1
	var on_stairs := tile_here in [Tiles.STAIRS_DOWN, Tiles.STAIRS_UP, Tiles.BRANCH_IN, Tiles.BRANCH_OUT, Tiles.DOOR_OPEN]
	var has_pts := p.stat_points > 0 or p.talent_points > 0
	var safe_wounded := p.hp < p.stat("max_hp") and world.visible_hostiles().is_empty()
	var high_risk := p.has_trait("mask_stances") and p.mask_risk >= World.MASK_RISK_MAX - 2
	_set_btn_accent("Get", has_loot, Palette.FALSE_SUN)
	_set_btn_accent("Use", has_use, Palette.FALSE_SUN)
	_set_btn_accent("Stairs", on_stairs, Palette.FALSE_SUN)
	_set_btn_accent("Build", has_pts, Palette.FALSE_SUN)
	_set_btn_accent("Rest", safe_wounded, Palette.GOOD)
	_set_btn_accent("Mask", high_risk, Palette.LUX)
	_set_btn_accent("Wait", p.has_status("pinned"), Palette.FALSE_SUN)


func _sync_mode_bar() -> void:
	if _mode_bar == null or not is_instance_valid(_mode_bar):
		return
	for c in _mode_bar.get_children():
		c.queue_free()
	var s := settings.text_scale()
	var bh := 36.0 * s
	if not aim_mode.is_empty():
		_mode_bar.visible = true
		var bn := _btn("Next", _cycle_aim)
		bn.custom_minimum_size.y = bh
		bn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bc := _btn("Confirm", _confirm_aim)
		bc.custom_minimum_size.y = bh
		bc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bc.add_theme_color_override("font_color", Palette.FALSE_SUN)
		var bx := _btn("Cancel", _cancel_aim)
		bx.custom_minimum_size.y = bh
		bx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for b in [bn, bc, bx]:
			b.focus_mode = Control.FOCUS_NONE
			_mode_bar.add_child(b)
	elif look_mode:
		_mode_bar.visible = true
		var bd := _btn("Done Looking", _toggle_look)
		bd.custom_minimum_size.y = bh
		bd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bd.focus_mode = Control.FOCUS_NONE
		_mode_bar.add_child(bd)
	elif not auto.is_empty() or not travel.is_empty():
		_mode_bar.visible = true
		var bs := _btn("Stop", func() -> void:
			_stop_auto()
			travel.clear()
			_sync_mode_bar())
		bs.custom_minimum_size.y = bh
		bs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bs.add_theme_color_override("font_color", Palette.ALERT)
		bs.focus_mode = Control.FOCUS_NONE
		_mode_bar.add_child(bs)
	elif world != null and world.state == World.State.PLAYING and world.player.has_status("pinned"):
		_mode_bar.visible = true
		var rem := world.player.status_turns("pinned")
		var bw := _btn("Wait 1 Turn (Space) — Pinned (%d)" % rem, func() -> void: _act_dir(Vector2i.ZERO))
		bw.custom_minimum_size.y = bh
		bw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bw.add_theme_color_override("font_color", Palette.FALSE_SUN)
		bw.focus_mode = Control.FOCUS_NONE
		_bind_explain(bw, Explain.action("Wait", settings, world))
		var bf := _btn("Fire (%s)" % _key_name("fire"), _act_fire)
		bf.custom_minimum_size.y = bh
		bf.focus_mode = Control.FOCUS_NONE
		_bind_explain(bf, Explain.action("fire", settings, world))
		var ba := _btn("Act (%s)" % _key_name("abilities"), _show_abilities)
		ba.custom_minimum_size.y = bh
		ba.focus_mode = Control.FOCUS_NONE
		_bind_explain(ba, Explain.action("abilities", settings, world))
		for b in [bw, bf, ba]:
			_mode_bar.add_child(b)
	else:
		_mode_bar.visible = false


## Called after any player action: redraw, autosave, and end-of-run screens.
func _after_action() -> void:
	aim_mode.clear()
	_hover_active = false
	look_label.visible = false
	if _look_icon != null:
		_look_icon.visible = false
		_look_icon.texture = null
	if map != null:
		map.aim_path = []
		map.marker = Vector2i(-1, -1) if travel.is_empty() else travel[travel.size() - 1]
		var skip_vfx := settings.instant_actions or (settings.instant_auto and (not auto.is_empty() or not travel.is_empty()))
		var suppress_spam := skip_vfx or _in_rest or not auto.is_empty() or not travel.is_empty()
		map.pump_events(skip_vfx)
		if audio != null:
			audio.handle_events(world, skip_vfx, suppress_spam)
			_sync_audio_context()
	elif audio != null:
		audio.handle_events(world, false, _in_rest)
		_sync_audio_context()
	if world.state != World.State.PLAYING:
		travel.clear()
		SaveIO.delete()
		_refresh()
		_show_end()
		return
	if world.depth != _last_depth or world.floor_id != _last_floor_id or world.turns - _last_save_turn >= AUTOSAVE_EVERY_TURNS:
		_last_depth = world.depth
		_last_floor_id = world.floor_id
		_autosave()
	if _banner != null and _banner_ttl < 3.5:
		_dismiss_banner()
	var sp := clampi(int(world.current_floor_def().get("sphere", 1)), 1, 7)
	if not _seen_spheres.has(sp):
		_seen_spheres[sp] = true
		var sf := frames.sphere_frame(sp)
		if not sf.is_empty():
			_show_banner("SPHERE %d" % sp, String(sf.get("title", "")), String(sf.get("subtitle", "")), "sphere_%d" % sp, Palette.FALSE_SUN)
	else:
		for foe in world.visible_hostiles():
			if (foe.tags.has("boss") or foe.unique) and not _seen_bosses.has(foe.template_id):
				_seen_bosses[foe.template_id] = true
				var mdef: Dictionary = db.get_def("monsters", foe.template_id)
				_show_banner(frames.boss_kicker(), foe.name, String(mdef.get("description", "Guardian of the Seal.")), "boss_seal", Palette.ALERT)
				break
	_refresh()


func _autosave() -> void:
	if world != null and world.state == World.State.PLAYING and screen == Screen.GAME:
		if SaveIO.save(world) == OK:
			_last_save_turn = world.turns
		codex.record_from_world(world)
		CodexIO.save(codex)


# ================================================================ actions

func _act_dir(dir: Vector2i) -> void:
	if _overlay_open() or world.state != World.State.PLAYING:
		return
	travel.clear()
	auto.clear()
	if dir == Vector2i.ZERO:
		world.player_wait()
	else:
		world.player_move(dir)
	_after_action()


func _act_pickup() -> void:
	if not _overlay_open():
		world.player_pickup()
		_after_action()


func _act_stairs() -> void:
	if not _overlay_open():
		if world.needs_gate_to_descend():
			_show_gate()
		else:
			world.player_stairs()
			_after_action()


func _act_rest() -> void:
	if not _overlay_open() and world.state == World.State.PLAYING:
		_in_rest = true
		var r := Assist.rest(world)
		_after_action()
		_in_rest = false
		_say(String(r["stop"]))


func _act_autofight() -> void:
	if _overlay_open() or world == null or world.state != World.State.PLAYING:
		return
	travel.clear()
	auto.clear()
	var r := Assist.autofight_step(world)
	if bool(r["acted"]):
		_after_action()
	else:
		_say(String(r["stop"]))


func _act_quickuse() -> void:
	if _overlay_open() or world == null or world.state != World.State.PLAYING:
		return
	_inv_drop_mode = false
	var cidx := Assist.FILTERS.find("consumable")
	if cidx >= 0:
		settings.inv_filter_index = cidx
	_show_inventory()


func _act_drop() -> void:
	if _overlay_open() or world == null or world.state != World.State.PLAYING:
		return
	_inv_drop_mode = true
	_drop_selected.clear()
	_show_inventory()


## One line under the map; empty clears it.
func _say(text: String) -> void:
	if look_label == null:
		return
	_hover_active = false
	look_label.text = text
	look_label.visible = text != ""
	if _look_icon != null:
		_look_icon.visible = false
		_look_icon.texture = null


func _act_explore() -> void:
	if _overlay_open() or world.state != World.State.PLAYING:
		return
	travel.clear()
	_start_auto({"kind": "explore", "st": Assist.new_state()})


func _start_floor_travel(dest: String) -> void:
	_close_overlay()
	_start_auto({"kind": "floor", "dest": dest, "st": Assist.new_state()})


func _start_auto(spec: Dictionary) -> void:
	auto = spec
	_auto_clock = 0.0
	_say("Esc or any key interrupts." if not settings.touch_controls else "Tap Stop or map to interrupt.")
	_sync_mode_bar()
	if settings.instant_auto:
		var guard := 0
		while not auto.is_empty() and guard < 600:
			guard += 1
			if not _auto_tick():
				break
		_sync_mode_bar()


## One automated step. Returns false when it has stopped (and says why).
func _auto_tick() -> bool:
	if auto.is_empty() or world.state != World.State.PLAYING:
		auto.clear()
		return false
	var r: Dictionary
	var akind := String(auto["kind"])
	if akind == "explore":
		r = Assist.explore_step(world, auto["st"])
	elif akind == "run":
		r = Assist.run_step(world, Vector2i(auto["dir"]), auto["st"])
	else:
		r = Assist.travel_step(world, String(auto["dest"]), auto["st"])
	if bool(r["acted"]):
		_after_action()
		if world.state != World.State.PLAYING:
			auto.clear()
			return false
		return true
	var why := String(r["stop"])
	if bool(r.get("done", false)) and akind == "explore":
		why = "Auto-explore: %s" % why
	auto.clear()
	_say(why)
	_refresh()
	return false


func _stop_auto() -> bool:
	if auto.is_empty():
		return false
	auto.clear()
	_say("Stopped.")
	_sync_mode_bar()
	return true


func _act_search() -> void:
	if not _overlay_open():
		world.player_search()
		_after_action()


func _act_interact() -> void:
	if _overlay_open() or world.state != World.State.PLAYING:
		return
	var m := world.current_floor()
	var candidates: Array[Vector2i] = [world.player.pos]
	for d in Grid.DIRS_8:
		candidates.append(world.player.pos + d)
	for fp in candidates:
		var feat := m.revealed_feature_at(fp)
		if Ecology.is_interactive(feat):
			if String(feat["kind"]) == "secret_door":
				if world.player_interact(fp, "open"):
					_after_action()
			else:
				_show_feature(feat)
			return
	world.log_msg("There is nothing interactive nearby.", "info")
	_refresh()


func _act_fire() -> void:
	if overlay != null or world.state != World.State.PLAYING:
		return
	var w := world.player.equipped("ranged")
	if w == null:
		world.log_msg("You have no ranged weapon equipped.", "info")
		_after_action()
		return
	var d := w.def(db)
	var r_bonus := 1 if world.player.has_trait("steady_aim") else 0
	_start_aim("fire", {"range": int(d.get("range", 5)) + r_bonus, "name": String(d["name"]),
		"acc": int(d.get("accuracy", 0)), "dtype": String(d.get("damage_type", "physical"))})


func _aim_targets(max_range: int) -> Array[Actor]:
	var foes: Array[Actor] = []
	for a in world.visible_hostiles():
		if Grid.chebyshev(world.player.pos, a.pos) <= max_range:
			foes.append(a)
	foes.sort_custom(func(a: Actor, b: Actor) -> bool:
		return Grid.chebyshev(world.player.pos, a.pos) < Grid.chebyshev(world.player.pos, b.pos))
	return foes


func _start_aim(kind: String, payload: Dictionary) -> void:
	travel.clear()
	look_mode = false
	aim_mode = payload.duplicate(true)
	aim_mode["kind"] = kind
	var max_r := int(aim_mode.get("range", 5))
	var foes := _aim_targets(max_r)
	if not foes.is_empty() and String(aim_mode.get("targeting", "enemy")) != "tile":
		aim_mode["target"] = foes[0].pos
	else:
		aim_mode["target"] = world.player.pos
	_update_aim_visual()
	_sync_mode_bar()


func _cancel_aim() -> void:
	aim_mode.clear()
	look_label.visible = false
	if map != null:
		map.aim_path = []
		map.marker = Vector2i(-1, -1)
		map.queue_redraw()
	_sync_mode_bar()


func _cycle_aim() -> void:
	var max_r := int(aim_mode.get("range", 5))
	var foes := _aim_targets(max_r)
	if foes.is_empty():
		return
	var cur: Vector2i = aim_mode.get("target", Vector2i(-1, -1))
	var next_idx := 0
	for i in foes.size():
		if foes[i].pos == cur:
			next_idx = (i + 1) % foes.size()
			break
	aim_mode["target"] = foes[next_idx].pos
	_update_aim_visual()


func _update_aim_visual() -> void:
	if aim_mode.is_empty() or map == null:
		return
	var t: Vector2i = aim_mode.get("target", world.player.pos)
	var max_r := int(aim_mode.get("range", 5))
	var tr := world.projectile_trace(world.player.pos, t, max_r)
	map.marker = t
	map.aim_path = tr["path"]
	map.queue_redraw()
	var foe := world.current_floor().actor_at(t)
	var hint := "Tap tile or Enter/%s to confirm; Tab cycles foes; Esc cancels." % _key_name("fire")
	if foe != null and not foe.is_player:
		var dist := Grid.chebyshev(world.player.pos, t)
		var pct := Combat.ranged_hit_chance(world.player, foe, dist, int(aim_mode.get("acc", 0)), String(aim_mode.get("dtype", "physical")))
		look_label.text = "Aim (%s): %s (%d%% hit). %s" % [aim_mode.get("name", ""), foe.name, pct, hint]
	else:
		look_label.text = "Aim (%s): (%d,%d). %s" % [aim_mode.get("name", ""), t.x, t.y, hint]
	look_label.visible = true


func _confirm_aim() -> void:
	if aim_mode.is_empty():
		return
	var kind := String(aim_mode.get("kind", ""))
	var t: Vector2i = aim_mode.get("target", Vector2i(-1, -1))
	var acted := false
	match kind:
		"fire":
			acted = world.player_fire(t)
		"item":
			acted = world.player_use_at(int(aim_mode.get("index", -1)), t)
		"talent":
			acted = world.player_use_talent(String(aim_mode.get("tid", "")), t)
	_cancel_aim()
	if acted:
		_after_action()
	else:
		_refresh()


func _update_inspect_readout(p: Vector2i) -> void:
	if world == null or look_label == null:
		return
	var fm := world.current_floor()
	var text := world.describe_at(p)
	var foe := fm.actor_at(p) if fm != null else null
	if foe != null and not foe.is_player and fm.is_visible(p):
		text += " " + Assist.inspect_actor(world, foe)
	look_label.text = text
	look_label.visible = text != ""
	if _look_icon != null:
		var entry := {}
		if registry != null and fm != null and fm.is_explored(p):
			if fm.is_visible(p) and foe != null:
				if foe.is_player:
					var layers := registry.player_layers(foe)
					if not layers.is_empty():
						entry = layers[0]
				else:
					entry = registry.actor_region(foe, db)
			else:
				var feat := fm.revealed_feature_at(p)
				if fm.is_visible(p) and String(feat.get("kind", "")) == "npc":
					entry = registry.npc_region(String(feat.get("sub", "")))
				else:
					var items := fm.items_at(p)
					if not items.is_empty():
						entry = registry.item_region(items[0], db)
		var tex := registry.make_atlas_texture(entry) if (registry != null and not entry.is_empty()) else null
		_look_icon.texture = tex
		_look_icon.visible = tex != null


func _toggle_look() -> void:
	_cancel_aim()
	_hover_active = false
	look_mode = not look_mode
	if look_mode and world != null:
		if map != null:
			map.marker = world.player.pos
			map.queue_redraw()
		look_label.text = "Look: arrows/tap inspect · Tab cycles targets · Enter walks there · Esc exits."
		look_label.visible = true
	else:
		if map != null:
			map.marker = Vector2i(-1, -1)
			map.queue_redraw()
		look_label.text = ""
		look_label.visible = false
		if _look_icon != null:
			_look_icon.visible = false
			_look_icon.texture = null
	_sync_mode_bar()


func _cycle_look_target() -> void:
	if world == null or map == null:
		return
	var fm := world.current_floor()
	if fm == null:
		return
	var spots: Array[Vector2i] = []
	for a in world.visible_hostiles():
		spots.append(a.pos)
	for it in fm.items:
		if fm.is_explored(it.pos) and not spots.has(it.pos):
			spots.append(it.pos)
	for feat in fm.features:
		var fp := Vector2i(int(feat.get("x", -1)), int(feat.get("y", -1)))
		if fm.in_bounds(fp) and fm.is_explored(fp) and not bool(feat.get("hidden", false)) and Ecology.is_interactive(feat) and not spots.has(fp):
			spots.append(fp)
	for sp in [fm.down_pos, fm.up_pos, fm.exit_pos]:
		if fm.in_bounds(sp) and fm.is_explored(sp) and not spots.has(sp):
			spots.append(sp)
	if spots.is_empty():
		return
	var me := world.player.pos
	spots.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return Grid.chebyshev(me, a) < Grid.chebyshev(me, b))
	var idx := 0
	for i in spots.size():
		if spots[i] == map.marker:
			idx = (i + 1) % spots.size()
			break
	map.marker = spots[idx]
	_update_inspect_readout(map.marker)
	map.queue_redraw()


func _on_tile_inspected(p: Vector2i) -> void:
	look_mode = false
	_hover_active = false
	map.marker = p
	_update_inspect_readout(p)
	map.queue_redraw()
	_sync_mode_bar()


func _on_tile_hovered(p: Vector2i) -> void:
	if world == null or screen != Screen.GAME or _overlay_open() or world.state != World.State.PLAYING:
		return
	if look_mode or not aim_mode.is_empty() or not travel.is_empty() or not auto.is_empty():
		return
	if p == _last_hover_tile:
		return
	_last_hover_tile = p
	var fm := world.current_floor()
	if fm == null or not fm.in_bounds(p) or not fm.is_explored(p):
		if tooltip != null:
			tooltip.hide_now()
		if _hover_active:
			_say("")
		return
	var foe := fm.actor_at(p)
	var feat := fm.revealed_feature_at(p)
	var items := fm.items_at(p)
	var tid := fm.get_tile(p)
	var pt := fm.portal_at(p)
	var rich := (fm.is_visible(p) and foe != null and not foe.is_player) or not items.is_empty() or not feat.is_empty() or not pt.is_empty() or Tiles.is_hazard(tid) or tid in [Tiles.STAIRS_DOWN, Tiles.STAIRS_UP, Tiles.BRANCH_IN, Tiles.BRANCH_OUT, Tiles.DOOR_SEALED, Tiles.DOOR_OPEN]
	_update_inspect_readout(p)
	_hover_active = true
	if tooltip != null:
		if rich:
			tooltip.show_immediate(Explain.tile(world, db, p, settings), get_viewport().get_mouse_position())
		else:
			tooltip.hide_now()


func _on_tile_tapped(p: Vector2i) -> void:
	if _overlay_open() or world.state != World.State.PLAYING:
		return
	if _stop_auto():
		return
	if not aim_mode.is_empty():
		aim_mode["target"] = p
		_confirm_aim()
		return
	if look_mode:
		_on_tile_inspected(p)
		return
	travel.clear()
	var me := world.player.pos
	var fm := world.current_floor()
	if p == me:
		var feat_here := fm.revealed_feature_at(me)
		if not Assist.takeable_at(world, fm, me).is_empty():
			world.player_pickup(true) # never scoops up a drop you left here; Get does
		elif Ecology.is_interactive(feat_here):
			_show_feature(feat_here)
			return
		elif fm.get_tile(me) in [Tiles.STAIRS_DOWN, Tiles.STAIRS_UP, Tiles.BRANCH_IN, Tiles.BRANCH_OUT]:
			_act_stairs()
			return
		else:
			world.player_wait()
		_after_action()
		return
	if Grid.is_adjacent(me, p):
		var feat_adj := fm.revealed_feature_at(p)
		if fm.actor_at(p) == null and Ecology.is_interactive(feat_adj):
			if String(feat_adj["kind"]) == "secret_door":
				world.player_interact(p, "open")
				_after_action()
			else:
				_show_feature(feat_adj)
			return
		world.player_move(p - me)
		_after_action()
		return
	if world.player.has_status("pinned"):
		world.player_move(Grid.sign_vec(p - me))
		_refresh()
		return
	var path := Pathing.path_to(world.current_floor(), me, p, true)
	if path.is_empty():
		look_label.text = "You know no way there."
		look_label.visible = true
		return
	travel = path
	_travel_seen = {}
	for a in world.visible_hostiles():
		_travel_seen[a.id] = true
	_travel_clock = 0.0
	map.marker = p
	map.queue_redraw()
	_sync_mode_bar()


func _process(delta: float) -> void:
	if _banner != null:
		_banner_ttl -= delta
		if _banner_ttl <= 0.0:
			_dismiss_banner()
		elif not settings.reduced_motion and _banner_ttl < 0.6 and is_instance_valid(_banner):
			_banner.modulate.a = clampf(_banner_ttl / 0.6, 0.0, 1.0)
	if not auto.is_empty() and screen == Screen.GAME and overlay == null:
		_auto_clock += delta
		var step_every := 1.0 / float(settings.travel_speed)
		while _auto_clock >= step_every and not auto.is_empty():
			_auto_clock -= step_every
			if not _auto_tick():
				break
		return
	if travel.is_empty() or screen != Screen.GAME or overlay != null:
		return
	_travel_clock += delta
	var interval := 1.0 / float(settings.travel_speed)
	while _travel_clock >= interval and not travel.is_empty():
		_travel_clock -= interval
		var next: Vector2i = travel.pop_front()
		var me := world.player.pos
		var fm := world.current_floor()
		if not Grid.is_adjacent(me, next) or fm.actor_at(next) != null:
			travel.clear()
			break
		var next_feat := fm.revealed_feature_at(next)
		var danger_trap := String(next_feat.get("kind", "")) == "trap" and not bool(next_feat.get("used", false))
		if Tiles.is_hazard(fm.get_tile(next)) or danger_trap:
			travel.clear()
			look_label.text = "You stop before the %s." % (Ecology.label(next_feat) if danger_trap else String(Tiles.NAMES.get(fm.get_tile(next), "hazard")))
			look_label.visible = true
			map.marker = next
			map.queue_redraw()
			break
		if world.player.has_status("pinned"):
			travel.clear()
			_sync_mode_bar()
			break
		world.player_move(next - me)
		var spotted: Actor = null
		for a in world.visible_hostiles():
			if not _travel_seen.has(a.id):
				spotted = a
				break
		if spotted != null:
			travel.clear()
		_after_action()
		if world.state != World.State.PLAYING:
			return
		if spotted != null:
			look_label.text = "You stop: the %s comes into view." % spotted.name
			look_label.visible = true
		if travel.is_empty():
			break


const KEY_DIRS := {
	KEY_UP: Vector2i(0, -1), KEY_KP_8: Vector2i(0, -1), KEY_K: Vector2i(0, -1), KEY_W: Vector2i(0, -1),
	KEY_DOWN: Vector2i(0, 1), KEY_KP_2: Vector2i(0, 1), KEY_J: Vector2i(0, 1), KEY_S: Vector2i(0, 1),
	KEY_LEFT: Vector2i(-1, 0), KEY_KP_4: Vector2i(-1, 0), KEY_H: Vector2i(-1, 0), KEY_A: Vector2i(-1, 0),
	KEY_RIGHT: Vector2i(1, 0), KEY_KP_6: Vector2i(1, 0), KEY_L: Vector2i(1, 0), KEY_D: Vector2i(1, 0),
	KEY_KP_7: Vector2i(-1, -1), KEY_Y: Vector2i(-1, -1),
	KEY_KP_9: Vector2i(1, -1), KEY_U: Vector2i(1, -1),
	KEY_KP_1: Vector2i(-1, 1), KEY_B: Vector2i(-1, 1),
	KEY_KP_3: Vector2i(1, 1), KEY_N: Vector2i(1, 1),
}
const WASD_KEY_DIRS := {
	KEY_UP: Vector2i(0, -1), KEY_KP_8: Vector2i(0, -1), KEY_W: Vector2i(0, -1),
	KEY_DOWN: Vector2i(0, 1), KEY_KP_2: Vector2i(0, 1), KEY_S: Vector2i(0, 1),
	KEY_LEFT: Vector2i(-1, 0), KEY_KP_4: Vector2i(-1, 0), KEY_A: Vector2i(-1, 0),
	KEY_RIGHT: Vector2i(1, 0), KEY_KP_6: Vector2i(1, 0), KEY_D: Vector2i(1, 0),
	KEY_KP_7: Vector2i(-1, -1), KEY_Q: Vector2i(-1, -1),
	KEY_KP_9: Vector2i(1, -1), KEY_E: Vector2i(1, -1),
	KEY_KP_1: Vector2i(-1, 1), KEY_Z: Vector2i(-1, 1),
	KEY_KP_3: Vector2i(1, 1), KEY_C: Vector2i(1, 1),
}


func _key_dirs() -> Dictionary:
	return WASD_KEY_DIRS if settings.key_preset == "wasd" else KEY_DIRS


func _event_mods(k: InputEventKey) -> int:
	var m := 0
	if k.shift_pressed:
		m |= KEY_MASK_SHIFT
	if k.ctrl_pressed:
		m |= KEY_MASK_CTRL
	if k.alt_pressed:
		m |= KEY_MASK_ALT
	return m


func _matched_shortcut(k: InputEventKey) -> String:
	var mods := _event_mods(k)
	var act := settings.action_for(k.keycode | mods)
	if act != "":
		return act
	if mods == KEY_MASK_SHIFT and k.unicode == 63:
		return "help"
	if mods == 0:
		return settings.action_for(k.keycode)
	return ""


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.is_pressed():
		return
	var k := event as InputEventKey
	var vp := get_viewport()
	if tooltip != null:
		tooltip.hide_now()
	if _capture_action != "":
		if vp != null:
			vp.set_input_as_handled()
		var mods := _event_mods(k)
		if k.keycode in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]:
			return
		var cap := k.keycode if k.keycode == KEY_ESCAPE else (k.keycode | mods)
		if k.unicode == 63 and k.keycode == KEY_SLASH:
			cap = KEY_SLASH
		_finish_capture(cap)
		return
	if screen == Screen.GAME and not _overlay_open() and _stop_auto():
		if vp != null:
			vp.set_input_as_handled()
		return
	if k.keycode == KEY_ESCAPE:
		if screen == Screen.GAME:
			if _overlay_open():
				_dismiss_overlay()
			elif not aim_mode.is_empty():
				_cancel_aim()
			elif look_mode or not travel.is_empty():
				travel.clear()
				if look_mode:
					_toggle_look()
			else:
				_show_pause()
			if vp != null:
				vp.set_input_as_handled()
		elif screen == Screen.CREATE or screen == Screen.END:
			_show_title()
		elif screen == Screen.TITLE and _menu_back.is_valid():
			var cb := _menu_back
			_menu_back = Callable()
			cb.call()
		return
	if _overlay_open() and screen == Screen.GAME:
		var focused := vp.gui_get_focus_owner() if vp != null else null
		if not (focused is LineEdit) and _event_mods(k) == 0 and _overlay_hotkeys.has(k.keycode):
			var hb: Button = _overlay_hotkeys[k.keycode] as Button
			if hb != null and is_instance_valid(hb) and not hb.disabled and hb.is_visible_in_tree():
				if vp != null:
					vp.set_input_as_handled()
				hb.pressed.emit()
				return
		return
	if screen != Screen.GAME or _overlay_open() or world.state != World.State.PLAYING:
		return
	var kdirs := _key_dirs()
	if not aim_mode.is_empty():
		if vp != null:
			vp.set_input_as_handled()
		if k.keycode == KEY_TAB:
			_cycle_aim()
		elif k.keycode in [KEY_ENTER, KEY_KP_ENTER] or _matched_shortcut(k) == "fire":
			_confirm_aim()
		elif kdirs.has(k.keycode):
			var fm := world.current_floor()
			var cur: Vector2i = aim_mode.get("target", world.player.pos)
			var step_dir: Vector2i = kdirs[k.keycode]
			var cand: Vector2i = cur + step_dir
			var max_r := int(aim_mode.get("range", 5))
			if fm != null and fm.in_bounds(cand) and Grid.chebyshev(world.player.pos, cand) <= max_r:
				aim_mode["target"] = cand
				_update_aim_visual()
		return
	if look_mode:
		if vp != null:
			vp.set_input_as_handled()
		if k.keycode == KEY_TAB:
			_cycle_look_target()
		elif kdirs.has(k.keycode):
			var fm := world.current_floor()
			var base: Vector2i = map.marker if (map != null and fm != null and fm.in_bounds(map.marker)) else world.player.pos
			var step_dir: Vector2i = kdirs[k.keycode]
			var cand: Vector2i = base + step_dir
			if fm != null and fm.in_bounds(cand):
				map.marker = cand
				_update_inspect_readout(cand)
				map.queue_redraw()
		elif k.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			var dest := map.marker if map != null else Vector2i(-1, -1)
			_toggle_look()
			var fm := world.current_floor()
			if fm != null and fm.in_bounds(dest) and fm.is_explored(dest) and fm.is_walkable(dest) and dest != world.player.pos:
				_on_tile_tapped(dest)
		elif k.keycode == KEY_SPACE or _matched_shortcut(k) == "look":
			_toggle_look()
		return
	if vp != null:
		vp.set_input_as_handled()
	var sc := _matched_shortcut(k)
	if k.shift_pressed and k.keycode in [KEY_5, KEY_KP_5]:
		_act_rest()
	elif k.shift_pressed and kdirs.has(k.keycode):
		_start_auto({"kind": "run", "dir": kdirs[k.keycode], "st": Assist.new_state()})
	elif k.unicode == 62 or k.unicode == 60 or k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
		_act_stairs()
	elif kdirs.has(k.keycode) and not k.shift_pressed and not k.ctrl_pressed and not k.alt_pressed:
		_act_dir(kdirs[k.keycode])
	elif k.keycode in [KEY_PERIOD, KEY_KP_5, KEY_SPACE, KEY_KP_PERIOD] and not k.shift_pressed:
		_act_dir(Vector2i.ZERO)
	elif k.keycode == KEY_COMMA and not k.shift_pressed:
		_act_pickup()
	elif sc != "":
		_run_shortcut(sc)
	elif k.keycode >= KEY_1 and k.keycode <= KEY_6:
		var idx := k.keycode - KEY_1
		var acts := world.learned_active_talents()
		if idx < acts.size():
			_activate_talent(acts[idx])


func _activate_talent(tid: String) -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var td := db.get_def("talents", tid)
	var p := world.player
	if p.cooldown(tid) <= 0 and p.resource >= int(td.get("cost", 0)) and String(td.get("targeting", "")) == "tile":
		_start_aim("talent", {"tid": tid, "range": int(td.get("range", 4)), "name": String(td["name"]), "targeting": "tile"})
	elif world.player_use_talent(tid):
		_after_action()
	else:
		_refresh()


func _run_shortcut(action: String) -> void:
	match action:
		"autofight": _act_autofight()
		"pickup": _act_pickup()
		"inventory":
			_inv_drop_mode = false
			_show_inventory()
		"quickuse": _act_quickuse()
		"drop": _act_drop()
		"rest": _act_rest()
		"explore": _act_explore()
		"look": _toggle_look()
		"build": _show_build()
		"abilities": _show_abilities()
		"fire": _act_fire()
		"search": _act_search()
		"interact": _act_interact()
		"masks": _show_masks()
		"dungeon_map": _show_dungeon_map()
		"atlas": _show_atlas()
		"people": _show_people()
		"threads": _show_threads()
		"codex": _show_codex()
		"help": _show_help()
		"logfilter": _cycle_log_filter()


func _cycle_log_filter() -> void:
	settings.log_filter_index = (settings.log_filter_index + 1) % GameSettings.LOG_FILTERS.size()
	settings.save_to_disk()
	_log_seen = -1
	_refresh()
	_say("Log: %s" % settings.log_filter_name())


## Asks before an irreversible choice, unless the player turned that off.
## "No" is focused, so a stray Enter keeps things as they are.
func _confirm(heading: String, detail: String, yes_label: String, on_yes: Callable, back: Callable) -> void:
	if not settings.confirm_destructive:
		on_yes.call()
		return
	var col := _open_overlay(heading, Palette.ALERT)
	col.add_child(_label(detail, Palette.TEXT_DIM, 0.9))
	var no := _btn("Keep as is", back)
	col.add_child(no)
	col.add_child(_btn(yes_label, func() -> void:
		if audio != null:
			audio.play_ui("ui_confirm")
		on_yes.call()))
	no.call_deferred("grab_focus")


# ================================================================ overlays

func _show_build() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var p := world.player
	var col := _open_overlay("Character Build")
	col.add_child(_label("Stat points: %d   Talent points: %d   Level %d" % [p.stat_points, p.talent_points, p.level], Palette.FALSE_SUN, 0.9))
	col.add_child(_label("Attributes (Might %d, Agility %d, Will %d)" % [p.stat("might"), p.stat("agility"), p.stat("will")], Palette.GOLD, 0.9))
	var res_parts: PackedStringArray = []
	for dt in ContentSchema.DAMAGE_TYPES:
		var rv := p.resist(dt)
		if rv != 0:
			res_parts.append("%s %+d%%" % [dt.capitalize(), rv])
	if not res_parts.is_empty():
		col.add_child(_label("Resists: " + ", ".join(res_parts), Palette.RECORD, 0.85))
	for st in p.statuses:
		var sid := String(st["id"])
		var sd := db.get_def("statuses", sid)
		var fx: PackedStringArray = []
		for mk in sd.get("mods", {}):
			fx.append("%s %+d" % [String(mk).replace("_", " "), int(sd["mods"][mk])])
		if int(sd.get("regen", 0)) != 0:
			fx.append("%+d health a turn" % int(sd["regen"]))
		var tail := (" (" + ", ".join(fx) + ")") if not fx.is_empty() else ""
		var then := ", then %s" % String(db.get_def("statuses", String(sd["on_expire"]))["name"]) if sd.has("on_expire") and db.has("statuses", String(sd["on_expire"])) else ""
		var srow := HBoxContainer.new()
		srow.add_theme_constant_override("separation", 6)
		var sicon := _sprite_rect(registry.status_region(sid), 18.0 * settings.text_scale()) if registry != null else null
		if sicon != null:
			sicon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			srow.add_child(sicon)
		var slbl := _label("%s, %d turns%s%s: %s" % [sd["name"], int(st["turns"]), then, tail, sd.get("description", "")], Color(String(sd.get("color", "#eee5d3"))).lerp(Palette.TEXT, 0.3), 0.82)
		slbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		srow.add_child(slbl)
		col.add_child(srow)
	for sline in ItemSets.summaries(p, db):
		col.add_child(_label("Set: " + sline, Palette.GOOD, 0.85))
	var cov_active: Array = world.covenants_state.get("active", [])
	var cov_broken: Array = world.covenants_state.get("broken", [])
	for cid in cov_active:
		col.add_child(_label("Covenant: %s" % Covenants.label(String(cid)), Palette.LUX, 0.85))
	for cid in cov_broken:
		col.add_child(_label("Broken: %s" % Covenants.label(String(cid)), Palette.ALERT, 0.82))
	var cov_btn := _btn("Covenants & Bargains...", _show_covenants)
	_overlay_bind(cov_btn, Explain.make("Covenants & Curse-Lock Bargains", "Swear conduct-driven patron covenants or seal a Curse-Lock Bargain on an equipped item.", "", "0 turns to inspect", Palette.LUX))
	col.add_child(cov_btn)
	var attr_row := HBoxContainer.new()
	attr_row.add_theme_constant_override("separation", 8)
	for attr in ContentSchema.ATTRIBUTES:
		var attr_name: String = attr
		var b := _btn("+1 %s" % attr_name.capitalize(), func() -> void:
			if world.player_spend_stat(attr_name):
				_refresh()
				_show_build())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = p.stat_points <= 0
		var adesc := "Increases melee damage and +2 Max HP per positive point." if attr_name == "might" else ("Increases Accuracy, Evasion, and +2% Crit." if attr_name == "agility" else "Increases occult status potency, Mask resilience, and non-physical ranged aim.")
		_overlay_bind(b, Explain.make("+1 " + attr_name.capitalize(), adesc, "", "Requires 1 unspent Attribute point", Palette.GOLD))
		attr_row.add_child(b)
	col.add_child(attr_row)

	var by_tree := {}
	for tid in db.ids("talents"):
		var td := db.get_def("talents", tid)
		if String(td["class_id"]) != p.class_id:
			continue
		var tname := String(td["tree"])
		if not by_tree.has(tname):
			by_tree[tname] = []
		by_tree[tname].append(td)
	for tname in by_tree:
		var tree_icon := _sprite_rect(registry.tree_icon_region(String(tname)), 20.0 * settings.text_scale()) if registry != null else null
		col.add_child(UiTheme.make_section_header(String(tname), Palette.GOLD, _fs(1.0), tree_icon))
		var list: Array = by_tree[tname]
		list.sort_custom(func(a, b): return int(a["tier"]) < int(b["tier"]))
		for td in list:
			var tid := String(td["id"])
			var rank := p.talent_rank(tid)
			var max_r := int(td["max_rank"])
			var reason := world.can_learn_talent(tid)
			var pips := "◆".repeat(rank) + "◇".repeat(maxi(0, max_r - rank))
			var tag := "Active (%d %s, %dcd)" % [int(td.get("cost", 0)), p.resource_label(), int(td.get("cooldown", 0))] if String(td["kind"]) == "active" else "Passive"
			var label_txt := "%s %s [%d/%d] — %s" % [td["name"], pips, rank, max_r, tag]
			var b := _btn(label_txt, func() -> void:
				if world.player_learn_talent(tid):
					_refresh()
					_show_build())
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.disabled = reason != ""
			_overlay_bind(b, Explain.make(String(td["name"]), String(td["description"]), "Tier %d" % int(td.get("tier", 1)), reason if reason != "" else "Click to learn (%d/%d)" % [rank, max_r], Palette.LUX))
			col.add_child(b)
			var desc := String(td["description"]) if reason == "" or rank >= max_r else "%s (%s)" % [td["description"], reason]
			col.add_child(_label(desc, Palette.TEXT_DIM, 0.78))
	col.add_child(_btn("Close", _close_overlay))


func _show_abilities() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var p := world.player
	var acts := world.learned_active_talents()
	var col := _open_overlay("Abilities (%s %d/%d)" % [p.resource_label(), p.resource, p.max_resource()])
	if acts.is_empty():
		col.add_child(_label("No active talents learned yet. Open Build to spend talent points.", Palette.TEXT_DIM))
	for i in acts.size():
		var tid := acts[i]
		var td := db.get_def("talents", tid)
		var cost := int(td.get("cost", 0))
		var cd := p.cooldown(tid)
		var key_tag := "[%d] " % (i + 1) if i < 6 else ""
		var status_tag := "CD %d" % cd if cd > 0 else ("%d %s" % [cost, p.resource_label()])
		var b := _btn("%s%s (%s)" % [key_tag, td["name"], status_tag], func() -> void:
			_close_overlay()
			_activate_talent(tid))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = cd > 0 or p.resource < cost
		_reg_hotkey(i, b)
		_overlay_bind(b, Explain.make(String(td["name"]), String(td["description"]), str(i + 1) if i < 6 else "", "%d %s · Cooldown %d turns" % [cost, p.resource_label(), int(td.get("cooldown", 0))], Palette.LUX))
		col.add_child(b)
		col.add_child(_label(String(td["description"]), Palette.TEXT_DIM, 0.78))
	col.add_child(_btn("Close", _close_overlay))


func _show_feature(feat: Dictionary, note: String = "") -> void:
	if world == null or world.state != World.State.PLAYING or overlay != null:
		return
	var pos := Vector2i(int(feat["x"]), int(feat["y"]))
	var kind := String(feat["kind"])
	var col := _open_overlay(Ecology.label(feat), Color(Ecology.color(feat)))
	if note != "":
		col.add_child(_label(note, Palette.FALSE_SUN, 0.88))
	col.add_child(_label(Ecology.description(feat), Palette.TEXT_DIM, 0.9))
	match kind:
		"altar":
			col.add_child(_btn("Cleanse curses (-3 HP, -apotheosis, +Way of Return)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "cleanse")
				_after_action()))
			col.add_child(_btn("Offer tithe (-4 HP: +2 max HP, full resource, -apotheosis)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "tithe")
				_after_action()))
		"shrine":
			col.add_child(_btn("Witness the floor (ID pack, reveal all traps/secrets)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "witness")
				_after_action()))
			col.add_child(_btn("Claim the Eye (+1 permanent Will, +2 apotheosis, +Serpent)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "steal")
				_after_action()))
		"ritual_circle":
			col.add_child(_btn("Inscribe affix onto weapon/armor (-4 HP, +apotheosis)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "inscribe")
				_after_action()))
			col.add_child(_btn("Drain circle (heal 50% HP, reset cooldowns & Mask risk)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "drain")
				_after_action()))
			if world.contract != "":
				var cdef: Dictionary = db.get_def("contracts", world.contract)
				col.add_child(_btn("Attest %s (-3 HP, advances oath)" % String(cdef.get("name", world.contract)), func() -> void:
					_close_overlay()
					world.player_interact(pos, "attest")
					_after_action()))
		"contract_lectern":
			for cid in db.ids("contracts"):
				var cdef: Dictionary = db.get_def("contracts", cid)
				var way_label := "Way of Return" if String(cdef.get("way", "return")) == "return" else "Serpent's Way"
				var tag := ""
				if world.contract == cid:
					tag = " [Active]"
				elif world.contract_log.has(cid):
					tag = " [Kept]" if String(world.contract_log[cid]) == "fulfilled" else " [Broken]"
				var cname := String(cdef.get("name", cid))
				var req_floors := int(cdef.get("floors", 2))
				var b := _btn("%s (%s, %d floors)%s" % [cname, way_label, req_floors, tag], func() -> void:
					_close_overlay()
					world.player_interact(pos, "sign:%s" % cid)
					_after_action())
				if world.contract != "" or world.contract_log.has(cid):
					b.disabled = true
				col.add_child(b)
				col.add_child(_label("%s  Oath: %s" % [String(cdef.get("description", "")), String(cdef.get("oath_text", ""))], Palette.TEXT_DIM, 0.78))
			if world.contract != "":
				col.add_child(_btn("Forsake active contract (Forsworn)", func() -> void:
					_confirm("Forsake active contract?", "Breaking your oath strips its boon immediately and brands you Forsworn.", "Forsake it",
						func() -> void:
							_close_overlay()
							world.player_interact(pos, "forsake")
							_after_action(),
						func() -> void: _show_feature(feat))))
		"vault_gate":
			col.add_child(_btn("Unlock with vault key or Ophite Key", func() -> void:
				_close_overlay()
				world.player_interact(pos, "key")
				_after_action()))
			col.add_child(_btn("Force the iron bars (-4 HP, +apotheosis, wakes floor)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "force")
				_after_action()))
		"merchant":
			var stock: Array = feat.get("stock", [])
			for i in stock.size():
				var row: Dictionary = stock[i]
				if bool(row.get("sold", false)):
					continue
				var item_def := db.get_def("items", String(row["id"]))
				var price := int(row.get("price_hp", 5))
				var sidx := i
				var hb := HBoxContainer.new()
				hb.add_theme_constant_override("separation", 8)
				var b1 := _btn("Buy %s (-%d HP)" % [item_def["name"], price], func() -> void:
					_close_overlay()
					world.player_interact(pos, "buy:%d:blood" % sidx)
					_after_action()
					var cur_f := world.current_floor().revealed_feature_at(pos)
					if not cur_f.is_empty() and String(cur_f.get("kind", "")) == "merchant" and not bool(cur_f.get("used", false)):
						var msg := String(world.messages[-1]["t"]) if not world.messages.is_empty() else ""
						_show_feature(cur_f, msg))
				b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hb.add_child(b1)
				hb.add_child(_btn("Barter item", func() -> void:
					_close_overlay()
					world.player_interact(pos, "buy:%d:barter" % sidx)
					_after_action()
					var cur_f := world.current_floor().revealed_feature_at(pos)
					if not cur_f.is_empty() and String(cur_f.get("kind", "")) == "merchant" and not bool(cur_f.get("used", false)):
						var msg := String(world.messages[-1]["t"]) if not world.messages.is_empty() else ""
						_show_feature(cur_f, msg)))
				col.add_child(hb)
		"challenge":
			col.add_child(_btn("Ring the Trial Bell (ambush + elite loot +1 stat pt)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "ring")
				_after_action()))
		"override_lever":
			col.add_child(_btn("Pull override lever (toggle linked portcullises)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "toggle")
				_after_action()))
		"rune_puzzle":
			col.add_child(_btn("Align the rings calmly (+XP, +resource, ID pack)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "solve_order")
				_after_action()))
			col.add_child(_btn("Snap the rune lock (+scaled gear, +1 Subjugation)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "solve_force")
				_after_action()))
		"abandoned_rite":
			col.add_child(_btn("Complete the chalk circle (-2 HP, Apostate Focus)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "complete")
				_after_action()))
			col.add_child(_btn("Dismantle safely (-1 Subjugation, +resource, +10 XP)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "dismantle")
				_after_action()))
		"sanctuary_hearth":
			col.add_child(_btn("Kindle deeply (spend 1 consumable if carried: 50% HP + full resource)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "rest_blood")
				_after_action()))
			col.add_child(_btn("Rest quietly (+6 HP, -1 Subjugation)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "rest_quiet")
				_after_action()))
		"echo_cache":
			col.add_child(_btn("Read survey notes (reveal traps & walls nearby)", func() -> void:
				_close_overlay()
				world.player_interact(pos, "read")
				_after_action()))
			col.add_child(_btn("Extract hidden salvage", func() -> void:
				_close_overlay()
				world.player_interact(pos, "salvage")
				_after_action()))
		"mythic_shrine":
			var eid := String(feat.get("sub", ""))
			if db.has("entities", eid):
				var ed := db.get_def("entities", eid)
				var fav := Cosmology.favor_of(world.cosmology_state, eid)
				var dis := Cosmology.disfavor_of(world.cosmology_state, eid)
				col.add_child(_label("%s • %s" % [String(ed["category"]).capitalize(), String(ed["tradition"])], Palette.GOLD, 0.84))
				col.add_child(_label("Domain: %s  (Favor %d / Disfavor %d)" % [String(ed["domain"]), fav, dis], Palette.TEXT_DIM, 0.82))
				col.add_child(_label("Note: %s" % String(ed.get("source_note", "")), Palette.TEXT_DIM, 0.74))
				for opt in [["investigate", "Study inscriptions (+10 XP, record lore)"], ["prayer", "Offer silent prayer (+1 favor)"], ["blood", "Offer blood (-4 HP, +2 favor)"], ["consumable", "Offer consumable (+2 favor)"], ["knowledge", "Offer focus (-2 resource, +2 favor)"]]:
					var cid: String = opt[0]
					col.add_child(_btn(String(opt[1]), func() -> void:
						_close_overlay()
						world.player_interact(pos, cid)
						_after_action()))
				var mbtn := _btn("Invoke Miracle (requires 3 favor)", func() -> void:
					_close_overlay()
					world.player_interact(pos, "miracle")
					_after_action())
				mbtn.disabled = fav < 3
				col.add_child(mbtn)
		"super_mob_trace":
			var smid := String(feat.get("sub", ""))
			if db.has("super_mobs", smid):
				var sd := db.get_def("super_mobs", smid)
				col.add_child(_label(String(sd["title"]), Palette.LUX, 0.86))
				col.add_child(_label(String(sd["omen_text"]), Palette.TEXT, 0.84))
				var mode_labels := {
					"investigate": "Investigate traces (+20 XP, +resource, zero combat)",
					"negotiate": "Negotiate safe passage (Will check, truce)",
					"worship": "Honor its territory (calm regional threat)",
					"bargain": "Bargain (-5 HP, claim artifact or +1 stat pt)",
					"ritual": "Perform binding ritual (pacify territory, +30 XP)",
					"retreat": "Withdraw quietly (Veiled status)",
					"challenge": "Challenge directly (manifests dangerous aspect!)",
				}
				for mode in sd.get("encounter_modes", ["investigate"]):
					var mid := String(mode)
					col.add_child(_btn(String(mode_labels.get(mid, mid.capitalize())), func() -> void:
						_close_overlay()
						world.player_interact(pos, mid)
						_after_action()))
		"npc":
			var nid := String(feat.get("sub", ""))
			if db.has("npcs", nid):
				var ndef := db.get_def("npcs", nid)
				var fid := String(ndef["faction"])
				var fdef := db.get_def("factions", fid)
				var st := world.npc_standing_of(nid)
				col.add_child(_label("%s  (Standing %+d)" % [String(fdef["name"]), st], Palette.GOLD, 0.85))
				col.add_child(_label("\"%s\"" % String(ndef["greeting"]), Palette.TEXT, 0.88))
				col.add_child(_btn("Speak & ask counsel", func() -> void:
					_close_overlay()
					world.player_interact(pos, "talk")
					_after_action()
					if world.state == World.State.PLAYING:
						var msg := String(world.messages[-1]["t"]) if not world.messages.is_empty() else ""
						var cur_f := world.current_floor().revealed_feature_at(pos)
						if not cur_f.is_empty():
							_show_feature(cur_f, msg)))
				var svc_btn := _btn("Accept help (%s)" % String(ndef["service"]).replace("_", " "), func() -> void:
					_close_overlay()
					world.player_interact(pos, "service")
					_after_action())
				if st <= -2 or bool(feat.get("used", false)):
					svc_btn.disabled = true
				col.add_child(svc_btn)
				var pole_id := String(ndef["faction_pole"])
				var pole_lbl := String(fdef["pole_a_label"] if pole_id == String(fdef["pole_a"]) else fdef["pole_b_label"])
				var opp_id := String(fdef["pole_b"] if pole_id == String(fdef["pole_a"]) else fdef["pole_a"])
				var opp_lbl := String(fdef["pole_a_label"] if opp_id == String(fdef["pole_a"]) else fdef["pole_b_label"])
				var rivals: Array[String] = []
				for other_id in db.ids("npcs"):
					if other_id == nid or String(db.get_def("npcs", other_id)["faction"]) != fid:
						continue
					if String(db.get_def("npcs", other_id)["faction_pole"]) != pole_id and world.npcs_met.has(other_id):
						rivals.append(String(db.get_def("npcs", other_id)["name"]))
				var rival_txt := "" if rivals.is_empty() else ", −1 with %s you have met" % ", ".join(rivals)
				col.add_child(_label("Backing costs nothing but loyalties: +1 Standing with %s%s. The house leans %s — Ways attested and colleagues you meet later follow it. Standing +2 improves their help; −2 makes them refuse it." % [String(ndef["name"]), rival_txt, pole_lbl], Palette.TEXT_DIM, 0.76))
				col.add_child(_btn("Back their pole (%s)" % pole_lbl, func() -> void:
					_close_overlay()
					world.player_interact(pos, "pledge")
					_after_action()))
				col.add_child(_label("Refusing costs: −1 Standing with %s, and swings %s to %s." % [String(ndef["name"]), String(fdef["name"]), opp_lbl], Palette.TEXT_DIM, 0.76))
				col.add_child(_btn("Refuse their ledger (−1 here)", func() -> void:
					_close_overlay()
					world.player_interact(pos, "refuse")
					_after_action()))
				var tids := Threads.matching_threads_for_npc(world.threads_state, db, nid)
				for tid in tids:
					var tdef := db.get_def("threads", tid)
					if Threads.is_known(world.threads_state, tid):
						col.add_child(_label("Thread [%s]: %s" % [String(tdef["name"]), String(tdef["description"])], Palette.FALSE_SUN, 0.82))
						col.add_child(_btn("Settle '%s' by sacrifice (-4 HP or pack item)" % String(tdef["name"]), func() -> void:
							_close_overlay()
							world.player_interact(pos, "thread_resolve:%s:sacrifice" % tid)
							_after_action()))
						col.add_child(_btn("Refuse '%s'" % String(tdef["name"]), func() -> void:
							_close_overlay()
							world.player_interact(pos, "thread_resolve:%s:refuse" % tid)
							_after_action()))
					else:
						col.add_child(_label("Whisper: %s" % String(tdef["lead_text"]), Palette.LORE, 0.82))
						col.add_child(_btn("Take up '%s'" % String(tdef["name"]), func() -> void:
							_close_overlay()
							world.player_interact(pos, "thread_accept:%s" % tid)
							_after_action()))
						col.add_child(_btn("Decline '%s'" % String(tdef["name"]), func() -> void:
							_close_overlay()
							world.player_interact(pos, "thread_resolve:%s:refuse" % tid)
							_after_action()))
	col.add_child(_btn("Leave", _close_overlay))


func _show_gate() -> void:
	if not world.needs_gate_to_descend() or overlay != null:
		return
	var next_fd := world.gate_target_def()
	if next_fd.is_empty():
		next_fd = db.floor_for_depth(world.depth + 1)
	var sphere := String(next_fd.get("sphere", "the next sphere"))
	var col := _open_overlay("Sphere Gate: %s" % sphere, Palette.FALSE_SUN)
	var gf: Dictionary = frames.data.get("gate_threshold", {})
	if not gf.is_empty():
		col.add_child(_label(String(gf.get("subtitle", "")), Palette.LORE, 0.82))
	if settings.warn_descent:
		for line in Assist.descent_warnings(world):
			col.add_child(_label("Advisory: " + line, Palette.FALSE_SUN, 0.85))
	col.add_child(_label("Choose how to cross into %s:" % next_fd.get("name", sphere), Palette.TEXT_DIM, 0.85))
	var choices := [
		["stormed", "Stormed", "Force the gate (-3 HP, +apotheosis)."],
		["serpents_key", "Serpent's Key", "Slip the seam (-2 HP, Serpent's Way, +apotheosis)."],
		["given_back", "Given Back", "Surrender 1 consumable (or 3 HP); Way of Return, -apotheosis."],
		["by_name", "By Name", "Speak your name (-apotheosis; alerts the nearest foe below)."],
	]
	var first: Button = null
	for i in choices.size():
		var ch: Array = choices[i]
		var method: String = ch[0]
		var ctitle: String = ch[1]
		var cdesc: String = ch[2]
		var b := _btn(ctitle, func() -> void:
			_close_overlay()
			if world.player_descend_gate(method):
				_after_action())
		_reg_hotkey(i, b)
		_overlay_bind(b, Explain.make(ctitle, cdesc, String.chr(97 + i), "Sphere Gate crossing", Palette.FALSE_SUN))
		col.add_child(b)
		col.add_child(_label(cdesc, Palette.TEXT_DIM, 0.78))
		if first == null:
			first = b
	col.add_child(_btn("Cancel", _close_overlay))
	if first != null:
		first.call_deferred("grab_focus")


func _show_masks() -> void:
	if not world.player.has_trait("mask_stances") or overlay != null:
		return
	var col := _open_overlay("Masks (risk %d/%d)" % [world.player.mask_risk, World.MASK_RISK_MAX])
	var mf: Dictionary = frames.data.get("mask_aspect", {})
	if not mf.is_empty():
		col.add_child(_label(String(mf.get("subtitle", "")), Palette.LORE, 0.82))
	var hk := 0
	for mid in Masks.ORDER:
		var m_id: String = mid
		var active := world.player.mask == m_id
		var title := "%s (worn)" % Masks.label(m_id) if active else Masks.label(m_id)
		var b := _btn(title, func() -> void:
			_close_overlay()
			if world.player_switch_mask(m_id):
				_after_action()
		)
		b.disabled = active
		_reg_hotkey(hk, b)
		_overlay_bind(b, Explain.make(Masks.label(m_id), Masks.summary(m_id), String.chr(97 + hk), "1 turn to switch", Color(Masks.color(m_id))))
		hk += 1
		col.add_child(b)
		col.add_child(_label(Masks.summary(m_id), Palette.TEXT_DIM, 0.78))
	if world.player.mask == Masks.UNION_ID:
		var ub := _btn("Lux Venefica (unified)", func() -> void: pass)
		ub.disabled = true
		col.add_child(ub)
		col.add_child(_label(Masks.summary(Masks.UNION_ID), Palette.TEXT_DIM, 0.78))
	elif world.player.is_venefica_unlocked():
		var verb := "Reunify: Lux Venefica" if int(world.player.flags.get("venefica_fractures", 0)) > 0 else "Unify: Lux Venefica"
		var reason := world.can_unify_venefica()
		var ub := _btn(verb if reason == "" else "%s (%s)" % [verb, reason], func() -> void:
			_close_overlay()
			if world.player_switch_mask(Masks.UNION_ID):
				_after_action()
		)
		ub.disabled = reason != ""
		_reg_hotkey(hk, ub)
		_overlay_bind(ub, Explain.make("Lux Venefica", Masks.summary(Masks.UNION_ID), String.chr(97 + hk), "", Palette.LUX))
		col.add_child(ub)
		col.add_child(_label(Masks.summary(Masks.UNION_ID), Palette.TEXT_DIM, 0.78))
	else:
		col.add_child(_label("Lux Venefica (locked): wear Nyx, Eris & Lilith (%d/3) or speak your Name at a gate." % world.player.masks_worn().size(), Palette.TEXT_DIM, 0.78))
	col.add_child(_btn("Close", _close_overlay))


## A modal panel over the game screen with a sticky header and bounded internal scroll.
func _open_overlay(title: String, title_color: Color = Palette.LUX, on_close: Callable = Callable()) -> VBoxContainer:
	_dismiss_banner()
	_close_overlay()
	if tooltip != null:
		tooltip.hide_now()
	travel.clear()
	auto.clear()
	_overlay_hotkeys.clear()
	if map != null:
		map.cancel_press()
	_overlay_close_cb = on_close
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(Palette.VOID, 0.82)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var safe := _safe_margins()
	var vp := get_viewport_rect().size
	var s := settings.text_scale()
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_top", maxi(12, int(safe.y) + 6))
	margin.add_theme_constant_override("margin_bottom", maxi(12, int(safe.w) + 6))
	margin.add_theme_constant_override("margin_left", maxi(12, int(safe.x) + 6))
	margin.add_theme_constant_override("margin_right", maxi(12, int(safe.z) + 6))
	center.add_child(margin)
	var avail_w := maxf(240.0, vp.x - safe.x - safe.z - 32.0)
	var max_body_h := maxf(140.0, vp.y - safe.y - safe.w - clampf(116.0 * minf(s, 1.35), 88.0, 160.0))
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minf(660.0 * s, avail_w)
	margin.add_child(panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", int(8 * minf(s, 1.3)))
	panel.add_child(outer)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	var tl := _label(title, title_color, 1.25)
	UiTheme.style_title_label(tl, _fs(1.22))
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(tl)
	if screen != Screen.END:
		var x_min := maxf(48.0 if settings.touch_controls else 44.0, 42.0 * minf(s, 1.25))
		var xbtn := _btn("×", _dismiss_overlay, x_min)
		xbtn.custom_minimum_size = Vector2(x_min, x_min)
		xbtn.focus_mode = Control.FOCUS_NONE
		_bind_explain(xbtn, Explain.make("Close", "Dismiss this panel.", "Esc"))
		hdr.add_child(xbtn)
	outer.add_child(hdr)

	var scroll := ScrollContainer.new()
	_configure_scroll(scroll, true)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", int(8 * minf(s, 1.3)))
	scroll.add_child(col)
	if settings.touch_controls:
		col.child_entered_tree.connect(func(n: Node) -> void: call_deferred("_enable_touch_scroll_passthrough", n))
	col.minimum_size_changed.connect(func() -> void:
		if is_instance_valid(scroll) and is_instance_valid(col):
			scroll.custom_minimum_size.y = minf(col.get_combined_minimum_size().y, max_body_h))

	_overlay_hint_lbl = _label("", Palette.TEXT_DIM, 0.76)
	_overlay_hint_lbl.add_theme_font_override("font", UiTheme.font_body_italic())
	_overlay_hint_lbl.visible = false
	outer.add_child(_overlay_hint_lbl)
	return col


func _dismiss_overlay() -> void:
	var cb := _overlay_close_cb
	_overlay_close_cb = Callable()
	if cb.is_valid():
		cb.call()
	else:
		_close_overlay()


func _close_overlay() -> void:
	_overlay_close_cb = Callable()
	_overlay_hotkeys.clear()
	_overlay_hint_lbl = null
	_inv_drop_mode = false
	if tooltip != null:
		tooltip.hide_now()
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null
	if map != null:
		map.cancel_press()
	if screen == Screen.GAME:
		_refresh()


func _show_dungeon_map() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var fd := world.current_floor_def()
	var col := _open_overlay("Dungeon Map — %s (Sphere %d)" % [String(fd.get("name", world.floor_id)), world.depth], Palette.FALSE_SUN)
	var vp_h := get_viewport_rect().size.y
	var portrait := get_viewport_rect().size.x < get_viewport_rect().size.y
	var dmap := MinimapView.new()
	dmap.expanded = true
	dmap.world = world
	dmap.color_mode = settings.color_mode
	dmap.high_contrast = settings.high_contrast
	dmap.custom_minimum_size = Vector2(0.0, clampf(vp_h * (0.38 if portrait else 0.46), 210.0, 420.0))
	col.add_child(dmap)

	var hover_lbl := _label("Hover a tile to inspect · Click any explored floor tile to travel safely.", Palette.RECORD, 0.84)
	col.add_child(hover_lbl)
	dmap.tile_hovered.connect(func(p: Vector2i) -> void:
		if p == Vector2i(-1, -1):
			hover_lbl.text = "Hover a tile to inspect · Click any explored floor tile to travel safely."
		else:
			hover_lbl.text = Explain.format_inline(Explain.tile(world, db, p, settings)))
	dmap.tile_tapped.connect(func(p: Vector2i) -> void:
		_close_overlay()
		_on_tile_tapped(p))

	var legend := _label("@ You   >/< Stairs   ◇ Branch   * Feature   • Loot   ◆ NPC   • Foe   ~ Hazard", Palette.TEXT_DIM, 0.78)
	UiTheme.style_mono_label(legend)
	col.add_child(legend)

	var pois := MinimapView.points_of_interest(world)
	if not pois.is_empty():
		col.add_child(UiTheme.make_section_header("Discovered Points of Interest (Click to Travel)", Palette.GOLD, _fs(0.95)))
		var pgrid := GridContainer.new()
		pgrid.columns = 1 if portrait else 2
		pgrid.add_theme_constant_override("h_separation", 8)
		pgrid.add_theme_constant_override("v_separation", 6)
		for i in pois.size():
			var poi: Dictionary = pois[i]
			var dest: Vector2i = poi["pos"]
			var pb := _btn(String(poi["label"]), func() -> void:
				_close_overlay()
				_on_tile_tapped(dest))
			pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			pb.add_theme_color_override("font_color", Color(poi.get("color", Palette.TEXT)))
			_reg_hotkey(i, pb)
			_overlay_bind(pb, Explain.tile(world, db, dest, settings))
			pgrid.add_child(pb)
		col.add_child(pgrid)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	var abtn := _btn("Seven Spheres Atlas (%s)" % GameSettings.key_display(settings.key_for("atlas")), _show_atlas)
	abtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_overlay_bind(abtn, Explain.action("atlas", settings))
	foot.add_child(abtn)
	var close := _btn("Close", _close_overlay)
	close.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(close)
	col.add_child(foot)
	close.call_deferred("grab_focus")


func _show_atlas() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var col := _open_overlay("Atlas of Terra Tenebrae", Palette.FALSE_SUN)
	var fmap_btn := _btn("Open Current Floor Map (%s)" % GameSettings.key_display(settings.key_for("dungeon_map")), _show_dungeon_map)
	_overlay_bind(fmap_btn, Explain.action("dungeon_map", settings))
	col.add_child(fmap_btn)
	col.add_child(_label("Discovered places (%d visited). Unwalked branches remain hidden." % world.visited_floors.size(), Palette.TEXT_DIM, 0.85))
	for d in range(1, db.max_depth() + 1):
		var sid := db.spine_floor_id(d)
		var sdef := db.floor_def(sid)
		var sphere := String(sdef.get("sphere", str(d)))
		var visited_s := world.visited_floors.has(sid)
		var here_s := world.floor_id == sid
		var s_line := "Sphere %d (%s): %s%s" % [d, sphere, String(sdef["name"]) if visited_s or d <= world.max_sphere_reached else "???", "  [HERE]" if here_s else ""]
		var srow := HBoxContainer.new()
		srow.add_theme_constant_override("separation", 8)
		var sem := _emblem_rect("sphere_%d" % d, 24.0 * settings.text_scale())
		if sem != null:
			srow.add_child(sem)
		var slbl := _label(s_line, Palette.LUX if here_s else (Palette.TEXT if visited_s else Palette.TEXT_DIM), 0.92)
		slbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		srow.add_child(slbl)
		col.add_child(srow)
		for pt in world.atlas.get(sid, []):
			var bid := String(pt.get("target", ""))
			if bid == "":
				continue
			var bdef := db.floor_def(bid)
			var vis_b := world.visited_floors.has(bid)
			var here_b := world.floor_id == bid
			var bname := String(bdef.get("name", bid)) if vis_b else "Unvisited branch (%s)" % String(bdef.get("region_kind", "branch")).capitalize()
			if visited_s or vis_b:
				col.add_child(_label("  · %s%s" % [bname, "  [HERE]" if here_b else ""], Palette.GOOD if here_b else Palette.TEXT_DIM, 0.82))
	var dests := Assist.travel_destinations(world)
	if not dests.is_empty():
		col.add_child(_label("Travel to a place you have been (stops for foes, hazards and unvisited gates):", Palette.GOLD, 0.88))
		for dd in dests:
			var fid := String(dd["floor_id"])
			var tb := _btn("Go: %s" % String(dd["name"]), func() -> void: _start_floor_travel(fid))
			tb.disabled = not bool(dd["reachable"])
			tb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			col.add_child(tb)
	var close := _btn("Close", _close_overlay)
	col.add_child(close)
	close.call_deferred("grab_focus")


func _show_people() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var col := _open_overlay("People & Institutions", Palette.FALSE_SUN)
	col.add_child(_label("Two-minded institutions (no single moral ledger):", Palette.GOLD, 0.88))
	col.add_child(_label("Backing a pole leans its house: Ways attested and colleagues you meet later follow that lean. Standing +2 improves a person's help; −2 makes them refuse it.", Palette.TEXT_DIM, 0.76))
	for fid in db.ids("factions"):
		var fdef := db.get_def("factions", fid)
		var pole := world.faction_pole_of(fid)
		var leaning := "[ %s  ◀———▶  %s ]" % [String(fdef["pole_a_label"]), String(fdef["pole_b_label"])]
		if pole == String(fdef["pole_a"]):
			leaning = "▶ %s  (vs %s)" % [String(fdef["pole_a_label"]), String(fdef["pole_b_label"])]
		elif pole == String(fdef["pole_b"]):
			leaning = "%s  ◀ (vs %s)" % [String(fdef["pole_b_label"]), String(fdef["pole_a_label"])]
		var frow := HBoxContainer.new()
		frow.add_theme_constant_override("separation", 8)
		var fem := _emblem_rect("faction:" + fid, 28.0 * settings.text_scale())
		if fem != null:
			frow.add_child(fem)
		var flbl := _label("%s — %s" % [String(fdef["name"]), leaning], Palette.TEXT if pole != "" else Palette.TEXT_DIM, 0.84)
		flbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		frow.add_child(flbl)
		col.add_child(frow)
	col.add_child(_label("Met below (%d/%d known):" % [world.npcs_met.size(), db.ids("npcs").size()], Palette.GOLD, 0.88))
	if world.npcs_met.is_empty():
		col.add_child(_label("  No recurring figures spoken with yet.", Palette.TEXT_DIM, 0.82))
	else:
		for nid in world.npcs_met:
			if db.has("npcs", nid):
				var ndef := db.get_def("npcs", nid)
				var st := world.npc_standing_of(nid)
				var tag := ""
				if st >= 2:
					tag = " · trusted: improved help"
				elif st <= -2:
					tag = " · shut out: refuses help"
				var nrow := HBoxContainer.new()
				nrow.add_theme_constant_override("separation", 8)
				var nsp := _sprite_rect(registry.npc_region(nid), 24.0 * settings.text_scale()) if registry != null else null
				if nsp != null:
					nrow.add_child(nsp)
				var nlbl := _label("%s (%s) — standing %+d%s" % [String(ndef["name"]), String(ndef["role"]), st, tag], Palette.ALERT if st <= -2 else Palette.TEXT, 0.82)
				nlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				nrow.add_child(nlbl)
				col.add_child(nrow)
	var close := _btn("Close", _close_overlay)
	col.add_child(close)
	close.call_deferred("grab_focus")


func _show_threads() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var col := _open_overlay("Threads Beneath the Record", Palette.FALSE_SUN)
	col.add_child(_label("Only threads you have uncovered are recorded here.", Palette.TEXT_DIM, 0.84))
	var act: Dictionary = world.threads_state.get("active", {})
	col.add_child(_label("Active (%d):" % act.size(), Palette.GOLD, 0.9))
	if act.is_empty():
		col.add_child(_label("  No active leads yet.", Palette.TEXT_DIM, 0.82))
	else:
		var akeys := act.keys()
		akeys.sort()
		for tid in akeys:
			if db.has("threads", String(tid)):
				var tdef := db.get_def("threads", String(tid))
				col.add_child(_label("  • %s — %s" % [String(tdef["name"]), String(tdef["description"])], Palette.TEXT, 0.82))
				for lead in Assist.thread_leads(world):
					if String(lead["thread"]) != String(tid):
						continue
					if bool(lead["visited"]):
						var fid := String(lead["floor_id"])
						col.add_child(_btn("Travel toward %s" % String(lead["floor_name"]), func() -> void: _start_floor_travel(fid)))
					else:
						col.add_child(_label("    " + String(lead["note"]), Palette.TEXT_DIM, 0.78))
				col.add_child(_btn("Abandon '%s'" % String(tdef["name"]), func() -> void:
					_confirm("Abandon '%s'?" % String(tdef["name"]), "The person who asked will remember. The thread is recorded as abandoned and cannot be taken up again.", "Abandon it",
						func() -> void:
							world.abandon_thread(String(tid))
							_close_overlay()
							_after_action(),
						_show_threads)))
	var comp: Array = world.threads_state.get("completed", [])
	if not comp.is_empty():
		col.add_child(_label("Settled (%d):" % comp.size(), Palette.GOOD, 0.88))
		for tid in comp:
			if db.has("threads", String(tid)):
				col.add_child(_label("  [+] " + String(db.get_def("threads", String(tid))["name"]), Palette.GOOD, 0.82))
	var ref_list: Array = world.threads_state.get("refused", [])
	var fail_list: Array = world.threads_state.get("failed", [])
	if not ref_list.is_empty() or not fail_list.is_empty():
		col.add_child(_label("Refused / Abandoned (%d):" % [ref_list.size() + fail_list.size()], Palette.ALERT, 0.88))
		for tid in ref_list:
			if db.has("threads", String(tid)):
				col.add_child(_label("  [×] %s [Refused]" % String(db.get_def("threads", String(tid))["name"]), Palette.TEXT_DIM, 0.82))
		for tid in fail_list:
			if db.has("threads", String(tid)):
				col.add_child(_label("  — %s [Abandoned]" % String(db.get_def("threads", String(tid))["name"]), Palette.TEXT_DIM, 0.82))
	var close := _btn("Close", _close_overlay)
	col.add_child(close)
	close.call_deferred("grab_focus")


func _show_codex(back: Callable = Callable()) -> void:
	if world != null:
		codex.record_from_world(world)
	var col: VBoxContainer
	if screen == Screen.GAME and not back.is_valid():
		col = _open_overlay("Codex of Terra Tenebrae", Palette.FALSE_SUN)
	else:
		_clear()
		_menu_back = back
		col = _menu_column(720.0)
		_subscreen_header(col, "Codex of Terra Tenebrae", Palette.FALSE_SUN, back)
	col.add_child(_label("Knowledge only — grants no power; unseen entries stay unrecorded.", Palette.TEXT_DIM, 0.84))
	var s := settings.text_scale()
	var tabs := HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 6)
	tabs.add_theme_constant_override("v_separation", 6)
	for tspec in [["overview", "Overview"], ["foes", "Foes"], ["places", "Places"], ["armory", "Armory"], ["pantheon", "Pantheon"], ["world", "World"], ["artifacts", "Artifacts"], ["seals", "Seals"], ["runs", "Runs"]]:
		var tid: String = tspec[0]
		var tb := _btn(String(tspec[1]), func() -> void:
			_codex_tab = tid
			_show_codex(back))
		tb.custom_minimum_size = Vector2(44.0 if settings.touch_controls else 0.0, maxf(44.0 if settings.touch_controls else 0.0, 36.0 * minf(s, 1.2)))
		tb.focus_mode = Control.FOCUS_NONE
		_compact_btn(tb, clampi(_fs(0.78), 13, 19))
		if _codex_tab == tid:
			UiTheme.style_primary_button(tb, settings)
		tabs.add_child(tb)
	col.add_child(tabs)

	if _codex_tab == "overview":
		col.add_child(_label("Atlas Places: %d / %d   Creatures: %d / %d   Armory & Relics: %d / %d" % [
			codex.floors.size(), db.ids("floors").size(),
			codex.creatures.size(), db.ids("monsters").size(),
			codex.items.size(), db.ids("items").size(),
		], Palette.GOLD, 0.88))
		col.add_child(_label("People: %d / %d   Institutions: %d / %d   Threads: %d / %d" % [
			codex.npcs.size(), db.ids("npcs").size(),
			codex.factions.size(), db.ids("factions").size(),
			codex.threads.size(), db.ids("threads").size(),
		], Palette.GOLD, 0.88))
		col.add_child(_label("Pantheon: %d / %d   Super-Mobs: %d / %d   Divine Orders: %d / %d   Legendary: %d / %d" % [
			codex.entities.size(), db.ids("entities").size(),
			codex.super_mobs.size(), db.ids("super_mobs").size(),
			codex.divine_factions.size(), db.ids("divine_factions").size(),
			codex.legendary_artifacts.size(), db.ids("legendary_artifacts").size(),
		], Palette.LUX, 0.84))
		col.add_child(_label("Conduct Mastery Seals: %d / %d (record-only, zero power)" % [
			codex.seals.size(), Codex.SEAL_DEFS.size()
		], Palette.FALSE_SUN, 0.84))
		if not codex.creatures.is_empty():
			var cnames: PackedStringArray = []
			var ckeys := codex.creatures.keys()
			ckeys.sort()
			for cid in ckeys:
				if db.has("monsters", String(cid)):
					cnames.append(String(db.get_def("monsters", String(cid))["name"]))
			col.add_child(_label("Encountered foes: " + ", ".join(cnames.slice(0, 12)) + (" ..." if cnames.size() > 12 else ""), Palette.TEXT, 0.8))
		if not codex.floors.is_empty():
			var fnames: PackedStringArray = []
			var fkeys := codex.floors.keys()
			fkeys.sort()
			for fid in fkeys:
				if db.has("floors", String(fid)):
					fnames.append(String(db.get_def("floors", String(fid))["name"]))
			col.add_child(_label("Walked regions: " + ", ".join(fnames), Palette.TEXT, 0.8))
		col.add_child(_label("Run History (%d recorded):" % codex.runs.size(), Palette.FALSE_SUN, 0.9))
		if codex.runs.is_empty():
			col.add_child(_label("  No completed descents yet.", Palette.TEXT_DIM, 0.82))
		else:
			for r in codex.runs.slice(0, 8):
				var line := "  %s (%s %s, %s) — %s at depth %d (%d turns, %d threads)" % [
					String(r.get("hero", "?")), String(r.get("species", "")), String(r.get("class_id", "")),
					String(Difficulty.profile(db, String(r.get("difficulty", "exile"))).get("name", "Exile")),
					String(r.get("title", r.get("outcome", ""))), int(r.get("depth", 1)), int(r.get("turns", 0)), int(r.get("threads_settled", 0))
				]
				col.add_child(_label(line, Palette.GOOD if String(r.get("outcome", "")) == "victory" else Palette.TEXT_DIM, 0.8))
	elif _codex_tab == "foes":
		col.add_child(UiTheme.make_section_header("Encountered Foes (%d / %d)" % [codex.creatures.size(), db.ids("monsters").size()], Palette.GOLD, _fs(0.95)))
		if codex.creatures.is_empty():
			col.add_child(_label("No creatures recorded yet.", Palette.TEXT_DIM, 0.84))
		else:
			var ckeys := codex.creatures.keys()
			ckeys.sort()
			for cid in ckeys:
				var sid := String(cid)
				if not db.has("monsters", sid):
					continue
				var md := db.get_def("monsters", sid)
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				var sp := _sprite_rect(registry.monster_region(sid), 28.0 * s) if registry != null else null
				if sp != null:
					sp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					row.add_child(sp)
				var desc := String(md.get("description", ""))
				var lbl := _label("%s (HP %d) — %s" % [String(md["name"]), int(md.get("hp", 0)), desc], Palette.TEXT, 0.82)
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(lbl)
				col.add_child(row)
	elif _codex_tab == "places":
		col.add_child(UiTheme.make_section_header("Walked Regions (%d / %d)" % [codex.floors.size(), db.ids("floors").size()], Palette.GOLD, _fs(0.95)))
		if codex.floors.is_empty():
			col.add_child(_label("No regions walked yet.", Palette.TEXT_DIM, 0.84))
		else:
			var fkeys := codex.floors.keys()
			fkeys.sort()
			for fid in fkeys:
				var sid := String(fid)
				if not db.has("floors", sid):
					continue
				var fd := db.get_def("floors", sid)
				var sp_num := clampi(int(fd.get("depth", 1)), 1, 7)
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				var em := _emblem_rect("sphere_%d" % sp_num, 22.0 * s)
				if em != null:
					em.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					row.add_child(em)
				var lbl := _label("%s — Sphere %d (%s)" % [String(fd["name"]), int(fd.get("depth", 1)), String(fd.get("sphere", ""))], Palette.TEXT, 0.84)
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(lbl)
				col.add_child(row)
	elif _codex_tab == "armory":
		col.add_child(UiTheme.make_section_header("Armory & Relics (%d / %d)" % [codex.items.size(), db.ids("items").size()], Palette.GOLD, _fs(0.95)))
		if codex.items.is_empty():
			col.add_child(_label("No articles recorded yet.", Palette.TEXT_DIM, 0.84))
		else:
			var ikeys := codex.items.keys()
			ikeys.sort()
			for iid in ikeys:
				var sid := String(iid)
				if not db.has("items", sid):
					continue
				var it_d := db.get_def("items", sid)
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				var isp := _sprite_rect(registry.item_template_region(sid, db), 28.0 * s) if registry != null else null
				if isp != null:
					isp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					row.add_child(isp)
				var lbl := _label("%s (%s) — %s" % [String(it_d["name"]), String(it_d.get("kind", "")), String(it_d.get("description", ""))], Color(String(it_d.get("color", "#eee5d3"))).lerp(Palette.TEXT, 0.35), 0.82)
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(lbl)
				col.add_child(row)
	elif _codex_tab == "pantheon":
		col.add_child(UiTheme.make_section_header("Discovered Pantheon (%d / %d)" % [codex.entities.size(), db.ids("entities").size()], Palette.LUX, _fs(0.95)))
		if codex.entities.is_empty():
			col.add_child(_label("No mythological entities encountered or recorded yet. Visit shrines and study inscriptions below.", Palette.TEXT_DIM, 0.84))
		else:
			var ekeys := codex.entities.keys()
			ekeys.sort()
			for eid in ekeys:
				var sid := String(eid)
				if not db.has("entities", sid):
					continue
				var ed := db.get_def("entities", sid)
				var fav := Cosmology.favor_of(world.cosmology_state, sid) if world != null and not world.cosmology_state.is_empty() else int(codex.entities[sid].get("favor", 0))
				var dis := Cosmology.disfavor_of(world.cosmology_state, sid) if world != null and not world.cosmology_state.is_empty() else 0
				var est := String((world.cosmology_state.get("entities", {}) as Dictionary).get(sid, {}).get("status", ed.get("status", ""))) if world != null else String(ed.get("status", ""))
				col.add_child(_label("%s [%s • %s] — %s  (Favor %d / Disfavor %d, %s)" % [
					String(ed["name"]), String(ed["category"]).capitalize(), String(ed["tradition"]), String(ed["domain"]), fav, dis, est
				], Palette.GOLD, 0.84))
				col.add_child(_label("  %s  (%s)" % [String(ed["history"]), String(ed["source_note"])], Palette.TEXT_DIM, 0.76))
	elif _codex_tab == "world":
		col.add_child(UiTheme.make_section_header("Living World & Chronicle", Palette.GOLD, _fs(0.95)))
		if world != null and not world.cosmology_state.is_empty():
			var th: Dictionary = world.cosmology_state.get("active_threats", {})
			if th.has(world.floor_id):
				var cur_th: Dictionary = th[world.floor_id]
				col.add_child(_label("Active Regional Threat Here: %s (hazard: %s)" % [String(cur_th.get("kind", "")).replace("_", " "), String(cur_th.get("hazard", "none"))], Palette.ALERT, 0.84))
		col.add_child(_label("Super-Mobs Encountered (%d / %d):" % [codex.super_mobs.size(), db.ids("super_mobs").size()], Palette.FALSE_SUN, 0.88))
		if codex.super_mobs.is_empty():
			col.add_child(_label("  None traced yet.", Palette.TEXT_DIM, 0.8))
		else:
			var smkeys := codex.super_mobs.keys()
			smkeys.sort()
			for smid in smkeys:
				if db.has("super_mobs", String(smid)):
					var sd := db.get_def("super_mobs", String(smid))
					col.add_child(_label("  %s (%s) — %s" % [String(sd["name"]), String(sd["category"]).replace("_", " "), String(sd["description"])], Palette.TEXT, 0.8))
		col.add_child(_label("Divine Orders (%d / %d):" % [codex.divine_factions.size(), db.ids("divine_factions").size()], Palette.FALSE_SUN, 0.88))
		if codex.divine_factions.is_empty():
			col.add_child(_label("  No divine orders uncovered yet.", Palette.TEXT_DIM, 0.8))
		else:
			var dfkeys := codex.divine_factions.keys()
			dfkeys.sort()
			for dfid in dfkeys:
				if db.has("divine_factions", String(dfid)):
					var fd := db.get_def("divine_factions", String(dfid))
					var fst: Dictionary = (world.cosmology_state.get("factions", {}) as Dictionary).get(String(dfid), {}) if world != null else {}
					var war := String(fst.get("active_war_with", ""))
					col.add_child(_label("  %s (Influence %d%s) — %s" % [
						String(fd["name"]), int(fst.get("influence", 50)), (" • WAR vs " + war.replace("_", " ")) if war != "" else "", String(fd["interpretation_note"])
					], Palette.TEXT, 0.78))
		col.add_child(_label("Witnessed World Chronicle (%d):" % codex.world_events.size(), Palette.FALSE_SUN, 0.88))
		if codex.world_events.is_empty():
			col.add_child(_label("  No witnessed events yet.", Palette.TEXT_DIM, 0.8))
		else:
			for ev in codex.world_events.slice(0, 12):
				col.add_child(_label("  [Epoch %d] %s" % [int(ev.get("epoch", 0)), String(ev.get("summary", ""))], Palette.TEXT_DIM, 0.78))
	elif _codex_tab == "artifacts":
		col.add_child(UiTheme.make_section_header("Legendary Artifacts (%d / %d)" % [codex.legendary_artifacts.size(), db.ids("legendary_artifacts").size()], Palette.GOLD, _fs(0.95)))
		if codex.legendary_artifacts.is_empty():
			col.add_child(_label("No legendary artifacts uncovered or rumored yet.", Palette.TEXT_DIM, 0.84))
		else:
			var akeys := codex.legendary_artifacts.keys()
			akeys.sort()
			for aid in akeys:
				var sid := String(aid)
				if not db.has("legendary_artifacts", sid):
					continue
				var ad := db.get_def("legendary_artifacts", sid)
				var ast: Dictionary = (world.cosmology_state.get("artifacts", {}) as Dictionary).get(sid, {}) if world != null else {}
				var st_lbl := String(ast.get("status", codex.legendary_artifacts[sid].get("status", "rumored")))
				col.add_child(_label("%s [%s] — %s" % [String(ad["name"]), st_lbl, String(ad["description"])], Color(String(ad.get("color", "#f2c35c"))).lerp(Palette.TEXT, 0.3), 0.84))
				col.add_child(_label("  Cost: %s  |  %s" % [String(ad["cost_desc"]), String(ad["history"])], Palette.TEXT_DIM, 0.76))
	elif _codex_tab == "seals":
		col.add_child(UiTheme.make_section_header("Conduct Mastery Seals (%d / %d)" % [codex.seals.size(), Codex.SEAL_DEFS.size()], Palette.FALSE_SUN, _fs(0.95)))
		col.add_child(_label("Record-only prestige earned on Victory — grants zero gameplay power.", Palette.TEXT_DIM, 0.8))
		for sdef in Codex.SEAL_DEFS:
			var sid := String(sdef["id"])
			var s_ent: Dictionary = codex.seals.get(sid, {})
			var earned := int(s_ent.get("earned", 0))
			var status := ("Earned %d× (best depth %d)" % [earned, int(s_ent.get("best_depth", 0))]) if earned > 0 else "Unclaimed"
			col.add_child(_label("%s  —  %s" % [String(sdef["name"]), status], Palette.GOOD if earned > 0 else Palette.TEXT_DIM, 0.88))
			col.add_child(_label("  %s" % String(sdef["desc"]), Palette.TEXT_DIM, 0.78))
	elif _codex_tab == "runs":
		col.add_child(UiTheme.make_section_header("Run History (%d recorded)" % codex.runs.size(), Palette.FALSE_SUN, _fs(0.95)))
		if codex.runs.is_empty():
			col.add_child(_label("  No completed descents yet.", Palette.TEXT_DIM, 0.82))
		else:
			for r in codex.runs:
				var line := "%s (%s %s, %s) — %s at depth %d (%d turns, %d threads)" % [
					String(r.get("hero", "?")), String(r.get("species", "")), String(r.get("class_id", "")),
					String(Difficulty.profile(db, String(r.get("difficulty", "exile"))).get("name", "Exile")),
					String(r.get("title", r.get("outcome", ""))), int(r.get("depth", 1)), int(r.get("turns", 0)), int(r.get("threads_settled", 0))
				]
				col.add_child(_label(line, Palette.GOOD if String(r.get("outcome", "")) == "victory" else Palette.TEXT_DIM, 0.82))
	var close := _btn("Close", func() -> void:
		_codex_tab = "overview"
		if back.is_valid():
			back.call()
		else:
			_close_overlay())
	col.add_child(close)
	close.call_deferred("grab_focus")


func _show_pause() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var col := _open_overlay("Paused")
	var fd := world.current_floor_def()
	col.add_child(_label("%s. Seed %d. Descent: %s." % [fd.get("name", ""), world.run_seed, String(Difficulty.profile(db, world.difficulty).get("name", "Exile"))], Palette.TEXT_DIM, 0.85))
	var pause_items: Array = [
		["Resume", _close_overlay, Explain.make("Resume", "Return to the dungeon.", "Esc")],
		["Dungeon Map", _show_dungeon_map, Explain.action("dungeon_map", settings)],
		["Atlas", _show_atlas, Explain.action("atlas", settings)],
		["Covenants & Bargains", _show_covenants, Explain.make("Covenants & Curse-Lock Bargains", "Swear conduct-driven patron covenants or bind an equipped item with a Curse-Lock Bargain.", "", "0 turns to inspect", Palette.LUX)],
		["People & Institutions", _show_people, Explain.action("people", settings)],
		["Threads", _show_threads, Explain.action("threads", settings)],
		["World Chronicle%s" % (" (%d)" % (world.cosmology_state.get("active_threats", {}) as Dictionary).size() if not (world.cosmology_state.get("active_threats", {}) as Dictionary).is_empty() else ""), func() -> void:
			_codex_tab = "world"
			_show_codex(), Explain.make("Living World Chronicle", "Inspect discovered super-mobs, divine orders, active regional threats, and witnessed world events.", "", "0 turns", Palette.LUX)],
		["Codex", _show_codex, Explain.action("codex", settings)],
		["Controls & Legend", _show_help, Explain.action("help", settings)],
		["Settings", func() -> void: _show_settings(_build_game_screen), Explain.make("Settings", "Display, accessibility, motion, audio, and keyboard/touch controls.")],
		["Reset layout & view", _reset_layout_and_view, Explain.action("Fit", settings)],
		["Save and return to title", func() -> void:
			_autosave()
			world = null
			_show_title(), Explain.make("Save & Exit to Title", "Saves the current run atomically and returns to the Title screen.")],
	]
	var resume: Button = null
	for i in pause_items.size():
		var item: Array = pause_items[i]
		var b := _btn(String(item[0]), item[1])
		if i == 0:
			UiTheme.style_primary_button(b, settings)
			resume = b
		_reg_hotkey(i, b)
		_overlay_bind(b, item[2])
		col.add_child(b)
	var copy_seed_btn := _btn("Copy Seed (%d)" % world.run_seed, Callable())
	copy_seed_btn.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(str(world.run_seed))
		copy_seed_btn.text = "Seed Copied!")
	_overlay_bind(copy_seed_btn, Explain.make("Copy Run Seed", "Copies seed %d to your clipboard so anyone can replay this exact dungeon layout." % world.run_seed, "", "0 turns", Palette.GOLD))
	_reg_hotkey(pause_items.size(), copy_seed_btn)
	col.add_child(copy_seed_btn)
	if world.player.hp * 100 <= world.player.stat("max_hp") * 35 and not world.oath_burn_used:
		var burn_cost := "break your active Contract" if world.contract != "" else "scar your Max HP by -2"
		var burn_btn := _btn("Burn Oath (Emergency Escape)", func() -> void:
			_confirm("Burn your oath?", "Once per run: %s, blink to the farthest safe tile with Veiled, and summon a patrolling Auditor-Hunter across future floors." % burn_cost, "Burn Oath",
				func() -> void:
					_close_overlay()
					world.player_burn_oath()
					_after_action(),
				_show_pause))
		burn_btn.add_theme_color_override("font_color", Palette.ALERT)
		_overlay_bind(burn_btn, Explain.make("Burn Oath (Desperation Escape)", "Once per run at <=35%% HP: %s to flee safely, drawing an Auditor-Hunter." % burn_cost, "", "1 turn · Once per run", Palette.ALERT))
		col.add_child(burn_btn)
	if resume != null:
		resume.call_deferred("grab_focus")


func _maybe_spawn_local_echo() -> void:
	if world == null:
		return
	var dir := DirAccess.open("user://morgues")
	if dir == null:
		return
	var files: Array[String] = []
	for f in dir.get_files():
		if f.ends_with(".txt"):
			files.append(f)
	files.sort()
	files.reverse()
	for i in mini(3, files.size()):
		var txt := FileAccess.get_file_as_string("user://morgues/" + files[i])
		if world.spawn_echo_from_morgue(txt) != null:
			world.log_msg("A pale echo of a fallen exile lingers somewhere on this Sphere.", "lore")
			return


func _show_covenants() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var col := _open_overlay("Covenants & Bargains", Palette.LUX)
	var act: Array = world.covenants_state.get("active", [])
	var brk: Array = world.covenants_state.get("broken", [])
	col.add_child(UiTheme.make_section_header("Patron Covenants", Palette.GOLD, _fs(0.95)))
	for cid in Covenants.ids():
		if cid == "oath_lock":
			continue
		var d: Dictionary = Covenants.DEFS[cid]
		var mod_parts: PackedStringArray = []
		for mk in d.get("mods", {}):
			mod_parts.append("%s %+d" % [String(mk).replace("_", " ").capitalize(), int(d["mods"][mk])])
		for rk in d.get("resists", {}):
			mod_parts.append("%s resist %+d%%" % [String(rk).capitalize(), int(d["resists"][rk])])
		var status_txt := " [Active]" if act.has(cid) else (" [Broken]" if brk.has(cid) else "")
		var b := _btn("%s%s" % [String(d["name"]), status_txt], func() -> void:
			_confirm("Swear %s?" % String(d["name"]), "Boon: %s\nTaboo: %s\nBreaking it adds +1 Subjugation and forfeits the boon." % [", ".join(mod_parts), String(d["taboo_desc"])], "Swear",
				func() -> void:
					if world.player_take_covenant(cid):
						_refresh()
					_show_covenants(),
				_show_covenants))
		b.disabled = act.has(cid) or brk.has(cid)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_overlay_bind(b, Explain.make(String(d["name"]), "Boon: %s · Taboo: %s" % [", ".join(mod_parts), String(d["taboo_desc"])], "", "0 turns", Palette.LUX))
		col.add_child(b)
		col.add_child(_label("  %s — Taboo: %s" % [", ".join(mod_parts), String(d["taboo_desc"])], Palette.TEXT_DIM, 0.78))
	col.add_child(UiTheme.make_section_header("Curse-Lock Bargain (Oath-Lock)", Palette.ALERT, _fs(0.95)))
	if act.has("oath_lock"):
		col.add_child(_label("Active: Accuracy +2, Damage +1, Will +2 (one item bound).", Palette.GOOD, 0.85))
	else:
		col.add_child(_label("Bind an equipped item as Cursed for Accuracy +2, Damage +1, Will +2:", Palette.TEXT_DIM, 0.82))
		var any_slot := false
		for slot in Actor.SLOTS:
			var eq := world.player.equipped(slot)
			if eq == null:
				continue
			any_slot = true
			var s_id := String(slot)
			var bb := _btn("Bind %s (%s)" % [s_id.capitalize(), world.item_name(eq)], func() -> void:
				_confirm("Seal Curse-Lock Bargain?", "Your %s becomes Cursed (locked until uncursed). You gain Accuracy +2, Damage +1, Will +2." % world.item_name(eq), "Seal Bargain",
					func() -> void:
						if world.player_take_curse_bargain(s_id):
							_refresh()
						_show_covenants(),
					_show_covenants))
			bb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			col.add_child(bb)
		if not any_slot:
			col.add_child(_label("(No items equipped to bind.)", Palette.TEXT_DIM, 0.8))
	col.add_child(_btn("Close", _close_overlay))


func _show_help() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var col := _open_overlay("Controls, Legend & Formulas", Palette.FALSE_SUN)
	var preset_name := "WASD 8-Way (WASD + QEZC)" if settings.key_preset == "wasd" else "DCSS / Vi + WASD (Arrows, Numpad, WASD, hjklyubn)"
	col.add_child(UiTheme.make_section_header("Movement & Tactics", Palette.GOLD, _fs(0.98)))
	var mv_lbl := _label("Control preset: %s\nMove / Bump Attack: Arrows, Numpad, or %s\nRun straight: Shift + Direction   Wait 1 turn: . / 5 / Space\nCautious Auto-Fight: %s (melee, ranged, or safe approach)\nAuto-Explore: %s   Rest until healed: %s / Shift+5\nStairs / Gate: > / < / Enter   Look: %s (Tab cycles, Enter travels)\nQuick-Use consumable: %s   Quick-Drop: %s   Talents: 1–6   Menus: a–p" % [
		preset_name,
		"WASD + QEZC" if settings.key_preset == "wasd" else "WASD (4-way) / hjklyubn",
		_key_name("autofight"),
		_key_name("explore"),
		_key_name("rest"),
		_key_name("look"),
		_key_name("quickuse"),
		_key_name("drop"),
	], Palette.TEXT, 0.84)
	col.add_child(mv_lbl)
	col.add_child(UiTheme.make_section_header("Inventory & Status Badges", Palette.GOLD, _fs(0.98)))
	col.add_child(_label(Explain.badge_legend(), Palette.RECORD, 0.84))
	col.add_child(UiTheme.make_section_header("Core Rules", Palette.GOLD, _fs(0.98)))
	col.add_child(_label("Hit chance = %d%% + %d%% × (Accuracy − Effective Evasion), clamped %d%%–%d%% (evasion soft-caps above 8: 8 + (EVA − 8) / 2; ranged: −5%% per tile beyond 3). Miss lines in the log show the chance rolled. Inspect any foe (hover or Look) to see your hit %% against it; striking an unaware foe always hits.\nBlocking = Braced: there is no shield slot — armor protects passively. Braced grants +3 Defense, +1 Evasion, +15%% physical resist for 5 turns (Fallen Knight: Shield Brace; Preliator Warden: Iron Posture; other talents/items can brace you). The status pill shows turns left.\nPhysical damage subtracts Defense (min 1). Fire, Cold, Radiant & Void bypass Defense and scale by Resist %%.\nElemental combos: Fire + Chilled = Thermal Shock (+4 & Sundered); Cold + Burning = Scalding Steam (+3 & Fog)." % [Combat.BASE_HIT, Combat.HIT_PER_POINT, Combat.MIN_HIT, Combat.MAX_HIT], Palette.TEXT_DIM, 0.82))
	var rebind_btn := _btn("Keyboard shortcuts & preset...", func() -> void: _show_controls(_build_game_screen))
	_overlay_bind(rebind_btn, Explain.make("Customize Controls", "Switch between DCSS/Vi and Modern WASD, or rebind individual commands."))
	col.add_child(rebind_btn)
	var close := _btn("Close", _close_overlay)
	col.add_child(close)
	close.call_deferred("grab_focus")


func _show_settings(back: Callable) -> void:
	var finish := func() -> void:
		settings.save_to_disk()
		_apply_theme()
		_sync_audio_settings()
		_settings_scroll_y = 0
		_settings_tab = "all"
		if screen == Screen.GAME:
			_close_overlay()
		back.call()
	var col: VBoxContainer
	if screen == Screen.GAME:
		col = _open_overlay("Settings", Palette.GOLD, finish)
	else:
		_clear()
		_menu_back = finish
		col = _menu_column(620.0)
		_subscreen_header(col, "Settings", Palette.GOLD, finish)
	var parent_scroll := col.get_parent() as ScrollContainer
	_settings_scroll = parent_scroll
	var rebuild := func() -> void:
		if _settings_scroll != null and is_instance_valid(_settings_scroll):
			_settings_scroll_y = _settings_scroll.scroll_vertical
		settings.save_to_disk()
		_apply_theme()
		_show_settings(back)
	var tip := func(ctrl: Control, sid: String) -> Control:
		if screen == Screen.GAME:
			_overlay_bind(ctrl, Explain.setting(sid))
		else:
			_bind_explain(ctrl, Explain.setting(sid))
		return ctrl
	var tabs := HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 6)
	tabs.add_theme_constant_override("v_separation", 6)
	for tspec in [["all", "All"], ["display", "Display"], ["access", "Access"], ["motion", "Motion"], ["audio", "Audio"], ["play", "Play"]]:
		var tid: String = tspec[0]
		var tb := _btn(String(tspec[1]), func() -> void:
			_settings_tab = tid
			_settings_scroll_y = 0
			_show_settings(back))
		tb.custom_minimum_size = Vector2(44.0 if settings.touch_controls else 0.0, maxf(44.0 if settings.touch_controls else 0.0, 34.0 * minf(settings.text_scale(), 1.2)))
		tb.focus_mode = Control.FOCUS_NONE
		_compact_btn(tb, clampi(_fs(0.76), 13, 18))
		if _settings_tab == tid:
			UiTheme.style_primary_button(tb, settings)
		tabs.add_child(tb)
	col.add_child(tabs)

	if _settings_tab in ["all", "display"]:
		col.add_child(UiTheme.make_section_header("Display & Renderer", Palette.GOLD, _fs(0.95)))
		col.add_child(tip.call(_stepper("Text size", "%d%%" % int(round(settings.text_scale() * 100)),
			func(d: int) -> void:
				settings.text_scale_index = clampi(settings.text_scale_index + d, 0, GameSettings.TEXT_SCALES.size() - 1)
				rebuild.call()), "text_size"))
		col.add_child(tip.call(_stepper("Control size", "%d%%" % int(round(settings.control_scale() * 100)),
			func(d: int) -> void:
				settings.control_scale_index = clampi(settings.control_scale_index + d, 0, GameSettings.CONTROL_SCALES.size() - 1)
				rebuild.call()), "control_scale"))
		col.add_child(tip.call(_stepper("Map tile size", "%d px" % settings.tile_size(),
			func(d: int) -> void:
				settings.tile_size_index = clampi(settings.tile_size_index + d, 0, GameSettings.TILE_SIZES.size() - 1)
				rebuild.call()), "tile_size"))
		col.add_child(tip.call(_btn("Renderer: %s" % ("Tiles (32x32)" if settings.render_mode == "tiles" else "Classic Glyph"), func() -> void:
			settings.render_mode = "glyph" if settings.render_mode == "tiles" else "tiles"
			_sync_map_settings()
			rebuild.call()), "render_mode"))
		col.add_child(tip.call(_stepper("Camera zoom", "%d%%" % int(round(settings.camera_zoom * 100)),
			func(d: int) -> void:
				var idx := GameSettings.ZOOM_LEVELS.find(settings.camera_zoom)
				if idx < 0:
					idx = 1
				settings.camera_zoom = GameSettings.ZOOM_LEVELS[clampi(idx + d, 0, GameSettings.ZOOM_LEVELS.size() - 1)]
				_sync_map_settings()
				rebuild.call()), "camera_zoom"))
		col.add_child(tip.call(_btn("Integer tile scaling: %s" % ("on" if settings.integer_scale else "off"), func() -> void:
			settings.integer_scale = not settings.integer_scale
			_sync_map_settings()
			rebuild.call()), "integer_scale"))
		col.add_child(tip.call(_btn("Decorative lighting: %s" % ("on" if settings.decorative_lighting else "off"), func() -> void:
			settings.decorative_lighting = not settings.decorative_lighting
			_sync_map_settings()
			rebuild.call()), "decorative_lighting"))
		col.add_child(tip.call(_btn("Minimap: %s" % ("on" if settings.minimap_enabled else "off"), func() -> void:
			settings.minimap_enabled = not settings.minimap_enabled
			_sync_map_settings()
			rebuild.call()), "minimap_enabled"))
		col.add_child(tip.call(_btn("Sidebar minimap (desktop): %s" % ("on" if settings.dock_minimap_sidebar else "off"), func() -> void:
			settings.dock_minimap_sidebar = not settings.dock_minimap_sidebar
			_sync_map_settings()
			rebuild.call()), "dock_minimap_sidebar"))
		col.add_child(tip.call(_stepper("Tooltip delay", "%d ms" % settings.tooltip_delay_ms,
			func(d: int) -> void:
				var idx := GameSettings.TOOLTIP_DELAYS.find(settings.tooltip_delay_ms)
				if idx < 0:
					idx = 2
				settings.tooltip_delay_ms = GameSettings.TOOLTIP_DELAYS[clampi(idx + d, 0, GameSettings.TOOLTIP_DELAYS.size() - 1)]
				rebuild.call()), "tooltip_delay"))

	if _settings_tab in ["all", "access"]:
		col.add_child(UiTheme.make_section_header("Accessibility", Palette.GOLD, _fs(0.95)))
		col.add_child(tip.call(_stepper("Color palette", GameSettings.COLOR_MODES[settings.color_mode],
			func(d: int) -> void:
				var n := GameSettings.COLOR_MODES.size()
				settings.color_mode = (settings.color_mode + d + n) % n
				_sync_map_settings()
				rebuild.call()), "color_mode"))
		col.add_child(tip.call(_btn("High contrast: %s" % ("on" if settings.high_contrast else "off"), func() -> void:
			settings.high_contrast = not settings.high_contrast
			_sync_map_settings()
			rebuild.call()), "high_contrast"))
		col.add_child(tip.call(_btn("Narrative framing: %s" % ("on" if settings.narrative_banners else "off"), func() -> void:
			settings.narrative_banners = not settings.narrative_banners
			rebuild.call()), "narrative_banners"))

	if _settings_tab in ["all", "motion"]:
		col.add_child(UiTheme.make_section_header("Motion & Feedback", Palette.GOLD, _fs(0.95)))
		col.add_child(tip.call(_stepper("Animation speed", "%.1fx" % settings.anim_speed,
			func(d: int) -> void:
				var idx := GameSettings.ANIM_SPEEDS.find(settings.anim_speed)
				if idx < 0:
					idx = 1
				settings.anim_speed = GameSettings.ANIM_SPEEDS[clampi(idx + d, 0, GameSettings.ANIM_SPEEDS.size() - 1)]
				_sync_map_settings()
				rebuild.call()), "anim_speed"))
		col.add_child(tip.call(_btn("Instant actions: %s" % ("on" if settings.instant_actions else "off"), func() -> void:
			settings.instant_actions = not settings.instant_actions
			_sync_map_settings()
			rebuild.call()), "instant_actions"))
		col.add_child(tip.call(_btn("Reduced motion: %s" % ("on" if settings.reduced_motion else "off"), func() -> void:
			settings.reduced_motion = not settings.reduced_motion
			_sync_map_settings()
			rebuild.call()), "reduced_motion"))
		col.add_child(tip.call(_btn("Screen shake: %s" % ("on" if settings.screen_shake else "off"), func() -> void:
			settings.screen_shake = not settings.screen_shake
			_sync_map_settings()
			rebuild.call()), "screen_shake"))
		col.add_child(tip.call(_btn("Particles: %s" % ("on" if settings.particles else "off"), func() -> void:
			settings.particles = not settings.particles
			_sync_map_settings()
			rebuild.call()), "particles"))
		col.add_child(tip.call(_btn("Floating combat text: %s" % ("on" if settings.floating_text else "off"), func() -> void:
			settings.floating_text = not settings.floating_text
			_sync_map_settings()
			rebuild.call()), "floating_text"))
		col.add_child(tip.call(_stepper("Flash intensity", "%d%%" % int(round(settings.flash_intensity * 100)),
			func(d: int) -> void:
				var idx := GameSettings.FLASH_LEVELS.find(settings.flash_intensity)
				if idx < 0:
					idx = 2
				settings.flash_intensity = GameSettings.FLASH_LEVELS[clampi(idx + d, 0, GameSettings.FLASH_LEVELS.size() - 1)]
				_sync_map_settings()
				rebuild.call()), "flash_intensity"))

	if _settings_tab in ["all", "audio"]:
		col.add_child(UiTheme.make_section_header("Audio", Palette.GOLD, _fs(0.95)))
		col.add_child(tip.call(_btn("Audio enabled: %s" % ("on" if settings.audio_enabled else "off"), func() -> void:
			settings.audio_enabled = not settings.audio_enabled
			_sync_audio_settings()
			_sync_audio_context()
			rebuild.call()), "audio_enabled"))
		col.add_child(tip.call(_btn("Footstep sounds: %s" % ("on" if settings.footstep_sounds else "off"), func() -> void:
			settings.footstep_sounds = not settings.footstep_sounds
			_sync_audio_settings()
			rebuild.call()), "footstep_sounds"))
		var vol_row := func(lbl: String, sid: String, getter: Callable, setter: Callable) -> Control:
			var val := float(getter.call())
			return tip.call(_stepper(lbl, "%d%%" % int(round(val * 100.0)), func(d: int) -> void:
				setter.call(clampf(roundf((float(getter.call()) + d * 0.1) * 10.0) / 10.0, 0.0, 1.0))
				_sync_audio_settings()
				rebuild.call()), sid)
		col.add_child(vol_row.call("Master volume", "vol_master", func() -> float: return settings.vol_master, func(v: float) -> void: settings.vol_master = v))
		col.add_child(vol_row.call("Music volume", "vol_music", func() -> float: return settings.vol_music, func(v: float) -> void: settings.vol_music = v))
		col.add_child(vol_row.call("Ambience volume", "vol_ambience", func() -> float: return settings.vol_ambience, func(v: float) -> void: settings.vol_ambience = v))
		col.add_child(vol_row.call("Combat SFX", "vol_combat", func() -> float: return settings.vol_combat, func(v: float) -> void: settings.vol_combat = v))
		col.add_child(vol_row.call("Interface SFX", "vol_interface", func() -> float: return settings.vol_interface, func(v: float) -> void: settings.vol_interface = v))
		col.add_child(vol_row.call("Narrative SFX", "vol_narrative", func() -> float: return settings.vol_narrative, func(v: float) -> void: settings.vol_narrative = v))

	if _settings_tab in ["all", "play"]:
		col.add_child(UiTheme.make_section_header("Controls & Gameplay", Palette.GOLD, _fs(0.95)))
		var preset_lbl := "DCSS / Vi + WASD" if settings.key_preset == "dcss" else "WASD 8-Way"
		col.add_child(tip.call(_btn("Control preset: %s" % preset_lbl, func() -> void:
			settings.set_key_preset("wasd" if settings.key_preset == "dcss" else "dcss")
			rebuild.call()), "key_preset"))
		col.add_child(tip.call(_stepper("Travel speed", "%d steps/s" % settings.travel_speed,
			func(d: int) -> void:
				settings.travel_speed = clampi(settings.travel_speed + d * 5, 5, 60)
				rebuild.call()), "travel_speed"))
		col.add_child(tip.call(_btn("On-screen controls: %s" % ("on" if settings.touch_controls else "off"), func() -> void:
			settings.touch_controls = not settings.touch_controls
			rebuild.call()), "touch_controls"))
		col.add_child(tip.call(_btn("Left-handed layout: %s" % ("on" if settings.left_handed else "off"), func() -> void:
			settings.left_handed = not settings.left_handed
			rebuild.call()), "left_handed"))
		col.add_child(tip.call(_btn("Auto-explore and travel: %s" % ("instant" if settings.instant_auto else "animated"), func() -> void:
			settings.instant_auto = not settings.instant_auto
			rebuild.call()), "instant_auto"))
		col.add_child(tip.call(_btn("Onboarding hints: %s" % ("on" if settings.hints_on else "off"), func() -> void:
			settings.hints_on = not settings.hints_on
			rebuild.call()), "hints_on"))
		col.add_child(tip.call(_btn("Show hints again", func() -> void:
			settings.hints_seen.clear()
			settings.hints_on = true
			rebuild.call()), "reset_hints"))
		col.add_child(tip.call(_btn("Gate advisories: %s" % ("on" if settings.warn_descent else "off"), func() -> void:
			settings.warn_descent = not settings.warn_descent
			rebuild.call()), "warn_descent"))
		col.add_child(tip.call(_btn("Confirm irreversible choices: %s" % ("on" if settings.confirm_destructive else "off"), func() -> void:
			settings.confirm_destructive = not settings.confirm_destructive
			rebuild.call()), "confirm_destructive"))
		col.add_child(tip.call(_btn("Load user://mods/ packs (restart): %s" % ("on" if settings.load_mods else "off"), func() -> void:
			settings.load_mods = not settings.load_mods
			rebuild.call()), "load_mods"))
		col.add_child(tip.call(_btn("Fallen Exile echoes: %s" % ("on" if settings.echoes_enabled else "off"), func() -> void:
			settings.echoes_enabled = not settings.echoes_enabled
			rebuild.call()), "echoes_enabled"))
		col.add_child(tip.call(_stepper("Message log", settings.log_filter_name(),
			func(d: int) -> void:
				var n := GameSettings.LOG_FILTERS.size()
				settings.log_filter_index = (settings.log_filter_index + d + n) % n
				_log_seen = -1
				rebuild.call()), "log_filter"))
		if not settings.touch_controls:
			var kb_btn := _btn("Keyboard shortcuts...", func() -> void:
				settings.save_to_disk()
				_settings_scroll_y = 0
				_show_controls(back))
			_bind_explain(kb_btn, Explain.make("Keyboard Shortcuts", "Rebind action keys or reset shortcuts to defaults."))
			col.add_child(kb_btn)
	if screen == Screen.GAME:
		var rv_btn := _btn("Reset layout & view", _reset_layout_and_view)
		_overlay_bind(rv_btn, Explain.action("Fit", settings))
		col.add_child(rv_btn)
	var done := _btn("Done", finish)
	UiTheme.style_primary_button(done, settings)
	col.add_child(done)
	if _settings_scroll_y > 0 and parent_scroll != null:
		var restore_y := _settings_scroll_y
		(func() -> void:
			if is_instance_valid(parent_scroll):
				parent_scroll.scroll_vertical = restore_y).call_deferred()
	else:
		done.call_deferred("grab_focus")


func _show_controls(back: Callable) -> void:
	var col: VBoxContainer
	if screen == Screen.GAME:
		col = _open_overlay("Keyboard shortcuts")
	else:
		_clear()
		_menu_back = func() -> void: _show_settings(back)
		col = _menu_column(620.0)
		_subscreen_header(col, "Keyboard shortcuts", Palette.GOLD, func() -> void:
			_capture_action = ""
			_controls_note = ""
			_show_settings(back))
	var preset_lbl := "DCSS / Vi + WASD" if settings.key_preset == "dcss" else "WASD 8-Way"
	var pbtn := _btn("Control preset: %s" % preset_lbl, func() -> void:
		settings.set_key_preset("wasd" if settings.key_preset == "dcss" else "dcss")
		settings.save_to_disk()
		_log_seen = -1
		_controls_note = "Preset switched to %s." % ("WASD 8-Way (QEZC)" if settings.key_preset == "wasd" else "DCSS / Vi + WASD")
		_show_controls(back))
	_bind_explain(pbtn, Explain.setting("key_preset"))
	col.add_child(pbtn)
	col.add_child(_label("Select a command, then press the new key (modifiers supported). Esc cancels. Movement, Enter, Space, 1–6 and Esc stay fixed.", Palette.TEXT_DIM, 0.85))
	if _controls_note != "":
		col.add_child(_label(_controls_note, Palette.FALSE_SUN, 0.85))
	for a in GameSettings.SHORTCUT_ORDER:
		var action: String = a
		var waiting := _capture_action == action
		var shown := "press a key..." if waiting else GameSettings.key_display(settings.key_for(action))
		var row := _btn("%s: %s" % [String(GameSettings.SHORTCUT_DEFAULTS[action][0]), shown], func() -> void:
			_capture_action = action
			_controls_note = ""
			_show_controls(back))
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_bind_explain(row, func() -> Dictionary: return Explain.action(action, settings))
		col.add_child(row)
	col.add_child(_btn("Reset to defaults", func() -> void:
		settings.reset_shortcuts()
		settings.save_to_disk()
		_log_seen = -1
		_controls_note = "Shortcuts reset."
		_show_controls(back)))
	var done := _btn("Back", func() -> void:
		_capture_action = ""
		_controls_note = ""
		_show_settings(back))
	col.add_child(done)
	done.call_deferred("grab_focus")


## Takes the key pressed while a command is waiting to be rebound.
func _finish_capture(keycode: int) -> void:
	var action := _capture_action
	_capture_action = ""
	if keycode == KEY_ESCAPE:
		_controls_note = ""
	else:
		var why := settings.rebind(action, keycode)
		_controls_note = why if why != "" else "%s is now %s." % [String(GameSettings.SHORTCUT_DEFAULTS[action][0]), GameSettings.key_display(keycode)]
		if why == "":
			settings.save_to_disk()
			_log_seen = -1
	_show_controls(_build_game_screen if screen == Screen.GAME else _show_title)


func _stepper(title: String, value: String, change: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var l := _label(title)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var btn_scale := maxf(settings.text_scale(), settings.control_scale())
	row.add_child(_btn("−", func() -> void: change.call(-1), 56.0 * btn_scale))
	var v := _label(value, Palette.FALSE_SUN)
	v.custom_minimum_size.x = 110.0 * settings.text_scale()
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(v)
	row.add_child(_btn("+", func() -> void: change.call(1), 56.0 * btn_scale))
	return row


func _show_inventory() -> void:
	if world == null or world.state != World.State.PLAYING:
		return
	var drop_mode := _inv_drop_mode
	if not drop_mode:
		_drop_selected.clear()
	var p := world.player
	var title := "Pack — Multi-Drop (%d/%d)" if drop_mode else "Pack (%d/%d)"
	var col := _open_overlay(title % [p.inventory.size(), Actor.INVENTORY_LIMIT], Palette.ALERT if drop_mode else Palette.GOLD)
	_inv_drop_mode = drop_mode
	var first: Button = null
	var underfoot := world.current_floor().items_at(p.pos)
	if not drop_mode and underfoot.size() >= 2:
		var take_all_btn := _btn("Take All Underfoot (%d)" % underfoot.size(), func() -> void:
			world.player_pickup_all(false)
			_after_action()
			_show_inventory())
		UiTheme.style_primary_button(take_all_btn, settings)
		_overlay_bind(take_all_btn, Explain.make("Take All Underfoot", "Collect all items lying on your tile until your Pack is full.", "", "1 turn", Palette.GOOD))
		col.add_child(take_all_btn)
	if not drop_mode:
		col.add_child(UiTheme.make_section_header("Equipped", Palette.GOLD, _fs(1.0)))
		for slot in Actor.SLOTS:
			var it := p.equipped(slot)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			var eq_icon := _sprite_rect(registry.item_region(it, db), 28.0 * settings.text_scale()) if (it != null and registry != null) else null
			if eq_icon != null:
				row.add_child(eq_icon)
			var eq_tag := ""
			if it != null and world.is_item_identified(it):
				if it.buc == "blessed":
					eq_tag = " [+]"
				elif it.buc == "cursed":
					eq_tag = " [×]"
			var text := "%s: %s%s" % [slot.capitalize(), world.item_name(it) if it != null else "nothing", eq_tag]
			var b := _btn(text, func() -> void: _show_item(it, -1, slot))
			b.disabled = it == null
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			if it != null:
				var tint := Color(it.effective_color(db)) if world.is_item_identified(it) else Color(String(it.def(db)["color"]))
				b.add_theme_color_override("font_color", tint.lerp(Palette.TEXT, 0.35))
				_overlay_bind(b, Explain.item(world, db, it))
			row.add_child(b)
			col.add_child(row)
			if first == null and not b.disabled:
				first = b
	col.add_child(UiTheme.make_section_header("Carried" + (" (toggle items to drop)" if drop_mode else ""), Palette.GOLD, _fs(1.0)))
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 6)
	var carried := VBoxContainer.new()
	var sort_btn := _btn("Sort: %s" % Assist.SORTS[settings.inv_sort_index], func() -> void:
		settings.inv_sort_index = (settings.inv_sort_index + 1) % Assist.SORTS.size()
		settings.save_to_disk()
		_show_inventory())
	sort_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_overlay_bind(sort_btn, Explain.make("Sort Carried Items", "Cycle ordering between recent pickup, name, item kind, and rarity."))
	var filter_btn := _btn("Show: %s" % Assist.FILTERS[settings.inv_filter_index], func() -> void:
		settings.inv_filter_index = (settings.inv_filter_index + 1) % Assist.FILTERS.size()
		settings.save_to_disk()
		_show_inventory())
	filter_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_overlay_bind(filter_btn, Explain.make("Filter Item Kind", "Filter carried items by weapon, ranged, armor, amulet, consumable, relic, or key."))
	var mode_btn := _btn("Done Dropping" if drop_mode else "Multi-Drop", func() -> void:
		_inv_drop_mode = not _inv_drop_mode
		if not _inv_drop_mode:
			_drop_selected.clear()
		_show_inventory())
	mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_overlay_bind(mode_btn, Explain.make("Multi-Drop Mode", "Toggle selecting multiple items to drop together in a single turn."))
	for c in [sort_btn, filter_btn, mode_btn]:
		c.focus_mode = Control.FOCUS_NONE
		controls.add_child(c)
	col.add_child(controls)
	var search_row := HBoxContainer.new()
	search_row.add_theme_constant_override("separation", 6)
	var search := LineEdit.new()
	search.placeholder_text = "Search carried items..."
	search.text = _inv_query
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.text_changed.connect(func(t: String) -> void:
		_inv_query = t
		_fill_carried(carried))
	var clear_q := _btn("×", func() -> void:
		_inv_query = ""
		search.text = ""
		_fill_carried(carried), 36.0 * settings.text_scale())
	clear_q.focus_mode = Control.FOCUS_NONE
	_overlay_bind(clear_q, Explain.make("Clear Search", "Clears the Pack search box."))
	search_row.add_child(search)
	search_row.add_child(clear_q)
	col.add_child(search_row)
	if drop_mode:
		var drop_bar := HBoxContainer.new()
		drop_bar.add_theme_constant_override("separation", 6)
		var low_indices: Array[int] = []
		for li in p.inventory.size():
			if Assist.is_inferior_duplicate(world, p.inventory[li]):
				low_indices.append(li)
		var sel_list: Array[int] = []
		var sel_precious := false
		for sk in _drop_selected:
			var si := int(sk)
			if si >= 0 and si < p.inventory.size():
				sel_list.append(si)
				var sit := p.inventory[si]
				if String(sit.def(db).get("kind", "")) == "relic" or sit.rarity in ["rare", "artifact"]:
					sel_precious = true
		var drop_sel_btn := _btn("Drop Selected (%d)" % sel_list.size(), func() -> void:
			if sel_list.is_empty():
				return
			var commit := func() -> void:
				world.player_drop_many(sel_list)
				_drop_selected.clear()
				_after_action()
				if p.inventory.is_empty():
					_inv_drop_mode = false
					_close_overlay()
				else:
					_show_inventory()
			if sel_precious:
				_confirm("Drop %d items?" % sel_list.size(), "Your selection includes rare, artifact, or relic gear. Dropped items stay on this floor.", "Drop All", commit, _show_inventory)
			else:
				commit.call())
		drop_sel_btn.disabled = sel_list.is_empty()
		drop_sel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var drop_low_btn := _btn("Drop [low] (%d)" % low_indices.size(), func() -> void:
			if low_indices.is_empty():
				return
			world.player_drop_many(low_indices)
			_drop_selected.clear()
			_after_action()
			if p.inventory.is_empty():
				_inv_drop_mode = false
				_close_overlay()
			else:
				_show_inventory())
		drop_low_btn.disabled = low_indices.is_empty()
		drop_low_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sel_all_btn := _btn("All" if sel_list.size() < p.inventory.size() else "None", func() -> void:
			if _drop_selected.size() < p.inventory.size():
				for ai in p.inventory.size():
					_drop_selected[ai] = true
			else:
				_drop_selected.clear()
			_show_inventory(), 64.0 * settings.text_scale())
		for db_btn in [drop_sel_btn, drop_low_btn, sel_all_btn]:
			db_btn.focus_mode = Control.FOCUS_NONE
			drop_bar.add_child(db_btn)
		col.add_child(drop_bar)
	col.add_child(carried)
	var carried_first := _fill_carried(carried)
	if first == null:
		first = carried_first
	var leg := _label(Explain.badge_legend(), Palette.TEXT_DIM, 0.72)
	col.add_child(leg)
	var close := _btn("Close", _close_overlay)
	col.add_child(close)
	(first if first != null else close).call_deferred("grab_focus")


## (Re)builds the carried list under the current sort, filter and search.
## Returns the first item button, if any.
func _fill_carried(box: VBoxContainer) -> Button:
	for c in box.get_children():
		c.queue_free()
	_overlay_hotkeys.clear()
	var p := world.player
	var first: Button = null
	var view := Assist.inventory_view(world, Assist.SORTS[settings.inv_sort_index], Assist.FILTERS[settings.inv_filter_index], _inv_query)
	if p.inventory.is_empty():
		box.add_child(_label("Nothing.", Palette.TEXT_DIM))
	elif view.is_empty():
		box.add_child(_label("Nothing matches. (%d carried)" % p.inventory.size(), Palette.TEXT_DIM))
	var drop_mode := _inv_drop_mode
	for hk in view.size():
		var i: int = view[hk]
		var it := p.inventory[i]
		var idx: int = i
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var icon := _sprite_rect(registry.item_region(it, db), 28.0 * settings.text_scale()) if registry != null else null
		if icon != null:
			row.add_child(icon)
		var cmp := Assist.compare_item(world, it)
		var tags := ""
		if not world.is_item_identified(it):
			tags += " [?]"
		else:
			if it.buc == "blessed":
				tags += " [+]"
			elif it.buc == "cursed":
				tags += " [×]"
			if String(cmp["slot"]) != "" and not bool(cmp["unknown"]):
				var has_up := false
				var has_dn := false
				for ln in cmp["lines"]:
					if String(ln).find("+") >= 0:
						has_up = true
					if String(ln).find("-") >= 0:
						has_dn = true
				if has_up and not has_dn:
					tags += " [▲]"
				elif has_dn and not has_up:
					tags += " [▼]"
				if Assist.is_inferior_duplicate(world, it):
					tags += " [low]"
		var sel_prefix := ("[✓] " if _drop_selected.has(idx) else "[ ] ") if drop_mode else ""
		var b := _btn(sel_prefix + world.item_name(it) + tags, func() -> void:
			if drop_mode:
				if _drop_selected.has(idx):
					_drop_selected.erase(idx)
				else:
					_drop_selected[idx] = true
				_show_inventory()
			else:
				_show_item(it, idx, ""))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var tint := Color(it.effective_color(db)) if world.is_item_identified(it) else Color(String(it.def(db)["color"]))
		b.add_theme_color_override("font_color", tint.lerp(Palette.TEXT, 0.35))
		_reg_hotkey(hk, b)
		_overlay_bind(b, Explain.item(world, db, it, cmp))
		row.add_child(b)
		box.add_child(row)
		if first == null:
			first = b
	return first


func _item_stats(it: Item) -> String:
	if not world.is_item_identified(it):
		return "Unidentified — equip, use, or read a scroll of witness to reveal its properties."
	var d := it.def(db)
	var parts: PackedStringArray = []
	if it.rarity != "common":
		parts.append("[%s]" % it.rarity.capitalize())
	if it.buc != "uncursed":
		parts.append(it.buc.capitalize())
	match String(d["kind"]):
		"weapon":
			parts.append("Damage %s (%s)" % [d["damage"], it.effective_damage_type(db)])
			if int(d.get("accuracy", 0)) != 0:
				parts.append("accuracy %+d" % int(d["accuracy"]))
			if int(d.get("crit", 0)) != 0:
				parts.append("critical %+d%%" % int(d["crit"]))
		"ranged":
			parts.append("Ranged %s (%s, range %d)" % [d["damage"], it.effective_damage_type(db), int(d["range"])])
			if int(d.get("accuracy", 0)) != 0:
				parts.append("accuracy %+d" % int(d["accuracy"]))
			if int(d.get("crit", 0)) != 0:
				parts.append("critical %+d%%" % int(d["crit"]))
		"armor":
			parts.append("Defense %d" % int(d["defense"]))
			if int(d.get("evasion", 0)) != 0:
				parts.append("evasion %+d" % int(d["evasion"]))
		"consumable":
			var eff := String(d["effect"])
			if eff == "heal":
				parts.append("Restores %s health" % d["heal"])
			elif eff == "projectile":
				parts.append("Thrown %s (%s, range %d)" % [d["damage"], String(d.get("damage_type", "physical")), int(d["range"])])
			elif eff == "scroll":
				parts.append("Scroll (range %d)" % int(d.get("range", 5)))
			else:
				var sd := db.get_def("statuses", String(d["status"]))
				parts.append("Grants %s for %d turns" % [sd["name"], int(sd["duration"])])
		"relic":
			parts.append("Work: %s\nTransmute: %s" % [d["work_desc"], d["transmute_desc"]])
	for stat_name in ContentSchema.MOD_STATS:
		var mv := it.total_mod(db, stat_name)
		if mv != 0:
			parts.append("%s %+d" % [stat_name.replace("_", " "), mv])
	for dt in ContentSchema.DAMAGE_TYPES:
		var rv := it.total_resist(db, dt)
		if rv != 0:
			parts.append("%s resist %+d%%" % [dt, rv])
	if it.effective_status(db) != "":
		parts.append("inflicts %s" % it.effective_status(db))
	var sid := String(d.get("set_id", ""))
	if sid != "":
		parts.append("Set: %s" % ItemSets.set_name(sid))
	return ", ".join(parts)


func _show_item(it: Item, index: int, slot: String) -> void:
	if it == null:
		return
	var d := it.def(db)
	var shown := world.item_name(it).capitalize()
	if Assist.is_inferior_duplicate(world, it):
		shown = "Inferior " + shown
	var col := _open_overlay(shown, Color(it.effective_color(db)).lerp(Palette.TEXT, 0.3))
	var sp := _sprite_rect(registry.item_region(it, db), 44.0 * settings.text_scale()) if registry != null else null
	if sp != null:
		var row_top := HBoxContainer.new()
		row_top.add_theme_constant_override("separation", 10)
		row_top.add_child(sp)
		var desc_lbl := _label(String(d["description"]) if world.is_item_identified(it) else "An unfamiliar article. Its properties are hidden until tested or witnessed.", Palette.TEXT_DIM)
		desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_top.add_child(desc_lbl)
		col.add_child(row_top)
	else:
		var desc_txt := String(d["description"]) if world.is_item_identified(it) else "An unfamiliar article. Its properties are hidden until tested or witnessed."
		col.add_child(_label(desc_txt, Palette.TEXT_DIM))
	col.add_child(_label(_item_stats(it), Palette.RECORD, 0.9))
	if world.is_item_identified(it) and not it.bio.is_empty():
		col.add_child(_label("Provenance:\n" + "\n".join(it.bio), Palette.LORE, 0.82))
	if slot == "" and Assist.slot_of(world, it) != "":
		var cmp := Assist.compare_item(world, it)
		var worn := String(cmp["equipped"])
		col.add_child(_label("Against %s:\n%s" % [worn if worn != "" else "an empty slot", "\n".join(cmp["lines"])], Palette.GOLD, 0.85))
		if String(cmp["warning"]) != "":
			col.add_child(_label(String(cmp["warning"]), Palette.ALERT, 0.85))
	var main: Button
	var hk := 0
	if slot != "":
		main = _btn("Take off", func() -> void:
			_close_overlay()
			world.player_unequip(slot)
			_after_action())
		_reg_hotkey(hk, main)
		_overlay_bind(main, Explain.make("Unequip", "Move this item back into your Pack (refused if Cursed).", "", "1 turn"))
		hk += 1
		col.add_child(main)
	else:
		if String(d["kind"]) == "relic":
			main = _btn("Work", func() -> void:
				_close_overlay()
				world.player_work_relic(index)
				_after_action())
			_reg_hotkey(hk, main)
			_overlay_bind(main, Explain.make("Work Relic", String(d.get("work_desc", "Invoke the Relic's repeatable effect at an HP cost.")), "", "1 turn · Repeatable", Palette.GOLD))
			hk += 1
			col.add_child(main)
			var tr_btn := _btn("Transmute", func() -> void:
				_confirm("Transmute %s?" % world.item_name(it), "The relic is consumed for a permanent gain, at a cost in Apotheosis and the Serpent's Way. This cannot be undone.", "Transmute it",
					func() -> void:
						_close_overlay()
						world.player_transmute_relic(index)
						_after_action(),
					func() -> void: _show_item(it, index, slot)))
			_reg_hotkey(hk, tr_btn)
			_overlay_bind(tr_btn, Explain.make("Transmute Relic", String(d.get("transmute_desc", "Consume permanently for a lasting boon.")), "", "Irreversible · +Apotheosis & +Serpent's Way", Palette.ALERT))
			hk += 1
			col.add_child(tr_btn)
		elif String(d["kind"]) == "consumable" and String(d.get("effect", "")) == "projectile":
			main = _btn("Throw", func() -> void:
				_close_overlay()
				var r_bonus := 1 if world.player.has_trait("steady_aim") else 0
				_start_aim("item", {"index": index, "range": int(d.get("range", 4)) + r_bonus, "name": world.item_name(it),
					"acc": 2, "dtype": String(d.get("damage_type", "physical"))}))
			_reg_hotkey(hk, main)
			_overlay_bind(main, Explain.make("Throw", "Aim and hurl this projectile at a visible target.", "", "1 turn", Palette.FALSE_SUN))
			hk += 1
			col.add_child(main)
		elif String(d["kind"]) == "consumable" and String(d.get("effect", "")) == "scroll" and not (String(d.get("spell", "")) in ["cinder_ward", "identify", "unbind"]):
			main = _btn("Cast", func() -> void:
				_close_overlay()
				var targ := "tile" if String(d.get("spell", "")) == "phase_step" else "enemy"
				_start_aim("item", {"index": index, "range": int(d.get("range", 5)), "name": world.item_name(it),
					"targeting": targ, "dtype": String(d.get("damage_type", "void"))}))
			_reg_hotkey(hk, main)
			_overlay_bind(main, Explain.make("Cast Scroll", "Aim and unleash this scroll.", "", "1 turn", Palette.LUX))
			hk += 1
			col.add_child(main)
		else:
			var verb := "Use" if String(d["kind"]) == "consumable" else "Equip"
			main = _btn(verb, func() -> void:
				_close_overlay()
				world.player_use(index)
				_after_action())
			_reg_hotkey(hk, main)
			_overlay_bind(main, Explain.make(verb, "Apply this consumable or wear this item in its slot.", "", "1 turn", Palette.GOOD))
			hk += 1
			col.add_child(main)
		var precious := String(d["kind"]) == "relic" or it.rarity in ["rare", "artifact"]
		var drop_btn := _btn("Drop", func() -> void:
			if precious:
				_confirm("Drop %s?" % world.item_name(it), "It stays on this floor; you can come back for it.", "Drop it",
					func() -> void:
						_close_overlay()
						world.player_drop(index)
						_after_action(),
					func() -> void: _show_item(it, index, slot))
			else:
				_close_overlay()
				world.player_drop(index)
				_after_action())
		_reg_hotkey(hk, drop_btn)
		_overlay_bind(drop_btn, Explain.make("Drop Item", "Leave this item on the floor tile beneath you.", "", "1 turn"))
		col.add_child(drop_btn)
	col.add_child(_btn("Back", _show_inventory))
	main.call_deferred("grab_focus")


func _show_end() -> void:
	codex.record_run_end(world)
	CodexIO.save(codex)
	var won := world.state == World.State.WON
	var vic := world.victory_kind() if won else {}
	var loss := {} if won else world.named_loss()
	var title := String(vic["title"]) if won else "Loss: %s" % String(loss["title"])
	var title_col := (Palette.FALSE_SUN if String(vic.get("id", "")) == "by_decree" else Palette.GOOD) if won else Palette.ALERT
	var col := _open_overlay(title, title_col)
	screen = Screen.END
	var end_emblem := "unwritten_door"
	if won:
		var vid := String(vic.get("id", ""))
		if vid == "by_decree":
			end_emblem = "by_decree"
		elif vid == "serpent":
			end_emblem = "way_serpent"
		elif vid == "return":
			end_emblem = "way_return"
	else:
		end_emblem = "loss_" + String(loss.get("id", "catalogued"))
	var eimg := _emblem_rect(end_emblem, 64.0 * settings.text_scale())
	if eimg != null:
		var ec := CenterContainer.new()
		ec.add_child(eimg)
		col.add_child(ec)
	var p := world.player
	var fd := world.current_floor_def()
	if won:
		col.add_child(_label(String(vic["epitaph"]), Palette.LORE))
	else:
		col.add_child(_label(String(loss["epitaph"]), Palette.LORE))
		col.add_child(_label("Slain by %s in %s." % [world.death_cause, fd.get("name", "the dark")], Palette.TEXT))
	var prof_name := String(Difficulty.profile(db, world.difficulty).get("name", "Exile"))
	col.add_child(_label("%s, %s %s, level %d (%s). %d turns. Seed %d." % [p.name.left(1).to_upper() + p.name.substr(1), db.get_def("species", p.species_id)["name"],
		db.get_def("classes", p.class_id)["name"], p.level, prof_name, world.turns, world.run_seed], Palette.TEXT_DIM, 0.9))
	var fl_n := world.visited_floors.size()
	var npc_n := world.npcs_met.size()
	var th_n := world.resolved_thread_count()
	col.add_child(_label("Journey: %d %s visited, %d %s met, %d %s settled. Return %d / Serpent %d / Apotheosis %d." % [
		fl_n, "floor" if fl_n == 1 else "floors",
		npc_n, "NPC" if npc_n == 1 else "NPCs",
		th_n, "thread" if th_n == 1 else "threads",
		world.way_return, world.way_serpent, world.apotheosis
	], Palette.RECORD, 0.85))
	var morgue_text := Morgue.format(world, db)
	var morgue_path := MorgueIO.save(morgue_text, world.run_seed, won)
	if not won:
		var lifelines := Morgue.unused_lifelines(world, db)
		if not lifelines.is_empty():
			col.add_child(UiTheme.make_section_header("Unused Lifelines", Palette.FALSE_SUN, _fs(0.95)))
			var lfp := PanelContainer.new()
			lfp.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.VOID, 0.85), Palette.PANEL_EDGE, 4, 8, 1))
			var shown := PackedStringArray()
			for i in mini(4, lifelines.size()):
				shown.append(lifelines[i])
			var lf_txt := " · ".join(shown)
			if lifelines.size() > 4:
				lf_txt += " (+%d more in Morgue)" % (lifelines.size() - 4)
			var lfl := _label(lf_txt, Palette.TEXT_DIM, 0.82)
			lfl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lfp.add_child(lfl)
			col.add_child(lfp)
	var moments := Morgue.last_moments(world, 6)
	if not moments.is_empty():
		col.add_child(UiTheme.make_section_header("Final Moments", Palette.GOLD, _fs(0.95)))
		var mf := PanelContainer.new()
		mf.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.VOID, 0.85), Palette.PANEL_EDGE, 4, 8, 1))
		var m_lines: PackedStringArray = []
		for m in moments:
			m_lines.append(_format_log_text(m))
		var ml := _label("\n".join(m_lines), Palette.TEXT_DIM, 0.8)
		UiTheme.style_mono_label(ml)
		mf.add_child(ml)
		col.add_child(mf)
	if not won:
		var epilogue := world.witness_epilogue(15)
		if not epilogue.is_empty():
			col.add_child(UiTheme.make_section_header("Aftermath (15 turns later)", Palette.LORE, _fs(0.9)))
			var efp := PanelContainer.new()
			efp.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.VOID, 0.78), Palette.PANEL_EDGE, 4, 8, 1))
			var efl := _label("\n".join(epilogue), Palette.TEXT_DIM, 0.78)
			efl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			efp.add_child(efl)
			col.add_child(efp)
	var seals := Morgue.conduct_seals(world)
	if not seals.is_empty():
		var conduct_col := UiTheme.make_section_header("Conduct Seals" if won else "Conducts Held", Palette.FALSE_SUN, _fs(0.95))
		var cc := PanelContainer.new()
		cc.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.VOID, 0.85), Palette.PANEL_EDGE, 4, 8, 1))
		var cl := _label(" · ".join(seals), Palette.TEXT_DIM, 0.82)
		cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cc.add_child(cl)
		col.add_child(conduct_col)
		col.add_child(cc)
	col.add_child(_label("Death is permanent: this run's save has been erased.", Palette.TEXT_DIM, 0.8) if not won else _label("This run's save has been erased.", Palette.TEXT_DIM, 0.8))
	var share_row := HBoxContainer.new()
	share_row.add_theme_constant_override("separation", 8)
	var copy_morgue := _btn("Copy Morgue", Callable())
	copy_morgue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy_morgue.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(morgue_text)
		copy_morgue.text = "Morgue Copied!")
	var m_tip := "Copies your full run summary, gear, talents, and final moments to the clipboard." + (" Auto-saved to %s." % morgue_path if morgue_path != "" else "")
	_overlay_bind(copy_morgue, Explain.make("Copy Run Morgue", m_tip, "", "Shareable plain-text run report", Palette.GOLD))
	share_row.add_child(copy_morgue)
	var end_seed_btn := _btn("Copy Seed", Callable())
	end_seed_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var run_seed_val := world.run_seed
	end_seed_btn.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(str(run_seed_val))
		end_seed_btn.text = "Seed Copied!")
	_overlay_bind(end_seed_btn, Explain.make("Copy Run Seed", "Copies seed %d so another player can retry this exact labyrinth." % run_seed_val, "", "Seed: %d" % run_seed_val, Palette.GOLD))
	share_row.add_child(end_seed_btn)
	col.add_child(share_row)
	_stop_replay_timer()
	_reset_replay_cache()
	if world.replay_recorder != null and not world.replay_recorder.commands.is_empty():
		_last_replay = world.replay_recorder
		_last_replay_hash = Replay.world_hash(world)
	else:
		_last_replay = null
		_last_replay_hash = ""
	var replay_row_ok := _last_replay != null and not _last_replay.commands.is_empty()
	if replay_row_ok:
		var watch_btn := _btn("Watch Replay (%d steps)" % _last_replay.commands.size(), func() -> void:
			_replay_step = 0
			_replay_playing = false
			_reset_replay_cache()
			_show_replay())
		_overlay_bind(watch_btn, Explain.make("Post-Run Omniscience Replay", "Steps through the deterministic command log with full-floor visibility to review awareness, positioning, and key turns.", "", "Read-only — never alters Morgue or Codex", Palette.FALSE_SUN))
		col.add_child(watch_btn)
	var again := _btn("New run", func() -> void:
		_stop_replay_timer()
		_reset_replay_cache()
		world = null
		_last_replay = null
		_last_replay_hash = ""
		_show_create())
	col.add_child(again)
	col.add_child(_btn("Title", func() -> void:
		_stop_replay_timer()
		_reset_replay_cache()
		world = null
		_last_replay = null
		_last_replay_hash = ""
		_show_title()))
	again.call_deferred("grab_focus")


func _reset_replay_cache() -> void:
	_replay_world = null
	_replay_step_idx = -1
	_replay_last_cmd = {}
	_replay_err = ""


func _stop_replay_timer() -> void:
	_replay_playing = false
	if _replay_timer != null:
		_replay_timer.stop()
		if is_instance_valid(_replay_timer):
			_replay_timer.queue_free()
		_replay_timer = null


func _render_replay_ascii(rw: World) -> String:
	var m := rw.current_floor()
	if m == null:
		return "(no floor)"
	var actor_map := {}
	for a in m.actors:
		if a.is_alive():
			actor_map[a.pos] = a
	var lines: PackedStringArray = []
	for y in m.height:
		var row := ""
		for x in m.width:
			var p := Vector2i(x, y)
			if p == rw.player.pos:
				row += "@"
			elif actor_map.has(p):
				var a: Actor = actor_map[p]
				row += a.glyph if a.awake else a.glyph.to_lower()
			else:
				var f := m.feature_at(p)
				if not f.is_empty():
					row += Ecology.glyph(f)
				elif not m.items_at(p).is_empty():
					row += "*"
				else:
					var t := m.get_tile(p)
					match t:
						Tiles.WALL: row += "#"
						Tiles.STAIRS_DOWN: row += ">"
						Tiles.STAIRS_UP: row += "<"
						Tiles.DOOR_SEALED: row += "+"
						Tiles.DOOR_OPEN: row += "'"
						Tiles.ASH_EMBER: row += "^"
						Tiles.RIME_ICE: row += "~"
						Tiles.MIASMA: row += "%"
						Tiles.SOLAR_GLARE: row += "!"
						Tiles.WATER_SHALLOW: row += "~"
						Tiles.SANCTUARY_FLOOR: row += "_"
						Tiles.IRON_GRATE: row += ":"
						Tiles.BRANCH_IN, Tiles.BRANCH_OUT: row += "O"
						_: row += "."
		lines.append(row)
	return "\n".join(lines)


func _show_replay() -> void:
	if _last_replay == null or _last_replay.commands.is_empty():
		return
	var col := _open_overlay("Omniscience Replay Viewer", Palette.FALSE_SUN)
	_overlay_close_cb = func() -> void:
		_stop_replay_timer()
		_show_end()
	var total := _last_replay.commands.size()
	_replay_step = clampi(_replay_step, 0, total)
	if _replay_world == null or _replay_step < _replay_step_idx or _replay_step_idx < 0:
		var res := Replay.replay_to_step(db, _last_replay, _replay_step)
		_replay_world = res.get("world", null)
		_replay_step_idx = int(res.get("step", 0))
		_replay_last_cmd = res.get("last_cmd", {})
		_replay_err = String(res.get("error", ""))
	else:
		_replay_err = ""
		while _replay_step_idx < _replay_step:
			var cmd: Dictionary = _last_replay.commands[_replay_step_idx]
			var act := String(cmd.get("a", ""))
			var args: Array = cmd.get("args", [])
			if not Replay.dispatch(_replay_world, act, args):
				_replay_err = "cmd %d (%s) failed at turn %d" % [_replay_step_idx, act, _replay_world.turns]
				break
			_replay_last_cmd = cmd
			_replay_step_idx += 1
		var cur_f := _replay_world.current_floor()
		if cur_f != null:
			cur_f.visible.fill(1)
	var rw: World = _replay_world
	if rw == null:
		col.add_child(_label("Unable to reconstruct replay: %s" % (_replay_err if _replay_err != "" else "unknown"), Palette.ALERT, 0.86))
		col.add_child(_btn("Back to Summary", func() -> void:
			_stop_replay_timer()
			_reset_replay_cache()
			_show_end()))
		return
	var lcmd: Dictionary = _replay_last_cmd
	var cmd_txt := "Start of run" if lcmd.is_empty() else ("%s %s" % [String(lcmd.get("a", "")), str(lcmd.get("args", []))])
	var hdr := "Step %d / %d  ·  Turn %d  ·  Depth %d (%s)  ·  HP %d/%d  ·  %s" % [
		_replay_step_idx, total, rw.turns, rw.depth,
		String(rw.current_floor_def().get("name", rw.floor_id)),
		rw.player.hp, rw.player.stat("max_hp"), cmd_txt,
	]
	col.add_child(_label(hdr, Palette.GOLD, 0.84))
	if not _replay_err.is_empty():
		col.add_child(_label("Replay error: %s" % _replay_err, Palette.ALERT, 0.8))
	elif _replay_step_idx == total and _last_replay_hash != "":
		var cur_h := Replay.world_hash(rw)
		var matched := cur_h == _last_replay_hash
		col.add_child(_label("SHA-256: %s" % ("verified bit-identical" if matched else "mismatch (live state differed, e.g. echo)"), Palette.GOOD if matched else Palette.FALSE_SUN, 0.78))
	var map_box := PanelContainer.new()
	map_box.add_theme_stylebox_override("panel", UiTheme.box(Color(Palette.VOID, 0.94), Palette.PANEL_EDGE, 4, 6, 1))
	var ml := _label(_render_replay_ascii(rw), Palette.TEXT, 0.56)
	UiTheme.style_mono_label(ml)
	ml.autowrap_mode = TextServer.AUTOWRAP_OFF
	var mscroll := ScrollContainer.new()
	_configure_scroll(mscroll, false)
	mscroll.custom_minimum_size = Vector2(0.0, 260.0)
	mscroll.add_child(ml)
	_enable_touch_scroll_passthrough(ml)
	map_box.add_child(mscroll)
	col.add_child(map_box)
	col.add_child(_label("Legend: @ you · Uppercase = awake foe · Lowercase = asleep · * loot · > / < stairs · : / | portcullis · / lever", Palette.TEXT_DIM, 0.74))
	var ctrl := HFlowContainer.new()
	ctrl.add_theme_constant_override("h_separation", 6)
	ctrl.add_theme_constant_override("v_separation", 6)
	var step_jump := func(next_s: int) -> void:
		_replay_playing = false
		_stop_replay_timer()
		_replay_step = clampi(next_s, 0, total)
		_show_replay()
	ctrl.add_child(_btn("|<", func() -> void: step_jump.call(0)))
	ctrl.add_child(_btn("-10", func() -> void: step_jump.call(_replay_step - 10)))
	ctrl.add_child(_btn("-1", func() -> void: step_jump.call(_replay_step - 1)))
	var play_btn := _btn("Pause" if _replay_playing else "Play", func() -> void:
		if _replay_playing:
			_stop_replay_timer()
			_show_replay()
		else:
			if _replay_step >= total:
				_replay_step = 0
			_replay_playing = true
			if _replay_timer == null:
				_replay_timer = Timer.new()
				_replay_timer.wait_time = 0.28
				_replay_timer.one_shot = false
				add_child(_replay_timer)
				_replay_timer.timeout.connect(func() -> void:
					if not _replay_playing or _last_replay == null or overlay == null or _replay_step >= _last_replay.commands.size():
						_stop_replay_timer()
						if _last_replay != null and overlay != null:
							_show_replay()
						return
					_replay_step += 1
					_show_replay())
			_replay_timer.start()
			_show_replay())
	ctrl.add_child(play_btn)
	ctrl.add_child(_btn("+1", func() -> void: step_jump.call(_replay_step + 1)))
	ctrl.add_child(_btn("+10", func() -> void: step_jump.call(_replay_step + 10)))
	ctrl.add_child(_btn(">|", func() -> void: step_jump.call(total)))
	col.add_child(ctrl)
	col.add_child(_btn("Back to Summary", func() -> void:
		_stop_replay_timer()
		_show_end()))
