class_name BattleScene
extends Node2D

const GRID_WIDTH := 12
const GRID_HEIGHT := 10
const TILE_WIDTH := 64.0
const TILE_HEIGHT := 32.0
const UNIT_SCENE := preload("res://scenes/characters/BattleUnit.tscn")
const KNOX_SPRITE := preload("res://assets/characters/knox/knox_idle.svg")
const VIC_SPRITE := preload("res://assets/characters/vic/vic_idle.svg")
const DOM_SPRITE := preload("res://assets/characters/dom/dom_idle.svg")
const CSD_SPRITE := preload("res://assets/characters/csd/csd_agent.svg")

@onready var grid: BattleGrid = $BattleGrid
@onready var units_root: Node2D = $Units
@onready var turn_manager: TurnManager = $TurnManager

var units: Array = []
var selected_unit: BattleUnit = null
var highlighted_tiles: Array = []
var range_preview_tiles: Array = []
var secured_evidence: Array[String] = []

var mission_data: Dictionary = {}
var mission_index := 0
var campaign_submitted := false
var medical_kits := 2
var starting_medical_kits := 2
var reinforcement_spawned := false
var enemy_delay := 1.0
var battle_finished := false
var mission_result := ""
var active_enemy: BattleUnit = null
var last_message := "Secure the evidence and return to extraction."

var action_mode := "command"
var command_menu := "main"
var selected_ability: Ability = null

var basic_attack: Ability
var vic_normal_attack: Ability
var dom_normal_attack: Ability
var knox_skill: Ability
var vic_skill: Ability
var dom_skill: Ability

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_load_mission()
	var campaign := get_node_or_null("/root/ChapterCampaign")
	if campaign != null and campaign.phase == "battle":
		medical_kits = int(get_node("/root/GameData").inventory.get("trauma_kit", 0))
	starting_medical_kits = medical_kits
	grid.configure(int(mission_data.get("width", GRID_WIDTH)), int(mission_data.get("height", GRID_HEIGHT)))
	_configure_graybox_map()
	_create_combat_abilities()
	_spawn_demo_units()
	turn_manager.turn_started.connect(_on_turn_started)
	turn_manager.round_started.connect(_on_round_started)
	turn_manager.initialize(units)
	last_message = "M: move • A: attack • S: skill • F: interact • E: wait. Gold tiles hold objectives; green tiles are extraction."
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if battle_finished:
		if event is InputEventKey and event.pressed and event.keycode == KEY_R:
			retry_battle()
		return

	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_ESCAPE:
				cancel_action_mode()
				return
			KEY_M:
				begin_move_mode()
				return
			KEY_A:
				begin_normal_attack_mode()
				return
			KEY_S:
				open_skills_menu()
				return
			KEY_I:
				show_item_message()
				return
			KEY_F:
				if selected_unit != null:
					try_collect_evidence(selected_unit)
				return
			KEY_E:
				end_current_turn()
				return

	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return

	var local_point: Vector2 = to_local(event.position)
	var clicked_unit: BattleUnit = _unit_near(local_point)

	if action_mode == "target" and clicked_unit != null:
		try_execute_selected_ability(clicked_unit)
		return

	if action_mode == "move" and selected_unit != null:
		var tile: Vector2i = screen_to_grid(local_point)
		if tile in highlighted_tiles:
			try_move_selected(tile)
		return

	if clicked_unit != null and clicked_unit.faction == "crew":
		select_unit(clicked_unit)

func grid_to_screen(pos: Vector2i) -> Vector2:
	return Vector2((pos.x - pos.y) * TILE_WIDTH * 0.5, (pos.x + pos.y) * TILE_HEIGHT * 0.5)

func screen_to_grid(screen_pos: Vector2) -> Vector2i:
	var gx: float = (screen_pos.x / (TILE_WIDTH * 0.5) + screen_pos.y / (TILE_HEIGHT * 0.5)) * 0.5
	var gy: float = (screen_pos.y / (TILE_HEIGHT * 0.5) - screen_pos.x / (TILE_WIDTH * 0.5)) * 0.5
	return Vector2i(roundi(gx), roundi(gy))

