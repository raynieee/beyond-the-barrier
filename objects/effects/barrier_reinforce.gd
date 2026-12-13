extends CanvasLayer
## Plays when a lectern is solved: a light blue beam rises from the lectern, the
## barrier appears overhead and its cells seal outward from where the beam hits.
##
## Story rule (docs/STORYLINE.md): it must always LOOK like a successful
## reinforcement and never show text. The kids are secretly weakening the barrier,
## so as the glow fades a few cracks quietly creep back in, more with every day.
##
## Usage: await preload("res://objects/effects/barrier_reinforce.gd").play(lectern, day_number)

signal finished

const DURATION := 3.6
const BLUE := Color(0.62, 0.88, 1.0)
const BLUE_EDGE := Color(0.86, 0.96, 1.0)
const CRACK_DARK := Color(0.10, 0.06, 0.20)
const HEX_R := 22.0
const DEPTH := 230.0  # how far down the screen the barrier reaches before fading out

var lectern: Node2D
var day := 1
var t := 0.0
var canvas: Node2D        # glow: beam, ring, barrier cells (additive, so it reads as light)
var crack_canvas: Node2D  # cracks drawn normally on top, so they can be dark
var cells: Array[Vector2] = []
var cracks: Array = []  # each crack is a PackedVector2Array in 0..1 screen units
var camera: Camera2D
var shaken := false

static func play(source: Node2D, day_number: int) -> Signal:
	var fx = load("res://objects/effects/barrier_reinforce.tscn").instantiate()
	fx.lectern = source
	fx.day = day_number
	var host: Node = source.get_tree().current_scene
	if host == null:
		host = source.get_parent()
	host.add_child(fx)
	return fx.finished

func _ready() -> void:
	layer = 5  # above the level, below the dialogue/HUD layers
	canvas = Node2D.new()
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	canvas.material = glow
	canvas.draw.connect(_draw_effect)
	add_child(canvas)
	crack_canvas = Node2D.new()
	crack_canvas.draw.connect(_draw_cracks)
	add_child(crack_canvas)
	camera = get_viewport().get_camera_2d()
	_build_cells()
	_build_cracks()

func _process(delta: float) -> void:
	t += delta
	if t >= 1.85 and not shaken:
		shaken = true
		_shake()
	canvas.queue_redraw()
	crack_canvas.queue_redraw()
	if t >= DURATION:
		finished.emit()
		queue_free()

# ---------------------------------------------------------------- layout

func _screen() -> Vector2:
	return get_viewport().get_visible_rect().size

func _dome_y(x: float) -> float:
	var s := _screen()
	var k := 90.0 / pow(s.x / 2.0, 2)
	return 24.0 + k * pow(x - s.x / 2.0, 2)

func _build_cells() -> void:
	var s := _screen()
	var w := HEX_R * sqrt(3.0)
	for row in range(-1, int(DEPTH / (HEX_R * 1.5)) + 3):
		for col in range(-1, int(s.x / w) + 2):
			var c := Vector2(col * w + (w / 2.0 if row % 2 else 0.0), row * HEX_R * 1.5)
			if c.y >= _dome_y(c.x) - HEX_R * 0.5 and c.y <= _dome_y(c.x) + DEPTH:
				cells.append(c)

# Same seed every day so yesterday's cracks are still there today, just with more added.
func _crack_count() -> int:
	if day <= 1:
		return 0
	return int(round(lerpf(1.0, 16.0, clampf((day - 2) / 23.0, 0.0, 1.0)))) + (2 if day >= 4 else 0)

func _build_cracks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1044  # the year gunpowder was invented
	for i in 18:
		var p := Vector2(rng.randf_range(0.05, 0.95), rng.randf_range(0.0, 0.18))
		var pts := PackedVector2Array([p])
		# The big crack from day 4 (the first two) runs longer than the rest
		var segments := 9 if i < 2 else rng.randi_range(3, 5)
		var dir := Vector2(rng.randf_range(-1, 1), rng.randf_range(0.4, 1.0)).normalized()
		for j in segments:
			dir = dir.rotated(rng.randf_range(-0.7, 0.7))
			p += dir * rng.randf_range(0.015, 0.035)
			pts.append(p)
		cracks.append(pts)

# ---------------------------------------------------------------- drawing

func _seg(a: float, b: float) -> float:
	return clampf((t - a) / (b - a), 0.0, 1.0)

func _lectern_screen_pos() -> Vector2:
	if not is_instance_valid(lectern):
		return _screen() / 2.0
	return lectern.get_viewport().get_canvas_transform() * (lectern.global_position + Vector2(0, -10))

