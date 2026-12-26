class_name UiTheme
extends RefCounted
## Centralized occult-medieval UI styling & typography helpers for Abyssal Sovereign.
## Presentation-only: never modifies World, Rng, or saves.

const FONT_DISPLAY_PATH := "res://assets/fonts/Cinzel[wght].ttf"
const FONT_BODY_PATH := "res://assets/fonts/Alegreya[wght].ttf"
const FONT_BODY_ITALIC_PATH := "res://assets/fonts/Alegreya-Italic[wght].ttf"
const FONT_MONO_PATH := "res://assets/fonts/JetBrainsMono[wght].ttf"

static var _font_cache: Dictionary = {}


static func clear_font_cache() -> void:
	_font_cache.clear()


static func _load_font_file(path: String) -> Font:
	var ck := "file:" + path
	if _font_cache.has(ck):
		return _font_cache[ck] as Font
	var f: Font = null
	if ResourceLoader.exists(path):
		var res := ResourceLoader.load(path)
		if res is Font:
			f = res as Font
	_font_cache[ck] = f
	return f


static func _make_variation(key: String, path: String, weight: int, fallbacks: Array[Font] = []) -> Font:
	if _font_cache.has(key):
		return _font_cache[key] as Font
	var base := _load_font_file(path)
	if base == null:
		return ThemeDB.fallback_font
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_opentype = {"wght": weight}
	var fb: Array[Font] = []
	for item in fallbacks:
		if item != null and not fb.has(item):
			fb.append(item)
	if ThemeDB.fallback_font != null and not fb.has(ThemeDB.fallback_font):
		fb.append(ThemeDB.fallback_font)
	fv.fallbacks = fb
	_font_cache[key] = fv
	return fv


static func font_mono() -> Font:
	return _make_variation("mono_400", FONT_MONO_PATH, 450, [])


static func font_mono_bold() -> Font:
	return _make_variation("mono_700", FONT_MONO_PATH, 700, [])


static func font_display() -> Font:
	return _make_variation("display_600", FONT_DISPLAY_PATH, 650, [font_mono()])


static func font_body() -> Font:
	return _make_variation("body_400", FONT_BODY_PATH, 450, [font_mono()])


static func font_body_bold() -> Font:
	return _make_variation("body_700", FONT_BODY_PATH, 700, [font_mono_bold()])


static func font_body_italic() -> Font:
	return _make_variation("body_italic_400", FONT_BODY_ITALIC_PATH, 450, [font_mono()])


static func style_title_label(lbl: Label, font_px: int = -1) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_override("font", font_display())
	if font_px > 0:
		lbl.add_theme_font_size_override("font_size", font_px)


static func style_mono_label(lbl: Label, font_px: int = -1, bold: bool = false) -> void:
	if lbl == null:
		return
	lbl.add_theme_font_override("font", font_mono_bold() if bold else font_mono())
	if font_px > 0:
		lbl.add_theme_font_size_override("font_size", font_px)


static func attach_keycap(btn: Button, key_text: String, font_px: int = 11) -> void:
	if btn == null or key_text == "":
		return
	var cap_px := clampi(font_px, 10, 14)
	var min_cap_w := float(maxi(20, key_text.length() * (cap_px - 3) + 10))
	for name_state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var sb := btn.get_theme_stylebox(name_state)
		if sb is StyleBoxFlat:
			var dup := (sb as StyleBoxFlat).duplicate() as StyleBoxFlat
			dup.content_margin_right = maxf(dup.content_margin_right, min_cap_w + 8.0)
			dup.content_margin_left = maxf(dup.content_margin_left, 6.0)
			btn.add_theme_stylebox_override(name_state, dup)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var old := btn.get_node_or_null("KeycapBadge")
	if old != null:
		old.queue_free()
	var cap := Label.new()
	cap.name = "KeycapBadge"
	cap.text = key_text
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap.add_theme_font_override("font", font_mono_bold())
	cap.add_theme_font_size_override("font_size", cap_px)
	cap.add_theme_color_override("font_color", Palette.GOLD)
	cap.add_theme_stylebox_override("normal", box(Color(Palette.VOID, 0.92), Color(Palette.GOLD, 0.45), 3, 3, 1, false))
	cap.anchor_left = 1.0
	cap.anchor_right = 1.0
	cap.anchor_top = 0.5
	cap.anchor_bottom = 0.5
	cap.offset_left = -(min_cap_w + 5.0)
	cap.offset_right = -5.0
	cap.offset_top = -float(cap_px + 4) * 0.5
	cap.offset_bottom = float(cap_px + 4) * 0.5
	btn.add_child(cap)


