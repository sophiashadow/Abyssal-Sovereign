class_name MapView
extends Control
## Dual-mode floor renderer ("tiles" or "glyph"), centred on the player, and
## input adapter turning taps/clicks into map coordinates. Short tap = tile_tapped;
## long press or right click = tile_inspected; scroll wheel = camera zoom.
## Presentation-only: never modifies World, Rng, or saves.

signal tile_tapped(pos: Vector2i)
signal tile_inspected(pos: Vector2i)
signal tile_hovered(pos: Vector2i)
signal zoom_changed(new_zoom: float)

const LONG_PRESS_SEC := 0.45

var world: World
var registry: AssetRegistry
var tile_px: int = 32
var render_mode: String = "tiles" ## "tiles" or "glyph"
var integer_scale: bool = true
var camera_zoom: float = 1.0
var decorative_lighting: bool = true
var minimap_enabled: bool = true
var minimap_on_canvas: bool = true
var color_mode: int = 0
var high_contrast: bool = false
## Highlighted tile (look mode, travel target); (-1, -1) for none.
var marker := Vector2i(-1, -1)
## Secondary highlight (e.g. hovering a foe in the sidebar Threats roster).
var highlight_tile := Vector2i(-1, -1)
var aim_path: Array[Vector2i] = []
var vfx := VfxLayer.new()
var _event_serial: int = 0
var _font: Font
var _press_at := -1.0
var _press_pos := Vector2.ZERO
var _hover_tile := Vector2i(-1, -1)
var _minimap_rect := Rect2()
var _draw_items: Dictionary = {}
var _draw_actors: Dictionary = {}
var _glow_tex: ImageTexture
var _vignette_tex: ImageTexture
var _ambient_time: float = 0.0
var _glow_queue: Array[Dictionary] = []
var _motes: Array[Dictionary] = []


func _ready() -> void:
	_font = UiTheme.font_mono()
	if _font == null:
		_font = ThemeDB.fallback_font
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ensure_light_textures()
	_init_motes()


func _ensure_light_textures() -> void:
	if _glow_tex == null:
		const SZ := 128
		var img := Image.create(SZ, SZ, false, Image.FORMAT_RGBA8)
		var ctr := float(SZ - 1) * 0.5
		for y in SZ:
			for x in SZ:
				var dx := (float(x) - ctr) / ctr
				var dy := (float(y) - ctr) / ctr
				var d := sqrt(dx * dx + dy * dy)
				var a := 0.0
				if d < 1.0:
					var t := 1.0 - d
					a = t * t * (3.0 - 2.0 * t) * t
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_glow_tex = ImageTexture.create_from_image(img)
	if _vignette_tex == null:
		const VSZ := 128
		var vimg := Image.create(VSZ, VSZ, false, Image.FORMAT_RGBA8)
		var vctr := float(VSZ - 1) * 0.5
		for y in VSZ:
			for x in VSZ:
				var nx := (float(x) - vctr) / vctr
				var ny := (float(y) - vctr) / vctr
				var d := sqrt(nx * nx * 0.82 + ny * ny * 0.92)
				var edge := clampf((d - 0.52) / 0.62, 0.0, 1.0)
				var a := edge * edge * 0.72
				vimg.set_pixel(x, y, Color(Palette.VOID.r, Palette.VOID.g, Palette.VOID.b, a))
		_vignette_tex = ImageTexture.create_from_image(vimg)


func _init_motes() -> void:
	_motes.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 0xAB155A1
	for _i in 22:
		_motes.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"vx": rng.randf_range(-0.010, 0.014),
			"vy": rng.randf_range(-0.018, -0.005),
			"r": rng.randf_range(1.0, 2.2),
			"phase": rng.randf_range(0.0, TAU),
			"alpha": rng.randf_range(0.10, 0.28),
		})


func cancel_press() -> void:
	_press_at = -1.0
	if _hover_tile != Vector2i(-1, -1):
		_hover_tile = Vector2i(-1, -1)
		tile_hovered.emit(_hover_tile)
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hover_tile != Vector2i(-1, -1):
		_hover_tile = Vector2i(-1, -1)
		tile_hovered.emit(_hover_tile)
		queue_redraw()


func _process(delta: float) -> void:
	# A held press turns into an inspect without waiting for release.
	if _press_at >= 0.0 and Time.get_ticks_msec() / 1000.0 - _press_at >= LONG_PRESS_SEC:
		_press_at = -1.0
		tile_inspected.emit(screen_to_tile(_press_pos))
	var dirty := false
	if vfx.has_active() and vfx.step(delta):
		dirty = true
	if decorative_lighting and not vfx.reduced_motion and world != null:
		_ambient_time = fmod(_ambient_time + delta, 1000.0)
		dirty = true
	if dirty:
		queue_redraw()


func pump_events(skip_anims: bool = false) -> void:
	if world == null:
		return
	_event_serial = vfx.consume_events(world.events, _event_serial, skip_anims)


