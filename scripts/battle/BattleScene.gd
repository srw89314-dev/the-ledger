class_name BattleScene
extends Node2D

const GRID_WIDTH := 12
const GRID_HEIGHT := 10
const TILE_WIDTH := 64.0
const TILE_HEIGHT := 32.0

@onready var grid: BattleGrid = $BattleGrid
@onready var units_root: Node2D = $Units
@onready var turn_manager: TurnManager = $TurnManager

var units: Array = []
var selected_unit: BattleUnit = null
var highlighted_tiles: Array = []
var secured_evidence: Array[String] = []
var battle_finished := false

func _ready() -> void:
	grid.configure(GRID_WIDTH, GRID_HEIGHT)
	_configure_graybox_map()
	queue_redraw()

func grid_to_screen(pos: Vector2i) -> Vector2:
	return Vector2(
		(pos.x - pos.y) * TILE_WIDTH * 0.5,
		(pos.x + pos.y) * TILE_HEIGHT * 0.5
	)

func screen_to_grid(screen_pos: Vector2) -> Vector2i:
	var gx := (screen_pos.x / (TILE_WIDTH * 0.5) + screen_pos.y / (TILE_HEIGHT * 0.5)) * 0.5
	var gy := (screen_pos.y / (TILE_HEIGHT * 0.5) - screen_pos.x / (TILE_WIDTH * 0.5)) * 0.5
	return Vector2i(roundi(gx), roundi(gy))

func select_unit(unit: BattleUnit) -> bool:
	if battle_finished or unit == null or unit.is_downed or unit.is_surrendered:
		return false
	if unit.faction != "crew":
		return false
	if turn_manager.current_unit() != null and turn_manager.current_unit() != unit:
		return false
	selected_unit = unit
	highlighted_tiles = grid.movement_range(unit)
	queue_redraw()
	return true

func clear_selection() -> void:
	selected_unit = null
	highlighted_tiles.clear()
	queue_redraw()

func try_move_selected(destination: Vector2i) -> Dictionary:
	if selected_unit == null:
		return {"success": false, "reason": "no_selected_unit"}
	var result := grid.move_unit(selected_unit, destination)
	if bool(result.get("success", false)):
		selected_unit.position = grid_to_screen(selected_unit.grid_position)
		highlighted_tiles = grid.movement_range(selected_unit)
		queue_redraw()
	return result

func try_collect_evidence(unit: BattleUnit) -> String:
	if unit == null or unit.faction != "crew":
		return ""
	var evidence_id := grid.collect_evidence(unit.grid_position)
	if evidence_id != "" and not secured_evidence.has(evidence_id):
		secured_evidence.append(evidence_id)
	_evaluate_mission()
	queue_redraw()
	return evidence_id

func _evaluate_mission() -> String:
	if battle_finished:
		return "finished"
	var eligible_crew := units.filter(func(candidate):
		return candidate is BattleUnit and candidate.faction == "crew" and not candidate.is_downed and not candidate.is_surrendered
	)
	if eligible_crew.is_empty():
		battle_finished = true
		return "failure"
	if secured_evidence.has("EVIDENCE_A"):
		for candidate in eligible_crew:
			if grid.is_extraction(candidate.grid_position):
				battle_finished = true
				return "success"
	return "ongoing"

func _configure_graybox_map() -> void:
	for pos in [Vector2i(5,3), Vector2i(5,4), Vector2i(5,5), Vector2i(8,7)]:
		grid.set_tile_type(pos, BattleGrid.TileType.BLOCKED)
	for pos in [Vector2i(3,5), Vector2i(4,5), Vector2i(6,6), Vector2i(7,6)]:
		grid.set_tile_type(pos, BattleGrid.TileType.DIFFICULT)
	for pos in [Vector2i(4,3), Vector2i(6,3), Vector2i(7,5), Vector2i(9,5)]:
		grid.set_tile_type(pos, BattleGrid.TileType.COVER_HALF)
	for pos in [Vector2i(7,2), Vector2i(8,2), Vector2i(8,5)]:
		grid.set_tile_type(pos, BattleGrid.TileType.COVER_FULL)
	grid.set_evidence(Vector2i(9,1), "EVIDENCE_A")
	for pos in [Vector2i(0,8), Vector2i(0,9), Vector2i(1,9)]:
		grid.set_extraction(pos)

func _draw() -> void:
	for x in range(grid.width):
		for y in range(grid.height):
			var pos := Vector2i(x, y)
			var center := grid_to_screen(pos)
			var points := PackedVector2Array([
				center + Vector2(0, -TILE_HEIGHT * 0.5),
				center + Vector2(TILE_WIDTH * 0.5, 0),
				center + Vector2(0, TILE_HEIGHT * 0.5),
				center + Vector2(-TILE_WIDTH * 0.5, 0),
			])
			var fill := Color(0.18, 0.20, 0.22, 1.0)
			var tile := grid.get_tile(pos)
			if bool(tile.get("extraction", false)):
				fill = Color(0.12, 0.35, 0.25, 1.0)
			elif str(tile.get("evidence_id", "")) != "":
				fill = Color(0.55, 0.43, 0.12, 1.0)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.BLOCKED:
				fill = Color(0.10, 0.10, 0.11, 1.0)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.DIFFICULT:
				fill = Color(0.28, 0.24, 0.20, 1.0)
			if pos in highlighted_tiles:
				fill = fill.lightened(0.25)
			draw_colored_polygon(points, fill)
			draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[3],points[0]]), Color(0.55,0.58,0.60,1.0), 1.0)
