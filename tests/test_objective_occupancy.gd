extends SceneTree

var failures: Array[String] = []

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	root.get_node("ChapterCampaign").mission_index = 0
	var battle = load("res://scenes/battle/BattleScene.tscn").instantiate()
	root.add_child(battle)
	await process_frame
	var knox: BattleUnit = battle.units[0]
	var guard: BattleUnit = battle.units[3]
	var evidence := Vector2i(9, 1)
	_expect(bool(battle.grid.place_unit(guard, evidence).get("success", false)), "Fixture places guard on evidence")
	guard.position = battle.grid_to_screen(evidence)
	guard.take_damage(guard.max_hp)
	_expect(guard.is_downed, "Damage downs guard")
	_expect(battle.grid.get_tile(evidence).get("unit") == null, "Downed signal immediately releases objective occupancy")
	_expect(battle.grid.has_evidence(evidence), "Objective remains intact after guard falls")
	_expect(guard.position == battle.grid_to_screen(evidence), "Downed guard stays visually on battlefield")
	_expect(bool(battle.grid.place_unit(knox, Vector2i(10, 1)).get("success", false)), "Fixture places active Knox beside objective")
	battle.begin_move_mode()
	_expect(bool(battle.try_move_selected(evidence).get("success", false)), "Crew can move legally onto fallen guard objective")
	_expect(battle.try_collect_evidence(knox) == "EVIDENCE_A", "Previously blocked evidence can be interacted with")
	battle.queue_free()
	await process_frame
	if failures.is_empty():
		print("Objective occupancy tests passed.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