func _draw_effect() -> void:
	var src := _lectern_screen_pos()
	var hit := Vector2(src.x, _dome_y(src.x))

	# 1. Ring burst around the lectern
	var ring := _seg(0.0, 0.5)
	if ring > 0.0 and ring < 1.0:
		var r := lerpf(6.0, 70.0, ring)
		_ellipse(src + Vector2(0, 14), r, r * 0.45, Color(BLUE, 1.0 - ring), 3.0)
		_ellipse(src + Vector2(0, 14), r * 0.6, r * 0.27, Color(BLUE_EDGE, (1.0 - ring) * 0.7), 2.0)

	# 2. Beam rising to the barrier
	var grow := _seg(0.25, 0.6)
	var beam_fade := 1.0 - _seg(1.7, 2.2)
	if grow > 0.0 and beam_fade > 0.0:
		var top := lerpf(src.y, hit.y, ease(grow, 0.5))
		var width := lerpf(7.0, 3.0, _seg(1.0, 1.8))
		canvas.draw_rect(Rect2(src.x - width * 2.0, top, width * 4.0, src.y - top), Color(BLUE, 0.25 * beam_fade))
		canvas.draw_rect(Rect2(src.x - width, top, width * 2.0, src.y - top), Color(BLUE, 0.75 * beam_fade))
		canvas.draw_rect(Rect2(src.x - 1.5, top, 3.0, src.y - top), Color(1, 1, 1, 0.95 * beam_fade))

	# 3-6. The barrier itself
	var appear := _seg(0.5, 0.9)
	var seal := _seg(0.9, 1.8)
	var flash := _seg(1.8, 1.95) * (1.0 - _seg(1.95, 2.3))
	var settle := _seg(2.1, 3.0)
	var vanish := _seg(3.0, DURATION)
	var alpha := appear * lerpf(1.0, 0.45, settle) * (1.0 - vanish)
	if alpha <= 0.0:
		return
	var max_d := 1.0
	for c in cells:
		max_d = maxf(max_d, c.distance_to(hit))
	for c in cells:
		var fade := 1.0 - clampf((c.y - _dome_y(c.x)) / DEPTH, 0.0, 1.0)
		var sealed := c.distance_to(hit) / max_d <= seal
		var boost := (1.5 if sealed else 1.0) + flash * 1.5
		var a := alpha * fade
		_hex(c, Color(BLUE, minf(1.0, a * 0.34 * boost)), Color(BLUE_EDGE, minf(1.0, a * 0.95 * boost)))

func _draw_cracks() -> void:
	var appear := _seg(0.5, 0.9)
	var seal := _seg(0.9, 1.8)
	var vanish := _seg(3.0, DURATION)
	var alpha := appear * (1.0 - vanish)
	if alpha <= 0.0:
		return
	var s := _screen()

	# Cracks: visible before the seal, hidden by it, then quietly creeping back as the glow fades.
	var count := _crack_count()
	var before := 1.0 - seal
	var creep := _seg(2.3, 3.1)
	for i in count:
		var pts: PackedVector2Array = cracks[i]
		var scaled := PackedVector2Array()
		for p in pts:
			scaled.append(Vector2(p.x * s.x, _dome_y(p.x * s.x) + p.y * s.y))
		# Before sealing: yesterday's cracks. After: today's set grows back in, a little at a time.
		var old_crack := i < _crack_count_for(day - 1)
		var shown := before if old_crack else 0.0
		var regrow := creep * (1.0 if old_crack else 0.85)
		var a := alpha * maxf(shown, regrow) * 0.9
		if a <= 0.01:
			continue
		var n := maxi(2, int(ceil(scaled.size() * (1.0 if shown > regrow else maxf(regrow, 0.2)))))
		var part := scaled.slice(0, mini(n, scaled.size()))
		crack_canvas.draw_polyline(part, Color(CRACK_DARK, a * 0.9), 4.0)
		crack_canvas.draw_polyline(part, Color(Color.WHITE, a * 0.9), 1.5)

func _crack_count_for(d: int) -> int:
	var keep := day
	day = d
	var n := _crack_count()
	day = keep
	return n

func _hex(c: Vector2, fill: Color, edge: Color) -> void:
	var pts := PackedVector2Array()
	for k in 6:
		pts.append(c + Vector2.from_angle(deg_to_rad(60 * k + 30)) * (HEX_R - 1.0))
	canvas.draw_colored_polygon(pts, fill)
	pts.append(pts[0])
	canvas.draw_polyline(pts, edge, 1.0)

func _ellipse(c: Vector2, rx: float, ry: float, col: Color, w: float) -> void:
	var pts := PackedVector2Array()
	for k in 33:
		var a := TAU * k / 32.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	canvas.draw_polyline(pts, col, w)

func _shake() -> void:
	if not camera:
		return
	var base := camera.offset
	var tw := camera.create_tween()
	for i in 6:
		tw.tween_property(camera, "offset", base + Vector2(randf_range(-3, 3), randf_range(-2, 2)), 0.035)
	tw.tween_property(camera, "offset", base, 0.05)
