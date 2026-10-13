extends Node
## Global campaign and demo state.
##
## This remains deliberately small, but now carries the first reusable campaign
## foundation: roster, cash, inventory, Heat, and mission results.

var unit_names: Array[String] = ["Knox", "Vic", "Dom"]
var battle_state: Dictionary = {}
var demo_flags: Dictionary = {}

var cash: int = 5000
var heat: int = 0
var inventory: Dictionary = {}
var roster: Array[String] = ["knox", "vic", "dom"]
var completed_missions: Array[String] = []
var unlocked_dossiers: Array[String] = ["knox", "vic", "dom", "reyes", "csd", "calloway", "willis_org"]

func add_cash(amount: int) -> void:
	cash = max(0, cash + amount)

func can_afford(amount: int) -> bool:
	return amount >= 0 and cash >= amount

func spend_cash(amount: int) -> bool:
	if amount < 0 or cash < amount:
		return false
	cash -= amount
	return true

func add_item(item_id: String, quantity: int = 1) -> void:
	if item_id.is_empty() or quantity <= 0:
		return
	inventory[item_id] = int(inventory.get(item_id, 0)) + quantity

func remove_item(item_id: String, quantity: int = 1) -> bool:
	if quantity <= 0:
		return false
	var owned: int = int(inventory.get(item_id, 0))
	if owned < quantity:
		return false
	owned -= quantity
	if owned <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = owned
	return true

func add_heat(amount: int) -> void:
	heat = max(0, heat + amount)

func add_to_roster(unit_id: String) -> void:
	if not unit_id.is_empty() and not roster.has(unit_id):
		roster.append(unit_id)

func mark_mission_complete(mission_id: String) -> void:
	if not mission_id.is_empty() and not completed_missions.has(mission_id):
		completed_missions.append(mission_id)


func reveal_dossier(entry_id: String) -> void:
	if not entry_id.is_empty() and not unlocked_dossiers.has(entry_id):
		unlocked_dossiers.append(entry_id)

func dossier_is_unlocked(entry_id: String) -> bool:
	return unlocked_dossiers.has(entry_id)
