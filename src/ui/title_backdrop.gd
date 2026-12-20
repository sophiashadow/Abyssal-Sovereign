class_name TitleBackdrop
extends Control
## Procedural occult astrolabe backdrop for the title screen.
## Purely cosmetic: never touches World, Rng, or saves.

var reduced_motion: bool = false:
	set(v):
		reduced_motion = v
		set_process(not reduced_motion)
		queue_redraw()

var _phase: float = 0.0
var _glow_tex: ImageTexture
var _motes: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_glow_tex()
	_init_motes()
	set_process(not reduced_motion)


func _ensure_glow_tex() -> void:
	if _glow_tex != null:
		return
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
				a = t * t * (3.0 - 2.0 * t)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	_glow_tex = ImageTexture.create_from_image(img)


func _init_motes() -> void:
	_motes.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x50732E16
	for _i in 32:
		_motes.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"vx": rng.randf_range(-0.004, 0.004),
			"vy": rng.randf_range(-0.010, -0.002),
			"r": rng.randf_range(0.8, 2.0),
			"phase": rng.randf_range(0.0, TAU),
			"tint": rng.randi_range(0, 2),
		})


func _process(delta: float) -> void:
	if reduced_motion:
		return
	_phase = fmod(_phase + delta * 0.14, TAU)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.VOID)
	if size.x <= 4.0 or size.y <= 4.0:
		return
	var ctr := Vector2(size.x * 0.5, size.y * 0.38)
	var max_r := minf(size.x, size.y) * 0.58
	# Smooth radial porphyry/gold/lux glow behind the crest & title.
	if _glow_tex != null:
		var r1 := max_r * 1.15
		draw_texture_rect(_glow_tex, Rect2(ctr - Vector2(r1, r1), Vector2(r1 * 2.0, r1 * 2.0)), false, Color(Palette.PORPHYRY.r, Palette.PORPHYRY.g, Palette.PORPHYRY.b, 0.55))
		var r2 := max_r * 0.72
		draw_texture_rect(_glow_tex, Rect2(ctr - Vector2(r2, r2), Vector2(r2 * 2.0, r2 * 2.0)), false, Color(Palette.PORPHYRY_LIGHT.r, Palette.PORPHYRY_LIGHT.g, Palette.PORPHYRY_LIGHT.b, 0.36))
		var r3 := max_r * 0.42
		draw_texture_rect(_glow_tex, Rect2(ctr - Vector2(r3, r3), Vector2(r3 * 2.0, r3 * 2.0)), false, Color(Palette.GOLD.r, Palette.GOLD.g, Palette.GOLD.b, 0.12))
		var r4 := max_r * 0.22
		draw_texture_rect(_glow_tex, Rect2(ctr - Vector2(r4, r4), Vector2(r4 * 2.0, r4 * 2.0)), false, Color(Palette.LUX.r, Palette.LUX.g, Palette.LUX.b, 0.11))

	# Subtle drifting dust/sigil motes.
	for mt in _motes:
		var mx := fposmod(float(mt["x"]) + float(mt["vx"]) * _phase * 2.0, 1.0)
		var my := fposmod(float(mt["y"]) + float(mt["vy"]) * _phase * 2.0, 1.0)
		var twinkle := 0.45 + 0.55 * sin(_phase * 6.0 + float(mt["phase"]))
		var tint_i := int(mt["tint"])
		var mcol := Palette.GOLD if tint_i == 0 else (Palette.SILVER if tint_i == 1 else Palette.LUX)
		draw_circle(Vector2(mx * size.x, my * size.y), float(mt["r"]), Color(mcol.r, mcol.g, mcol.b, 0.24 * twinkle))

	# Inner rotating sacred octagram seal.
	var oct_r := max_r * 0.34
	var oct_col := Color(Palette.GOLD, 0.14)
	for sq in range(2):
		var rot := _phase * (0.18 if sq == 0 else -0.18) + (0.0 if sq == 0 else PI * 0.25)
		var pts := PackedVector2Array()
		for c in range(4):
			var a := rot + float(c) * (TAU / 4.0)
			pts.append(ctr + Vector2(cos(a), sin(a)) * oct_r)
		pts.append(pts[0])
		draw_polyline(pts, oct_col, 1.0)

	# Seven concentric planetary Sphere rings with cardinal hairlines and sigil nodes.
	for i in range(1, 8):
		var frac := float(i) / 7.5
		var rad := max_r * (0.18 + frac * 0.78)
		var col: Color = Palette.SPHERE_ACCENTS.get(i, Palette.GOLD)
		var ring_alpha := 0.12 + 0.02 * float(8 - i)
		draw_arc(ctr, rad, 0.0, TAU, 72, Color(col, ring_alpha), 1.2 if i == 4 or i == 7 else 1.0)
		var spin := _phase * (0.35 if i % 2 == 0 else -0.25) * (1.0 + float(i) * 0.08)
		var dot_ang := spin + float(i) * (TAU / 7.0)
		var dot_pos := ctr + Vector2(cos(dot_ang), sin(dot_ang)) * rad
		draw_circle(dot_pos, 2.8, Color(col, 0.52))

	# Outer astrolabe degree ticks.
	var outer_r := max_r * 0.96
	for k in range(24):
		var ang := _phase * 0.12 + float(k) * (TAU / 24.0)
		var dir := Vector2(cos(ang), sin(ang))
		var tlen := 10.0 if k % 6 == 0 else 5.0
		draw_line(ctr + dir * (outer_r - tlen), ctr + dir * outer_r, Color(Palette.GOLD, 0.24 if k % 6 == 0 else 0.12), 1.0)

	# Cardinal astrolabe axes.
	var tick_col := Color(Palette.GOLD, 0.18)
	draw_line(ctr - Vector2(max_r * 0.96, 0.0), ctr + Vector2(max_r * 0.96, 0.0), tick_col, 1.0)
	draw_line(ctr - Vector2(0.0, max_r * 0.96), ctr + Vector2(0.0, max_r * 0.96), tick_col, 1.0)
