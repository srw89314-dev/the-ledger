class_name Mission01Environment
extends Node2D

@export var draw_props: bool = false

const TILE_WIDTH := 64.0
const TILE_HEIGHT := 32.0

func _ready() -> void:
	queue_redraw()

func grid_to_screen(pos: Vector2i) -> Vector2:
	return Vector2(
		(pos.x - pos.y) * TILE_WIDTH * 0.5,
		(pos.x + pos.y) * TILE_HEIGHT * 0.5
	)

func _diamond(center: Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		center + Vector2(0, -TILE_HEIGHT * 0.5),
		center + Vector2(TILE_WIDTH * 0.5, 0),
		center + Vector2(0, TILE_HEIGHT * 0.5),
		center + Vector2(-TILE_WIDTH * 0.5, 0),
	])

func _draw() -> void:
	if draw_props:
		_draw_props()
	else:
		_draw_floor()

func _draw_floor() -> void:
	for x in range(12):
		for y in range(10):
			var pos := Vector2i(x, y)
			var center := grid_to_screen(pos)
			var base := Color(0.19, 0.20, 0.21, 1.0)
			if (x + y) % 2 == 0:
				base = Color(0.21, 0.22, 0.23, 1.0)
			if x >= 8 and y <= 4:
				base = Color(0.17, 0.19, 0.20, 1.0)
			draw_colored_polygon(_diamond(center), base)

	# industrial lane striping near insertion/extraction
	for pos in [Vector2i(0, 8), Vector2i(0, 9), Vector2i(1, 9)]:
		var c := grid_to_screen(pos)
		draw_line(c + Vector2(-18, -4), c + Vector2(18, 4), Color(0.58, 0.52, 0.18, 0.65), 3.0)

	# subtle concrete seams
	for x in range(1, 11, 2):
		var a := grid_to_screen(Vector2i(x, 0))
		var b := grid_to_screen(Vector2i(x, 9))
		draw_line(a, b, Color(0.10, 0.11, 0.12, 0.35), 1.0)

func _draw_props() -> void:
	# blocked structural/storage masses
	for pos in [Vector2i(5, 3), Vector2i(5, 4), Vector2i(5, 5)]:
		_draw_wall_stack(pos)
	_draw_wall_stack(Vector2i(8, 7))

	# difficult clutter
	for pos in [Vector2i(3, 5), Vector2i(4, 5), Vector2i(6, 6), Vector2i(7, 6)]:
		_draw_clutter(pos)

	# half cover: desks / cabinets
	for pos in [Vector2i(4, 3), Vector2i(6, 3), Vector2i(7, 5), Vector2i(9, 5)]:
		_draw_half_cover(pos)

	# full cover: archive shelving
	for pos in [Vector2i(7, 2), Vector2i(8, 2), Vector2i(8, 5)]:
		_draw_full_cover(pos)

	_draw_evidence_terminal(Vector2i(9, 1))
	_draw_extraction_hint()

func _draw_wall_stack(pos: Vector2i) -> void:
	var c := grid_to_screen(pos)
	var top := PackedVector2Array([
		c + Vector2(-23, -12), c + Vector2(0, -23),
		c + Vector2(23, -12), c + Vector2(0, 0)
	])
	draw_colored_polygon(top, Color(0.25, 0.27, 0.29, 1.0))
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-23, -12), c + Vector2(0, 0),
		c + Vector2(0, 18), c + Vector2(-23, 5)
	]), Color(0.14, 0.15, 0.17, 1.0))
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(23, -12), c + Vector2(0, 0),
		c + Vector2(0, 18), c + Vector2(23, 5)
	]), Color(0.18, 0.19, 0.21, 1.0))

func _draw_half_cover(pos: Vector2i) -> void:
	var c := grid_to_screen(pos)
	draw_rect(Rect2(c + Vector2(-19, -17), Vector2(38, 15)), Color(0.32, 0.27, 0.22, 1.0))
	draw_line(c + Vector2(-17, -2), c + Vector2(-17, 8), Color(0.16, 0.14, 0.12, 1.0), 3.0)
	draw_line(c + Vector2(17, -2), c + Vector2(17, 8), Color(0.16, 0.14, 0.12, 1.0), 3.0)

func _draw_full_cover(pos: Vector2i) -> void:
	var c := grid_to_screen(pos)
	draw_rect(Rect2(c + Vector2(-20, -42), Vector2(40, 40)), Color(0.20, 0.23, 0.25, 1.0))
	for y in [-34, -24, -14]:
		draw_line(c + Vector2(-17, y), c + Vector2(17, y), Color(0.43, 0.46, 0.49, 1.0), 2.0)
	for x in [-11, 0, 11]:
		draw_line(c + Vector2(x, -40), c + Vector2(x, -4), Color(0.12, 0.14, 0.16, 1.0), 1.0)

func _draw_clutter(pos: Vector2i) -> void:
	var c := grid_to_screen(pos)
	draw_rect(Rect2(c + Vector2(-17, -10), Vector2(15, 12)), Color(0.35, 0.29, 0.20, 1.0))
	draw_rect(Rect2(c + Vector2(1, -7), Vector2(13, 10)), Color(0.28, 0.24, 0.19, 1.0))
	draw_line(c + Vector2(-22, 6), c + Vector2(19, -2), Color(0.12, 0.12, 0.12, 1.0), 2.0)

func _draw_evidence_terminal(pos: Vector2i) -> void:
	var c := grid_to_screen(pos)
	draw_rect(Rect2(c + Vector2(-14, -34), Vector2(28, 28)), Color(0.16, 0.19, 0.22, 1.0))
	draw_rect(Rect2(c + Vector2(-10, -30), Vector2(20, 13)), Color(0.67, 0.53, 0.12, 1.0))
	draw_line(c + Vector2(0, -6), c + Vector2(0, 4), Color(0.11, 0.12, 0.13, 1.0), 4.0)
	draw_string(ThemeDB.fallback_font, c + Vector2(-20, -39), "ARCHIVE", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.82, 0.74, 0.45, 1.0))

func _draw_extraction_hint() -> void:
	var c := grid_to_screen(Vector2i(0, 9))
	# partial getaway car beyond the map edge
	draw_rect(Rect2(c + Vector2(-72, -20), Vector2(58, 25)), Color(0.10, 0.13, 0.16, 1.0))
	draw_rect(Rect2(c + Vector2(-58, -31), Vector2(27, 13)), Color(0.19, 0.25, 0.29, 1.0))
	draw_circle(c + Vector2(-58, 8), 7.0, Color(0.05, 0.05, 0.05, 1.0))
	draw_circle(c + Vector2(-25, 8), 7.0, Color(0.05, 0.05, 0.05, 1.0))
