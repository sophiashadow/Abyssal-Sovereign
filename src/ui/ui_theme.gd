class_name UiTheme
extends RefCounted
## Centralized occult-medieval UI styling helpers for Abyssal Sovereign.
## Presentation-only: never modifies World, Rng, or saves.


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
	t.set_stylebox("panel", "PanelContainer", box(panel_bg, edge_col, pad, 5, 2, true))
	t.set_stylebox("normal", "LineEdit", box(Palette.VOID, edge_col, pad, 4, 2, false))
	t.set_stylebox("focus", "LineEdit", box(Palette.VOID, Palette.FALSE_SUN, pad, 4, 2, false))
	t.set_color("font_color", "LineEdit", Palette.TEXT)
	t.set_stylebox("background", "ProgressBar", box(Palette.VOID, edge_col, 0, 2, 1, false))
	t.set_stylebox("fill", "ProgressBar", box(Palette.GOLD, Palette.GOLD, 0, 2, 0, false))
	var sep := StyleBoxLine.new()
	sep.color = Color(edge_col, 0.7)
	sep.thickness = 1
	t.set_stylebox("separator", "HSeparator", sep)
	return t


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
	b.add_theme_stylebox_override("pressed", box(Palette.PORPHYRY_LIGHT.lightened(0.08), Palette.LUX, pad, 5, 2, false))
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
