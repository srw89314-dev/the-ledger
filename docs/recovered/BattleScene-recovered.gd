extends Node2D

@onready var battle_grid: BattleGrid = $BattleGrid
@onready var turn_manager: TurnManager = $TurnManager
@onready var battle_ui = $BattleUI

var all_units: Array = []
var crew_units: Array = []
var enemy_units: Array = []
var selected_unit: BattleUnit = null
var battle_active: bool = false

func _ready() -> void:
	_spawn_units()
	turn_manager.initialize(all_units)
	turn_manager.turn_started.connect(_on_turn_started)
	battle_active = true

func _spawn_units() -> void:
	# Crew positions
	var crew_data = [
		{"id": "knox",  "pos": Vector2i(2, 4), "color": Color.CRIMSON},
		{"id": "vic",   "pos": Vector2i(2, 6), "color": Color.TEAL},
		{"id": "dom",   "pos": Vector2i(2, 8), "color": Color.ORANGE},
	]
	for data in crew_data:
		var unit = _create_unit(data.id, "crew", data.color)
		battle_grid.place_unit(unit, data.pos)
		crew_units.append(unit)
		all_units.append(unit)

	# Enemy positions
	var enemy_positions = [
		Vector2i(8, 2), Vector2i(8, 4), Vector2i(8, 6),
		Vector2i(9, 3), Vector2i(9, 5), Vector2i(9, 7),
	]
	for pos in enemy_positions:
		var unit = _create_unit("csd_agent", "csd", Color.STEEL_BLUE)
		battle_grid.place_unit(unit, pos)
		enemy_units.append(unit)
		all_units.append(unit)

func _create_unit(unit_id: String, faction: String, color: Color) -> BattleUnit:
	var unit_scene = preload("res://scenes/battle/BattleUnit.tscn")
	var unit = unit_scene.instantiate()
	unit.unit_id = unit_id
	unit.faction = faction
	# Apply stats from unit definitions
	_apply_unit_stats(unit, unit_id)
	unit.initialize_stats()
	unit.unit_downed.connect(func(): _on_unit_downed(unit))
	add_child(unit)
	return unit

func _apply_unit_stats(unit: BattleUnit, unit_id: String) -> void:
	match unit_id:
		"knox":      unit.base_hp=220;unit.base_grit=12;unit.base_atk=28;unit.base_def=22;unit.base_spd=28;unit.base_aim=32;unit.base_mov=5;unit.display_name="Knox"
		"vic":       unit.base_hp=200;unit.base_grit=14;unit.base_atk=26;unit.base_def=24;unit.base_spd=26;unit.base_aim=35;unit.base_mov=4;unit.display_name="Vic"
		"dom":       unit.base_hp=280;unit.base_grit=10;unit.base_atk=35;unit.base_def=30;unit.base_spd=18;unit.base_aim=22;unit.base_mov=4;unit.display_name="Dom"
		"csd_agent": unit.base_hp=120;unit.base_grit=6;unit.base_atk=18;unit.base_def=14;unit.base_spd=22;unit.base_aim=28;unit.base_mov=3;unit.display_name="CSD Agent"

func _on_turn_started(unit: BattleUnit) -> void:
	if unit.faction == "crew":
		battle_ui.show_crew_actions(unit)
	else:
		# Enemy turn — run AI
		await get_tree().create_timer(0.5).timeout  # Brief pause before AI acts
		_run_enemy_ai(unit)

func _run_enemy_ai(unit: BattleUnit) -> void:
	# Score all crew units
	var best_target: BattleUnit = null
	var best_score: float = -1.0
	for crew in crew_units:
		if crew.is_downed: continue
		var hp_pct = float(crew.current_hp) / float(crew.max_hp)
		var distance = unit.grid_position.distance_to(crew.grid_position)
		var score = (1.0 - hp_pct) * 2.0 + (10.0 - distance) * 1.0
		if score > best_score:
			best_score = score
			best_target = crew
	if best_target == null:
		turn_manager.advance_turn(); return
	# Try to attack
	var distance = unit.grid_position.distance_to(best_target.grid_position)
	if distance <= 4 and battle_grid.los(unit.grid_position, best_target.grid_position):
		# Attack
		var ability = _get_basic_attack_ability(unit)
		AbilitySystem.execute(unit, ability, best_target, battle_grid, all_units)
		await get_tree().create_timer(0.8).timeout
	else:
		# Move toward target
		var range = battle_grid.movement_range(unit)
		var best_move = unit.grid_position
		var best_dist = distance
		for tile in range:
			var d = tile.distance_to(best_target.grid_position)
			if d < best_dist:
				best_dist = d; best_move = tile
		if best_move != unit.grid_position:
			battle_grid.move_unit(unit, best_move)
		await get_tree().create_timer(0.5).timeout
	_check_win_loss()
	turn_manager.advance_turn()

func _on_unit_downed(unit: BattleUnit) -> void:
	_check_win_loss()

func _check_win_loss() -> void:
	var enemies_alive = enemy_units.filter(func(u): return not u.is_downed)
	if enemies_alive.is_empty():
		_battle_won(); return
	if _is_knox_downed_unreachable():
		_battle_lost()

func _is_knox_downed_unreachable() -> bool:
	var knox = crew_units[0]
	if not knox.is_downed: return false
	for unit in crew_units:
		if unit == knox or unit.is_downed: continue
		if unit.grid_position.distance_to(knox.grid_position) <= 1:
			return false
	return true

func _battle_won() -> void:
	battle_active = false
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://scenes/dialogue/PostBattleScene.tscn")

func _battle_lost() -> void:
	battle_active = false
	battle_ui.show_retry_screen()

func _get_basic_attack_ability(unit: BattleUnit) -> Ability:
	# Return the first ability in the unit's kit (basic attack)
	if unit.available_abilities.size() > 0:
		return unit.available_abilities[0]
	# Fallback: create an ad-hoc basic attack
	var a = Ability.new()
	a.ability_id = "basic_attack"; a.grit_cost = 0
	a.range_min = 1; a.range_max = 4; a.targets = "enemy"
	a.effect_type = "damage"; a.base_power = 10
	a.stat_scaling = "atk"; a.scaling_factor = 0.5
	return a
