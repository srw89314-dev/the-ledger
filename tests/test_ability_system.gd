extends SceneTree

var failures: Array[String] = []
var fixtures: Array[Node] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_invalid_target_does_not_spend_grit()
	_test_out_of_range_does_not_spend_grit()
	_test_line_of_sight_does_not_spend_grit()
	_test_valid_attack_spends_grit_and_sets_cooldown()

	for fixture in fixtures:
		fixture.free()
	fixtures.clear()

	if failures.is_empty():
		print("AbilitySystem tests passed.")
		quit(0)
		return

	for failure in failures:
		push_error(failure)
	quit(1)


func _unit(faction: String, position: Vector2i) -> BattleUnit:
	var unit := BattleUnit.new()
	fixtures.append(unit)
	unit.faction = faction
	unit.base_aim = 100
	unit.initialize_stats()
	unit.grid_position = position
	return unit


func _ability() -> Ability:
	var ability := Ability.new()
	ability.ability_id = "test_attack"
	ability.grit_cost = 2
	ability.cooldown_turns = 1
	ability.range_min = 1
	ability.range_max = 3
	ability.targets = "enemy"
	ability.effect_type = "damage"
	ability.base_power = 10
	ability.can_crit = false
	return ability


func _grid() -> BattleGrid:
	var grid := BattleGrid.new()
	fixtures.append(grid)
	grid.configure(6, 6)
	return grid


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _test_invalid_target_does_not_spend_grit() -> void:
	var grid := _grid()
	var user := _unit("crew", Vector2i(0, 0))
	var ally := _unit("crew", Vector2i(0, 1))
	grid.place_unit(user, user.grid_position)
	grid.place_unit(ally, ally.grid_position)
	var grit_before := user.current_grit
	var result := AbilitySystem.execute(user, _ability(), ally, grid, [user, ally])
	_expect(not bool(result["success"]), "Ally should be invalid for an enemy ability.")
	_expect(user.current_grit == grit_before, "Invalid target must not spend GRIT.")


func _test_out_of_range_does_not_spend_grit() -> void:
	var grid := _grid()
	var user := _unit("crew", Vector2i(0, 0))
	var enemy := _unit("csd", Vector2i(5, 5))
	grid.place_unit(user, user.grid_position)
	grid.place_unit(enemy, enemy.grid_position)
	var grit_before := user.current_grit
	var result := AbilitySystem.execute(user, _ability(), enemy, grid, [user, enemy])
	_expect(result["failure_reason"] == "target_out_of_range", "Range should be enforced.")
	_expect(user.current_grit == grit_before, "Out-of-range ability must not spend GRIT.")


func _test_line_of_sight_does_not_spend_grit() -> void:
	var grid := _grid()
	var user := _unit("crew", Vector2i(0, 0))
	var enemy := _unit("csd", Vector2i(2, 0))
	grid.place_unit(user, user.grid_position)
	grid.place_unit(enemy, enemy.grid_position)
	grid.set_tile_type(Vector2i(1, 0), BattleGrid.TileType.COVER_FULL)
	var grit_before := user.current_grit
	var result := AbilitySystem.execute(user, _ability(), enemy, grid, [user, enemy])
	_expect(
		result["failure_reason"] == "line_of_sight_blocked",
		"Full cover should block required line of sight."
	)
	_expect(user.current_grit == grit_before, "Blocked ability must not spend GRIT.")


func _test_valid_attack_spends_grit_and_sets_cooldown() -> void:
	var grid := _grid()
	var user := _unit("crew", Vector2i(0, 0))
	var enemy := _unit("csd", Vector2i(0, 2))
	grid.place_unit(user, user.grid_position)
	grid.place_unit(enemy, enemy.grid_position)
	var ability := _ability()
	var grit_before := user.current_grit
	var hp_before := enemy.current_hp
	var result := AbilitySystem.execute(user, ability, enemy, grid, [user, enemy])
	_expect(bool(result["success"]), "Valid ability should succeed.")
	_expect(user.current_grit == grit_before - 2, "Valid ability should spend GRIT.")
	_expect(enemy.current_hp < hp_before, "Valid attack should damage target.")
	_expect(user.ability_cooldowns.has("test_attack"), "Cooldown should be recorded.")
