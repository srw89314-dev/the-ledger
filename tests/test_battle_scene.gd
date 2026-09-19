extends SceneTree

var failures: Array[String] = []

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/battle/BattleScene.tscn") as PackedScene
	_expect(packed != null, "BattleScene should load as a PackedScene.")
	if packed == null:
		_finish()
		return

	var battle := packed.instantiate() as BattleScene
	_expect(battle != null, "BattleScene should instantiate.")
	if battle == null:
		_finish()
		return

	root.add_child(battle)
	await process_frame

	_expect(battle.units.size() == 6, "Playable v0.1 should spawn six units.")
	_expect(battle.turn_manager.current_unit() != null, "TurnManager should have an active unit.")
	_expect(battle.turn_manager.current_unit().unit_id == "knox", "Knox should begin the first round.")
	_expect(battle.grid.has_evidence(Vector2i(9, 1)), "Evidence tile should exist.")
	_expect(battle.grid.is_extraction(Vector2i(0, 8)), "Extraction zone should exist.")
	_expect(battle.screen_to_grid(battle.grid_to_screen(Vector2i(4, 6))) == Vector2i(4, 6), "Grid/screen conversion should round-trip.")

	battle.queue_free()
	await process_frame
	_finish()

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _finish() -> void:
	if failures.is_empty():
		print("BattleScene smoke tests passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)
