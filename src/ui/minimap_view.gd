class_name MinimapView
extends Control
## Interactive tactical minimap & full-floor Dungeon Map canvas.
## Supports docked sidebar mode, expanded modal map mode, hover inspection,
## and click-to-travel without ever modifying World or Rng.

signal tile_tapped(pos: Vector2i)
signal tile_hovered(pos: Vector2i)
signal expand_requested()

var world: World
var color_mode: int = 0
var high_contrast: bool = false
var expanded: bool = false
var hover_tile := Vector2i(-1, -1)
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
	mouse_exited.connect(func() -> void:
		if hover_tile != Vector2i(-1, -1):
			hover_tile = Vector2i(-1, -1)
			tile_hovered.emit(hover_tile)
			queue_redraw())


func _tile_at_local(pos: Vector2) -> Vector2i:
	if world == null or _cell <= 0.0:
		return Vector2i(-1, -1)
	var m := world.current_floor()
	if m == null:
		return Vector2i(-1, -1)
	var tx := int(floorf((pos.x - _origin.x) / _cell))
	var ty := int(floorf((pos.y - _origin.y) / _cell))
	var p := Vector2i(tx, ty)
	return p if m.in_bounds(p) else Vector2i(-1, -1)


func _gui_input(event: InputEvent) -> void:
	if world == null:
		return
	var m := world.current_floor()
	if m == null:
		return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		var p := _tile_at_local(mm.position)
		if p != hover_tile:
			hover_tile = p
			tile_hovered.emit(hover_tile)
			if expanded:
				queue_redraw()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed and not expanded:
			expand_requested.emit()
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var p := _tile_at_local(mb.position)
			if p != Vector2i(-1, -1) and m.is_explored(p) and m.is_walkable(p):
				tile_tapped.emit(p)
				accept_event()


## Discovered points of interest on the current floor (stairs, portals, shrines, NPCs).
static func points_of_interest(w: World) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if w == null:
		return out
	var m := w.current_floor()
	if m == null:
		return out
	if m.in_bounds(m.down_pos) and m.is_explored(m.down_pos):
		out.append({"label": "Stairs Down (>)", "pos": m.down_pos, "kind": "stairs_down", "color": Palette.FALSE_SUN})
	if m.in_bounds(m.up_pos) and m.is_explored(m.up_pos):
		out.append({"label": "Stairs Up (<)", "pos": m.up_pos, "kind": "stairs_up", "color": Palette.RECORD})
	for pt in m.portals:
		var pp := Vector2i(int(pt.get("x", -1)), int(pt.get("y", -1)))
		if m.in_bounds(pp) and m.is_explored(pp):
			out.append({
				"label": "Passage: %s" % String(pt.get("label", pt.get("target", "Branch"))),
				"pos": pp,
				"kind": "portal",
				"color": Palette.GOOD,
			})
	for feat in m.features:
		var fp := Vector2i(int(feat.get("x", -1)), int(feat.get("y", -1)))
		if not m.in_bounds(fp) or not m.is_explored(fp):
			continue
		if bool(feat.get("hidden", false)) or bool(feat.get("used", false)):
			continue
		var fk := String(feat.get("kind", ""))
		if fk == "npc":
			if m.is_visible(fp):
				var nid := String(feat.get("sub", ""))
				var nname := String(w.db.get_def("npcs", nid).get("name", nid)) if (w.db != null and w.db.has("npcs", nid)) else nid
				out.append({"label": "NPC: %s" % nname, "pos": fp, "kind": "npc", "color": Palette.GOOD})
		elif Ecology.is_interactive(feat):
			out.append({"label": Ecology.label(feat), "pos": fp, "kind": fk, "color": Palette.GOLD})
	return out


