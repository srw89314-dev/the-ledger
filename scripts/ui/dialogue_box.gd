extends CanvasLayer

@onready var _portrait: TextureRect = $Root/Panel/Margin/Body/Portrait
@onready var _speaker_label: Label = $Root/Panel/Margin/Body/Text/SpeakerLabel
@onready var _text_label: Label = $Root/Panel/Margin/Body/Text/TextLabel
@onready var _continue_label: Label = $Root/Panel/Margin/Body/Text/ContinueLabel

var _full_text: String = ""
var _typing: bool = false
var _typing_token: int = 0
var characters_per_second: float = 38.0

func _ready() -> void:
	visible = false
	_continue_label.visible = false

func show_line(speaker: String, text: String, portrait_path: String = "") -> void:
	_typing_token += 1
	var token := _typing_token
	_speaker_label.text = speaker.to_upper()
	_set_portrait(portrait_path)
	_full_text = text
	_text_label.text = ""
	_continue_label.visible = false
	visible = true
	_typing = true

	if _full_text.is_empty():
		_finish_typing()
		return

	var delay: float = 1.0 / characters_per_second
	for i in range(_full_text.length()):
		if token != _typing_token:
			return
		_text_label.text = _full_text.substr(0, i + 1)
		await get_tree().create_timer(delay).timeout
	_finish_typing()

func is_typing() -> bool:
	return _typing

func complete_current_line() -> void:
	if not _typing:
		return
	_typing_token += 1
	_text_label.text = _full_text
	_finish_typing()

func _finish_typing() -> void:
	_typing = false
	_continue_label.visible = true

func hide_box() -> void:
	_typing_token += 1
	_typing = false
	_continue_label.visible = false
	visible = false


func _set_portrait(path: String) -> void:
	if not path.is_empty() and ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			_portrait.texture = loaded as Texture2D
			_portrait.visible = true
			return
	_portrait.texture = null
	_portrait.visible = false