func effective_tile_px() -> int:
	var raw := float(tile_px) * clampf(camera_zoom, 0.75, 2.0)
	if integer_scale:
		var snapped_mult := maxf(0.5, roundf(raw / 16.0) * 0.5)
		return clampi(int(roundf(snapped_mult * 32.0)), 12, 96)
	return clampi(int(roundf(raw)), 12, 96)


func _origin() -> Vector2i:
	var px := effective_tile_px()
	var cols := maxi(1, int(size.x / px))
	var rows := maxi(1, int(size.y / px))
	if world == null:
		return Vector2i.ZERO
	return world.player.pos - Vector2i(cols / 2, rows / 2)


func _offset() -> Vector2:
	var px := effective_tile_px()
	var cols := maxi(1, int(size.x / px))
	var rows := maxi(1, int(size.y / px))
	return Vector2((size.x - cols * px) / 2.0, (size.y - rows * px) / 2.0)


func screen_to_tile(p: Vector2) -> Vector2i:
	var px := effective_tile_px()
	var local := p - _offset()
	return _origin() + Vector2i(floori(local.x / px), floori(local.y / px))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			camera_zoom = clampf(camera_zoom + 0.25, 0.75, 2.0)
			zoom_changed.emit(camera_zoom)
			queue_redraw()
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			camera_zoom = clampf(camera_zoom - 0.25, 0.75, 2.0)
			zoom_changed.emit(camera_zoom)
			queue_redraw()
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			tile_inspected.emit(screen_to_tile(mb.position))
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if minimap_enabled and minimap_on_canvas and _minimap_rect.has_point(mb.position):
					accept_event()
					return
				_press_at = Time.get_ticks_msec() / 1000.0
				_press_pos = mb.position
			elif _press_at >= 0.0:
				_press_at = -1.0
				tile_tapped.emit(screen_to_tile(mb.position))
			accept_event()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _press_at >= 0.0 and mm.position.distance_to(_press_pos) > maxf(24.0, float(effective_tile_px())):
			_press_at = -1.0
		var next_hover := Vector2i(-1, -1) if (minimap_enabled and minimap_on_canvas and _minimap_rect.has_point(mm.position)) else screen_to_tile(mm.position)
		if next_hover != _hover_tile:
			_hover_tile = next_hover
			tile_hovered.emit(_hover_tile)
			queue_redraw()


