extends SceneTree

var failures: Array[String] = []

func _init() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run() -> void:
	var unit := BattleUnit.new()
	unit.initialize_stats()
	unit.apply_status(StatusEffectFactory.create("stun", 1))
	unit.start_turn()
	_expect(not unit.can_act(), "One-turn stun must block action on its expiry turn.")
	_expect(not unit.can_move(), "One-turn stun must block movement on its expiry turn.")
	unit.end_turn()
	unit.start_turn()
	_expect(unit.can_act() and unit.can_move(), "Expired stun must release the next turn.")
	unit.free()
	var burning := BattleUnit.new()
	burning.unit_id = "burning"
	burning.base_spd = 30
	burning.initialize_stats()
	burning.current_hp = 5
	burning.apply_status(StatusEffectFactory.create("burning", 1))
	var survivor := BattleUnit.new()
	survivor.unit_id = "survivor"
	survivor.initialize_stats()
	var manager := TurnManager.new()
	manager.initialize([burning, survivor])
	_expect(burning.is_downed, "Start-turn damage must down a unit whose HP is exhausted.")
	_expect(manager.current_unit() == survivor, "Turn manager must advance when start-turn status downs the actor.")
	manager.free()
	burning.free()
	survivor.free()
	if failures.is_empty():
		print("Status turn tests passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)
