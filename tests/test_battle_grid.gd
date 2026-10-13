extends SceneTree

var failures: Array[String] = []
var fixtures: Array[Node] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_bounds_and_terrain()
	_test_occupancy_and_allied_traversal()
	_test_full_path_cost()
	_test_cover_and_line_of_sight()
	_test_evidence_and_extraction()
	_test_knockback_collision()

	for fixture in fixtures:
		fixture.free()
	fixtures.clear()

	if failures.is_empty():
		print("BattleGrid tests passed.")
		quit(0)
		return

	for failure in failures:
		push_error(failure)
	quit(1)


func _new_grid(size: Vector2i = Vector2i(5, 5)) -> BattleGrid:
	var grid := BattleGrid.new()
	fixtures.append(grid)
	grid.configure(size.x, size.y)
	return grid


func _new_unit(faction: String = "crew", movement: int = 4) -> BattleUnit:
	var unit := BattleUnit.new()
	fixtures.append(unit)
	unit.faction = faction
	unit.base_mov = movement
	unit.initialize_stats()
	return unit


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _test_bounds_and_terrain() -> void:
	var grid := _new_grid(Vector2i(3, 3))
	_expect(grid.valid(Vector2i(0, 0)), "Origin should be valid.")
	_expect(grid.valid(Vector2i(2, 2)), "Last tile should be valid.")
	_expect(not grid.valid(Vector2i(3, 2)), "Outside x bound should be invalid.")
	grid.set_tile_type(Vector2i(1, 1), BattleGrid.TileType.DIFFICULT)
	_expect(
		grid.move_cost(Vector2i(1, 0), Vector2i(1, 1)) == 2,
		"Difficult terrain should cost two movement points."
	)


func _test_occupancy_and_allied_traversal() -> void:
	var grid := _new_grid()
	var mover := _new_unit("crew", 4)
	var ally := _new_unit("crew", 4)
	var enemy := _new_unit("csd", 4)
	grid.place_unit(mover, Vector2i(0, 0))
	grid.place_unit(ally, Vector2i(1, 0))
	grid.place_unit(enemy, Vector2i(0, 1))

	var reachable := grid.movement_range(mover)
	_expect(Vector2i(2, 0) in reachable, "Mover should traverse through an ally.")
	_expect(
		not (Vector2i(1, 0) in reachable),
		"An allied occupied tile should not be a destination."
	)
	_expect(
		not (Vector2i(0, 1) in reachable),
		"An enemy occupied tile should block movement."
	)


func _test_full_path_cost() -> void:
	var grid := _new_grid()
	var mover := _new_unit("crew", 4)
	grid.place_unit(mover, Vector2i(0, 0))
	var result := grid.move_unit(mover, Vector2i(2, 0))
	_expect(bool(result.get("success", false)), "Two-tile move should succeed.")
	_expect(int(result.get("cost", -1)) == 2, "Move should charge the full path cost.")
	_expect(mover.movement_remaining == 2, "Movement remaining should reflect full cost.")


func _test_cover_and_line_of_sight() -> void:
	var grid := _new_grid()
	var defender := Vector2i(2, 2)
	grid.set_tile_type(defender, BattleGrid.TileType.COVER_HALF)
	grid.set_cover_directions(defender, [Vector2i(0, -1)])
	_expect(
		grid.get_cover_penalty(Vector2i(2, 0), defender) == 25.0,
		"Directional half cover should apply a 25-point hit penalty."
	)

	grid.set_tile_type(Vector2i(1, 0), BattleGrid.TileType.COVER_FULL)
	_expect(
		not grid.has_line_of_sight(Vector2i(0, 0), Vector2i(2, 0)),
		"Full cover between units should block line of sight."
	)


func _test_evidence_and_extraction() -> void:
	var grid := _new_grid()
	var evidence_pos := Vector2i(3, 3)
	grid.set_evidence(evidence_pos, "calloway_manifest")
	grid.set_extraction(Vector2i(4, 4))
	_expect(grid.has_evidence(evidence_pos), "Evidence tile should report evidence.")
	_expect(
		grid.collect_evidence(evidence_pos) == "calloway_manifest",
		"Collecting evidence should return its identifier."
	)
	_expect(not grid.has_evidence(evidence_pos), "Evidence should clear after collection.")
	_expect(grid.is_extraction(Vector2i(4, 4)), "Extraction tile should be detected.")


func _test_knockback_collision() -> void:
	var grid := _new_grid()
	var target := _new_unit("csd", 4)
	var blocker := _new_unit("crew", 4)
	grid.place_unit(target, Vector2i(1, 0))
	grid.place_unit(blocker, Vector2i(2, 0))
	var hp_before := target.current_hp
	var result := grid.apply_knockback(target, Vector2i(0, 0), 1)
	_expect(bool(result.get("collision", false)), "Occupied knockback tile should collide.")
	_expect(target.grid_position == Vector2i(1, 0), "Collision must not overwrite occupant.")
	_expect(target.current_hp == hp_before - 10, "Collision should apply flat damage.")