## Pure spatial hash for cosmetic tile variants; never touches World.rng.
static func _tile_variant(p: Vector2i, floor_hash: int) -> int:
	var h := (p.x * 73856093) ^ (p.y * 19349663) ^ floor_hash
	return absi(h) & 3


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.VOID)
	if world == null:
		_minimap_rect = Rect2()
		return
	var m := world.current_floor()
	var px := effective_tile_px()
	var cols := maxi(1, int(size.x / px))
	var rows := maxi(1, int(size.y / px))
	var o := _origin()
	var off := _offset() + vfx.screen_shake_offset()
	var fsize := maxi(10, int(px * 0.82))
	var floor_hash := int(m.floor_id.hash())
	var fdef := world.current_floor_def()
	var rkind := String(fdef.get("region_kind", "spine"))
	var use_tiles := render_mode == "tiles" and registry != null
	var sight := maxi(2, world.player.stat("sight"))

	_glow_queue.clear()
	_draw_items.clear()
	for it in m.items:
		var ip: Vector2i = it.pos
		if ip.x >= o.x and ip.x < o.x + cols and ip.y >= o.y and ip.y < o.y + rows:
			_draw_items[ip] = it
	_draw_actors.clear()
	for a in m.actors:
		if a.is_alive():
			var ap: Vector2i = a.pos
			if ap.x >= o.x and ap.x < o.x + cols and ap.y >= o.y and ap.y < o.y + rows:
				_draw_actors[ap] = a

	for cy in rows:
		for cx in cols:
			var p := o + Vector2i(cx, cy)
			if not m.in_bounds(p) or not m.is_explored(p):
				continue
			var vis := m.is_visible(p)
			var cell := off + Vector2(cx * px, cy * px)
			var rect := Rect2(cell, Vector2(px, px))
			var tile_id := m.get_tile(p)
			var feat := m.revealed_feature_at(p)
			var dist := Grid.chebyshev(world.player.pos, p)
			var shade := Color.WHITE
			if not vis:
				shade = Color(0.45, 0.43, 0.50, 1.0) if high_contrast else Color(0.32, 0.30, 0.37, 1.0)
			elif dist > sight - 2 and sight > 3:
				shade = Color(0.84, 0.82, 0.88, 1.0)
			if rkind == "sanctuary" and tile_id == Tiles.FLOOR:
				shade = shade.lerp(Color(0.84, 0.98, 0.92, 1.0), 0.16)
			elif rkind == "vault" and tile_id == Tiles.FLOOR:
				shade = shade.lerp(Color(0.98, 0.90, 0.78, 1.0), 0.14)
			elif rkind == "stronghold" and tile_id == Tiles.WALL:
				shade = shade.lerp(Color(0.96, 0.84, 0.84, 1.0), 0.14)
			elif rkind == "settlement" and tile_id == Tiles.FLOOR:
				shade = shade.lerp(Color(0.96, 0.92, 0.86, 1.0), 0.12)

			if use_tiles:
				var treg := registry.tile_region(world.depth, tile_id, _tile_variant(p, floor_hash))
				if not treg.is_empty():
					draw_texture_rect_region(treg["texture"], rect, treg["rect"], shade)
					if tile_id != Tiles.WALL:
						_draw_floor_ao(m, p, rect, px, vis)
						if vis and tile_id == Tiles.WATER_SHALLOW:
							_draw_water_shimmer(rect, p)
					elif vis:
						_draw_wall_bevel(m, p, rect, px)
					_draw_hazard_pattern(rect, tile_id, vis)
					var drew_top := false
					if not feat.is_empty():
						var fkind := String(feat.get("kind", ""))
						if fkind == "npc":
							if vis:
								var nreg := registry.npc_region(String(feat.get("sub", "")))
								if not nreg.is_empty():
									_draw_contact_shadow(rect, 0.28, 0.11, 0.34)
									draw_texture_rect_region(nreg["texture"], rect, nreg["rect"], Color.WHITE)
									_draw_npc_signifier(rect)
									drew_top = true
						else:
							var freg := registry.feature_region(world.depth, fkind, bool(feat.get("used", false)))
							if not freg.is_empty():
								draw_texture_rect_region(freg["texture"], rect, freg["rect"], shade)
								if vis and Ecology.is_interactive(feat) and not bool(feat.get("used", false)):
									_draw_interactable_pip(rect)
					if _draw_items.has(p) and not _draw_actors.has(p):
						var it: Item = _draw_items[p]
						var ireg := registry.item_region(it, world.db)
						if not ireg.is_empty():
							var item_mod := Color.WHITE if vis else shade
							_draw_contact_shadow(rect, 0.22, 0.08, 0.30 if vis else 0.18)
							draw_texture_rect_region(ireg["texture"], rect, ireg["rect"], item_mod)
							_draw_item_frame(rect, it, vis)
							drew_top = true
					if vis and _draw_actors.has(p):
						var a: Actor = _draw_actors[p]
						var bob_y := 0.0
						if decorative_lighting and not vfx.reduced_motion:
							bob_y = sin(_ambient_time * 2.8 + float(a.id) * 1.37) * clampf(float(px) * 0.028, 0.5, 1.4)
						var arect := Rect2(rect.position + vfx.actor_tile_offset(a.id) * px + Vector2(0.0, bob_y), rect.size)
						var shadow_rect := Rect2(rect.position + vfx.actor_tile_offset(a.id) * px, rect.size)
						var hit_mod := vfx.actor_hit_modulate(a.pos)
						if a.is_player:
							var layers := registry.player_layers(a)
							if not layers.is_empty():
								_draw_contact_shadow(shadow_rect, 0.30, 0.11, 0.38)
								for lr in layers:
									draw_texture_rect_region(lr["texture"], arect, lr["rect"], hit_mod)
								_draw_player_ring(shadow_rect)
								drew_top = true
						else:
							var areg := registry.actor_region(a, world.db)
							if not areg.is_empty():
								_draw_contact_shadow(shadow_rect, 0.30, 0.11, 0.38)
								if decorative_lighting and (a.tags.has("boss") or a.unique or a.is_elite):
									var acol := Palette.LUX if a.tags.has("boss") else Palette.FALSE_SUN
									var apulse := 1.0 + (0.10 * sin(_ambient_time * 3.0 + float(a.id)) if not vfx.reduced_motion else 0.0)
									_glow_queue.append({"ctr": shadow_rect.get_center(), "r": shadow_rect.size.x * (1.25 if a.tags.has("boss") else 0.85) * apulse, "col": acol, "a": 0.14 if a.tags.has("boss") else 0.08})
								_draw_actor_underlay(shadow_rect, a)
								draw_texture_rect_region(areg["texture"], arect, areg["rect"], hit_mod)
								_draw_actor_overlays(arect, a)
								drew_top = true
					if decorative_lighting and vis:
						_queue_or_draw_tile_glow(rect, tile_id, feat)
					if drew_top or feat.is_empty() or not _draw_actors.has(p):
						continue
				# Fall through to glyph fallback if any atlas/region is missing.

			# Classic glyph renderer (also serves as graceful per-cell fallback).
			var glyph := String(Palette.TILE_GLYPH[tile_id])
			var col: Color = Palette.TILE_COLOR[tile_id]
			var role := "terrain"
			if Tiles.is_hazard(tile_id):
				role = "miasma" if tile_id == Tiles.MIASMA else ("danger" if tile_id == Tiles.ASH_EMBER else "hazard")
			elif tile_id == Tiles.STAIRS_DOWN:
				role = "gold"
			elif tile_id == Tiles.DOOR_SEALED:
				role = "danger"
			elif tile_id in [Tiles.DOOR_OPEN, Tiles.BRANCH_IN, Tiles.BRANCH_OUT]:
				role = "good"
			if vis and _draw_actors.has(p):
				var a: Actor = _draw_actors[p]
				glyph = a.glyph
				col = Color(a.color)
				role = "player" if a.is_player else "hostile"
			elif _draw_items.has(p):
				var it: Item = _draw_items[p]
				var d := it.def(world.db)
				glyph = String(d["glyph"])
				col = Color(it.effective_color(world.db)) if world.is_item_identified(it) else Color(String(d["color"]))
				if not world.is_item_identified(it) and (it.rarity != "common" or it.buc == "blessed"):
					col = col.lerp(Palette.FALSE_SUN, 0.35)
				role = "item"
			elif not feat.is_empty():
				glyph = Ecology.glyph(feat)
				col = Color(Ecology.color(feat))
				role = "friendly" if String(feat.get("kind", "")) == "npc" else ("danger" if String(feat.get("kind", "")) == "trap" else "feature")
			col = Palette.color_for_mode(col, role, color_mode, high_contrast)
			if not vis:
				col = Palette.remembered_hc(col, high_contrast)
			if vis and _draw_actors.has(p) and _draw_actors[p] != world.player:
				draw_rect(rect, Color(col, 0.18))
				if (_draw_actors[p] as Actor).tags.has("boss") or (_draw_actors[p] as Actor).is_elite:
					draw_rect(rect, Palette.color_for_mode(Palette.FALSE_SUN, "gold", color_mode, high_contrast), false, 1.5)
			_glyph(cell, glyph, col, fsize, px)

	# Draw live 3x3 danger zones for any visible boss/elite telegraphing a slam.
	_draw_telegraph_zones(m, o, off, px)
	if not aim_path.is_empty():
		var aim_col := Palette.color_for_mode(Palette.FALSE_SUN, "gold", color_mode, high_contrast)
		for ap in aim_path:
			if m.in_bounds(ap):
				var ac := off + Vector2(ap - o) * px
				draw_rect(Rect2(ac, Vector2(px, px)), Color(aim_col, 0.24))
				draw_rect(Rect2(ac + Vector2(3, 3), Vector2(px - 6, px - 6)), Color(aim_col, 0.65), false, 1.0)
	if _hover_tile != Vector2i(-1, -1) and m.in_bounds(_hover_tile) and m.is_explored(_hover_tile) and _hover_tile != marker:
		var hc := off + Vector2(_hover_tile - o) * px
		var hcol := Color(Palette.IVORY, 0.55)
		var arm := clampf(float(px) * 0.24, 4.0, 8.0)
		draw_line(hc, hc + Vector2(arm, 0), hcol, 1.2)
		draw_line(hc, hc + Vector2(0, arm), hcol, 1.2)
		draw_line(hc + Vector2(px, 0), hc + Vector2(px - arm, 0), hcol, 1.2)
		draw_line(hc + Vector2(px, 0), hc + Vector2(px, arm), hcol, 1.2)
		draw_line(hc + Vector2(0, px), hc + Vector2(arm, px), hcol, 1.2)
		draw_line(hc + Vector2(0, px), hc + Vector2(0, px - arm), hcol, 1.2)
		draw_line(hc + Vector2(px, px), hc + Vector2(px - arm, px), hcol, 1.2)
		draw_line(hc + Vector2(px, px), hc + Vector2(px, px - arm), hcol, 1.2)
	if m.in_bounds(highlight_tile):
		var htc := off + Vector2(highlight_tile - o) * px
		var htcol := Palette.color_for_mode(Palette.ALERT, "hostile", color_mode, high_contrast)
		draw_rect(Rect2(htc, Vector2(px, px)), Color(htcol, 0.22))
		draw_rect(Rect2(htc, Vector2(px, px)), htcol, false, 2.0)
	if m.in_bounds(marker):
		var mc := off + Vector2(marker - o) * px
		var mcol := Palette.color_for_mode(Palette.FALSE_SUN, "gold", color_mode, high_contrast)
		draw_rect(Rect2(mc, Vector2(px, px)), mcol, false, 2.0)
	if decorative_lighting:
		_draw_queued_glows()
		_draw_player_lantern(o, off, px, sight)
		if not vfx.reduced_motion:
			_draw_ambient_motes()
		_draw_vignette()
	vfx.draw_effects(self, o, off, px, _font, fsize, size)
	if minimap_enabled and minimap_on_canvas and size.x >= 340.0 and size.y >= 220.0:
		_draw_minimap(m)
	else:
		_minimap_rect = Rect2()


