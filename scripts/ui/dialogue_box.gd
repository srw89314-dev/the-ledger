extends CanvasLayer
## Minimal dialogue box UI: shows a speaker name and a line of text.
## Carries no dialogue logic itself — DialogueManager drives it.

@onready var _speaker_label: Label = $Root/Panel/Margin/VBox/SpeakerLabel
@onready var _text_label: Label = $Root/Panel/Margin/VBox/TextLabel


func _ready() -> void:
	visible = false


func show_line(speaker: String, text: String) -> void:
	_speaker_label.text = speaker
	_text_label.text = text
	visible = true


func hide_box() -> void:
	visible = false
