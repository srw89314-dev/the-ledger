class_name BattleGrid
extends Node2D

const TILE_SIZE := Vector2i(64, 32)
const CARDINAL_DIRECTIONS = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

enum TileType {
	OPEN,
	COVER_HALF,
	COVER_FULL,
	DIFFICULT,
	RESTRICTED,
	FIRE,
	WATER,
	OIL,
	ELEV_1,
	ELEV_2,
	ELEV_3,
	ELEV_4,
	INTERACTABLE,
	BLOCKED,
}

@export var width: int = 12
@export var height: int = 10

var tiles: Array = []


func _ready() -> void:
	if tiles.is_empty():
		reset_grid()


func configure(new_width: int, new_height: int) -> void:
	width = max(1, new_width)
	height = max(1, new_height)
	reset_grid()


func reset_grid() -> void:
	tiles.clear()
	for x in range(width):
		var column: Array = []
		for y in range(height):
			column.append(_new_tile())
		tiles.append(column)


func _new_tile() -> Dictionary:
	return {
		"type": TileType.OPEN,
		"elevation": 0,
		"cover_dirs": [],
		"hazard": false,
		"interactable": "",
		"evidence_id": "",
		"extraction": false,
		"unit": null,
	}


# ── Tile queries and setup ─────────────────────