func _draw_telegraph_zones(m: FloorMap, origin: Vector2i, off: Vector2, px: int) -> void:
	var pulse := 0.24 + (0.14 * sin(_ambient_time * 7.5) if not vfx.reduced_motion else 0.0)
	var danger := Palette.color_for_mode(Palette.ALERT, "danger", color_mode, high_contrast)
	var edge := Palette.color_for_mode(Palette.FALSE_SUN, "gold", color_mode, high_contrast)
	for a in m.actors:
		if a.is_player or not a.is_alive():
			continue
		if not a.flags.has("telegraph_x") or not a.flags.has("telegraph_y"):
			continue
		var tpos := Vector2i(int(a.flags["telegraph_x"]), int(a.flags["telegraph_y"]))
		if not m.in_bounds(tpos) or not m.is_visible(tpos):
			continue
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var q := tpos + Vector2i(dx, dy)
				if not m.in_bounds(q) or m.get_tile(q) == Tiles.WALL or not m.is_explored(q) or Grid.chebyshev(a.pos, q) > 2:
					continue
				var qc := off + Vector2(q - origin) * px
				var qr := Rect2(qc, Vector2(px, px))
				draw_rect(qr, Color(danger, pulse))
				draw_rect(qr.grow(-1.0), Color(edge, pulse * 2.2), false, 1.4 if (dx == 0 and dy == 0) else 1.0)
				if dx == 0 and dy == 0:
					draw_line(qc + Vector2(3, 3), qc + Vector2(px - 3, px - 3), Color(edge, 0.55), 1.0)
					draw_line(qc + Vector2(px - 3, 3), qc + Vector2(3, px - 3), Color(edge, 0.55), 1.0)


