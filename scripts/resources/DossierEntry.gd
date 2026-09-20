class_name DossierEntry
extends Resource

@export var entry_id: String = ""
@export var category: String = ""
@export var display_name: String = ""
@export var subtitle: String = ""
@export var affiliation: String = ""
@export var status: String = ""
@export var portrait_path: String = ""
@export var unlocked: bool = false
@export_multiline var summary: String = ""
@export var notes: Array[String] = []
@export var linked_mission_ids: Array[String] = []
@export var related_entry_ids: Array[String] = []
@export var recruitable: bool = false