func select_unit(unit: BattleUnit) -> bool:
	if battle_finished or unit == null or unit.is_downed or unit.is_surrendered:
		return false
	if unit.faction != "crew" or turn_manager.current_unit() != unit:
		return false
	selected_unit = unit
	action_mode = "command"
	command_menu = "main"
	selected_ability = null
	highlighted_tiles.clear()
	range_preview_tiles.clear()
	queue_redraw()
	return true

func clear_selection() -> void:
	selected_unit = null
	action_mode = "command"
	command_menu = "main"
	selected_ability = null
	highlighted_tiles.clear()
	range_preview_tiles.clear()
	queue_redraw()

func cancel_action_mode() -> void:
	if battle_finished:
		return
	action_mode = "command"
	command_menu = "main"
	selected_ability = null
	highlighted_tiles.clear()
	range_preview_tiles.clear()
	last_message = "Choose a command."
	queue_redraw()

func begin_move_mode() -> void:
	if battle_finished or selected_unit == null:
		return
	if selected_unit.has_moved_this_turn or not selected_unit.can_move():
		last_message = "Move has already been used this turn."
		return
	action_mode = "move"
	command_menu = "main"
	selected_ability = null
	range_preview_tiles.clear()
	highlighted_tiles = grid.movement_range(selected_unit)
	last_message = "Move: choose a highlighted tile."
	queue_redraw()

func begin_normal_attack_mode() -> void:
	if battle_finished or selected_unit == null or not selected_unit.can_act():
		return
	var attack: Ability = get_normal_attack(selected_unit)
	_begin_target_mode(attack, "Attack")

func open_skills_menu() -> void:
	if battle_finished or selected_unit == null or not selected_unit.can_act():
		return
	action_mode = "command"
	command_menu = "skills"
	selected_ability = null
	highlighted_tiles.clear()
	range_preview_tiles.clear()
	last_message = "Choose a skill."
	queue_redraw()

func close_skills_menu() -> void:
	command_menu = "main"
	action_mode = "command"
	selected_ability = null
	highlighted_tiles.clear()
	range_preview_tiles.clear()
	last_message = "Choose a command."
	queue_redraw()

func begin_special_skill_mode() -> void:
	if battle_finished or selected_unit == null or not selected_unit.can_act():
		return
	var skill: Ability = get_special_skill(selected_unit)
	if skill == null:
		last_message = "No special skill is assigned."
		return
	if not selected_unit.is_ability_ready(skill):
		last_message = "%s is not ready or needs more GRIT." % skill.display_name
		return
	_begin_target_mode(skill, "Skill")

func _begin_target_mode(ability: Ability, command_name: String) -> void:
	if ability == null:
		return
	selected_ability = ability
	action_mode = "target"
	command_menu = "main"
	range_preview_tiles = _ability_range_tiles(selected_unit, ability)
	highlighted_tiles = _valid_target_tiles(selected_unit, ability)
	last_message = "%s: %s — choose a highlighted target." % [command_name, ability.display_name]
	queue_redraw()

func show_item_message() -> void:
	if not _is_current_crew(selected_unit) or not selected_unit.can_act():
		return
	action_mode = "command"
	command_menu = "main"
	selected_ability = null
	highlighted_tiles.clear()
	range_preview_tiles.clear()
	if medical_kits <= 0:
		last_message = "No field trauma kits remain."
	elif selected_unit.current_hp >= selected_unit.max_hp:
		last_message = "Full health. No kit consumed."
	else:
		selected_unit.heal(55)
		selected_unit.has_acted_this_turn = true
		medical_kits -= 1
		last_message = "%s used a trauma kit (+55 HP). %d kits remain." % [selected_unit.display_name, medical_kits]
	queue_redraw()