func _draw_hazard_pattern(rect: Rect2, tile_id: int, vis: bool) -> void:
	if not Tiles.is_hazard(tile_id):
		return
	var a := 0.35 if vis else 0.18
	var p := rect.position
	var s := rect.size
	match tile_id:
		Tiles.ASH_EMBER:
			var c := Palette.color_for_mode(Color("#ff7a33"), "danger", color_mode, high_contrast)
			draw_line(p + Vector2(3, s.y - 4), p + Vector2(9, s.y - 10), Color(c, a), 1.5)
		Tiles.RIME_ICE:
			draw_line(p + Vector2(3, 3), p + Vector2(8, 8), Color(Color("#6ec6ff"), a), 1.0)
		Tiles.MIASMA:
			var mc := Palette.color_for_mode(Color("#8f7ae0"), "miasma", color_mode, high_contrast)
			draw_circle(p + s * 0.5, s.x * 0.22, Color(mc, a * 0.5))
		Tiles.SOLAR_GLARE:
			draw_rect(rect, Color(Palette.FALSE_SUN, a * 0.25), false, 1.0)


func _draw_interactable_pip(rect: Rect2) -> void:
	var c := Palette.color_for_mode(Palette.FALSE_SUN, "gold", color_mode, high_contrast)
	var p := rect.position + Vector2(rect.size.x - 5, 4)
	draw_circle(p, 2.0, c)


func _draw_npc_signifier(rect: Rect2) -> void:
	var c := Palette.color_for_mode(Palette.GOOD, "friendly", color_mode, high_contrast)
	var top := rect.position + Vector2(rect.size.x - 5, 2)
	var pts := PackedVector2Array([top + Vector2(0, -2), top + Vector2(3, 1), top + Vector2(0, 4), top + Vector2(-3, 1)])
	draw_colored_polygon(pts, c)


func _draw_item_frame(rect: Rect2, it: Item, vis: bool) -> void:
	if not vis:
		return
	var is_art := it.rarity == "artifact"
	var is_rare_or_blessed := it.rarity == "rare" or (world.is_item_identified(it) and it.buc == "blessed")
	if is_art:
		draw_rect(rect.grow(-1.0), Palette.LUX, false, 1.5)
	elif is_rare_or_blessed:
		draw_rect(rect.grow(-2.0), Palette.FALSE_SUN, false, 1.0)
	elif world.is_item_identified(it) and it.buc == "cursed":
		draw_rect(rect.grow(-2.0), Palette.color_for_mode(Palette.ALERT, "danger", color_mode, high_contrast), false, 1.0)
	if (is_art or is_rare_or_blessed) and decorative_lighting and not vfx.reduced_motion:
		var pulse := sin(_ambient_time * 3.6 + rect.position.x * 0.07 + rect.position.y * 0.11)
		if pulse > 0.25:
			var sc := Palette.LUX if is_art else Palette.IVORY
			var gp := rect.position + Vector2(rect.size.x * 0.72, rect.size.y * 0.26)
			var arm := clampf(rect.size.x * 0.10 * pulse, 1.5, 4.0)
			var ga := (pulse - 0.25) / 0.75 * 0.9
			draw_line(gp - Vector2(arm, 0.0), gp + Vector2(arm, 0.0), Color(sc, ga), 1.0)
			draw_line(gp - Vector2(0.0, arm), gp + Vector2(0.0, arm), Color(sc, ga), 1.0)


