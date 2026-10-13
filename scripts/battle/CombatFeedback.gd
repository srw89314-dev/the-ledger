extends Node2D
## Original synthesized cues and readable damage numbers; development presentation.
var tracked: Dictionary = {}
var sounds: Dictionary = {}
var evidence_count := 0
var battle

func _ready() -> void:
	battle = get_parent()
	for kind in ["step", "impact", "evidence"]:
		sounds[kind] = _synthesize(kind)

func _process(_delta: float) -> void:
	for unit in battle.units:
		var id: int = unit.get_instance_id()
		if not tracked.has(id):
			tracked[id] = unit.grid_position
			unit.hp_changed.connect(_health_changed.bind(unit))
		elif tracked[id] != unit.grid_position:
			tracked[id] = unit.grid_position
			if unit.grid_position.x >= 0:
				_play("step")
	if battle.secured_evidence.size() > evidence_count:
		evidence_count = battle.secured_evidence.size()
		_play("evidence")

func _health_changed(old_hp: int, new_hp: int, unit: BattleUnit) -> void:
	if old_hp == new_hp:
		return
	var text := Label.new()
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.text = str(new_hp - old_hp) if new_hp < old_hp else "+%d" % (new_hp - old_hp)
	text.add_theme_color_override("font_color", Color("f0ba96") if new_hp < old_hp else Color("91d6af"))
	text.add_theme_color_override("font_outline_color", Color("101820"))
	text.add_theme_constant_override("outline_size", 4)
	text.add_theme_font_size_override("font_size", 19)
	text.position = to_local(unit.global_position) + Vector2(-12, -62)
	text.z_index = 20
	add_child(text)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(text, "position:y", text.position.y - 25, 0.7)
	tween.tween_property(text, "modulate:a", 0.0, 0.7)
	tween.chain().tween_callback(text.queue_free)
	if new_hp < old_hp:
		_play("impact")

func _play(kind: String) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = sounds[kind]
	player.volume_db = -22.0
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _synthesize(kind: String) -> AudioStreamWAV:
	var rate := 22050
	var duration: float = 0.24 if kind == "evidence" else 0.08
	var count := int(rate * duration)
	var samples := PackedByteArray()
	samples.resize(count * 2)
	var random := RandomNumberGenerator.new()
	random.seed = 73 # Never change the gameplay RNG used by combat.
	for i in range(count):
		var t: float = float(i) / rate
		var envelope: float = pow(1.0 - float(i) / count, 3.0)
		var value: float
		match kind:
			"evidence": value = sin(TAU * (660.0 if t < 0.12 else 880.0) * t) * envelope * 0.5
			"impact": value = (random.randf_range(-0.7, 0.7) + sin(TAU * 95.0 * t) * 0.3) * envelope
			_: value = sin(TAU * 145.0 * t) * envelope * 0.3
		var sample := clampi(int(value * 32767.0), -32768, 32767)
		samples.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = samples
	return stream
