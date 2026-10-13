class_name RoleDefinition
extends Resource

@export var role_id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var category: String = "entry"
@export var max_rank: int = 5
@export var prerequisite_roles: Dictionary = {}
@export var story_requirement: String = ""
@export var allowed_weapon_tags: Array[String] = []
@export var allowed_protection_tags: Array[String] = []
@export var active_ability_ids: Array[String] = []
@export var passive_ability_ids: Array[String] = []
@export var reaction_ability_ids: Array[String] = []
@export var hp_growth: float = 1.0
@export var grit_growth: float = 1.0
@export var atk_growth: float = 1.0
@export var def_growth: float = 1.0
@export var spd_growth: float = 1.0
@export var aim_growth: float = 1.0
