extends Node

const PRE_BATTLE_SCENE := preload("res://scenes/main/PreBattleScene.tscn")
const BATTLE_SCENE := preload("res://scenes/battle/BattleScene.tscn")

var current_scene: Node = null

func _ready() -> void:
	_show_pre_battle()

func _show_pre_battle() -> void:
	_clear_current_scene()
	var briefing := PRE_BATTLE_SCENE.instantiate()
	current_scene = briefing
	add_child(briefing)
	briefing.briefing_finished.connect(_on_briefing_finished)

func _on_briefing_finished() -> void:
	_show_battle()

func _show_battle() -> void:
	_clear_current_scene()
	var battle := BATTLE_SCENE.instantiate()
	current_scene = battle
	add_child(battle)
	var hud = battle.get_node_or_null("BattleHUD")
	if hud != null and hud.has_method("bind"):
		hud.bind(battle)

func _clear_current_scene() -> void:
	if current_scene != null and is_instance_valid(current_scene):
		current_scene.queue_free()
		current_scene = null
