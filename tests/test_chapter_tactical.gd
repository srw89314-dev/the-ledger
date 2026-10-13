extends SceneTree

# Main paths use only the same commands available to a player. Mission index
# selects the map under test; combat stats, positions and results are not injected.
var failures: Array[String] = []
var completed: Array[String] = []
var moves := 0
var attacks := 0
var interactions := 0
var enemy_turns := 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var campaign = root.get_node("ChapterCampaign")
	for index in range(3):
		seed(61013 + index)
		campaign.mission_index = index
		var battle = load("res://scenes/battle/BattleScene.tscn").instantiate()
		battle.enemy_delay = 0.001
		root.add_child(battle)
		await process_frame
		_expect(battle.mission_index == index, "Mission index selects map %d" % index)
		_expect(not battle.select_unit(battle.units[1]), "Inactive crew cannot be selected")
		_expect(battle.try_collect_evidence(battle.units[1]) == "", "Inactive crew cannot interact")
		var start_moves := moves
		var start_attacks := attacks
		var start_enemy := enemy_turns
		var turns := 0
		var last_enemy = null
		var timeout_at := Time.get_ticks_msec() + 90000
		while not battle.battle_finished and turns < 300 and Time.get_ticks_msec() < timeout_at:
			var unit = battle.turn_manager.current_unit()
			if unit == null:
				break
			if unit.faction != "crew":
				if unit != last_enemy:
					enemy_turns += 1
					last_enemy = unit
				# Commands must not advance an enemy-owned turn.
				battle.end_current_turn()
				_expect(battle.turn_manager.current_unit() == unit, "Wait cannot skip enemy turn")
				await process_frame
				continue
			last_enemy = null
			turns += 1
			_play_turn(battle, unit)
			if not battle.battle_finished:
				battle.end_current_turn()
			await process_frame
		var summary: Dictionary = battle.results_summary()
		print("TACTICAL map=%d result=%s turns=%d rounds=%d moves=%d attacks=%d enemy_turns=%d evidence=%s" % [index, battle.mission_result, turns, battle.turn_manager.round_number, moves-start_moves, attacks-start_attacks, enemy_turns-start_enemy, str(battle.secured_evidence)])
		_expect(battle.mission_result == "success", "Mission %d completed through legal commands" % index)
		_expect(moves > start_moves and attacks > start_attacks and enemy_turns > start_enemy, "Mission %d exercises movement, attacks and actual enemy turns" % index)
		_expect(battle.required_evidence_secured(), "Mission %d required evidence collected" % index)
		if index == 2:
			_expect(bool(summary.get("witness", false)), "Final mission dispatcher rescued through interaction")
		if battle.mission_result == "success":
			completed.append(str(summary.get("mission_id", index)))
		battle.queue_free()
		await process_frame
	await _failure_retry()
	_finish()

func _play_turn(battle, unit) -> void:
	var enemies: Array = battle.units.filter(func(u): return u.faction != "crew" and not u.is_downed and not u.is_surrendered)
	if not enemies.is_empty():
		# Fire first when possible; then advance into a legal firing position.
		_fire(battle, enemies)
		var destination: Vector2i = unit.grid_position
		var best_score := -INF
		var ability: Ability = battle.get_normal_attack(unit)
		for tile in battle.grid.movement_range(unit):
			var distance := 999
			var can_fire := false
			for enemy in enemies:
				var d: int = battle.grid.grid_distance(tile, enemy.grid_position)
				distance = mini(distance, d)
				if d >= ability.range_min and d <= ability.range_max and battle.grid.has_line_of_sight(tile, enemy.grid_position):
					can_fire = true
			var score: float = -distance + (10.0 if can_fire and unit.can_act() else 0.0) + battle.grid.get_cover_value(tile)
			if score > best_score:
				best_score = score
				destination = tile
		_move(battle, unit, destination)
		_fire(battle, enemies)
		return
	# Once the threat is cleared, collect optional records before the required
	# authorization, then route a surviving crew member to extraction.
	var destinations: Array[Vector2i] = []
	for entry in battle.mission_data.get("evidence", []):
		if str(entry["id"]) not in battle.secured_evidence and str(entry["id"]) not in battle.mission_data.get("required", []):
			destinations.append(Vector2i(entry["pos"][0], entry["pos"][1]))
	if destinations.is_empty():
		for entry in battle.mission_data.get("evidence", []):
			if str(entry["id"]) not in battle.secured_evidence:
				destinations.append(Vector2i(entry["pos"][0], entry["pos"][1]))
	if destinations.is_empty():
		for entry in battle.mission_data.get("extraction", []):
			destinations.append(Vector2i(entry[0], entry[1]))
	if destinations.is_empty():
		return
	var desired: Vector2i = destinations[0]
	var destination := _toward(battle, unit, desired)
	_move(battle, unit, destination)
	if not battle.battle_finished and battle.grid.has_evidence(unit.grid_position):
		var collected: String = battle.try_collect_evidence(unit)
		if collected != "":
			interactions += 1

func _toward(battle, unit, goal: Vector2i) -> Vector2i:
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

func _move(battle, unit, destination: Vector2i) -> void:
	if destination == unit.grid_position or not unit.can_move():
		return
	battle.begin_move_mode()
	var result: Dictionary = battle.try_move_selected(destination)
	_expect(bool(result.get("success", false)), "Highlighted reachable destination moves legally")
	if bool(result.get("success", false)):
		moves += 1

func _fire(battle, enemies: Array) -> void:
	var unit = battle.turn_manager.current_unit()
	if not unit.can_act():
		return
	battle.begin_special_skill_mode()
	if not _fire_target(battle, enemies):
		battle.begin_normal_attack_mode()
		_fire_target(battle, enemies)

func _fire_target(battle, enemies: Array) -> bool:
	for enemy in enemies:
		if not enemy.is_downed and enemy.grid_position in battle.highlighted_tiles:
			var result: Dictionary = battle.try_execute_selected_ability(enemy)
			_expect(bool(result.get("success", false)), "Valid target attack executes legally")
			if bool(result.get("success", false)):
				attacks += 1
				return true
	return false

func _failure_retry() -> void:
	# Failure regression deliberately applies damage, independently of the legal
	# success paths. Retry must reload a fresh mission, rather than revive stale state.
	root.get_node("ChapterCampaign").mission_index = 2
	var packed: PackedScene = load("res://scenes/battle/BattleScene.tscn")
	var battle = packed.instantiate()
	battle.enemy_delay = 0.001
	root.add_child(battle)
	current_scene = battle
	await process_frame
	for unit in battle.units:
		if unit.faction == "crew":
			unit.take_damage(99999)
	_expect(battle._evaluate_mission() == "failure", "All crew down triggers defeat")
	battle.retry_battle()
	await process_frame
	await process_frame
	var retried = current_scene
	_expect(retried != null and retried != battle, "Retry replaces failed scene")
	if retried != null:
		_expect(not retried.battle_finished and retried.mission_index == 2, "Retry preserves selected mission and resets battle")
		_expect(retried.secured_evidence.is_empty(), "Retry clears collected evidence")
		for unit in retried.units:
			if unit.faction == "crew":
				_expect(not unit.is_downed and unit.current_hp == unit.max_hp, "Retry restores crew health")
		retried.queue_free()
		await process_frame

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _finish() -> void:
	if failures.is_empty():
		print("Chapter tactical legal-command paths passed: %s. Moves=%d attacks=%d interactions=%d enemy turns=%d; defeat/retry passed." % [str(completed), moves, attacks, interactions, enemy_turns])
		print("Chapter tactical tests passed.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
