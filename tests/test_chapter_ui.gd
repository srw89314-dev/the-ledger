extends SceneTree
## Real UI transitions; battles themselves are covered by the tactical integration suite.
var failures: Array[String] = []
var campaign: Node
var main: Node
func _initialize() -> void:
	call_deferred("_run")
func check(value: bool, message: String) -> void:
	if not value: failures.append(message)
func press_button(text: String) -> void:
	for child in main.content.get_children():
		if child is Button and child.text == text:
			child.pressed.emit()
			return
	failures.append("Missing button: " + text)
func check_ui_width(node: Node) -> void:
	if node == null: return
	if node is Control:
		check(node.size.x <= 1280.5, "Control width exceeds viewport: " + str(node.name))
	for child in node.get_children(): check_ui_width(child)
func _run() -> void:
	campaign = root.get_node("ChapterCampaign")
	campaign.save_path = "user://campaign_ui_test.json"
	main = load("res://scenes/main/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	press_button("New Game — Chapter One")
	await process_frame
	check(campaign.phase == "opening", "New Game reaches opening")
	check_ui_width(main.canvas)
	press_button("Promise Dom: protect the crew")
	await process_frame
	check(campaign.phase == "briefing", "Opening choice reaches briefing")
	check(campaign.flags.get("crew_promise") == "protect", "Choice persisted")
	press_button("Main Menu")
	await process_frame
	press_button("Settings")
	await process_frame
	press_button("Back")
	await process_frame
	check(campaign.phase == "briefing", "Settings via menu preserves campaign")
	press_button("Continue")
	await process_frame
	check(campaign.phase == "briefing", "Continue restores briefing")
	press_button("Private Supplier")
	await process_frame
	press_button("Buy Red-Dot Optic")
	await process_frame
	check(root.get_node("GameData").cash == 1150, "Supplier deducts purchase price")
	press_button("Back")
	await process_frame
	press_button("Crew / Equipment")
	await process_frame
	press_button("Equip red_dot_optic on vic")
	await process_frame
	check(campaign.equipment.vic.has("red_dot_optic"), "Crew screen equipment changes persistent loadout")
	press_button("Back")
	await process_frame
	press_button("Character & Faction Ledger [L]")
	await process_frame
	check(paused and main.ledger_screen.visible, "Ledger pauses gameplay and opens")
	main.ledger_screen.close_button.pressed.emit()
	await process_frame
	check(not paused, "Ledger closes and restores gameplay")
	press_button("Deploy crew")
	await process_frame
	check(campaign.phase == "battle" and is_instance_valid(main.current_scene), "Deploy loads actual battlefield")
	main._toggle_pause()
	await process_frame
	check(paused, "Pause stops scene tree")
	main._toggle_pause()
	await process_frame
	check(not paused and main.pause_panel == null, "Pause resumes and cleans panel")
	var hud = main.current_scene.get_node("BattleHUD/Panel")
	check(hud.get_rect().size.x >= 380, "HUD command panel has readable minimum width")
	check(main.current_scene.position.x >= 800, "Battle origin separates map from HUD")
	var battle = main.current_scene
	for x in [0, battle.grid.width - 1]:
		for y in [0, battle.grid.height - 1]:
			var point: Vector2 = battle.to_global(battle.grid_to_screen(Vector2i(x, y)))
			check(point.x - 35 > hud.get_global_rect().end.x and point.x + 35 <= 1280, "Map corners avoid HUD and right viewport edge")
			check(point.y >= 0 and point.y + 18 <= 800, "Map corners fit vertical viewport")
	check_ui_width(main.canvas)
	main._clear()
	campaign.phase = "briefing"
	await process_frame
	for index in range(3):
		if campaign.phase == "interlude": campaign.finish_interlude()
		campaign.begin_mission()
		campaign.complete_mission({"success": true, "mission_index": index, "evidence_secured": true, "witness_rescued": true})
	main._show_campaign()
	await process_frame
	check(campaign.phase == "finale", "Finale rendered after three simulated outcomes")
	check(root.get_node("GameData").dossier_is_unlocked("vane"), "Consequence interlude unlocks Vane dossier")
	main.ledger_screen.open_ledger()
	for entry in main.ledger_screen.entries:
		if entry.get("id") == "vane": main.ledger_screen._show_entry(entry)
	check(main.ledger_screen.name_label.text == "Silas Vane", "Vane dossier renders")
	check(main.ledger_screen.notes_label.text.contains("Ending route:"), "Dossier reflects completed chapter outcome")
	main.ledger_screen.close_ledger()
	check_ui_width(main.canvas)
	press_button("Review crew and equipment")
	await process_frame
	press_button("Back")
	await process_frame
	check(campaign.phase == "finale", "Crew Back preserves terminal ending")
	check(not main.content.get_children().any(func(child): return child is Button and child.text == "Deploy crew"), "No replay deployment from finale")
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(campaign.save_path)
	if not failures.is_empty():
		for failure in failures: push_error(failure)
		quit(1)
	else:
		print("Campaign UI transition tests passed.")
		quit(0)
