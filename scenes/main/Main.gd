extends Node

const PRE_BATTLE_SCENE := preload("res://scenes/main/PreBattleScene.tscn")
const BATTLE_SCENE := preload("res://scenes/battle/BattleScene.tscn")
const LEDGER_SCENE := preload("res://scenes/ui/LedgerScreen.tscn")

var current_scene: Node = null
var ledger_screen: Node = null

func _ready() -> void:
	ledger_screen = LEDGER_SCENE.instantiate()
	add_child(ledger_screen)
	_show_pre_battle()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_L:
		if DialogueManager.is_dialogue_active:
			return
		if ledger_screen != null and ledger_screen.has_method("open_ledger"):
			ledger_screen.call("open_ledger")
			get_viewport().set_input_as_handled()

func _show_pre_battle() -> void:
	_clear_current_scene()
	var briefing: Node = PRE_BATTLE_SCENE.instantiate()
	current_scene = briefing
	add_child(briefing)
	briefing.connect("briefing_finished", _on_briefing_finished)

func _on_briefing_finished() -> void:
	_show_battle()

func _show_battle() -> void:
	_clear_current_scene()
	var battle: Node = BATTLE_SCENE.instantiate()
	current_scene = battle
	add_child(battle)
	var hud: Node = battle.get_node_or_null("BattleHUD")
	if hud != null and hud.has_method("bind"):
		hud.bind(battle)

func _clear_current_scene() -> void:
	if current_scene != null and is_instance_valid(current_scene):
		current_scene.queue_free()
		current_scene = null