func try_move_selected(destination: Vector2i) -> Dictionary:
	if not _is_current_crew(selected_unit) or action_mode != "move":
		return {"success": false, "reason": "move_not_active"}
	if selected_unit.has_moved_this_turn:
		return {"success": false, "reason": "move_already_used"}

	var result: Dictionary = grid.move_unit(selected_unit, destination)
	if bool(result.get("success", false)):
		selected_unit.position = grid_to_screen(selected_unit.grid_position)
		selected_unit.has_moved_this_turn = true
		action_mode = "command"
		command_menu = "main"
		highlighted_tiles.clear()
		range_preview_tiles.clear()
		last_message = "%s moved. Choose an action or Wait." % selected_unit.display_name
		if grid.has_evidence(selected_unit.grid_position):
			last_message = "Evidence located. Use Interact to secure it."
		_evaluate_mission()
		queue_redraw()
	return result

func try_execute_selected_ability(target: BattleUnit) -> Dictionary:
	if not _is_current_crew(selected_unit) or selected_ability == null or action_mode != "target":
		return {"success": false, "failure_reason": "ability_not_selected"}
	if target == null:
		return {"success": false, "failure_reason": "invalid_target"}
	if target.grid_position not in highlighted_tiles:
		last_message = "%s is not a valid target for %s." % [target.display_name, selected_ability.display_name]
		queue_redraw()
		return {"success": false, "failure_reason": "invalid_target"}

	var ability_used: Ability = selected_ability
	var result: Dictionary = AbilitySystem.execute(selected_unit, ability_used, target, grid, units)
	_sync_unit_positions()

	if bool(result.get("success", false)):
		var damage: int = int(result.get("damage", 0))
		var criticals: int = int(result.get("critical_hits", 0))
		if damage == 0 and ability_used.effect_type == "damage":
			last_message = "%s missed %s with %s." % [
				selected_unit.display_name,
				target.display_name,
				ability_used.display_name
			]
		elif ability_used.effect_type == "damage":
			var suffix := " CRITICAL!" if criticals > 0 else ""
			last_message = "%s used %s on %s for %d damage.%s" % [
				selected_unit.display_name,
				ability_used.display_name,
				target.display_name,
				damage,
				suffix
			]
		else:
			last_message = "%s used %s." % [selected_unit.display_name, ability_used.display_name]
		_evaluate_mission()
	else:
		last_message = "%s failed: %s" % [
			ability_used.display_name,
			str(result.get("failure_reason", "unknown"))
		]

	action_mode = "command"
	command_menu = "main"
	selected_ability = null
	highlighted_tiles.clear()
	range_preview_tiles.clear()
	queue_redraw()
	return result

func try_collect_evidence(unit: BattleUnit) -> String:
	if not _is_current_crew(unit):
		return ""
	if not unit.can_act():
		last_message = "This unit has already used its action."
		return ""
	if not grid.has_evidence(unit.grid_position):
		last_message = "There is no evidence on this tile."
		queue_redraw()
		return ""

	var evidence_id: String = grid.collect_evidence(unit.grid_position)
	if evidence_id != "" and not secured_evidence.has(evidence_id):
		secured_evidence.append(evidence_id)
		unit.has_acted_this_turn = true
		last_message = "%s rescued the dispatcher. Escort arranged through Reyes." % unit.display_name if evidence_id == "WITNESS" else "%s secured %s. Required objectives: %s" % [unit.display_name, evidence_id, "complete" if required_evidence_secured() else "still pending"]

	action_mode = "command"
	command_menu = "main"
	selected_ability = null
	highlighted_tiles.clear()
	range_preview_tiles.clear()
	_evaluate_mission()
	queue_redraw()
	return evidence_id

func retry_battle() -> void:
	get_tree().reload_current_scene()

func end_current_turn() -> void:
	if battle_finished or not _is_current_crew(turn_manager.current_unit()):
		return
	var ending: BattleUnit = turn_manager.current_unit()
	if ending != null:
		last_message = "%s waited." % ending.display_name
	clear_selection()
	turn_manager.advance_turn()

func _on_turn_started(unit: BattleUnit) -> void:
	if battle_finished:
		return
	if unit.faction == "crew":
		select_unit(unit)
		last_message = "%s is ready. Choose a command." % unit.display_name
	else:
		last_message = "%s is acting..." % unit.display_name
		call_deferred("_run_enemy_turn", unit)
	queue_redraw()

