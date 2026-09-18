class_name TurnManager
extends Node

signal turn_started(unit: BattleUnit)
signal round_started(round_number: int)

var turn_order: Array = []
var current_index: int = 0
var round_number: int = 0

func initialize(units: Array) -> void:
	turn_order = units.filter(func(u): return not u.is_downed)
	turn_order.sort_custom(func(a, b): return a.spd > b.spd)
	round_number = 1
	current_index = 0
	round_started.emit(round_number)
	_start_current_turn()

func advance_turn() -> void:
	current_index += 1
	# Skip downed units
	while current_index < turn_order.size() and turn_order[current_index].is_downed:
		current_index += 1
	# New round
	if current_index >= turn_order.size():
		current_index = 0
		round_number += 1
		# Rebuild turn order (units may have been downed)
		turn_order = turn_order.filter(func(u): return not u.is_downed)
		turn_order.sort_custom(func(a, b): return a.spd > b.spd)
		round_started.emit(round_number)
	_start_current_turn()

func _start_current_turn() -> void:
	if turn_order.is_empty():
		return
	var unit = turn_order[current_index]
	unit.start_turn()
	GameData.current_turn_unit = unit
	turn_started.emit(unit)

func current_unit() -> BattleUnit:
	if turn_order.is_empty(): return null
	return turn_order[current_index]

func remove_unit(unit: BattleUnit) -> void:
	# Called when a unit is downed mid-turn
	# Don't remove from array — just flag as downed
	# turn_order rebuild happens at round start
	if current_unit() == unit:
		advance_turn()
