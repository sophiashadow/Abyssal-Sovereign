class_name TooltipLayer
extends CanvasLayer
## Custom occult-ledger tooltip overlay for Abyssal Sovereign.
## Clamps cleanly to viewport, supports hover delay and keyboard/focus sync,
## and clears native Godot tooltips to avoid double popups.

var delay_sec: float = 0.16

var _card: PanelContainer
var _title_lbl: Label
var _key_pill: Label
var _body_lbl: Label
var _meta_lbl: Label
var _active_ctrl: Control = null
var _active_provider: Variant = null
var _hover_elapsed: float = 0.0
var _pending: bool = false
var _last_mouse := Vector2.ZERO
var _last_shown_hash: int = 0


func _ready() -> void:
	layer = 120
	_card = PanelContainer.new()
	_card.visible = false
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.z_index = 200
	_card.add_theme_stylebox_override("panel", UiTheme.box(Color("#120d16", 0.97), Palette.GOLD, 10, 6, 2, true))

	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 4)
	_card.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_theme_constant_override("separation", 8)
	_title_lbl = Label.new()
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_override("font", UiTheme.font_display())
	_title_lbl.add_theme_font_size_override("font_size", 15)
	_title_lbl.add_theme_color_override("font_color", Palette.FALSE_SUN)
	hdr.add_child(_title_lbl)

	_key_pill = Label.new()
	_key_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_key_pill.add_theme_font_override("font", UiTheme.font_mono_bold())
	_key_pill.add_theme_font_size_override("font_size", 12)
	_key_pill.add_theme_color_override("font_color", Palette.GOLD)
	_key_pill.add_theme_stylebox_override("normal", UiTheme.box(Color(Palette.VOID, 0.95), Color(Palette.GOLD, 0.55), 4, 3, 1, false))
	_key_pill.visible = false
	hdr.add_child(_key_pill)
	vb.add_child(hdr)

	_body_lbl = Label.new()
	_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.custom_minimum_size.x = 220.0
	_body_lbl.add_theme_font_override("font", UiTheme.font_body())
	_body_lbl.add_theme_font_size_override("font_size", 14)
	_body_lbl.add_theme_color_override("font_color", Palette.TEXT)
	vb.add_child(_body_lbl)

	_meta_lbl = Label.new()
	_meta_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_meta_lbl.custom_minimum_size.x = 220.0
	_meta_lbl.add_theme_font_override("font", UiTheme.font_body_italic())
	_meta_lbl.add_theme_font_size_override("font_size", 13)
	_meta_lbl.add_theme_color_override("font_color", Palette.TEXT_DIM)
	_meta_lbl.visible = false
	vb.add_child(_meta_lbl)

	add_child(_card)


func bind(ctrl: Control, provider: Variant, focus_cb: Callable = Callable()) -> void:
	if ctrl == null or not is_instance_valid(ctrl):
		return
	ctrl.tooltip_text = ""
	if ctrl.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
	ctrl.mouse_entered.connect(func() -> void:
		if not is_instance_valid(ctrl):
			return
		_active_ctrl = ctrl
		_active_provider = provider
		_hover_elapsed = 0.0
		_pending = true
		_last_mouse = ctrl.get_viewport().get_mouse_position() if ctrl.get_viewport() != null else Vector2.ZERO
		if focus_cb.is_valid():
			focus_cb.call(_eval(provider)))
	ctrl.mouse_exited.connect(func() -> void:
		if _active_ctrl == ctrl:
			hide_now())
	ctrl.tree_exiting.connect(func() -> void:
		if _active_ctrl == ctrl:
			hide_now())
	if focus_cb.is_valid():
		ctrl.focus_entered.connect(func() -> void:
			focus_cb.call(_eval(provider)))


func hide_now() -> void:
	_active_ctrl = null
	_active_provider = null
	_pending = false
	_hover_elapsed = 0.0
	_last_shown_hash = 0
	if _card != null and is_instance_valid(_card):
		_card.visible = false


func show_immediate(info: Dictionary, screen_pos: Vector2) -> void:
	if info.is_empty():
		hide_now()
		return
	_active_ctrl = null
	_active_provider = null
	_pending = false
	_last_mouse = screen_pos
	_apply_info(info)
	_position_card(screen_pos)


func _eval(provider: Variant) -> Dictionary:
	if provider is Callable:
		var fn := provider as Callable
		if fn.is_valid():
			var res: Variant = fn.call()
			return res as Dictionary if res is Dictionary else {}
		return {}
	if provider is Dictionary:
		return provider as Dictionary
	return {}


func _process(delta: float) -> void:
	if _active_ctrl != null:
		if not is_instance_valid(_active_ctrl) or not _active_ctrl.is_visible_in_tree():
			hide_now()
			return
		var vp := _active_ctrl.get_viewport()
		if vp != null:
			_last_mouse = vp.get_mouse_position()
	if _pending:
		_hover_elapsed += delta
		if _hover_elapsed >= delay_sec:
			_pending = false
			var info := _eval(_active_provider)
			if info.is_empty():
				hide_now()
				return
			_apply_info(info)
			_position_card(_last_mouse)
	elif _card != null and _card.visible and _active_ctrl != null:
		_position_card(_last_mouse)


func _apply_info(info: Dictionary) -> void:
	if _card == null or not is_instance_valid(_card):
		return
	var title := String(info.get("title", ""))
	var key := String(info.get("key", ""))
	var body := String(info.get("body", ""))
	var meta := String(info.get("meta", ""))
	var accent: Color = info.get("accent", Palette.GOLD)
	var h := hash(title + "|" + key + "|" + body + "|" + meta)
	if h != _last_shown_hash:
		_last_shown_hash = h
		_title_lbl.text = title
		_title_lbl.add_theme_color_override("font_color", accent.lerp(Palette.IVORY, 0.2))
		_key_pill.text = key
		_key_pill.visible = key != ""
		_body_lbl.text = body
		_body_lbl.visible = body != ""
		_meta_lbl.text = meta
		_meta_lbl.visible = meta != ""
		_card.add_theme_stylebox_override("panel", UiTheme.box(Color("#120d16", 0.97), accent.lerp(Palette.GOLD, 0.4), 10, 6, 2, true))
		_card.reset_size()
	_card.visible = true


func _position_card(cursor: Vector2) -> void:
	if _card == null or not is_instance_valid(_card):
		return
	var vp_rect := get_viewport().get_visible_rect()
	var max_w := minf(340.0, maxf(200.0, vp_rect.size.x - 24.0))
	_body_lbl.custom_minimum_size.x = minf(280.0, max_w - 24.0)
	_meta_lbl.custom_minimum_size.x = minf(280.0, max_w - 24.0)
	_card.custom_minimum_size = Vector2.ZERO
	_card.size = Vector2(max_w, 0.0)
	var csz := _card.get_combined_minimum_size()
	csz.x = clampf(csz.x, 180.0, max_w)
	var pos := cursor + Vector2(16.0, 18.0)
	if pos.x + csz.x > vp_rect.size.x - 10.0:
		pos.x = cursor.x - csz.x - 14.0
	if pos.y + csz.y > vp_rect.size.y - 10.0:
		pos.y = cursor.y - csz.y - 14.0
	pos.x = clampf(pos.x, 10.0, maxf(10.0, vp_rect.size.x - csz.x - 10.0))
	pos.y = clampf(pos.y, 10.0, maxf(10.0, vp_rect.size.y - csz.y - 10.0))
	_card.position = pos
	_card.size = csz