func _draw_floor_ao(m: FloorMap, p: Vector2i, rect: Rect2, px: int, vis: bool) -> void:
	var cell := rect.position
	var base_a := 0.42 if vis else 0.26
	var north := p + Vector2i(0, -1)
	if m.in_bounds(north) and m.get_tile(north) == Tiles.WALL:
		var band := clampf(float(px) * 0.28, 4.0, 12.0)
		draw_rect(Rect2(cell, Vector2(px, band * 0.42)), Color(Palette.VOID, base_a))
		draw_rect(Rect2(cell + Vector2(0, band * 0.42), Vector2(px, band * 0.58)), Color(Palette.VOID, base_a * 0.40))
	var west := p + Vector2i(-1, 0)
	if m.in_bounds(west) and m.get_tile(west) == Tiles.WALL:
		var sw := clampf(float(px) * 0.14, 2.0, 6.0)
		draw_rect(Rect2(cell, Vector2(sw, px)), Color(Palette.VOID, base_a * 0.50))
	var east := p + Vector2i(1, 0)
	if m.in_bounds(east) and m.get_tile(east) == Tiles.WALL:
		var se := clampf(float(px) * 0.12, 2.0, 5.0)
		draw_rect(Rect2(cell + Vector2(px - se, 0), Vector2(se, px)), Color(Palette.VOID, base_a * 0.42))


func _draw_wall_bevel(m: FloorMap, p: Vector2i, rect: Rect2, px: int) -> void:
	var cell := rect.position
	var south := p + Vector2i(0, 1)
	var north := p + Vector2i(0, -1)
	if m.in_bounds(south) and m.get_tile(south) != Tiles.WALL:
		draw_line(cell + Vector2(0, px - 1), cell + Vector2(px, px - 1), Color(Palette.SILVER, 0.14), 1.0)
	if m.in_bounds(north) and not m.is_explored(north):
		draw_rect(Rect2(cell, Vector2(px, 2.0)), Color(Palette.VOID, 0.55))


func _draw_contact_shadow(rect: Rect2, rx_frac: float, ry_frac: float, alpha: float) -> void:
	var ctr := Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y + rect.size.y * 0.87)
	var rx := rect.size.x * rx_frac
	var ry := rect.size.y * ry_frac
	var pts := PackedVector2Array()
	const SEGS := 12
	for i in SEGS:
		var ang := float(i) * TAU / float(SEGS)
		pts.append(ctr + Vector2(cos(ang) * rx, sin(ang) * ry))
	draw_colored_polygon(pts, Color(Palette.VOID, alpha))


func _draw_water_shimmer(rect: Rect2, p: Vector2i) -> void:
	if vfx.reduced_motion:
		return
	var wave := sin(_ambient_time * 1.9 + float(p.x) * 0.9 + float(p.y) * 1.3)
	if wave <= 0.15:
		return
	var y_off := rect.size.y * (0.34 + 0.18 * sin(_ambient_time * 0.8 + float(p.x + p.y)))
	var x_start := rect.size.x * (0.18 + 0.08 * wave)
	var seg_len := rect.size.x * 0.34
	var col := Color(Palette.SILVER, 0.16 * wave)
	draw_line(rect.position + Vector2(x_start, y_off), rect.position + Vector2(x_start + seg_len, y_off), col, 1.0)


func _draw_player_ring(rect: Rect2) -> void:
	var c := Palette.color_for_mode(Palette.SILVER, "player", color_mode, high_contrast)
	var pulse := 0.50 + 0.18 * sin(_ambient_time * 2.6) if (decorative_lighting and not vfx.reduced_motion) else 0.55
	draw_arc(rect.position + Vector2(rect.size.x * 0.5, rect.size.y - 3), rect.size.x * 0.28, 0.0, TAU, 16, Color(c, pulse), 1.0)


func _draw_actor_underlay(rect: Rect2, a: Actor) -> void:
	var hcol := Palette.color_for_mode(Palette.ALERT, "hostile", color_mode, high_contrast)
	var p := rect.position
	var w := rect.size.x
	var h := rect.size.y
	if a.tags.has("boss") or a.unique:
		var bcol := Palette.LUX if a.tags.has("boss") else Palette.FALSE_SUN
		draw_arc(rect.get_center(), w * 0.44, 0.0, TAU, 16, bcol, 1.5)
		draw_arc(rect.get_center(), w * 0.36, 0.0, TAU, 8, Color(hcol, 0.75), 1.0)
	elif a.is_elite:
		draw_rect(rect.grow(-1.0), Color(Palette.FALSE_SUN, 0.7), false, 1.2)
	# Hostile non-color corner brackets at bottom corners
	draw_line(p + Vector2(2, h - 6), p + Vector2(2, h - 2), hcol, 1.5)
	draw_line(p + Vector2(2, h - 2), p + Vector2(6, h - 2), hcol, 1.5)
	draw_line(p + Vector2(w - 2, h - 6), p + Vector2(w - 2, h - 2), hcol, 1.5)
	draw_line(p + Vector2(w - 6, h - 2), p + Vector2(w - 2, h - 2), hcol, 1.5)


