class_name TurnManager
extends Node

signal turn_started(unit: BattleUnit)
signal round_started(round_number: int)
signal battle_exhausted

var turn_order: Array = []
var current_index: int = -1
var round_number: int = 0

var _registered_units: Array = []


func initialize(units: Array) -> void:
	_registered_units = []
	for candidate in units:
		if candidate is BattleUnit and not _registered_units.has(candidate):
			_registered_units.append(candidate)

	round_number = 1
	_rebuild_turn_order()
	current_index = 0

	if turn_order.is_empty():
		current_index = -1
		battle_exhausted.emit()
		return

	round_started.emit(round_number)
	_start_current_turn()


func advance_turn() -> void:
	var previous := current_unit()
	if previous != null and not previous.is_downed:
		previous.end_turn()

	current_index += 1
	while current_index < turn_order.size() and not _is_turn_eligible(turn_order[current_index]):
		current_index += 1

	if current_index >= turn_order.size():
		_start_new_round()
		return

	_start_current_turn()


func current_unit() -> BattleUnit:
	if current_index < 0 or current_index >= turn_order.size():
		return null
	var unit = turn_order[current_index]
	return unit if unit is BattleUnit else null


func register_unit(unit: BattleUnit) -> bool:
	if unit == null or _registered_units.has(unit):
		return false
	_registered_units.append(unit)
	return true


func unregister_unit(unit: BattleUnit) -> bool:
	if unit == null or not _registered_units.has(unit):
		return false

	var was_current := current_unit() == unit
	var removed_index := turn_order.find(unit)
	_registered_units.erase(unit)
	turn_order.erase(unit)
	if removed_index >= 0 and removed_index < current_index:
		current_index -= 1

	if turn_order.is_empty():
		current_index = -1
		battle_exhausted.emit()
	elif was_current:
		while current_index < turn_order.size() and not _is_turn_eligible(turn_order[current_index]):
			current_index += 1
		if current_index >= turn_order.size():
			_start_new_round()
		else:
			_start_current_turn()
	return true


func get_registered_units() -> Array:
	return _registered_units.duplicate()


static func get_turn_order(units: Array) -> Array:
	var ordered: Array = []
	for candidate in units:
		if candidate is BattleUnit and _is_turn_eligible(candidate):
			ordered.append(candidate)
	ordered.sort_custom(_comes_before)
	return ordered


func _start_new_round() -> void:
	round_number += 1
	_rebuild_turn_order()
	current_index = 0

	if turn_order.is_empty():
		current_index = -1
		battle_exhausted.emit()
		return

	round_started.emit(round_number)
	_start_current_turn()


func _rebuild_turn_order() -> void:
	turn_order = get_turn_order(_registered_units)


func _start_current_turn() -> void:
	var unit := current_unit()
	if unit == null:
		battle_exhausted.emit()
		return
	unit.start_turn()
	if not _is_turn_eligible(unit):
		advance_turn()
		return
	turn_started.emit(unit)


static func _is_turn_eligible(candidate) -> bool:
	return (
		candidate is BattleUnit
		and not candidate.is_downed
		and not candidate.is_surrendered
	)


static func _comes_before(a: BattleUnit, b: BattleUnit) -> bool:
	if a.spd == b.spd:
		if a.unit_id == b.unit_id:
			return a.get_instance_id() < b.get_instance_id()
		return a.unit_id < b.unit_id
	return a.spd > b.spd
