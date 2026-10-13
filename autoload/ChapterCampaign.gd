extends Node
## Chapter One's persistent state. GameData remains the shared economy/roster API.
var save_path: String = "user://chapter_one.json"
const MISSION_NAMES := ["First Contact", "The Evidence Trail", "The Breaking Point"]
var mission_index: int = 0
var phase: String = "menu"
var results: Array = []
var flags: Dictionary = {}
var equipment: Dictionary = {"knox": [], "vic": [], "dom": []}
var experience: Dictionary = {"knox": 0, "vic": 0, "dom": 0}
var last_message: String = ""
var settings: Dictionary = {"master_volume": 0.7, "fullscreen": false}

func new_game() -> void:
	mission_index = 0
	phase = "opening"
	results.clear()
	flags.clear()
	equipment = {"knox": [], "vic": [], "dom": []}
	experience = {"knox": 0, "vic": 0, "dom": 0}
	GameData.cash = 1800
	GameData.heat = 0
	GameData.inventory.clear()
	GameData.completed_missions.clear()
	GameData.demo_flags.clear()
	GameData.battle_state.clear()
	GameData.unlocked_dossiers.assign(["knox", "vic", "dom", "reyes", "csd", "calloway", "willis_org"])
	GameData.add_item("trauma_kit", 2)
	save_game()

func finish_opening() -> void:
	if phase == "opening":
		phase = "briefing"
		save_game()

func finish_interlude() -> void:
	if phase == "interlude":
		phase = "briefing"
		save_game()

func begin_mission() -> void:
	if phase != "briefing" or results.size() != mission_index:
		return
	phase = "battle"
	save_game()

func complete_mission(result: Dictionary) -> void:
	if phase != "battle" or not bool(result.get("success", false)) or not bool(result.get("evidence_secured", true)) or result.is_empty():
		return
	if result.has("mission_index") and int(result.mission_index) != mission_index:
		return
	var expected_ids := ["first_contact", "evidence_trail", "breaking_point"]
	if result.has("mission_id") and str(result.mission_id) != expected_ids[mission_index]:
		return
	if results.size() != mission_index or GameData.completed_missions.has("chapter_one_%d" % (mission_index + 1)):
		return
	var entry: Dictionary = result.duplicate(true)
	entry["mission_index"] = mission_index
	results.append(entry)
	var optional: bool = bool(result.get("optional_complete", result.get("optional", false)))
	var evidence: Array = result.get("evidence", [])
	optional = optional or evidence.has("ROUTING_LIST") or evidence.has("BOARD_MINUTES")
	var bonus: int = 350 if optional else 0
	var payout: int = 900 + mission_index * 350 + bonus
	GameData.add_cash(payout)
	GameData.add_heat(int(result.get("heat", 1 + int(result.get("enemies_downed", 0)) / 3)))
	GameData.mark_mission_complete("chapter_one_%d" % (mission_index + 1))
	for id in experience:
		experience[id] = int(experience[id]) + 100 + mission_index * 50
	flags["crew_trust"] = int(flags.get("crew_trust", 0)) + (1 if int(result.get("crew_downed", 0)) == 0 else -1)
	flags["routing_intel"] = bool(flags.get("routing_intel", false)) or evidence.has("ROUTING_LIST")
	flags["evidence_%d" % mission_index] = bool(result.get("evidence_secured", true))
	if mission_index == 2:
		flags["witness_rescued"] = bool(result.get("witness_rescued", false))
		flags["final_choice"] = str(result.get("choice", flags.get("final_choice", "publish")))
		flags["chapter_one_complete"] = true
		flags["story_record"] = "Calloway archive recovered; witness " + ("rescued" if flags.witness_rescued else "lost") + "; approach " + str(flags.final_choice)
		phase = "finale"
	else:
		mission_index += 1
		phase = "interlude"
		if mission_index == 2: GameData.reveal_dossier("vane")
	last_message = "Operation complete. $%d secured; crew experience awarded." % payout
	save_game()

