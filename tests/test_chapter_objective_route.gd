extends "res://tests/test_chapter_tactical.gd"

func _run() -> void:
	seed(61013)
	root.get_node("ChapterCampaign").mission_index = 0
	var battle = load("res://scenes/battle/BattleScene.tscn").instantiate()
	battle.enemy_delay = 0.001
	root.add_child(battle)
	await process_frame
	var turns := 0
	var timeout_at := Time.get_ticks_msec() + 60000
	while not battle.battle_finished and turns < 100 and Time.get_ticks_msec() < timeout_at:
		var unit = battle.turn_manager.current_unit()
		if unit.faction != "crew":
			await process_frame
			continue
		turns += 1
		var enemies: Array = battle.units.filter(func(u): return u.faction != "crew" and not u.is_downed and not u.is_surrendered)
		if enemies.size() > 1:
			_play_turn(battle, unit)
		elif unit.unit_id == "knox":
			var goal := Vector2i(9, 1) if not battle.required_evidence_secured() else Vector2i(0, 8)
			_move(battle, unit, _toward(battle, unit, goal))
			if not battle.battle_finished and battle.grid.has_evidence(unit.grid_position):
				if battle.try_collect_evidence(unit) != "":
					interactions += 1
		elif unit.unit_id == "dom":
			_move(battle, unit, _toward(battle, unit, Vector2i(0, 8)))
		if not battle.battle_finished:
			battle.end_current_turn()
		await process_frame
	var living_enemies: Array = battle.units.filter(func(u): return u.faction != "crew" and not u.is_downed and not u.is_surrendered)
	print("OBJECTIVE ROUTE result=%s rounds=%d turns=%d moves=%d attacks=%d enemies_alive=%d" % [battle.mission_result, battle.turn_manager.round_number, turns, moves, attacks, living_enemies.size()])
	_expect(battle.mission_result == "success", "Evidence-first route wins through legal movement and interaction")
	_expect(not living_enemies.is_empty(), "Objective victory leaves at least one guard alive")
	_expect(interactions == 1, "Route collects real evidence")
	battle.queue_free()
	await process_frame
	if failures.is_empty():
		print("Chapter objective route tests passed.")
		quit(0)
	else:
		_finish()

func _toward(battle, unit, goal: Vector2i) -> Vector2i:
	# Reverse flood-fill ranks destinations by navigable distance without changing
	# the grid or movement budget; the controller still validates each actual move.
	var distances: Dictionary = {goal: 0}
	var frontier: Array[Vector2i] = [goal]
	while not frontier.is_empty():
		var pos: Vector2i = frontier.pop_front()
		for neighbor in battle.grid.neighbors(pos):
			if not distances.has(neighbor) and battle.grid.is_traversable(neighbor, unit):
				distances[neighbor] = int(distances[pos]) + 1
				frontier.append(neighbor)
	var destination: Vector2i = unit.grid_position
	var closest := 999999
	for tile in battle.grid.movement_range(unit):
		var distance: int = int(distances.get(tile, 999999))
		if distance < closest:
			closest = distance
			destination = tile
	return destination
