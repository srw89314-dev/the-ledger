class_name BattleUnitView
extends BattleUnit

@export var marker_radius := 14.0

func _ready() -> void:
	super._ready()
	queue_redraw()
	hp_changed.connect(_on_hp_changed)
	unit_downed.connect(_on_unit_downed)

func _draw() -> void:
	var marker := Color(0.22, 0.55, 0.85, 1.0) if faction == "crew" else Color(0.75, 0.24, 0.22, 1.0)
	if is_downed:
		marker = marker.darkened(0.55)
	draw_circle(Vector2.ZERO, marker_radius, marker)
	draw_circle(Vector2.ZERO, marker_radius, Color(0.92,0.92,0.92,1.0), false, 2.0)
	var ratio := 0.0 if max_hp <= 0 else float(current_hp) / float(max_hp)
	draw_rect(Rect2(-18, -24, 36, 4), Color(0.08,0.08,0.08,1.0))
	draw_rect(Rect2(-18, -24, 36 * ratio, 4), Color(0.25,0.75,0.35,1.0))

func _on_hp_changed(_old_val: int, _new_val: int) -> void:
	queue_redraw()

func _on_unit_downed() -> void:
	queue_redraw()
