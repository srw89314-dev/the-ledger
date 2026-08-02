extends Node
## Bootstrap scene. Currently just kicks off a test dialogue so
## DialogueManager can be verified in the editor — remove this once real
## game flow (title screen, mission select, etc.) lands here instead.


func _ready() -> void:
	DialogueManager.start_dialogue("res://data/dialogue/demo_intro.json")