func choose(key: String, value: String) -> void:
	flags[key] = value
	save_game()

func catalogue() -> Array:
	var file := FileAccess.open("res://data/shops/safehouse_supplier.json", FileAccess.READ)
	if file == null:
		return []
	var data = JSON.parse_string(file.get_as_text())
	return data.get("inventory", []) if data is Dictionary else []

func purchase(item_id: String) -> bool:
	for item in catalogue():
		if str(item.get("item_id", "")) == item_id:
			if not GameData.spend_cash(int(item.get("price", 0))):
				last_message = "Insufficient cash. Keep reserves for the operation."
				return false
			GameData.add_item(item_id)
			last_message = "Purchased %s." % str(item.get("name", item_id))
			save_game()
			return true
	return false

func equip(unit_id: String, item_id: String) -> bool:
	if not equipment.has(unit_id) or not item_id in ["concealable_vest", "red_dot_optic", "breaching_rounds", "encrypted_radio"]:
		return false
	if equipment[unit_id].has(item_id) or not GameData.remove_item(item_id):
		return false
	equipment[unit_id].append(item_id)
	save_game()
	return true

func unequip(unit_id: String, item_id: String) -> void:
	if equipment.has(unit_id) and equipment[unit_id].has(item_id):
		equipment[unit_id].erase(item_id)
		GameData.add_item(item_id)
		save_game()

func equipment_bonus(unit_id: String) -> Dictionary:
	var bonus := {"defense": 0, "aim": 0, "speed": 0, "power": 0, "grit": 0}
	for item in equipment.get(unit_id, []):
		match item:
			"concealable_vest": bonus.defense += 3
			"red_dot_optic": bonus.aim += 12
			"breaching_rounds": bonus.power += 3
			"encrypted_radio": bonus.grit += 10
	bonus.power += int(int(experience.get(unit_id, 0)) / 150.0)
	return bonus

func save_game() -> bool:
	var payload := {"version": 1, "mission_index": mission_index, "phase": phase, "results": results, "flags": flags, "equipment": equipment, "experience": experience, "settings": settings, "cash": GameData.cash, "heat": GameData.heat, "inventory": GameData.inventory, "completed_missions": GameData.completed_missions, "unlocked_dossiers": GameData.unlocked_dossiers}
	var file := FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if file == null:
		last_message = "Save failed: could not open the save file."
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	var err := DirAccess.rename_absolute(save_path + ".tmp", save_path)
	if err != OK:
		last_message = "Save failed: could not replace the save file."
	return err == OK

func has_save() -> bool:
	return FileAccess.file_exists(save_path)

