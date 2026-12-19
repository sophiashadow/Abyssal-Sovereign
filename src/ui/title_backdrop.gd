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


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(not reduced_motion)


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
	var max_r := minf(size.x, size.y) * 0.56
	# Soft radial porphyry/gold glow behind the crest & title.
	draw_circle(ctr, max_r * 0.98, Color(Palette.PORPHYRY, 0.34))
	draw_circle(ctr, max_r * 0.62, Color(Palette.PORPHYRY_LIGHT, 0.24))
	draw_circle(ctr, max_r * 0.34, Color(Palette.GOLD, 0.08))
	draw_circle(ctr, max_r * 0.18, Color(Palette.LUX, 0.07))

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
