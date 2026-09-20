extends Control

signal briefing_finished

func _ready() -> void:
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended, CONNECT_ONE_SHOT)
	DialogueManager.start_dialogue("res://data/dialogue/mission01_pre.json")

func _on_dialogue_ended() -> void:
	briefing_finished.emit()