static func box(bg: Color, edge: Color, pad: int = 8, radius: int = 5, border: int = 2, shadow: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(border)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	if shadow:
		s.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
		s.shadow_size = 4
		s.shadow_offset = Vector2(0, 2)
	return s


static func build_theme(settings: GameSettings, base_font_px: int) -> Theme:
	var t := Theme.new()
	t.default_font = font_body()
	t.default_font_size = base_font_px
	var scale := settings.text_scale() if settings != null else 1.0
	var hc := settings.high_contrast if settings != null else false
	var pad := int(8 * scale)
	var edge_col := Palette.RECORD if hc else Palette.PANEL_EDGE
	var panel_bg := Color("#1a141d") if hc else Palette.PANEL
	var normal := box(panel_bg, edge_col, pad, 5, 2, false)
	var hover := box(panel_bg.lightened(0.1), Palette.GOLD, pad, 5, 2, false)
	var pressed := box(Palette.PORPHYRY_LIGHT, Palette.FALSE_SUN, pad, 5, 2, false)
	var focus := box(Color(0, 0, 0, 0), Palette.FALSE_SUN, pad, 5, 2, false)
	for state in ["normal", "disabled"]:
		t.set_stylebox(state, "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("hover_pressed", "Button", pressed)
	t.set_stylebox("focus", "Button", focus)
	t.set_color("font_color", "Button", Palette.TEXT)
	t.set_color("font_hover_color", "Button", Palette.FALSE_SUN)
	t.set_color("font_pressed_color", "Button", Palette.FALSE_SUN)
	t.set_color("font_disabled_color", "Button", Palette.TEXT_DIM.darkened(0.3))
	t.set_color("font_color", "Label", Palette.TEXT)
	t.set_color("default_color", "RichTextLabel", Palette.TEXT)
	t.set_font("normal_font", "RichTextLabel", font_body())
	t.set_font("bold_font", "RichTextLabel", font_body_bold())
	t.set_font("italics_font", "RichTextLabel", font_body_italic())
	t.set_font("mono_font", "RichTextLabel", font_mono())
	t.set_stylebox("panel", "PanelContainer", box(panel_bg, edge_col, pad, 5, 2, true))
	t.set_stylebox("normal", "LineEdit", box(Palette.VOID, edge_col, pad, 4, 2, false))
	t.set_stylebox("focus", "LineEdit", box(Palette.VOID, Palette.FALSE_SUN, pad, 4, 2, false))
	t.set_color("font_color", "LineEdit", Palette.TEXT)
	t.set_stylebox("background", "ProgressBar", box(Palette.VOID, edge_col, 0, 2, 1, false))
	t.set_stylebox("fill", "ProgressBar", box(Palette.GOLD, Palette.GOLD, 0, 2, 0, false))
	t.set_stylebox("panel", "TooltipPanel", box(Color("#120d16"), Palette.GOLD, 8, 5, 2, true))
	t.set_color("font_color", "TooltipLabel", Palette.TEXT)
	t.set_font("font", "TooltipLabel", font_body())
	t.set_font_size("font_size", "TooltipLabel", maxi(13, int(round(base_font_px * 0.85))))
	var sep := StyleBoxLine.new()
	sep.color = Color(edge_col, 0.7)
	sep.thickness = 1
	t.set_stylebox("separator", "HSeparator", sep)
	_apply_scrollbar_theme(t, settings != null and settings.touch_controls, edge_col)
	return t


static func _apply_scrollbar_theme(t: Theme, touch_ui: bool, edge_col: Color) -> void:
	var empty := StyleBoxEmpty.new()
	for bar_type: String in ["VScrollBar", "HScrollBar"]:
		var vertical: bool = bar_type == "VScrollBar"
		var track: StyleBox
		var grab_states: Dictionary
		if touch_ui:
			track = empty
			grab_states = {
				"grabber": Color(Palette.GOLD, 0.35),
				"grabber_highlight": Color(Palette.GOLD, 0.55),
				"grabber_pressed": Color(Palette.GOLD, 0.55),
			}
		else:
			var dt := StyleBoxFlat.new()
			dt.bg_color = Color(Palette.VOID, 0.72)
			dt.border_color = Color(edge_col, 0.5)
			dt.set_border_width_all(1)
			dt.set_corner_radius_all(4)
			dt.set_content_margin_all(0)
			if vertical:
				dt.content_margin_left = 4.0
				dt.content_margin_right = 4.0
			else:
				dt.content_margin_top = 4.0
				dt.content_margin_bottom = 4.0
			track = dt
			grab_states = {
				"grabber": edge_col.lightened(0.18),
				"grabber_highlight": Palette.GOLD,
				"grabber_pressed": Palette.FALSE_SUN,
			}
		t.set_stylebox("scroll", bar_type, track)
		t.set_stylebox("scroll_focus", bar_type, track)
		for state_name: String in grab_states.keys():
			var gb := StyleBoxFlat.new()
			gb.bg_color = grab_states[state_name]
			var rad: int = 2 if touch_ui else 4
			var margin: float = 2.0 if touch_ui else 4.0
			gb.set_corner_radius_all(rad)
			gb.set_content_margin_all(0)
			if vertical:
				gb.content_margin_left = margin
				gb.content_margin_right = margin
			else:
				gb.content_margin_top = margin
				gb.content_margin_bottom = margin
			t.set_stylebox(state_name, bar_type, gb)
		for step_state: String in ["increment", "increment_highlight", "increment_pressed", "decrement", "decrement_highlight", "decrement_pressed"]:
			t.set_stylebox(step_state, bar_type, empty)


static func style_primary_button(b: Button, settings: GameSettings) -> void:
	if b == null:
		return
	var scale := settings.text_scale() if settings != null else 1.0
	var hc := settings.high_contrast if settings != null else false
	var pad := int(8 * scale)
	var edge := Palette.FALSE_SUN if hc else Palette.GOLD
	var bg := Palette.PORPHYRY.lightened(0.08) if hc else Palette.PORPHYRY
	b.add_theme_stylebox_override("normal", box(bg, edge, pad, 5, 2, true))
	b.add_theme_stylebox_override("hover", box(Palette.PORPHYRY_LIGHT, Palette.FALSE_SUN, pad, 5, 2, true))
	b.add_theme_stylebox_override("pressed", box(Palette.PORPHYRY_LIGHT.lightened(0.08), Palette.FALSE_SUN, pad, 5, 2, false))
	b.add_theme_stylebox_override("hover_pressed", box(Palette.PORPHYRY_LIGHT.lightened(0.08), Palette.FALSE_SUN, pad, 5, 2, false))
	b.add_theme_color_override("font_color", Palette.IVORY)
	b.add_theme_color_override("font_hover_color", Palette.FALSE_SUN)


static func style_card(p: PanelContainer, settings: GameSettings, accent: Color = Palette.PANEL_EDGE, pad: int = 8) -> void:
	if p == null:
		return
	var hc := settings.high_contrast if settings != null else false
	var bg := Color("#1a141d") if hc else Color(Palette.PANEL, 0.96)
	var edge := Palette.RECORD if (hc and accent == Palette.PANEL_EDGE) else accent
	p.add_theme_stylebox_override("panel", box(bg, edge, pad, 5, 1 if accent == Palette.PANEL_EDGE else 2, true))


static func make_section_header(title: String, color: Color, font_px: int, icon: TextureRect = null) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	if icon != null:
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
	var lbl := Label.new()
	lbl.text = title
	lbl.add_theme_font_override("font", font_display())
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", font_px)
	row.add_child(lbl)
	var rule := ColorRect.new()
	rule.color = Color(color, 0.35)
	rule.custom_minimum_size = Vector2(16.0, 1.0)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(rule)
	return row


static func make_status_pill(icon: TextureRect, label_txt: String, col: Color, tooltip: String, font_px: int) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.tooltip_text = tooltip
	pill.mouse_filter = Control.MOUSE_FILTER_PASS
	pill.add_theme_stylebox_override("panel", box(Color(Palette.VOID, 0.88), Color(col, 0.72), 4, 4, 1, false))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	if icon != null:
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(icon)
	var lbl := Label.new()
	lbl.text = label_txt
	lbl.add_theme_color_override("font_color", col.lerp(Palette.TEXT, 0.35))
	lbl.add_theme_font_size_override("font_size", maxi(11, font_px))
	hb.add_child(lbl)
	pill.add_child(hb)
	return pill
