extends "res://tests/test_chapter_tactical.gd"

# Full acceptance route reuses the legal tactical solver, while navigating the
# actual menu, opening choice, hubs, mission-result transitions and ending.
func _run() -> void:
	var campaign = root.get_node("ChapterCampaign")
	var game = root.get_node("GameData")
	campaign.save_path = "user://chapter_e2e_test.json"
	campaign.phase = "menu"
	change_scene_to_file("res://scenes/main/Main.tscn")
	await process_frame
	await process_frame
	var main = current_scene
	_press(main, "New Game — Chapter One")
	_expect(campaign.phase == "opening", "New Game opens narrative")
	_expect(_has_text(main, "THE SPARK"), "Opening narrative renders")
	_press(main, "Promise Dom: protect the crew")
	_expect(campaign.phase == "briefing", "Opening choice reaches mission-one hub")
	_expect(campaign.flags.get("crew_promise", "") == "protect", "Opening choice persists")
	var initial_cash: int = game.cash
	for index in range(3):
		seed(61013 + index)
		main = current_scene
		_expect(campaign.mission_index == index, "Connected route selects mission %d" % index)
		if index == 2:
			_press(main, "Plan: deliver privately to Reyes")
		_press(main, "Deploy crew")
		await process_frame
		var battle = main.current_scene
		_expect(battle is BattleScene, "Deploy creates tactical scene")
		battle.enemy_delay = 0.001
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
				await process_frame
				continue
			last_enemy = null
			turns += 1
			_play_turn(battle, unit)
			if not battle.battle_finished:
				battle.end_current_turn()
			await process_frame
		print("E2E mission=%d result=%s rounds=%d evidence=%s" % [index, battle.mission_result, battle.turn_manager.round_number, str(battle.secured_evidence)])
		_expect(battle.mission_result == "success", "Connected mission %d legally completes" % index)
		if battle.mission_result != "success":
			_finish()
			return
		var evidence: Array = battle.secured_evidence.duplicate()
		# This is the actual player's mission-result continuation action.
		battle.continue_campaign()
		await process_frame
		await process_frame
		_expect(current_scene != main, "Mission results transition into new hub scene")
		_expect(campaign.results.size() == index + 1, "Actual mission result persists once")
		_expect(campaign.results[index].get("evidence", []) == evidence, "Collected tactical records persist")
		_expect(game.completed_missions.has("chapter_one_%d" % (index + 1)), "Mission completion record persists")
		if index < 2:
			_expect(campaign.phase == "interlude", "Mission %d reaches narrative interlude" % index)
			_expect(campaign.mission_index == index + 1, "Interlude advances mission selection")
			_expect(_has_text(current_scene, "THE CREW" if index == 0 else "CONSEQUENCES"), "Connected interlude narrative renders")
	_expect(campaign.phase == "finale", "Third tactical mission reaches chapter ending")
	_expect(_has_text(current_scene, "CHAPTER ONE COMPLETE"), "Chapter completion screen renders")
	_expect(_has_text(current_scene, "CHAPTER TWO"), "Ending provides Chapter Two hook")
	_expect(campaign.flags.get("witness_rescued", false), "Actual rescued dispatcher affects ending")
	_expect(campaign.flags.get("final_choice", "") == "reyes", "Selected ending route persists")
	_expect(game.cash > initial_cash, "Actual operations award campaign money")
	for id in ["knox", "vic", "dom"]:
		_expect(int(campaign.experience.get(id, 0)) == 450, "All crew earn actual mission XP")
	var final_cash: int = game.cash
	_press(current_scene, "Save ending")
	_expect(campaign.has_save(), "Ending save exists")
	_press(current_scene, "Return to main menu")
	_expect(_has_button(current_scene, "Continue"), "Ending returns to menu")
	_press(current_scene, "Continue")
	_expect(campaign.phase == "finale", "Continue restores completed ending")
	_expect(campaign.results.size() == 3 and game.cash == final_cash, "Continue preserves results and money")
	_expect(campaign.flags.get("witness_rescued", false), "Continue preserves witness consequence")
	DirAccess.remove_absolute(campaign.save_path)
	if failures.is_empty():
		print("Chapter end-to-end passed: UI New Game -> opening choice -> 3 legal battles -> 2 interludes -> Reyes/witness finale -> save -> menu -> Continue. Moves=%d attacks=%d interactions=%d actual enemy turns=%d; cash=%d XP=450 per crew." % [moves, attacks, interactions, enemy_turns, game.cash])
		print("Chapter end-to-end tests passed.")
		quit(0)
	else:
		_finish()

func _press(main, text: String) -> void:
	for node in main.content.get_children():
		if node is Button and node.text == text:
			_expect(not node.disabled, "UI action is enabled: " + text)
			if not node.disabled:
				node.pressed.emit()
			return
	_expect(false, "UI action exists: " + text)

func _has_button(main, text: String) -> bool:
	for node in main.content.get_children():
		if node is Button and node.text == text:
			return true
	return false

func _has_text(main, text: String) -> bool:
	for node in main.content.get_children():
		if node is Label and text in node.text:
			return true
	return false
