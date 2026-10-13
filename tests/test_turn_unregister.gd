extends SceneTree

var failures: Array[String] = []

func _init() -> void:
	call_deferred("_run")

func _unit(id: String, speed: int) -> BattleUnit:
	var unit := BattleUnit.new()
	unit.unit_id = id
	unit.base_spd = speed
	unit.initialize_stats()
	return unit

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var first := _unit("first", 30)
	var second := _unit("second", 20)
	var last := _unit("last", 10)
	var manager := TurnManager.new()
	manager.initialize([first, second, last])
	manager.advance_turn()
	manager.unregister_unit(first)
	_expect(manager.current_unit() == second, "Removing an earlier unit must preserve the current actor.")
	manager.advance_turn()
	_expect(manager.current_unit() == last, "Earlier removal must not skip the next actor.")
	manager.free()
	manager = TurnManager.new()
	manager.initialize([first, second, last])
	manager.advance_turn()
	manager.advance_turn()
	manager.unregister_unit(last)
	_expect(manager.round_number == 2, "Removing the final current actor must begin the next round.")
	_expect(manager.current_unit() == first, "Next round after current tail removal must start at the fastest survivor.")
	manager.free()
	manager = TurnManager.new()
	manager.initialize([first, second, last])
	second.is_surrendered = true
	manager.unregister_unit(first)
	_expect(manager.current_unit() == last, "Removing current actor must skip ineligible successors.")
	manager.unregister_unit(last)
	_expect(manager.current_unit() == null, "No eligible actors must exhaust battle even with surrendered survivors.")
	manager.free()
	first.free()
	second.free()
	last.free()
	if failures.is_empty():
		print("TurnManager unregister tests passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)
