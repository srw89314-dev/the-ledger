class_name BattleScene
extends Node2D

const GRID_WIDTH := 12
const GRID_HEIGHT := 10
const TILE_WIDTH := 64.0
const TILE_HEIGHT := 32.0
const UNIT_SCENE := preload("res://scenes/characters/BattleUnit.tscn")

@onready var grid: BattleGrid = $BattleGrid
@onready var units_root: Node2D = $Units
@onready var turn_manager: TurnManager = $TurnManager

var units: Array = []
var selected_unit: BattleUnit = null
var highlighted_tiles: Array = []
var secured_evidence: Array[String] = []
var battle_finished := false
var mission_result := ""
var targeting_attack := false
var basic_attack: Ability
var sharpshooter_attack: Ability
var breacher_attack: Ability
var active_enemy: BattleUnit = null
var last_message := "Secure the evidence and return to extraction."

func _ready() -> void:
	grid.configure(GRID_WIDTH, GRID_HEIGHT)
	_configure_graybox_map()
	basic_attack = _make_basic_attack()
	sharpshooter_attack = _make_sharpshooter_attack()
	breacher_attack = _make_breacher_attack()
	_spawn_demo_units()
	turn_manager.turn_started.connect(_on_turn_started)
	turn_manager.round_started.connect(_on_round_started)
	turn_manager.initialize(units)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if battle_finished:
		if event is InputEventKey and event.pressed and event.keycode == KEY_R:
			retry_battle()
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_E:
			end_current_turn()
			return
		if event.keycode == KEY_A and selected_unit != null:
			begin_attack_mode()
			return
		if event.keycode == KEY_F and selected_unit != null:
			try_collect_evidence(selected_unit)
			return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var local_point := to_local(event.position)
	var clicked_unit := _unit_near(local_point)
	if targeting_attack and clicked_unit != null:
		try_basic_attack(clicked_unit)
		return
	if clicked_unit != null and clicked_unit.faction == "crew":
		select_unit(clicked_unit)
		return
	if selected_unit != null:
		var tile := screen_to_grid(local_point)
		if tile in highlighted_tiles:
			try_move_selected(tile)

func grid_to_screen(pos: Vector2i) -> Vector2:
	return Vector2((pos.x - pos.y) * TILE_WIDTH * 0.5, (pos.x + pos.y) * TILE_HEIGHT * 0.5)

func screen_to_grid(screen_pos: Vector2) -> Vector2i:
	var gx := (screen_pos.x / (TILE_WIDTH * 0.5) + screen_pos.y / (TILE_HEIGHT * 0.5)) * 0.5
	var gy := (screen_pos.y / (TILE_HEIGHT * 0.5) - screen_pos.x / (TILE_WIDTH * 0.5)) * 0.5
	return Vector2i(roundi(gx), roundi(gy))

func select_unit(unit: BattleUnit) -> bool:
	if battle_finished or unit == null or unit.is_downed or unit.is_surrendered:
		return false
	if unit.faction != "crew" or turn_manager.current_unit() != unit:
		return false
	selected_unit = unit
	targeting_attack = false
	highlighted_tiles = grid.movement_range(unit)
	queue_redraw()
	return true

func clear_selection() -> void:
	selected_unit = null
	targeting_attack = false
	highlighted_tiles.clear()
	queue_redraw()

func begin_attack_mode() -> void:
	if battle_finished or selected_unit == null or not selected_unit.can_act():
		return
	targeting_attack = true
	highlighted_tiles.clear()
	last_message = "Attack mode: click a hostile within range and line of sight."
	queue_redraw()

func try_move_selected(destination: Vector2i) -> Dictionary:
	if selected_unit == null:
		return {"success": false, "reason": "no_selected_unit"}
	var result := grid.move_unit(selected_unit, destination)
	if bool(result.get("success", false)):
		selected_unit.position = grid_to_screen(selected_unit.grid_position)
		last_message = "%s moved %d movement point(s)." % [selected_unit.display_name, int(result.get("cost", 0))]
		highlighted_tiles = grid.movement_range(selected_unit)
		if grid.has_evidence(selected_unit.grid_position):
			last_message = "Evidence located. Use Interact (F) to secure it."
		_evaluate_mission()
		queue_redraw()
	return result