func _draw_actor_overlays(rect: Rect2, a: Actor) -> void:
	var p := rect.position
	var w := rect.size.x
	if a.is_elite:
		var pts := PackedVector2Array([
			p + Vector2(w - 8, 5), p + Vector2(w - 6, 2), p + Vector2(w - 4, 5),
		])
		draw_colored_polygon(pts, Palette.FALSE_SUN)
	var max_hp := maxi(1, a.stat("max_hp"))
	if a.hp < max_hp:
		var frac := clampf(float(a.hp) / float(max_hp), 0.0, 1.0)
		var bar_w := w - 6.0
		var bar_p := p + Vector2(3.0, rect.size.y - 4.0)
		draw_rect(Rect2(bar_p, Vector2(bar_w, 2.5)), Palette.VOID)
		var hp_col := Palette.color_for_mode(Palette.ALERT, "hostile", color_mode, high_contrast)
		draw_rect(Rect2(bar_p, Vector2(bar_w * frac, 2.5)), hp_col)
	if bool(a.flags.get("telegraph_slam", false)) or a.has_status("telegraph_slam") or a.flags.has("telegraph_x"):
		var warn := Palette.color_for_mode(Palette.FALSE_SUN, "gold", color_mode, high_contrast)
		draw_line(p + Vector2(4, 3), p + Vector2(4, 9), warn, 2.0)
		draw_circle(p + Vector2(4, 12), 1.2, warn)
	if a.flags.has("adapted_type"):
		var dt := String(a.flags["adapted_type"])
		var wcol := Palette.LUX if dt == "void" else (Color("#ff7a33") if dt == "fire" else (Color("#6ec6ff") if dt == "cold" else (Palette.FALSE_SUN if dt == "radiant" else Palette.SILVER)))
		draw_rect(Rect2(p + Vector2(w - 7.0, 2.0), Vector2(5.0, 5.0)), wcol)
		draw_rect(Rect2(p + Vector2(w - 7.0, 2.0), Vector2(5.0, 5.0)), Palette.VOID, false, 1.0)


func _queue_or_draw_tile_glow(rect: Rect2, tile_id: int, feat: Dictionary) -> void:
	var ctr := rect.get_center()
	var r := rect.size.x * 1.15
	var fkind := String(feat.get("kind", ""))
	if tile_id == Tiles.ASH_EMBER or fkind == "sanctuary_hearth":
		var flick := 1.0 + (0.14 * sin(_ambient_time * 4.3 + ctr.x * 0.1) if not vfx.reduced_motion else 0.0)
		_glow_queue.append({"ctr": ctr, "r": r * flick, "col": Color("#ff7a33"), "a": 0.14})
		_glow_queue.append({"ctr": ctr, "r": r * 0.52 * flick, "col": Palette.FALSE_SUN, "a": 0.10})
	elif tile_id == Tiles.SOLAR_GLARE:
		_glow_queue.append({"ctr": ctr, "r": r * 1.1, "col": Palette.FALSE_SUN, "a": 0.12})
	elif tile_id == Tiles.DOOR_SEALED:
		var dpulse := 1.0 + (0.12 * sin(_ambient_time * 2.6) if not vfx.reduced_motion else 0.0)
		_glow_queue.append({"ctr": ctr, "r": r * 1.2 * dpulse, "col": Palette.ALERT, "a": 0.14})
		_glow_queue.append({"ctr": ctr, "r": r * 0.6 * dpulse, "col": Palette.LUX, "a": 0.10})
	elif (fkind == "mythic_shrine" or fkind == "super_mob_trace") and not bool(feat.get("used", false)):
		var mpulse := 1.0 + (0.12 * sin(_ambient_time * 3.1 + ctr.y * 0.08) if not vfx.reduced_motion else 0.0)
		var mcol := Palette.FALSE_SUN if fkind == "mythic_shrine" else Palette.LUX
		_glow_queue.append({"ctr": ctr, "r": r * 1.15 * mpulse, "col": mcol, "a": 0.15})
	elif tile_id == Tiles.STAIRS_DOWN:
		_glow_queue.append({"ctr": ctr, "r": r * 0.9, "col": Palette.GOLD, "a": 0.10})
	elif tile_id == Tiles.STAIRS_UP:
		_glow_queue.append({"ctr": ctr, "r": r * 0.85, "col": Palette.SILVER, "a": 0.09})
	elif fkind in ["altar", "shrine", "ritual_circle"] and not bool(feat.get("used", false)):
		var pulse := 1.0 + (0.12 * sin(_ambient_time * 2.2 + ctr.y * 0.05) if not vfx.reduced_motion else 0.0)
		var gcol := Palette.LUX if fkind == "ritual_circle" else Palette.GOLD
		_glow_queue.append({"ctr": ctr, "r": r * 0.95 * pulse, "col": gcol, "a": 0.13})


func _draw_queued_glows() -> void:
	if _glow_tex == null or _glow_queue.is_empty():
		return
	for g in _glow_queue:
		var r: float = g["r"]
		var ctr: Vector2 = g["ctr"]
		var col: Color = g["col"]
		var a: float = g["a"]
		draw_texture_rect(_glow_tex, Rect2(ctr - Vector2(r, r), Vector2(r * 2.0, r * 2.0)), false, Color(col.r, col.g, col.b, a))


