# ════════════════════════════════════════════
# StatusEffect.gd — Base class
# ════════════════════════════════════════════
class_name StatusEffect
extends Resource

@export var effect_id: String = ""
@export var display_name: String = ""
var duration: int = 1
@export var icon_id: String = ""
@export var prevents_action: bool = false
@export var prevents_movement: bool = false
@export var damage_per_turn: int = 0
@export var code_damage_per_turn: int = 0
@export var stat_modifiers: Dictionary = {}

var _backup: Dictionary = {}

func on_apply(unit: BattleUnit) -> void:
    for stat in stat_modifiers:
        var val = unit.get(stat)
        if val != null:
            _backup[stat] = stat_modifiers[stat]
            unit.set(stat, val + stat_modifiers[stat])

func on_tick(unit: BattleUnit) -> void:
    duration -= 1
    if damage_per_turn > 0: unit.take_damage(damage_per_turn)
    if code_damage_per_turn > 0: unit.modify_code(-code_damage_per_turn)

func on_remove(unit: BattleUnit) -> void:
    for stat in _backup:
        var val = unit.get(stat)
        if val != null: unit.set(stat, val - _backup[stat])
    _backup.clear()
