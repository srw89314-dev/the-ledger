extends SceneTree
## Campaign transitions use simulated mission outcomes. This suite does not
## establish tactical playability; battle integration is validated separately.

var failures: Array[String] = []
var campaign: Node
var economy: Node

func _init() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _snapshot() -> Dictionary:
	return JSON.parse_string(JSON.stringify({
		"phase": campaign.phase,
		"mission_index": campaign.mission_index,
		"results": campaign.results.duplicate(true),
		"flags": campaign.flags.duplicate(true),
		"experience": campaign.experience.duplicate(true),
		"equipment": campaign.equipment.duplicate(true),
		"cash": economy.cash,
		"heat": economy.heat,
		"inventory": economy.inventory.duplicate(true),
		"completed": economy.completed_missions.duplicate(),
		"dossiers": economy.unlocked_dossiers.duplicate(),
	}))

func _finish() -> void:
	if failures.is_empty():
		print("Chapter campaign simulated-result transition tests passed.")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)

func _run() -> void:
	campaign = root.get_node("ChapterCampaign")
	economy = root.get_node("GameData")
	campaign.save_path = "user://test_chapter_campaign.json"
	campaign.new_game()
	_expect(campaign.phase == "opening" and campaign.mission_index == 0, "New Game starts at the opening of Mission One.")
	_expect(campaign.results.is_empty() and campaign.flags.is_empty(), "New Game clears prior outcomes and narrative choices.")
	_expect(economy.inventory.get("trauma_kit", 0) == 2, "New Game grants the crew's starting medical inventory.")
	_expect(campaign.has_save(), "New Game establishes a recoverable checkpoint.")
	var before := _snapshot()
	campaign.begin_mission()
	_expect(_snapshot() == before, "Opening cannot be skipped by beginning a battle directly.")
	campaign.complete_mission({"success": true, "evidence_secured": true})
	_expect(_snapshot() == before, "Mission outcomes outside battle cannot award progression.")
	campaign.finish_opening()
	_expect(campaign.phase == "briefing", "Finishing the opening unlocks the first briefing.")
	before = _snapshot()
	campaign.finish_interlude()
	_expect(_snapshot() == before, "Interlude advancement is rejected outside an interlude.")

	# Supplier and equipment ownership must conserve both cash and inventory.
	var catalog: Array = campaign.catalogue()
	_expect(catalog.size() >= 4, "Supplier exposes the existing crew preparation catalogue.")
	var optic_price: int = 0
	for item in catalog:
		if item.get("item_id", "") == "red_dot_optic":
			optic_price = int(item.get("price", 0))
	var cash_before: int = economy.cash
	_expect(campaign.purchase("red_dot_optic"), "Crew can purchase an affordable optic.")
	_expect(economy.cash == cash_before - optic_price and economy.inventory.get("red_dot_optic", 0) == 1, "Purchasing deducts exactly the catalogue price and grants one item.")
	_expect(campaign.equip("vic", "red_dot_optic"), "Vic can equip an owned optic.")
	_expect(economy.inventory.get("red_dot_optic", 0) == 0 and campaign.equipment.vic.has("red_dot_optic"), "Equipping transfers ownership from inventory to the crew member.")
	_expect(campaign.equipment_bonus("vic").aim > campaign.equipment_bonus("knox").aim, "Equipped optics change only their owner's aim.")
	before = _snapshot()
	_expect(not campaign.equip("vic", "red_dot_optic"), "Equipping an already equipped item is rejected.")
	_expect(not campaign.equip("unknown", "red_dot_optic"), "Unknown crew members cannot acquire equipment.")
	_expect(not campaign.equip("dom", "trauma_kit"), "Consumables cannot become permanent equipment.")
	_expect(not campaign.purchase("unknown_item"), "Unknown catalogue items cannot be purchased.")
	_expect(_snapshot() == before, "Rejected preparation operations leave persistent state unchanged.")
	economy.cash = 0
	before = _snapshot()
	_expect(not campaign.purchase("concealable_vest"), "Unaffordable supplier purchases fail.")
	_expect(_snapshot() == before, "Unaffordable purchases do not create inventory or negative cash.")
	economy.cash = cash_before - optic_price
	campaign.unequip("vic", "red_dot_optic")
	_expect(economy.inventory.get("red_dot_optic", 0) == 1 and not campaign.equipment.vic.has("red_dot_optic"), "Unequipping restores exactly one inventory item.")
	campaign.unequip("vic", "red_dot_optic")
	_expect(economy.inventory.get("red_dot_optic", 0) == 1, "Repeated unequip cannot duplicate equipment.")
	_expect(campaign.equip("vic", "red_dot_optic"), "Returned equipment can be equipped again.")
	campaign.choose("approach", "quiet")
	campaign.settings = {"master_volume": 0.35, "fullscreen": false}
	_expect(campaign.save_game(), "Preparation state saves successfully.")
	before = _snapshot()
	campaign.phase = "menu"
	campaign.flags.clear()
	campaign.equipment = {"knox": [], "vic": [], "dom": []}
	economy.inventory.clear()
	economy.cash = 1
	_expect(campaign.load_game(), "Saved preparation checkpoint loads.")
	_expect(_snapshot() == before, "Save/load restores resources, choices, inventory, equipment, and progression exactly.")
	_expect(is_equal_approx(float(campaign.settings.master_volume), 0.35), "Save/load restores audio settings.")

	# These outcomes are intentionally simulated; battle tests own objective validation.
	for mission in range(3):
		_expect(campaign.mission_index == mission and campaign.phase == "briefing", "Mission %d begins from its connected briefing." % (mission + 1))
		campaign.begin_mission()
		_expect(campaign.phase == "battle", "Mission %d accepts the briefing-to-battle transition." % (mission + 1))
		before = _snapshot()
		campaign.complete_mission({})
		_expect(_snapshot() == before, "An empty mission outcome cannot advance progression.")
		campaign.complete_mission({"success": false, "evidence_secured": true})
		_expect(_snapshot() == before, "Defeat cannot award cash, experience, or chapter advancement.")
		campaign.complete_mission({"success": true, "evidence_secured": false})
		_expect(_snapshot() == before, "Victory without required evidence cannot advance the campaign.")
		campaign.complete_mission({"success": true, "mission_index": 99, "evidence_secured": true})
		_expect(_snapshot() == before, "Outcomes for an invalid mission cannot be claimed.")
		# A battle save deliberately restarts its mission rather than fabricating a midturn restore.
		_expect(campaign.save_game() and campaign.load_game(), "Mission-start checkpoint saves and loads.")
		_expect(campaign.phase == "briefing" and campaign.mission_index == mission, "Loading an unfinished battle returns to its briefing.")
		campaign.begin_mission()
		cash_before = economy.cash
		campaign.complete_mission({"success": true, "mission_index": mission, "evidence_secured": true, "optional_complete": mission == 1, "heat": 2, "witness_rescued": true, "choice": "publish"})
		_expect(campaign.results.size() == mission + 1, "Each completed mission records one outcome.")
		_expect(economy.cash > cash_before, "Mission success awards resources.")
		_expect(economy.completed_missions.size() == mission + 1, "Mission completions persist in the shared campaign state.")
		for crew_id in ["knox", "vic", "dom"]:
			_expect(int(campaign.experience[crew_id]) > 0, "Mission success advances every crew member.")
		before = _snapshot()
		campaign.complete_mission({"success": true, "evidence_secured": true})
		_expect(_snapshot() == before, "Duplicate mission completion cannot award resources twice.")
		campaign.begin_mission()
		_expect(_snapshot() == before, "The next battle cannot bypass its connecting story scene.")
		if mission < 2:
			_expect(campaign.phase == "interlude", "Missions One and Two connect to narrative interludes.")
			campaign.finish_interlude()
			_expect(campaign.phase == "briefing", "Finishing an interlude unlocks the next briefing.")
	_expect(campaign.phase == "finale" and campaign.mission_index == 2, "Mission Three concludes in the chapter finale.")
	_expect(campaign.flags.get("witness_rescued", false), "The witness rescue survives into finale consequences.")
	_expect(campaign.flags.get("final_choice", "") == "publish", "The final decision survives into the chapter outcome.")
	_expect(campaign.results[1].get("optional_complete", false), "Optional evidence success remains in the mission record.")
	_expect(campaign.save_game(), "The completed chapter produces a persistent finale checkpoint.")
	before = _snapshot()
	campaign.phase = "menu"
	economy.cash = 0
	_expect(campaign.load_game(), "Continue resumes the completed chapter.")
	_expect(_snapshot() == before, "Completed chapter state survives a full save/load cycle.")
	# Structurally valid JSON must also be rejected atomically when field values
	# would fail typed assignment or conversion after loading.
	var valid_save: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(campaign.save_path))
	for field in ["completed_missions", "unlocked_dossiers", "settings", "inventory", "equipment", "experience"]:
		var damaged: Dictionary = valid_save.duplicate(true)
		damaged.cash = 777
		match field:
			"completed_missions", "unlocked_dossiers": damaged[field] = [10]
			"settings": damaged.settings.master_volume = "not-a-volume"
			"inventory": damaged.inventory.trauma_kit = -2
			"equipment": damaged.equipment.knox = [123]
			"experience": damaged.experience.knox = "not-experience"
		var corrupt_file := FileAccess.open(campaign.save_path, FileAccess.WRITE)
		corrupt_file.store_string(JSON.stringify(damaged))
		corrupt_file.close()
		_expect(not campaign.load_game() and _snapshot() == before, "Invalid " + field + " values reject the save without mutating live state.")
	# Invalid or missing checkpoints must fail without corrupting live progression.
	var save_file := FileAccess.open(campaign.save_path, FileAccess.WRITE)
	save_file.store_string("{broken-json")
	save_file.close()
	_expect(not campaign.load_game() and _snapshot() == before, "Malformed saves fail without changing live state.")
	save_file = FileAccess.open(campaign.save_path, FileAccess.WRITE)
	save_file.store_string(JSON.stringify({"version": 99}))
	save_file.close()
	_expect(not campaign.load_game() and _snapshot() == before, "Incompatible saves fail without changing live state.")
	DirAccess.remove_absolute(campaign.save_path)
	_expect(not campaign.load_game() and _snapshot() == before, "Missing saves fail without changing live state.")
	campaign.new_game()
	_expect(campaign.phase == "opening" and campaign.results.is_empty(), "A fresh run clears the completed chapter.")
	_expect(campaign.experience.knox == 0 and campaign.equipment.vic.is_empty(), "A fresh run resets crew progression and gear ownership.")
	_expect(economy.cash == 1800 and economy.heat == 0 and economy.completed_missions.is_empty(), "A fresh run restores starting economy without retaining mission rewards.")
	campaign.finish_opening()
	for mission in range(3):
		campaign.begin_mission()
		campaign.complete_mission({"success": true, "mission_index": mission, "evidence_secured": true, "witness_rescued": false, "choice": "leverage"})
		if mission < 2:
			campaign.finish_interlude()
	_expect(campaign.phase == "finale" and campaign.flags.get("final_choice", "") == "leverage", "The alternate finale decision is preserved independently.")
	_expect(not campaign.flags.get("witness_rescued", true), "Failing to rescue the witness remains a distinct chapter consequence.")
	DirAccess.remove_absolute(campaign.save_path)
	DirAccess.remove_absolute(campaign.save_path + ".tmp")
	_finish()
