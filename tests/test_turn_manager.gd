extends SceneTree

var failures: Array[String] = []
var fixtures: Array[Node] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_speed_order()
	_test_down_units_are_skipped()
	_test_round_advance()
	_test_empty_battle()

	for fixture in fixtures:
		fixture.free()
	fixtures.clear()

	if failures.is_empty():
		print("TurnManager tests passed.")
		quit(0)
		return

	for failure in failures:
		push_error(failure)
	quit(1)


func _unit(id: String, speed: int) -> BattleUnit:
	var unit := BattleUnit.new()
	fixtures.append(unit)
	unit.unit_id = id
	unit.base_spd = speed
	unit.initialize_stats()
	return unit


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _test_speed_order() -> void:
	var slow := _unit("slow", 10)
	var fast := _unit("fast", 30)
	var medium := _unit("medium", 20)
	var order := TurnManager.get_turn_order([slow, fast, medium])
	_expect(order == [fast, medium, slow], "Turn order should sort by SPD descending.")


func _test_down_units_are_skipped() -> void:
	var active := _unit("active", 10)
	var down := _unit("down", 30)
	down.is_downed = true
	var order := TurnManager.get_turn_order([active, down])
	_expect(order == [active], "Downed units should not receive turns.")


func _test_round_advance() -> void:
	var manager := TurnManager.new()
	fixtures.append(manager)
	var first := _unit("first", 30)
	var second := _unit("second", 20)
	manager.initialize([second, first])
	_expect(manager.current_unit() == first, "Fastest unit should begin the round.")
	manager.advance_turn()
	_expect(manager.current_unit() == second, "Second unit should follow.")
	manager.advance_turn()
	_expect(manager.round_number == 2, "Advancing past final unit should start round two.")
	_expect(manager.current_unit() == first, "Round two should rebuild SPD order.")


func _test_empty_battle() -> void:
	var manager := TurnManager.new()
	fixtures.append(manager)
	manager.initialize([])
	_expect(manager.current_unit() == null, "Empty battle should have no current unit.")
	_expect(manager.current_index == -1, "Empty battle should use an invalid current index.")