func _draw_player_lantern(origin: Vector2i, off: Vector2, px: int, sight: int) -> void:
	if world == null or _glow_tex == null:
		return
	var pctr := off + (Vector2(world.player.pos - origin) + Vector2(0.5, 0.5)) * px
	var flicker := 1.0 + (0.045 * sin(_ambient_time * 3.1) + 0.025 * sin(_ambient_time * 7.3) if not vfx.reduced_motion else 0.0)
	var rad := float(px) * clampf(float(sight) * 0.58, 2.2, 4.4) * flicker
	draw_texture_rect(_glow_tex, Rect2(pctr - Vector2(rad, rad), Vector2(rad * 2.0, rad * 2.0)), false, Color(Palette.GOLD.r, Palette.GOLD.g, Palette.GOLD.b, 0.12))
	var inner_r := rad * 0.48
	draw_texture_rect(_glow_tex, Rect2(pctr - Vector2(inner_r, inner_r), Vector2(inner_r * 2.0, inner_r * 2.0)), false, Color(Palette.FALSE_SUN.r, Palette.FALSE_SUN.g, Palette.FALSE_SUN.b, 0.09))


func _draw_ambient_motes() -> void:
	if world == null or size.x < 80.0 or size.y < 80.0:
		return
	var accent: Color = Palette.SPHERE_ACCENTS.get(world.depth, Palette.SILVER)
	for mt in _motes:
		var mx := fposmod(float(mt["x"]) + float(mt["vx"]) * _ambient_time, 1.0)
		var my := fposmod(float(mt["y"]) + float(mt["vy"]) * _ambient_time, 1.0)
		var twinkle := 0.55 + 0.45 * sin(_ambient_time * 1.8 + float(mt["phase"]))
		var pos := Vector2(mx * size.x, my * size.y)
		var a := float(mt["alpha"]) * twinkle
		draw_circle(pos, float(mt["r"]), Color(accent.r, accent.g, accent.b, a))


func _draw_vignette() -> void:
	if size.x < 120.0 or size.y < 120.0:
		return
	if _vignette_tex != null:
		draw_texture_rect(_vignette_tex, Rect2(Vector2.ZERO, size), false, Color.WHITE)


func _draw_minimap(m: FloorMap) -> void:
	if m.width <= 0 or m.height <= 0:
		_minimap_rect = Rect2()
		return
	var cell := 2.0 if (m.width * 3 > 152 or m.height * 3 > 104) else 3.0
	var mw := float(m.width) * cell
	var mh := float(m.height) * cell
	var frame := Rect2(8.0, 8.0, mw + 8.0, mh + 18.0)
	_minimap_rect = frame
	draw_rect(frame, Color(Palette.PANEL, 0.86))
	var edge := Palette.RECORD if high_contrast else Color(Palette.GOLD, 0.55)
	draw_rect(frame, edge, false, 1.0)
	var ox := frame.position.x + 4.0
	var oy := frame.position.y + 4.0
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
			draw_rect(Rect2(ox + float(x) * cell, oy + float(y) * cell, cell, cell), c)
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
				draw_rect(Rect2(ox + float(fp.x) * cell, oy + float(fp.y) * cell, cell, cell), npc_col)
		elif Ecology.is_interactive(feat):
			draw_rect(Rect2(ox + float(fp.x) * cell, oy + float(fp.y) * cell, cell, cell), feat_col)
	var foe_col := Palette.color_for_mode(Palette.ALERT, "hostile", color_mode, high_contrast)
	for a in m.actors:
		if a.is_alive() and not a.is_player and m.is_visible(a.pos):
			draw_rect(Rect2(ox + float(a.pos.x) * cell, oy + float(a.pos.y) * cell, cell, cell), foe_col)
	var pp := world.player.pos
	var pr := Rect2(ox + float(pp.x) * cell - 0.5, oy + float(pp.y) * cell - 0.5, cell + 1.0, cell + 1.0)
	draw_rect(pr, Palette.LUX)
	draw_rect(Rect2(ox + float(pp.x) * cell, oy + float(pp.y) * cell, maxf(1.0, cell - 0.5), maxf(1.0, cell - 0.5)), Palette.IVORY)
	var pct := int(round(100.0 * float(explored_cnt) / float(maxi(1, open_cnt))))
	var txt := "%d%%" % clampi(pct, 0, 100)
	var tpos := Vector2(frame.position.x + frame.size.x - 28.0, frame.position.y + frame.size.y - 3.0)
	draw_string(_font, tpos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Palette.TEXT_DIM)


func _glyph(cell: Vector2, glyph: String, col: Color, fsize: int, px: int) -> void:
	var sz := _font.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
	var asc := _font.get_ascent(fsize)
	var desc := _font.get_descent(fsize)
	var pos := cell + Vector2((px - sz.x) / 2.0, (px - (asc + desc)) / 2.0 + asc)
	draw_string(_font, pos, glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)