func _draw_glyph(p: Vector2i, ch: String, col: Color, ox: float, oy: float) -> void:
	if not expanded or _cell < 8.0 or _font == null:
		return
	var gpx := clampi(int(_cell * 0.85), 8, 13)
	var pos := Vector2(ox + float(p.x) * _cell, oy + float(p.y) * _cell + _cell * 0.82)
	draw_string(_font, pos, ch, HORIZONTAL_ALIGNMENT_CENTER, _cell, gpx, col)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.VOID, 0.96 if expanded else 0.94))
	var edge := Palette.RECORD if high_contrast else Color(Palette.GOLD, 0.65 if expanded else 0.55)
	draw_rect(Rect2(Vector2.ZERO, size), edge, false, 1.0)
	if world == null:
		return
	var m := world.current_floor()
	if m == null or m.width <= 0 or m.height <= 0:
		return
	var pad_x := 14.0 if expanded else 10.0
	var footer_h := 22.0 if expanded else 16.0
	var avail_w := maxf(24.0, size.x - pad_x)
	var avail_h := maxf(24.0, size.y - footer_h - 6.0)
	_cell = clampf(minf(avail_w / float(m.width), avail_h / float(m.height)), 3.0 if expanded else 1.5, 14.0 if expanded else 4.0)
	var mw := float(m.width) * _cell
	var mh := float(m.height) * _cell
	var ox := floorf((size.x - mw) * 0.5)
	var oy := floorf((size.y - footer_h - mh) * 0.5) + 2.0
	_origin = Vector2(ox, oy)

	var wall_col := Color(Palette.PANEL_EDGE, 0.90)
	var floor_mem := Color(Palette.PORPHYRY_LIGHT, 0.80)
	var floor_vis := Palette.IRON.lightened(0.20)
	var water_col: Color = Palette.TILE_COLOR.get(Tiles.WATER_SHALLOW, Color("#5e7a99"))
	var sanc_col: Color = Palette.TILE_COLOR.get(Tiles.SANCTUARY_FLOOR, Color("#6e8b82"))
	var stairs_col := Palette.color_for_mode(Palette.FALSE_SUN, "gold", color_mode, high_contrast)
	var branch_col := Palette.color_for_mode(Palette.GOOD, "good", color_mode, high_contrast)
	var haz_col := Palette.color_for_mode(Color("#ff7a33"), "danger", color_mode, high_contrast)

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
			elif Tiles.is_hazard(t):
				c = haz_col if m.is_visible(p) else haz_col.darkened(0.35)
			elif t == Tiles.WATER_SHALLOW:
				c = water_col if m.is_visible(p) else Color(water_col, 0.65)
			elif t == Tiles.SANCTUARY_FLOOR:
				c = sanc_col if m.is_visible(p) else Color(sanc_col, 0.68)
			elif t != Tiles.WALL:
				c = floor_vis if m.is_visible(p) else floor_mem
			draw_rect(Rect2(ox + float(x) * _cell, oy + float(y) * _cell, _cell, _cell), c)
			if t == Tiles.STAIRS_DOWN:
				_draw_glyph(p, ">", Palette.VOID, ox, oy)
			elif t == Tiles.STAIRS_UP:
				_draw_glyph(p, "<", Palette.VOID, ox, oy)
			elif t == Tiles.BRANCH_IN or t == Tiles.BRANCH_OUT:
				_draw_glyph(p, "◇", Palette.VOID, ox, oy)
			elif t == Tiles.DOOR_SEALED:
				_draw_glyph(p, "+", Palette.IVORY, ox, oy)

	for it in m.items:
		if not m.in_bounds(it.pos) or not m.is_explored(it.pos):
			continue
		var ir := Rect2(ox + float(it.pos.x) * _cell + _cell * 0.2, oy + float(it.pos.y) * _cell + _cell * 0.2, maxf(1.5, _cell * 0.6), maxf(1.5, _cell * 0.6))
		draw_rect(ir, Palette.RECORD)
		_draw_glyph(it.pos, "•", Palette.IVORY, ox, oy)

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
				_draw_glyph(fp, "◆", Palette.VOID, ox, oy)
		elif Ecology.is_interactive(feat):
			draw_rect(Rect2(ox + float(fp.x) * _cell, oy + float(fp.y) * _cell, _cell, _cell), feat_col)
			_draw_glyph(fp, "✦", Palette.VOID, ox, oy)

	var foe_col := Palette.color_for_mode(Palette.ALERT, "hostile", color_mode, high_contrast)
	for a in m.actors:
		if a.is_alive() and not a.is_player and m.is_visible(a.pos):
			var big := a.tags.has("boss") or a.is_elite
			if big and expanded:
				draw_rect(Rect2(ox + float(a.pos.x) * _cell - 1.0, oy + float(a.pos.y) * _cell - 1.0, _cell + 2.0, _cell + 2.0), Palette.FALSE_SUN)
			draw_rect(Rect2(ox + float(a.pos.x) * _cell, oy + float(a.pos.y) * _cell, _cell, _cell), foe_col)
			_draw_glyph(a.pos, "B" if a.tags.has("boss") else "●", Palette.IVORY, ox, oy)

	var pp := world.player.pos
	draw_rect(Rect2(ox + float(pp.x) * _cell - 1.0, oy + float(pp.y) * _cell - 1.0, _cell + 2.0, _cell + 2.0), Palette.LUX)
	draw_rect(Rect2(ox + float(pp.x) * _cell, oy + float(pp.y) * _cell, maxf(1.5, _cell), maxf(1.5, _cell)), Palette.IVORY)
	_draw_glyph(pp, "@", Palette.VOID, ox, oy)

	if expanded and m.in_bounds(hover_tile):
		draw_rect(Rect2(ox + float(hover_tile.x) * _cell - 1.0, oy + float(hover_tile.y) * _cell - 1.0, _cell + 2.0, _cell + 2.0), Palette.FALSE_SUN, false, 1.5)

	var pct := clampi(int(round(100.0 * float(explored_cnt) / float(maxi(1, open_cnt)))), 0, 100)
	var txt := "%d%% explored · %dx%d floor" % [pct, m.width, m.height] if expanded else "%d%% explored" % pct
	var fs := 12 if expanded else 10
	draw_string(_font, Vector2(8.0, size.y - 5.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Palette.TEXT_DIM)