func _on_round_started(round_number: int) -> void:
	var pressure: int = int(mission_data.get("pressure_round", 0))
	if pressure > 0 and round_number >= pressure and not reinforcement_spawned and not battle_finished:
		for entry in [Vector2i(11, 9), Vector2i(11, 8), Vector2i(10, 9)]:
			if grid.is_valid_destination(entry):
				_spawn_unit("reinforcement", "CSD Response", "csd", entry, 19)
				turn_manager.register_unit(units.back())
				reinforcement_spawned = true
				last_message = "CSD response team has arrived. Secure the objective and extract!"
				break
	queue_redraw()

func _run_enemy_turn(enemy: BattleUnit) -> void:
	if battle_finished:
		return

	active_enemy = enemy
	queue_redraw()
	await get_tree().create_timer(enemy_delay, false).timeout

	if battle_finished or not is_instance_valid(enemy):
		return
	if enemy.is_downed or enemy.is_surrendered:
		active_enemy = null
		queue_redraw()
		turn_manager.advance_turn()
		return

	var target: BattleUnit = _nearest_crew(enemy)
	if target == null:
		_evaluate_mission()
		active_enemy = null
		queue_redraw()
		if not battle_finished:
			turn_manager.advance_turn()
		return

	var enemy_attack: Ability = get_normal_attack(enemy)
	if _can_use_ability(enemy, target, enemy_attack):
		var result: Dictionary = AbilitySystem.execute(enemy, enemy_attack, target, grid, units)
		_sync_unit_positions()
		var damage: int = int(result.get("damage", 0))
		last_message = ("%s missed %s." % [enemy.display_name, target.display_name]) if damage == 0 else ("%s attacked %s for %d damage." % [enemy.display_name, target.display_name, damage])
	else:
		_move_enemy_toward(enemy, target)
		queue_redraw()
		await get_tree().create_timer(minf(0.25, enemy_delay), false).timeout
		if _can_use_ability(enemy, target, enemy_attack):
			var followup: Dictionary = AbilitySystem.execute(enemy, enemy_attack, target, grid, units)
			_sync_unit_positions()
			var followup_damage: int = int(followup.get("damage", 0))
			last_message = ("%s missed %s." % [enemy.display_name, target.display_name]) if followup_damage == 0 else ("%s attacked %s for %d damage." % [enemy.display_name, target.display_name, followup_damage])

	_evaluate_mission()
	await get_tree().create_timer(minf(0.30, enemy_delay), false).timeout
	active_enemy = null
	queue_redraw()
	if not battle_finished:
		turn_manager.advance_turn()

func _move_enemy_toward(enemy: BattleUnit, target: BattleUnit) -> void:
	var attack: Ability = get_normal_attack(enemy)
	var best_pos: Vector2i = enemy.grid_position
	var best_score: float = _enemy_position_score(best_pos, target, attack)
	for pos in grid.movement_range(enemy):
		if pos == enemy.grid_position:
			continue
		var score: float = _enemy_position_score(pos, target, attack)
		if score > best_score:
			best_score = score
			best_pos = pos
	if best_pos != enemy.grid_position:
		grid.move_unit(enemy, best_pos)
		enemy.position = grid_to_screen(enemy.grid_position)

func _enemy_position_score(pos: Vector2i, target: BattleUnit, attack: Ability) -> float:
	var distance: int = grid.grid_distance(pos, target.grid_position)
	var legal_range := distance >= attack.range_min and distance <= attack.range_max
	var clear_shot := grid.has_line_of_sight(pos, target.grid_position)
	var proximity_score: float = -float(abs(distance - attack.range_max))
	return proximity_score + (20.0 if legal_range and clear_shot else 0.0) + grid.get_cover_value(pos) * 4.0

