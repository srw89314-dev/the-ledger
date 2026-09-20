class_name BattleUnitView
extends BattleUnit

@export var marker_radius: float = 14.0
@export var sprite_texture: Texture2D
@export var sprite_scale: float = 0.55

var name_label: Label
var character_sprite: Sprite2D

func _ready() -> void:
	super._ready()
	_create_character_sprite()
	name_label = Label.new()
	name_label.text = display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(-45, 18)
	name_label.size = Vector2(90, 24)
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.05, 1.0))
	name_label.add_theme_constant_override("outline_size", 4)
	add_child(name_label)
	queue_redraw()
	hp_changed.connect(_on_hp_changed)
	unit_downed.connect(_on_unit_downed)
	unit_revived.connect(_on_unit_revived)

func _create_character_sprite() -> void:
	character_sprite = Sprite2D.new()
	character_sprite.texture = sprite_texture
	character_sprite.scale = Vector2(sprite_scale, sprite_scale)
	character_sprite.position = Vector2(0, -18)
	character_sprite.visible = sprite_texture != null
	add_child(character_sprite)

func _draw() -> void:
	var marker: Color = Color(0.22, 0.55, 0.85, 1.0) if faction == "crew" else Color(0.75, 0.24, 0.22, 1.0)
	if is_downed:
		marker = marker.darkened(0.55)
	if sprite_texture == null:
		draw_circle(Vector2.ZERO, marker_radius, marker)
		draw_circle(Vector2.ZERO, marker_radius, Color(0.92, 0.92, 0.92, 1.0), false, 2.0)
	var ratio: float = 0.0 if max_hp <= 0 else float(current_hp) / float(max_hp)
	draw_rect(Rect2(-18, -24, 36, 4), Color(0.08, 0.08, 0.08, 1.0))
	draw_rect(Rect2(-18, -24, 36.0 * ratio, 4), Color(0.25, 0.75, 0.35, 1.0))
	if is_downed:
		draw_line(Vector2(-9, -9), Vector2(9, 9), Color.WHITE, 3.0)
		draw_line(Vector2(9, -9), Vector2(-9, 9), Color.WHITE, 3.0)

func _on_hp_changed(old_val: int, new_val: int) -> void:
	queue_redraw()
	if new_val >= old_val:
		return
	modulate = Color(1.0, 0.55, 0.55, 1.0)
	scale = Vector2(1.12, 1.12)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate", Color.WHITE, 0.22)
	tween.tween_property(self, "scale", Vector2.ONE, 0.22)

func _on_unit_downed() -> void:
	if name_label != null:
		name_label.text = "%s [DOWN]" % display_name
	queue_redraw()

func _on_unit_revived(_hp: int) -> void:
	if name_label != null:
		name_label.text = display_name
	queue_redraw()