func try_basic_attack(target: BattleUnit) -> Dictionary:
	if selected_unit == null:
		return {"success": false, "failure_reason": "no_selected_unit"}
	if target == null or target.faction == selected_unit.faction:
		targeting_attack = false
		last_message = "Invalid attack target."
		queue_redraw()
		return {"success": false, "failure_reason": "invalid_target"}
	var attack: Ability = _attack_for(selected_unit)
	var result := AbilitySystem.execute(selected_unit, attack, target, grid, units)
	_sync_unit_positions()
	targeting_attack = false
	highlighted_tiles.clear()
	if bool(result.get("success", false)):
		var damage := int(result.get("damage", 0))
		last_message = ("%s missed %s." % [selected_unit.display_name, target.display_name]) if damage == 0 else ("%s attacked %s for %d damage." % [selected_unit.display_name, target.display_name, damage])
		_evaluate_mission()
	else:
		last_message = "Attack failed: %s" % str(result.get("failure_reason", "unknown"))
	queue_redraw()
	return result

func try_collect_evidence(unit: BattleUnit) -> String:
	if unit == null or unit.faction != "crew":
		return ""
	if not grid.has_evidence(unit.grid_position):
		last_message = "There is no evidence on this tile."
		queue_redraw()
		return ""
	var evidence_id: String = grid.collect_evidence(unit.grid_position)
	if evidence_id != "" and not secured_evidence.has(evidence_id):
		secured_evidence.append(evidence_id)
		unit.has_acted_this_turn = true
		last_message = "%s secured the evidence. Return to extraction." % unit.display_name
	_evaluate_mission()
	queue_redraw()
	return evidence_id

func retry_battle() -> void:
	get_tree().reload_current_scene()

func end_current_turn() -> void:
	if battle_finished:
		return
	var ending := turn_manager.current_unit()
	if ending != null:
		last_message = "%s ended their turn." % ending.display_name
	clear_selection()
	turn_manager.advance_turn()

func _on_turn_started(unit: BattleUnit) -> void:
	if battle_finished:
		return
	if unit.faction == "crew":
		select_unit(unit)
		last_message = "%s is ready." % unit.display_name
	else:
		last_message = "%s is acting..." % unit.display_name
		call_deferred("_run_enemy_turn", unit)
	queue_redraw()

func _on_round_started(_round_number: int) -> void:
	queue_redraw()

func _run_enemy_turn(enemy: BattleUnit) -> void:
	if battle_finished:
		return
	active_enemy = enemy
	queue_redraw()
	await get_tree().create_timer(1.35).timeout
	if enemy == null or enemy.is_downed or enemy.is_surrendered:
		active_enemy = null
		queue_redraw()
		turn_manager.advance_turn()
		return
	var target := _nearest_crew(enemy)
	if target == null:
		_evaluate_mission()
		active_enemy = null
		queue_redraw()
		if not battle_finished:
			turn_manager.advance_turn()
		return
	if _can_attack(enemy, target):
		var result := AbilitySystem.execute(enemy, basic_attack, target, grid, units)
		_sync_unit_positions()
		var damage := int(result.get("damage", 0))
		last_message = ("%s missed %s." % [enemy.display_name, target.display_name]) if damage == 0 else ("%s attacked %s for %d damage." % [enemy.display_name, target.display_name, damage])
	else:
		_move_enemy_toward(enemy, target)
		queue_redraw()
		await get_tree().create_timer(0.25).timeout
		if _can_attack(enemy, target):
			var followup := AbilitySystem.execute(enemy, basic_attack, target, grid, units)
			_sync_unit_positions()
			var followup_damage := int(followup.get("damage", 0))
			last_message = ("%s missed %s." % [enemy.display_name, target.display_name]) if followup_damage == 0 else ("%s attacked %s for %d damage." % [enemy.display_name, target.display_name, followup_damage])
	_evaluate_mission()
	await get_tree().create_timer(0.30).timeout
	active_enemy = null
	queue_redraw()
	if not battle_finished:
		turn_manager.advance_turn()

