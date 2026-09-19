extends Node

const BATTLE_SCENE := preload("res://scenes/battle/BattleScene.tscn")

func _ready() -> void:
	var battle := BATTLE_SCENE.instantiate()
	add_child(battle)
	var hud = battle.get_node_or_null("BattleHUD")
	if hud != null and hud.has_method("bind"):
		hud.bind(battle)
