extends Control

signal briefing_finished

func _ready() -> void:
	if not DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	DialogueManager.start_dialogue("res://data/dialogue/mission01_pre.json")

func _exit_tree() -> void:
	if DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_dialogue_ended)

func _on_dialogue_ended() -> void:
	briefing_finished.emit()