func _can_use_ability(attacker: BattleUnit, target: BattleUnit, ability: Ability) -> bool:
	if attacker == null or target == null or ability == null:
		return false
	if not attacker.is_ability_ready(ability):
		return false
	if target.is_downed or target.is_surrendered:
		return false
	if ability.targets == "enemy" and target.faction == attacker.faction:
		return false
	if ability.targets == "ally" and target.faction != attacker.faction:
		return false
	var distance: int = grid.grid_distance(attacker.grid_position, target.grid_position)
	return (
		distance >= ability.range_min
		and distance <= ability.range_max
		and (not ability.requires_line_of_sight or grid.has_line_of_sight(attacker.grid_position, target.grid_position))
	)

func _ability_range_tiles(attacker: BattleUnit, ability: Ability) -> Array:
	var tiles: Array = []
	if attacker == null or ability == null:
		return tiles
	for x in range(grid.width):
		for y in range(grid.height):
			var pos := Vector2i(x, y)
			var distance: int = grid.grid_distance(attacker.grid_position, pos)
			if distance >= ability.range_min and distance <= ability.range_max:
				tiles.append(pos)
	return tiles

func _valid_target_tiles(attacker: BattleUnit, ability: Ability) -> Array:
	var tiles: Array = []
	for candidate in units:
		if candidate is BattleUnit and _can_use_ability(attacker, candidate, ability):
			tiles.append(candidate.grid_position)
	return tiles

