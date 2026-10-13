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
	var hp_before := unit.current_hp
	unit.take_damage(0)
	unit.take_damage(-20)
	_expect(unit.current_hp == hp_before, "Zero and negative damage must not injure a unit.")
	unit.take_damage(50)
	var injured_hp := unit.current_hp
	unit.heal(-20)
	_expect(unit.current_hp == injured_hp, "Negative healing must not damage a unit.")
	unit.heal(9999)
	_expect(unit.current_hp == unit.max_hp, "Healing must respect maximum HP.")
	var grit_before := unit.current_grit
	_expect(not unit.spend_grit(-2), "Negative GRIT cost must be rejected.")
	_expect(unit.current_grit == grit_before, "Negative cost must not create GRIT.")
	unit.restore_grit(-99)
	_expect(unit.current_grit == grit_before, "Negative GRIT restoration must be ignored.")
	unit.spend_grit(3)
	unit.restore_grit(9999)
	_expect(unit.current_grit == unit.max_grit, "Restoring GRIT must respect maximum.")
	unit.take_damage(9999)
	unit.heal(9999)
	_expect(unit.is_downed and unit.current_hp == 0, "Healing cannot silently revive a downed unit.")
	unit.revive(2.0)
	_expect(unit.current_hp == unit.max_hp and not unit.is_downed, "Revive fraction must clamp to maximum HP.")
	unit.take_damage(9999)
	unit.revive(-2.0)
	_expect(unit.current_hp >= 1 and unit.current_hp <= unit.max_hp, "Negative revive fraction must remain bounded.")
	unit.free()
	if failures.is_empty():
		print("BattleUnit boundary tests passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)