func load_game() -> bool:
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return false
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		last_message = "Save file is incompatible or damaged."
		return false
	var data = parser.data
	if not data is Dictionary or typeof(data.get("version")) not in [TYPE_INT, TYPE_FLOAT] or data.version != 1:
		last_message = "Save file is incompatible or damaged."
		return false
	# Validate the entire snapshot before changing live state.
	for field in ["flags", "equipment", "experience", "inventory", "settings"]:
		if not data.get(field) is Dictionary:
			last_message = "Save file is damaged: invalid " + field
			return false
	for field in ["results", "completed_missions", "unlocked_dossiers"]:
		if not data.get(field) is Array:
			last_message = "Save file is damaged: invalid " + field
			return false
	for field in ["mission_index", "cash", "heat"]:
		if typeof(data.get(field)) not in [TYPE_INT, TYPE_FLOAT] or float(data[field]) < 0:
			last_message = "Save file is damaged: invalid " + field
			return false
	for quantity in data.inventory.values():
		if typeof(quantity) not in [TYPE_INT, TYPE_FLOAT] or float(quantity) < 0:
			last_message = "Save file is damaged: invalid inventory quantities."
			return false
	for field in ["completed_missions", "unlocked_dossiers"]:
		for value in data[field]:
			if not value is String:
				last_message = "Save file is damaged: invalid " + field + " entry."
				return false
	for field in ["cash", "heat", "mission_index"]:
		if not _valid_count(data.get(field)):
			last_message = "Save file is damaged: invalid " + field
			return false
	var volume = data.settings.get("master_volume")
	if typeof(volume) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(volume)) or float(volume) < 0.0 or float(volume) > 1.0 or not data.settings.get("fullscreen") is bool:
		last_message = "Save file is damaged: invalid settings."
		return false
	for id in ["knox", "vic", "dom"]:
		if not data.equipment.get(id) is Array or not _valid_count(data.experience.get(id)):
			last_message = "Save file is damaged: invalid crew state."
			return false
		var seen: Array = []
		for item in data.equipment[id]:
			if not item is String or item not in ["concealable_vest", "red_dot_optic", "breaching_rounds", "encrypted_radio"] or item in seen:
				last_message = "Save file is damaged: invalid equipment."
				return false
			seen.append(item)
	for item in data.inventory:
		if not _valid_count(data.inventory[item]):
			last_message = "Save file is damaged: invalid inventory quantity."
			return false
	for result in data.results:
		if not result is Dictionary:
			last_message = "Save file is damaged: invalid mission result."
			return false
		if result.has("evidence"):
			if not result.evidence is Array:
				last_message = "Save file is damaged: invalid evidence record."
				return false
			for evidence_id in result.evidence:
				if not evidence_id is String:
					last_message = "Save file is damaged: invalid evidence entry."
					return false
	for key in data.flags:
		if key == "crew_trust":
			if typeof(data.flags[key]) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(data.flags[key])):
				last_message = "Save file is damaged: invalid crew trust."
				return false
		elif key in ["crew_promise", "final_choice", "story_record"]:
			if not data.flags[key] is String:
				last_message = "Save file is damaged: invalid narrative flag."
				return false
		elif key in ["routing_intel", "witness_rescued", "chapter_one_complete", "evidence_0", "evidence_1", "evidence_2"]:
			if not data.flags[key] is bool:
				last_message = "Save file is damaged: invalid objective flag."
				return false
	var saved_index: int = int(data.get("mission_index", -1))
	var saved_phase: String = str(data.get("phase", ""))
	if saved_index < 0 or saved_index > 2 or saved_phase not in ["opening", "briefing", "battle", "interlude", "finale"]:
		last_message = "Save file is damaged: invalid chapter state."
		return false
	for id in ["knox", "vic", "dom"]:
		if not data.equipment.get(id) is Array or typeof(data.experience.get(id)) not in [TYPE_INT, TYPE_FLOAT]:
			last_message = "Save file is damaged: invalid crew state."
			return false
	if data.results.size() != (3 if saved_phase == "finale" else saved_index):
		last_message = "Save file is damaged: inconsistent mission history."
		return false
	mission_index = saved_index
	phase = str(data.get("phase", "opening"))
	if phase == "battle":
		phase = "briefing" # Mission-start checkpoints deliberately restart the operation.
	results = data.get("results", [])
	flags = data.get("flags", {})
	equipment = data.get("equipment", {"knox": [], "vic": [], "dom": []})
	experience = data.get("experience", {"knox": 0, "vic": 0, "dom": 0})
	settings = data.get("settings", settings)
	GameData.cash = int(data.get("cash", 1800))
	GameData.heat = int(data.get("heat", 0))
	GameData.inventory = data.get("inventory", {})
	GameData.completed_missions.assign(data.get("completed_missions", []))
	GameData.unlocked_dossiers.assign(data.get("unlocked_dossiers", []))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(float(settings.get("master_volume", 0.7)), 0.001)))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if bool(settings.get("fullscreen", false)) else DisplayServer.WINDOW_MODE_WINDOWED)
	return true

func _valid_count(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and float(value) >= 0.0 and float(value) == floor(float(value)) and float(value) <= 2147483647.0