func _nearest_crew(enemy: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	var best_distance := 999999
	for candidate in units:
		if not candidate is BattleUnit or candidate.faction != "crew" or candidate.is_downed or candidate.is_surrendered:
			continue
		var distance: int = grid.grid_distance(enemy.grid_position, candidate.grid_position)
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best

func _spawn_demo_units() -> void:
	var crew_positions: Array = mission_data.get("crew", [[1, 8], [2, 7], [1, 6]])
	_spawn_unit("knox", "Knox", "crew", _data_position(crew_positions[0]), 32)
	_spawn_unit("vic", "Vic", "crew", _data_position(crew_positions[1]), 28)
	_spawn_unit("dom", "Dom", "crew", _data_position(crew_positions[2]), 24)
	for enemy in mission_data.get("enemies", []):
		_spawn_unit(str(enemy["id"]), str(enemy["name"]), "csd", _data_position(enemy["pos"]), int(enemy.get("speed", 20)))
		var unit: BattleUnit = units.back()
		unit.unit_type = str(enemy.get("role", "standard"))
		unit.base_hp = int(enemy.get("hp", 55))
		if unit.unit_type == "leader":
			unit.base_def = 28
			unit.base_atk = 28
		elif unit.unit_type == "marksman":
			unit.base_aim = 90
			unit.base_mov = 3
		unit.initialize_stats()
		if unit.unit_type == "leader":
			unit.modulate = Color(1.0, 0.72, 0.52)
		elif unit.unit_type == "marksman":
			unit.modulate = Color(0.66, 0.86, 1.0)

func _spawn_unit(id: String, name_text: String, faction_name: String, pos: Vector2i, speed: int) -> void:
	var unit: BattleUnit = UNIT_SCENE.instantiate() as BattleUnit
	unit.unit_id = id
	unit.display_name = name_text
	unit.faction = faction_name
	unit.base_spd = speed
	unit.base_aim = 85
	unit.base_hp = 130 if faction_name == "crew" else 55
	unit.base_atk = 32 if faction_name == "crew" else 18

	if id == "vic":
		unit.current_role = "sharpshooter"
		unit.unit_type = "sharpshooter"
		unit.base_aim = 96
		unit.base_atk = 27
	elif id == "dom":
		unit.current_role = "breacher"
		unit.unit_type = "breacher"
		unit.base_hp = 180
		unit.base_def = 36
		unit.base_atk = 38
		unit.base_aim = 78
		unit.base_spd = 20
		unit.base_mov = 3

	var campaign := get_node_or_null("/root/ChapterCampaign")
	if faction_name == "crew" and campaign != null:
		var bonus: Dictionary = campaign.equipment_bonus(id)
		unit.base_def += int(bonus.get("defense", 0))
		unit.base_aim += int(bonus.get("aim", 0))
		unit.base_spd += int(bonus.get("speed", 0))
		unit.base_atk += int(bonus.get("power", 0))
		unit.base_grit += int(bonus.get("grit", 0))
	if unit is BattleUnitView:
		(unit as BattleUnitView).sprite_texture = _sprite_for_unit(id, faction_name)
	units_root.add_child(unit)
	unit.initialize_stats()
	unit.unit_downed.connect(_release_fallen_unit.bind(unit))
	var placement: Dictionary = grid.place_unit(unit, pos)
	if not bool(placement.get("success", false)):
		push_error("Could not place %s at %s" % [name_text, pos])
		unit.queue_free()
		return
	unit.position = grid_to_screen(pos)
	units.append(unit)

func _release_fallen_unit(unit: BattleUnit) -> void:
	if grid.valid(unit.grid_position):
		unit.position = grid_to_screen(unit.grid_position)
		grid.remove_unit(unit)
	queue_redraw()

func _sprite_for_unit(id: String, faction_name: String) -> Texture2D:
	if id == "knox":
		return KNOX_SPRITE
	if id == "vic":
		return VIC_SPRITE
	if id == "dom":
		return DOM_SPRITE
	if faction_name != "crew":
		return CSD_SPRITE
	return null

func _create_combat_abilities() -> void:
	basic_attack = _make_damage_ability("basic_attack", "Sidearm", 1, 3, 16, 0.45, 0)
	basic_attack.can_crit = false

	vic_normal_attack = _make_damage_ability("rifle_shot", "Rifle Shot", 2, 5, 12, 0.35, 0)
	vic_normal_attack.can_crit = false

	dom_normal_attack = _make_damage_ability("shotgun", "Shotgun", 1, 2, 18, 0.45, 0)
	dom_normal_attack.can_crit = false

	knox_skill = _make_damage_ability("command_shot", "Command Shot", 1, 4, 20, 0.50, 2)
	knox_skill.pierces_cover = true
	knox_skill.can_crit = false

	vic_skill = _make_damage_ability("precision_shot", "Precision Shot", 2, 7, 16, 0.45, 2)
	vic_skill.can_crit = true

	dom_skill = _make_damage_ability("breach_shot", "Breach Shot", 1, 2, 22, 0.55, 2)
	dom_skill.pierces_cover = true
	dom_skill.knockback_tiles = 1
	dom_skill.can_crit = false

func _make_damage_ability(
	id: String,
	name_text: String,
	min_range: int,
	max_range: int,
	power: int,
	scaling: float,
	grit_cost: int
) -> Ability:
	var ability := Ability.new()
	ability.ability_id = id
	ability.display_name = name_text
	ability.grit_cost = grit_cost
	ability.range_min = min_range
	ability.range_max = max_range
	ability.targets = "enemy"
	ability.requires_line_of_sight = true
	ability.effect_type = "damage"
	ability.base_power = power
	ability.stat_scaling = "atk"
	ability.scaling_factor = scaling
	return ability

func get_normal_attack(unit: BattleUnit) -> Ability:
	if unit == null:
		return basic_attack
	if unit.unit_type in ["marksman", "leader"]:
		return vic_normal_attack
	if unit.unit_id == "vic":
		return vic_normal_attack
	if unit.unit_id == "dom":
		return dom_normal_attack
	return basic_attack

func get_special_skill(unit: BattleUnit) -> Ability:
	if unit == null:
		return null
	if unit.unit_id == "vic":
		return vic_skill
	if unit.unit_id == "dom":
		return dom_skill
	if unit.unit_id == "knox":
		return knox_skill
	return null

func get_skill_description(unit: BattleUnit) -> String:
	if unit == null:
		return ""
	match unit.unit_id:
		"knox":
			return "Cover-piercing leader shot."
		"vic":
			return "Long-range precision shot with critical chance."
		"dom":
			return "Heavy cover-piercing shot with 1-tile knockback."
	return ""

func _attack_for(unit: BattleUnit) -> Ability:
	return get_normal_attack(unit)

func _sync_unit_positions() -> void:
	for candidate in units:
		if candidate is BattleUnit and grid.valid(candidate.grid_position):
			candidate.position = grid_to_screen(candidate.grid_position)
			# Fallen units remain visible but cannot permanently seal an objective.
			if candidate.is_downed or candidate.is_surrendered:
				grid.remove_unit(candidate)

func _unit_near(point: Vector2) -> BattleUnit:
	var nearest: BattleUnit = null
	var nearest_distance: float = 22.0
	for candidate in units:
		if not candidate is BattleUnit or candidate.is_downed:
			continue
		var distance: float = candidate.position.distance_to(point)
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest = candidate
	return nearest

func _evaluate_mission() -> String:
	if battle_finished:
		return mission_result

	var eligible_crew: Array = units.filter(func(candidate):
		return candidate is BattleUnit and candidate.faction == "crew" and not candidate.is_downed and not candidate.is_surrendered
	)

	if eligible_crew.is_empty():
		battle_finished = true
		mission_result = "failure"
		last_message = "MISSION FAILED — all eligible crew are down."
		clear_selection()
		return mission_result

	if required_evidence_secured():
		for candidate in eligible_crew:
			if grid.is_extraction(candidate.grid_position):
				battle_finished = true
				mission_result = "success"
				last_message = "MISSION SUCCESS — evidence secured and crew extracted."
				clear_selection()
				return mission_result

	mission_result = "ongoing"
	return mission_result

func _load_mission() -> void:
	var campaign := get_node_or_null("/root/ChapterCampaign")
	if campaign != null:
		mission_index = clampi(int(campaign.mission_index), 0, 2)
	var content: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/missions/chapter_one.json"))
	if content is Dictionary and content.get("missions", []).size() > mission_index:
		mission_data = content["missions"][mission_index]
	else:
		push_error("Chapter mission data could not load.")

func _data_position(value: Array) -> Vector2i:
	return Vector2i(int(value[0]), int(value[1]))

func _configure_graybox_map() -> void:
	for key in ["blocked", "difficult", "half_cover", "full_cover"]:
		var tile_type: int = {"blocked": BattleGrid.TileType.BLOCKED, "difficult": BattleGrid.TileType.DIFFICULT, "half_cover": BattleGrid.TileType.COVER_HALF, "full_cover": BattleGrid.TileType.COVER_FULL}[key]
		for coordinates in mission_data.get(key, []):
			var pos := _data_position(coordinates)
			grid.set_tile_type(pos, tile_type)
			if key in ["half_cover", "full_cover"]:
				grid.set_cover_directions(pos, BattleGrid.CARDINAL_DIRECTIONS)
	for entry in mission_data.get("evidence", []):
		grid.set_evidence(_data_position(entry["pos"]), str(entry["id"]))
	for coordinates in mission_data.get("extraction", []):
		grid.set_extraction(_data_position(coordinates))
	if mission_index != 0:
		$EnvironmentProps.hide()

func _is_current_crew(unit: BattleUnit) -> bool:
	return not battle_finished and unit != null and unit.faction == "crew" and turn_manager.current_unit() == unit and not unit.is_downed and not unit.is_surrendered

func required_evidence_secured() -> bool:
	for evidence_id in mission_data.get("required", ["EVIDENCE_A"]):
		if str(evidence_id) not in secured_evidence:
			return false
	return true

func objective_text() -> String:
	var lines: Array[String] = [str(mission_data.get("title", "Chapter One"))]
	for entry in mission_data.get("evidence", []):
		var marker := "SECURED" if str(entry["id"]) in secured_evidence else "pending"
		lines.append("%s [%s]" % [str(entry["label"]), marker])
	lines.append("Return any surviving crew member to green extraction. Trauma kits: %d" % medical_kits)
	return "\n".join(lines)

func results_summary() -> Dictionary:
	var downed := 0
	var enemies := 0
	for unit in units:
		if unit.faction == "crew" and unit.is_downed:
			downed += 1
		elif unit.faction != "crew" and (unit.is_downed or unit.is_surrendered):
			enemies += 1
	return {"success": mission_result == "success", "mission_id": str(mission_data.get("id", "")), "evidence": secured_evidence.duplicate(), "witness": "WITNESS" in secured_evidence, "witness_rescued": "WITNESS" in secured_evidence, "rounds": turn_manager.round_number, "crew_downed": downed, "enemies_downed": enemies}

func continue_campaign() -> void:
	if not battle_finished or mission_result != "success" or campaign_submitted:
		return
	campaign_submitted = true
	var campaign := get_node_or_null("/root/ChapterCampaign")
	if campaign != null:
		var kits_used: int = starting_medical_kits - medical_kits
		if kits_used > 0:
			get_node("/root/GameData").remove_item("trauma_kit", kits_used)
		campaign.complete_mission(results_summary())
	get_tree().change_scene_to_file("res://scenes/main/Main.tscn")

func return_to_menu() -> void:
	var campaign := get_node_or_null("/root/ChapterCampaign")
	if campaign != null:
		campaign.phase = "briefing"
		campaign.save_game()
	get_tree().change_scene_to_file("res://scenes/main/Main.tscn")

func _draw() -> void:
	for x in range(grid.width):
		for y in range(grid.height):
			var pos := Vector2i(x, y)
			var center := grid_to_screen(pos)
			var points := PackedVector2Array([
				center + Vector2(0, -TILE_HEIGHT * 0.5),
				center + Vector2(TILE_WIDTH * 0.5, 0),
				center + Vector2(0, TILE_HEIGHT * 0.5),
				center + Vector2(-TILE_WIDTH * 0.5, 0),
			])

			var fill := Color(0.18, 0.20, 0.22, 0.52)
			var tile: Dictionary = grid.get_tile(pos)

			if bool(tile.get("extraction", false)):
				fill = Color(0.12, 0.35, 0.25, 0.72)
			elif str(tile.get("evidence_id", "")) != "":
				fill = Color(0.55, 0.43, 0.12, 0.72)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.COVER_HALF:
				fill = Color(0.20, 0.28, 0.34, 0.62)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.COVER_FULL:
				fill = Color(0.15, 0.20, 0.28, 0.62)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.BLOCKED:
				fill = Color(0.10, 0.10, 0.11, 0.72)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.DIFFICULT:
				fill = Color(0.28, 0.24, 0.20, 0.62)

			if action_mode == "move" and pos in highlighted_tiles:
				fill = fill.lightened(0.25)
			elif action_mode == "target" and pos in range_preview_tiles:
				fill = Color(0.34, 0.16, 0.16, 0.72)
				if pos in highlighted_tiles:
					fill = Color(0.68, 0.12, 0.12, 0.88)

			draw_colored_polygon(points, fill)
			draw_polyline(
				PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]),
				Color(0.55, 0.58, 0.60, 1.0),
				1.0
			)

			if mission_index > 0 and int(tile.get("type", BattleGrid.TileType.OPEN)) in [BattleGrid.TileType.BLOCKED, BattleGrid.TileType.COVER_HALF, BattleGrid.TileType.COVER_FULL]:
				var prop_height: float = 23.0 if int(tile.get("type")) != BattleGrid.TileType.COVER_HALF else 9.0
				draw_colored_polygon(PackedVector2Array([center + Vector2(-20, -6), center + Vector2(0, 4), center + Vector2(20, -6), center + Vector2(20, -prop_height), center + Vector2(0, -prop_height - 10), center + Vector2(-20, -prop_height)]), Color(0.24, 0.28, 0.31))
				draw_line(center + Vector2(-20, -prop_height), center + Vector2(0, -prop_height + 10), Color(0.45, 0.50, 0.53), 1.0)
			if bool(tile.get("extraction", false)):
				draw_circle(center, 4.0, Color(0.35, 0.95, 0.55, 1.0))
			elif str(tile.get("evidence_id", "")) != "":
				draw_circle(center, 6.0, Color(1.0, 0.78, 0.18, 1.0))

	if selected_unit != null:
		draw_circle(selected_unit.position, 20.0, Color(0.95, 0.85, 0.25, 1.0), false, 3.0)

	if active_enemy != null and not active_enemy.is_downed:
		draw_circle(active_enemy.position, 20.0, Color(1.0, 0.35, 0.25, 1.0), false, 3.0)