func valid(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < width and pos.y >= 0 and pos.y < height


func get_tile(pos: Vector2i) -> Dictionary:
	if not valid(pos):
		return {}
	return tiles[pos.x][pos.y]


func set_tile_type(pos: Vector2i, tile_type: int) -> bool:
	var tile := get_tile(pos)
	if tile.is_empty():
		return false
	tile["type"] = tile_type
	return true


func set_cover_directions(pos: Vector2i, directions: Array) -> bool:
	var tile := get_tile(pos)
	if tile.is_empty():
		return false
	tile["cover_dirs"] = directions.duplicate()
	return true


func set_evidence(pos: Vector2i, evidence_id: String) -> bool:
	var tile := get_tile(pos)
	if tile.is_empty():
		return false
	tile["evidence_id"] = evidence_id
	return true


func set_extraction(pos: Vector2i, enabled: bool = true) -> bool:
	var tile := get_tile(pos)
	if tile.is_empty():
		return false
	tile["extraction"] = enabled
	return true


func grid_distance(from_pos: Vector2i, to_pos: Vector2i) -> int:
	return abs(from_pos.x - to_pos.x) + abs(from_pos.y - to_pos.y)


func neighbors(pos: Vector2i) -> Array:
	var result: Array = []
	for direction in CARDINAL_DIRECTIONS:
		var neighbor: Vector2i = pos + direction
		if valid(neighbor):
			result.append(neighbor)
	return result


func elevation(pos: Vector2i) -> int:
	return int(get_tile(pos).get("elevation", 0))


func _blocks_movement(pos: Vector2i) -> bool:
	var tile := get_tile(pos)
	if tile.is_empty():
		return true
	var tile_type: int = int(tile.get("type", TileType.OPEN))
	return tile_type == TileType.BLOCKED or tile_type == TileType.RESTRICTED


func is_traversable(pos: Vector2i, mover: BattleUnit = null) -> bool:
	if _blocks_movement(pos):
		return false

	var occupant: Variant = get_tile(pos).get("unit")
	if occupant == null or occupant == mover:
		return true
	if mover == null:
		return false
	return occupant is BattleUnit and occupant.faction == mover.faction


func is_valid_destination(pos: Vector2i, mover: BattleUnit = null) -> bool:
	if _blocks_movement(pos):
		return false
	var occupant: Variant = get_tile(pos).get("unit")
	return occupant == null or occupant == mover


# ── Movement and pathfinding ───────────────────

func move_cost(from_pos: Vector2i, to_pos: Vector2i) -> int:
	if not valid(from_pos) or not valid(to_pos):
		return 999999
	var tile := get_tile(to_pos)
	var terrain_cost: int = 2 if int(tile.get("type", TileType.OPEN)) == TileType.DIFFICULT else 1
	return terrain_cost + abs(elevation(to_pos) - elevation(from_pos))


func movement_range(unit: BattleUnit) -> Array:
	var result: Array = []
	if unit == null or not valid(unit.grid_position):
		return result

	var search := _movement_search(unit, unit.movement_remaining)
	var costs: Dictionary = search["costs"]
	for pos in costs:
		if pos == unit.grid_position or is_valid_destination(pos, unit):
			result.append(pos)
	return result


func find_path(unit: BattleUnit, destination: Vector2i) -> Array:
	var empty: Array = []
	if unit == null or not valid(unit.grid_position):
		return empty
	if not is_valid_destination(destination, unit):
		return empty

	var search := _movement_search(unit, unit.movement_remaining)
	var costs: Dictionary = search["costs"]
	var previous: Dictionary = search["previous"]
	if not costs.has(destination):
		return empty

	var path: Array = []
	var cursor: Vector2i = destination
	while cursor != unit.grid_position:
		path.push_front(cursor)
		if not previous.has(cursor):
			return empty
		cursor = previous[cursor]
	path.push_front(unit.grid_position)
	return path


func path_cost(path: Array) -> int:
	if path.size() <= 1:
		return 0
	var total := 0
	for index in range(1, path.size()):
		total += move_cost(path[index - 1], path[index])
	return total


func _movement_search(unit: BattleUnit, budget: int) -> Dictionary:
	var start: Vector2i = unit.grid_position
	var costs: Dictionary = {}
	var previous: Dictionary = {}
	var frontier: Array = []
	costs[start] = 0
	frontier.append({"pos": start, "cost": 0})

	while not frontier.is_empty():
		var current: Dictionary = _pop_lowest_cost(frontier)
		var current_pos: Vector2i = current["pos"]
		var current_cost: int = int(current["cost"])

		if current_cost != int(costs.get(current_pos, current_cost)):
			continue

		for next_pos in neighbors(current_pos):
			if not is_traversable(next_pos, unit):
				continue
			var next_cost: int = current_cost + move_cost(current_pos, next_pos)
			if next_cost > budget:
				continue
			if not costs.has(next_pos) or next_cost < int(costs[next_pos]):
				costs[next_pos] = next_cost
				previous[next_pos] = current_pos
				frontier.append({"pos": next_pos, "cost": next_cost})

	return {"costs": costs, "previous": previous}


func _pop_lowest_cost(frontier: Array) -> Dictionary:
	var best_index := 0
	for index in range(1, frontier.size()):
		if int(frontier[index]["cost"]) < int(frontier[best_index]["cost"]):
			best_index = index
	return frontier.pop_at(best_index)


func place_unit(unit: BattleUnit, pos: Vector2i) -> Dictionary:
	if unit == null:
		return _failure("missing_unit")
	if not valid(pos):
		return _failure("out_of_bounds")
	if not is_valid_destination(pos, unit):
		return _failure("destination_unavailable")

	var old_pos: Vector2i = unit.grid_position
	if valid(old_pos):
		var old_tile := get_tile(old_pos)
		if old_tile.get("unit") == unit:
			old_tile["unit"] = null

	var new_tile := get_tile(pos)
	new_tile["unit"] = unit
	unit.grid_position = pos
	return {"success": true, "position": pos}


func move_unit(unit: BattleUnit, destination: Vector2i) -> Dictionary:
	if unit == null:
		return _failure("missing_unit")
	if not unit.can_move():
		return _failure("unit_cannot_move")

	var path := find_path(unit, destination)
	if path.is_empty():
		return _failure("unreachable_destination")

	var cost: int = path_cost(path)
	if cost > unit.movement_remaining:
		return _failure("insufficient_movement")

	var placed := place_unit(unit, destination)
	if not bool(placed.get("success", false)):
		return placed

	unit.movement_remaining -= cost
	unit.has_moved_this_turn = true
	return {
		"success": true,
		"position": destination,
		"path": path,
		"cost": cost,
	}


func remove_unit(unit: BattleUnit) -> bool:
	if unit == null:
		return false
	if valid(unit.grid_position):
		var tile := get_tile(unit.grid_position)
		if tile.get("unit") == unit:
			tile["unit"] = null
	unit.grid_position = Vector2i(-1, -1)
	return true


# ── Cover, elevation, and line of sight ────────

func get_cover_value(pos: Vector2i) -> float:
	match int(get_tile(pos).get("type", TileType.OPEN)):
		TileType.COVER_HALF:
			return 0.25
		TileType.COVER_FULL:
			return 0.50
		_:
			return 0.0


func cover_value(pos: Vector2i) -> float:
	return get_cover_value(pos)


func get_cover_penalty(from_pos: Vector2i, to_pos: Vector2i) -> float:
	var tile := get_tile(to_pos)
	if tile.is_empty():
		return 0.0
	var direction: Vector2i = _direction_sign(from_pos - to_pos)
	if direction in tile.get("cover_dirs", []):
		return get_cover_value(to_pos) * 100.0
	return 0.0


func get_elevation_bonus(from_pos: Vector2i, to_pos: Vector2i) -> float:
	var difference: int = elevation(from_pos) - elevation(to_pos)
	if difference > 0:
		return 10.0
	if difference < 0:
		return -10.0
	return 0.0


func has_line_of_sight(from_pos: Vector2i, to_pos: Vector2i) -> bool:
	if not valid(from_pos) or not valid(to_pos):
		return false

	var dx: int = to_pos.x - from_pos.x
	var dy: int = to_pos.y - from_pos.y
	var steps: int = maxi(absi(dx), absi(dy))
	if steps == 0:
		return true

	for index in range(1, steps):
		var sample: Vector2i = Vector2i(
			roundi(from_pos.x + dx * float(index) / steps),
			roundi(from_pos.y + dy * float(index) / steps)
		)
		var tile_type: int = int(get_tile(sample).get("type", TileType.OPEN))
		if tile_type == TileType.BLOCKED or tile_type == TileType.COVER_FULL:
			return false
	return true


func los(from_pos: Vector2i, to_pos: Vector2i) -> bool:
	return has_line_of_sight(from_pos, to_pos)


func _direction_sign(value: Vector2i) -> Vector2i:
	return Vector2i(_axis_sign(value.x), _axis_sign(value.y))


func _axis_sign(value: int) -> int:
	if value > 0:
		return 1
	if value < 0:
		return -1
	return 0


# ── Evidence and extraction ────────────────────

func has_evidence(pos: Vector2i) -> bool:
	return str(get_tile(pos).get("evidence_id", "")) != ""


func collect_evidence(pos: Vector2i) -> String:
	var tile := get_tile(pos)
	if tile.is_empty():
		return ""
	var evidence_id := str(tile.get("evidence_id", ""))
	if evidence_id != "":
		tile["evidence_id"] = ""
	return evidence_id


func is_extraction(pos: Vector2i) -> bool:
	return bool(get_tile(pos).get("extraction", false))


# ── Knockback ──────────────────────────────────

func apply_knockback(
	unit: BattleUnit,
	away_from: Vector2i,
	tiles_to_move: int
) -> Dictionary:
	if unit == null or not valid(unit.grid_position):
		return _failure("invalid_unit_position")
	if tiles_to_move <= 0:
		return {"success": true, "tiles_moved": 0, "collision": false}

	var direction := _knockback_direction(unit.grid_position - away_from)
	if direction == Vector2i.ZERO:
		return _failure("missing_direction")

	var moved: int = 0
	for _index in range(tiles_to_move):
		var next_pos: Vector2i = unit.grid_position + direction
		if (
			not valid(next_pos)
			or _blocks_movement(next_pos)
			or get_tile(next_pos).get("unit") != null
		):
			unit.take_damage(10)
			return {
				"success": true,
				"tiles_moved": moved,
				"collision": true,
			}

		var drop: int = elevation(unit.grid_position) - elevation(next_pos)
		if drop > 0:
			unit.take_damage(drop * 15)

		var placed := place_unit(unit, next_pos)
		if not bool(placed.get("success", false)):
			return _failure("knockback_placement_failed")
		moved += 1

	return {"success": true, "tiles_moved": moved, "collision": false}


func _knockback_direction(delta: Vector2i) -> Vector2i:
	if abs(delta.x) >= abs(delta.y) and delta.x != 0:
		return Vector2i(_axis_sign(delta.x), 0)
	if delta.y != 0:
		return Vector2i(0, _axis_sign(delta.y))
	return Vector2i.ZERO


func _failure(reason: String) -> Dictionary:
	return {"success": false, "reason": reason}