func _move_enemy_toward(enemy: BattleUnit, target: BattleUnit) -> void:
	var best_pos := enemy.grid_position
	var best_distance := grid.grid_distance(enemy.grid_position, target.grid_position)
	for pos in grid.movement_range(enemy):
		if pos == enemy.grid_position:
			continue
		var distance := grid.grid_distance(pos, target.grid_position)
		if distance < best_distance:
			best_distance = distance
			best_pos = pos
	if best_pos != enemy.grid_position:
		grid.move_unit(enemy, best_pos)
		enemy.position = grid_to_screen(enemy.grid_position)

func _can_attack(attacker: BattleUnit, target: BattleUnit) -> bool:
	var attack: Ability = _attack_for(attacker)
	var distance: int = grid.grid_distance(attacker.grid_position, target.grid_position)
	return (
		attacker.is_ability_ready(attack)
		and distance >= attack.range_min
		and distance <= attack.range_max
		and (not attack.requires_line_of_sight or grid.has_line_of_sight(attacker.grid_position, target.grid_position))
	)

func _nearest_crew(enemy: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	var best_distance := 999999
	for candidate in units:
		if not candidate is BattleUnit or candidate.faction != "crew" or candidate.is_downed or candidate.is_surrendered:
			continue
		var distance := grid.grid_distance(enemy.grid_position, candidate.grid_position)
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best

func _spawn_demo_units() -> void:
	_spawn_unit("knox", "Knox", "crew", Vector2i(1,8), 32)
	_spawn_unit("vic", "Vic", "crew", Vector2i(2,7), 28)
	_spawn_unit("dom", "Dom", "crew", Vector2i(1,6), 24)
	_spawn_unit("csd_1", "CSD-1", "csd", Vector2i(7,5), 22)
	_spawn_unit("csd_2", "CSD-2", "csd", Vector2i(9,3), 20)
	_spawn_unit("csd_3", "CSD-3", "csd", Vector2i(10,6), 18)

func _spawn_unit(id: String, name_text: String, faction_name: String, pos: Vector2i, speed: int) -> void:
	var unit := UNIT_SCENE.instantiate() as BattleUnit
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
	units_root.add_child(unit)
	unit.initialize_stats()
	var placement := grid.place_unit(unit, pos)
	if not bool(placement.get("success", false)):
		push_error("Could not place %s at %s" % [name_text, pos])
		unit.queue_free()
		return
	unit.position = grid_to_screen(pos)
	units.append(unit)

func _make_basic_attack() -> Ability:
	var ability := Ability.new()
	ability.ability_id = "basic_attack"
	ability.display_name = "Basic Attack"
	ability.grit_cost = 0
	ability.range_min = 1
	ability.range_max = 3
	ability.targets = "enemy"
	ability.requires_line_of_sight = true
	ability.effect_type = "damage"
	ability.base_power = 16
	ability.stat_scaling = "atk"
	ability.scaling_factor = 0.45
	ability.can_crit = false
	return ability

func _make_sharpshooter_attack() -> Ability:
	var ability := Ability.new()
	ability.ability_id = "sharpshooter_attack"
	ability.display_name = "Precision Shot"
	ability.grit_cost = 0
	ability.range_min = 2
	ability.range_max = 7
	ability.targets = "enemy"
	ability.requires_line_of_sight = true
	ability.effect_type = "damage"
	ability.base_power = 14
	ability.stat_scaling = "atk"
	ability.scaling_factor = 0.40
	ability.can_crit = true
	return ability

func _make_breacher_attack() -> Ability:
	var ability := Ability.new()
	ability.ability_id = "breach_shot"
	ability.display_name = "Breach Shot"
	ability.grit_cost = 0
	ability.range_min = 1
	ability.range_max = 2
	ability.targets = "enemy"
	ability.requires_line_of_sight = true
	ability.effect_type = "damage"
	ability.base_power = 22
	ability.stat_scaling = "atk"
	ability.scaling_factor = 0.55
	ability.can_crit = false
	ability.pierces_cover = true
	ability.knockback_tiles = 1
	return ability

func _attack_for(unit: BattleUnit) -> Ability:
	if unit == null:
		return basic_attack
	if unit.unit_id == "vic":
		return sharpshooter_attack
	if unit.unit_id == "dom":
		return breacher_attack
	return basic_attack

func _sync_unit_positions() -> void:
	for candidate in units:
		if candidate is BattleUnit and grid.valid(candidate.grid_position):
			candidate.position = grid_to_screen(candidate.grid_position)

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
	var eligible_crew := units.filter(func(candidate):
		return candidate is BattleUnit and candidate.faction == "crew" and not candidate.is_downed and not candidate.is_surrendered
	)
	if eligible_crew.is_empty():
		battle_finished = true
		mission_result = "failure"
		last_message = "MISSION FAILED — all eligible crew are down."
		clear_selection()
		return mission_result
	if secured_evidence.has("EVIDENCE_A"):
		for candidate in eligible_crew:
			if grid.is_extraction(candidate.grid_position):
				battle_finished = true
				mission_result = "success"
				last_message = "MISSION SUCCESS — evidence secured and crew extracted."
				clear_selection()
				return mission_result
	mission_result = "ongoing"
	return mission_result

func _configure_graybox_map() -> void:
	for pos in [Vector2i(5,3), Vector2i(5,4), Vector2i(5,5), Vector2i(8,7)]:
		grid.set_tile_type(pos, BattleGrid.TileType.BLOCKED)
	for pos in [Vector2i(3,5), Vector2i(4,5), Vector2i(6,6), Vector2i(7,6)]:
		grid.set_tile_type(pos, BattleGrid.TileType.DIFFICULT)
	for pos in [Vector2i(4,3), Vector2i(6,3), Vector2i(7,5), Vector2i(9,5)]:
		grid.set_tile_type(pos, BattleGrid.TileType.COVER_HALF)
		grid.set_cover_directions(pos, BattleGrid.CARDINAL_DIRECTIONS)
	for pos in [Vector2i(7,2), Vector2i(8,2), Vector2i(8,5)]:
		grid.set_tile_type(pos, BattleGrid.TileType.COVER_FULL)
		grid.set_cover_directions(pos, BattleGrid.CARDINAL_DIRECTIONS)
	grid.set_evidence(Vector2i(9,1), "EVIDENCE_A")
	for pos in [Vector2i(0,8), Vector2i(0,9), Vector2i(1,9)]:
		grid.set_extraction(pos)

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
			var fill := Color(0.18, 0.20, 0.22, 1.0)
			var tile := grid.get_tile(pos)
			if bool(tile.get("extraction", false)):
				fill = Color(0.12, 0.35, 0.25, 1.0)
			elif str(tile.get("evidence_id", "")) != "":
				fill = Color(0.55, 0.43, 0.12, 1.0)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.COVER_HALF:
				fill = Color(0.20, 0.28, 0.34, 1.0)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.COVER_FULL:
				fill = Color(0.15, 0.20, 0.28, 1.0)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.BLOCKED:
				fill = Color(0.10, 0.10, 0.11, 1.0)
			elif int(tile.get("type", BattleGrid.TileType.OPEN)) == BattleGrid.TileType.DIFFICULT:
				fill = Color(0.28, 0.24, 0.20, 1.0)
			if pos in highlighted_tiles:
				fill = fill.lightened(0.25)
			if targeting_attack and selected_unit != null:
				var occupant = tile.get("unit")
				if occupant is BattleUnit and occupant.faction != selected_unit.faction and _can_attack(selected_unit, occupant):
					fill = Color(0.48, 0.12, 0.12, 1.0)
			draw_colored_polygon(points, fill)
			draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[3],points[0]]), Color(0.55,0.58,0.60,1.0), 1.0)
			if bool(tile.get("extraction", false)):
				draw_circle(center, 4.0, Color(0.35, 0.95, 0.55, 1.0))
			elif str(tile.get("evidence_id", "")) != "":
				draw_circle(center, 6.0, Color(1.0, 0.78, 0.18, 1.0))

	if selected_unit != null:
		draw_circle(selected_unit.position, 20.0, Color(0.95, 0.85, 0.25, 1.0), false, 3.0)
	if active_enemy != null and not active_enemy.is_downed:
		draw_circle(active_enemy.position, 20.0, Color(1.0, 0.35, 0.25, 1.0), false, 3.0)
