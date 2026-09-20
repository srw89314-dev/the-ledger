class_name RecruitProfile
extends Resource

@export var recruit_id: String = ""
@export var display_name: String = ""
@export var unique_story_character: bool = false
@export var starting_role_id: String = "associate"
@export var signature_role_id: String = ""
@export var recruitment_source: String = "professional"
@export var recruitment_condition: String = ""
@export var starting_code: int = 7
@export var starting_loyalty: int = 5
@export var trait_ids: Array[String] = []
@export var available_from_mission: String = ""
