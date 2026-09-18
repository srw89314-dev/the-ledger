class_name Ability
extends Resource

@export var ability_id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var ability_type: String = "active"  # active, reaction, support, movement

# Cost
@export var grit_cost: int = 0
@export var cooldown_turns: int = 0

# Range
@export var range_min: int = 0
@export var range_max: int = 1
@export var area_type: String = "single"  # single, area_2, area_3, line, adjacent_all

# Targeting
@export var targets: String = "enemy"  # enemy, ally, self, any, tile, area
@export var requires_line_of_sight: bool = true

# Effect
@export var effect_type: String = "damage"
# damage / heal / status / code_damage / grit_restore / move / buff / summon
@export var base_power: int = 0
@export var stat_scaling: String = "atk"  # atk, edge, def, aim, spd
@export var scaling_factor: float = 0.5
@export var status_effect_id: String = ""
@export var status_duration: int = 0
@export var knockback_tiles: int = 0  # 0 = no knockback

# Flags
@export var is_silent: bool = false
@export var targets_code: bool = false
@export var is_lethal: bool = true
@export var can_crit: bool = true
@export var pierces_cover: bool = false

# Role
@export var role: String = "enforcer"
@export var tier: int = 1

# VFX/SFX
@export var animation_id: String = ""
@export var sfx_id: String = ""
