class_name ShopDefinition
extends Resource

@export var shop_id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var vendor_name: String = ""
@export var inventory_item_ids: Array[String] = []
@export var unlock_mission_id: String = ""
@export var required_reputation: int = 0
@export var heat_limit: int = -1
