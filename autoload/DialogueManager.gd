extends Node
## Minimal dialogue playback for the demo. Registered as an autoload.
##
## Loads a JSON file of {speaker, text} lines and shows them one at a time,
## advancing on spacebar or a left click. No portraits, no branching choices,
## no moral-choice hooks yet — those are later systems.

signal dialogue_ended

const DialogueBoxScene := preload("res://scenes/ui/DialogueBox.tscn")

var is_dialogue_active: bool = false

var _dialogue_box: Node = null
var _lines: Array = []
var _line_index: int = -1


func start_dialogue(json_path: String) -> void:
	var file := FileAccess.open(json_path, FileAccess.READ)
	if file == null:
		push_error("DialogueManager: could not open dialogue file: %s" % json_path)
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Array):
		push_error("DialogueManager: dialogue file is not a JSON array: %s" % json_path)
		return

	_lines = parsed
	_line_index = -1
	is_dialogue_active = true

	if _dialogue_box == null:
		_dialogue_box = DialogueBoxScene.instantiate()
		get_tree().root.add_child.call_deferred(_dialogue_box)
		await _dialogue_box.ready

	_advance()


func _unhandled_input(event: InputEvent) -> void:
	if not is_dialogue_active:
		return

	var wants_advance := false
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		wants_advance = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		wants_advance = true

	if wants_advance:
		if _dialogue_box != null and _dialogue_box.has_method("is_typing") and bool(_dialogue_box.call("is_typing")):
			_dialogue_box.call("complete_current_line")
		else:
			_advance()
		get_viewport().set_input_as_handled()


func _advance() -> void:
	_line_index += 1

	if _line_index >= _lines.size():
		_end_dialogue()
		return

	var line: Dictionary = _lines[_line_index]
	_dialogue_box.call("show_line", str(line.get("speaker", "")), str(line.get("text", "")), str(line.get("portrait", "")))


func _end_dialogue() -> void:
	is_dialogue_active = false
	_lines = []
	_line_index = -1
	_dialogue_box.call("hide_box")
	dialogue_ended.emit()
