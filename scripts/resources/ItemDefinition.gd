class_name ItemDefinition
extends Resource

@export var item_id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var category: String = "consumable"
@export var price: int = 0
@export var sell_price: int = 0
@export var tags: Array[String] = []
@export var stat_modifiers: Dictionary = {}
@export var ability_id: String = ""
@export var consumable: bool = false
@export var unique_item: bool = false
