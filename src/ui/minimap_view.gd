class_name MinimapView
extends Control
## Docked tactical minimap widget for desktop sidebar (keeps map viewport unobstructed).
## Clicking an explored floor tile starts tap-to-travel; presentation-only.

signal tile_tapped(pos: Vector2i)

var world: World
var color_mode: int = 0
var high_contrast: bool = false
var _font: Font
var _cell: float = 2.0
var _origin := Vector2.ZERO


func _ready() -> void:
	_font = UiTheme.font_mono()
	if _font == null:
		_font = ThemeDB.fallback_font
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE


func _gui_input(event: InputEvent) -> void:
	if world == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var m := world.current_floor()
			if m == null or _cell <= 0.0:
				return
			var tx := int(floorf((mb.position.x - _origin.x) / _cell))
			var ty := int(floorf((mb.position.y - _origin.y) / _cell))
			var p := Vector2i(tx, ty)
			if m.in_bounds(p) and m.is_explored(p) and m.is_walkable(p):
				tile_tapped.emit(p)
				accept_event()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.VOID, 0.94))
	var edge := Palette.RECORD if high_contrast else Color(Palette.GOLD, 0.55)
	draw_rect(Rect2(Vector2.ZERO, size), edge, false, 1.0)
	if world == null:
		return
	var m := world.current_floor()
	if m == null or m.width <= 0 or m.height <= 0:
		return
	var avail_w := maxf(24.0, size.x - 10.0)
	var avail_h := maxf(24.0, size.y - 20.0)
	_cell = clampf(minf(avail_w / float(m.width), avail_h / float(m.height)), 1.5, 4.0)
	var mw := float(m.width) * _cell
	var mh := float(m.height) * _cell
	var ox := floorf((size.x - mw) * 0.5)
	var oy := floorf((size.y - 14.0 - mh) * 0.5) + 2.0
	_origin = Vector2(ox, oy)
	var wall_col := Color(Palette.PANEL_EDGE, 0.85)
	var floor_mem := Color(Palette.PORPHYRY_LIGHT, 0.80)
	var floor_vis := Palette.IRON.lightened(0.18)
	var stairs_col := Palette.color_for_mode(Palette.FALSE_SUN, "gold", color_mode, high_contrast)
	var branch_col := Palette.color_for_mode(Palette.GOOD, "good", color_mode, high_contrast)
	var explored_cnt := 0
	var open_cnt := 0
	for y in m.height:
		for x in m.width:
			var p := Vector2i(x, y)
			var t := m.get_tile(p)
			if t != Tiles.WALL:
				open_cnt += 1
			if not m.is_explored(p):
				continue
			if t != Tiles.WALL:
				explored_cnt += 1
			var c := wall_col
			if t == Tiles.STAIRS_DOWN or t == Tiles.STAIRS_UP:
				c = stairs_col
			elif t == Tiles.BRANCH_IN or t == Tiles.BRANCH_OUT or t == Tiles.DOOR_OPEN:
				c = branch_col
			elif t == Tiles.DOOR_SEALED:
				c = Palette.LUX
			elif t != Tiles.WALL:
				c = floor_vis if m.is_visible(p) else floor_mem
			draw_rect(Rect2(ox + float(x) * _cell, oy + float(y) * _cell, _cell, _cell), c)
	var feat_col := Palette.color_for_mode(Palette.GOLD, "gold", color_mode, high_contrast)
	var npc_col := Palette.color_for_mode(Palette.GOOD, "friendly", color_mode, high_contrast)
	for feat in m.features:
		var fp := Vector2i(int(feat.get("x", -1)), int(feat.get("y", -1)))
		if not m.in_bounds(fp) or not m.is_explored(fp):
			continue
		if bool(feat.get("hidden", false)) or bool(feat.get("used", false)):
			continue
		var fk := String(feat.get("kind", ""))
		if fk == "npc":
			if m.is_visible(fp):
				draw_rect(Rect2(ox + float(fp.x) * _cell, oy + float(fp.y) * _cell, _cell, _cell), npc_col)
		elif Ecology.is_interactive(feat):
			draw_rect(Rect2(ox + float(fp.x) * _cell, oy + float(fp.y) * _cell, _cell, _cell), feat_col)
	var foe_col := Palette.color_for_mode(Palette.ALERT, "hostile", color_mode, high_contrast)
	for a in m.actors:
		if a.is_alive() and not a.is_player and m.is_visible(a.pos):
			draw_rect(Rect2(ox + float(a.pos.x) * _cell, oy + float(a.pos.y) * _cell, _cell, _cell), foe_col)
	var pp := world.player.pos
	draw_rect(Rect2(ox + float(pp.x) * _cell - 0.5, oy + float(pp.y) * _cell - 0.5, _cell + 1.0, _cell + 1.0), Palette.LUX)
	draw_rect(Rect2(ox + float(pp.x) * _cell, oy + float(pp.y) * _cell, maxf(1.0, _cell - 0.5), maxf(1.0, _cell - 0.5)), Palette.IVORY)
	var pct := clampi(int(round(100.0 * float(explored_cnt) / float(maxi(1, open_cnt)))), 0, 100)
	var txt := "%d%% explored" % pct
	draw_string(_font, Vector2(6.0, size.y - 4.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Palette.TEXT_DIM)
