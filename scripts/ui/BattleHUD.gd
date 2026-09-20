class_name BattleHUD
extends CanvasLayer

@onready var status_label: Label = $Panel/Margin/VBox/Status
@onready var objective_label: Label = $Panel/Margin/VBox/Objective
@onready var help_label: Label = $Panel/Margin/VBox/Help

@onready var move_button: Button = $Panel/Margin/VBox/Commands/Move
@onready var attack_button: Button = $Panel/Margin/VBox/Commands/Attack
@onready var skills_button: Button = $Panel/Margin/VBox/Commands/Skills
@onready var item_button: Button = $Panel/Margin/VBox/Commands/Item
@onready var interact_button: Button = $Panel/Margin/VBox/Commands/Interact
@onready var wait_button: Button = $Panel/Margin/VBox/Commands/Wait

@onready var skill_row: HBoxContainer = $Panel/Margin/VBox/SkillRow
@onready var skill_button: Button = $Panel/Margin/VBox/SkillRow/Skill1
@onready var skill_info: Label = $Panel/Margin/VBox/SkillRow/SkillInfo
@onready var skill_back_button: Button = $Panel/Margin/VBox/SkillRow/Back

@onready var result_panel: PanelContainer = $ResultPanel
@onready var result_title: Label = $ResultPanel/Margin/VBox/Title
@onready var result_message: Label = $ResultPanel/Margin/VBox/Message
@onready var retry_button: Button = $ResultPanel/Margin/VBox/Retry

var battle

func _ready() -> void:
	move_button.pressed.connect(_on_move_pressed)
	attack_button.pressed.connect(_on_attack_pressed)
	skills_button.pressed.connect(_on_skills_pressed)
	item_button.pressed.connect(_on_item_pressed)
	interact_button.pressed.connect(_on_interact_pressed)
	wait_button.pressed.connect(_on_wait_pressed)
	skill_button.pressed.connect(_on_skill_pressed)
	skill_back_button.pressed.connect(_on_skill_back_pressed)
	retry_button.pressed.connect(_on_retry_pressed)

func bind(scene) -> void:
	battle = scene

func _process(_delta: float) -> void:
	if battle == null:
		return

	var current: BattleUnit = battle.turn_manager.current_unit()
	var current_name: String = "None" if current == null else current.display_name
	var selected: BattleUnit = battle.selected_unit
	var selected_text: String = "No crew unit selected"

	if selected != null:
		var role_name: String = selected.current_role.capitalize()
		var normal_attack: Ability = battle.get_normal_attack(selected)
		selected_text = "%s — %s | HP %d/%d  GRIT %d/%d  MOV %d  ATK RNG %d-%d" % [
			selected.display_name,
			role_name,
			selected.current_hp,
			selected.max_hp,
			selected.current_grit,
			selected.max_grit,
			selected.movement_remaining,
			normal_attack.range_min,
			normal_attack.range_max
		]

	status_label.text = "Round %d | Turn: %s\n%s" % [
		battle.turn_manager.round_number,
		current_name,
		selected_text
	]

	var evidence_secured: bool = battle.secured_evidence.has("EVIDENCE_A")
	var evidence: String = "SECURED" if evidence_secured else "NOT SECURED"
	objective_label.text = "OBJECTIVE: Secure evidence [%s] and return to green extraction.\n%s" % [
		evidence,
		battle.last_message
	]

	var player_turn: bool = current != null and current.faction == "crew" and not battle.battle_finished
	var can_move: bool = player_turn and selected != null and selected.can_move() and not selected.has_moved_this_turn
	var can_act: bool = player_turn and selected != null and selected.can_act()

	move_button.disabled = not can_move
	attack_button.disabled = not can_act
	skills_button.disabled = not can_act
	item_button.disabled = not player_turn or selected == null
	interact_button.disabled = (
		not can_act
		or not battle.grid.has_evidence(selected.grid_position)
	)
	wait_button.disabled = not player_turn

	var skill: Ability = battle.get_special_skill(selected) if selected != null else null
	skill_button.disabled = not can_act or skill == null
	if skill != null:
		skill_button.text = "%s (%d GRIT)" % [skill.display_name, skill.grit_cost]
		skill_info.text = "Range %d-%d | %s" % [
			skill.range_min,
			skill.range_max,
			battle.get_skill_description(selected)
		]
	else:
		skill_button.text = "No Skill"
		skill_info.text = "No special skill assigned."

	skill_row.visible = battle.command_menu == "skills" and not battle.battle_finished

	result_panel.visible = battle.battle_finished
	if battle.battle_finished:
		var success: bool = battle.mission_result == "success"
		result_title.text = "MISSION COMPLETE" if success else "MISSION FAILED"
		result_message.text = (
			"Evidence secured. Crew extracted. Calloway takes the hit."
			if success
			else "The crew can no longer complete the objective."
		)
		help_label.text = "Mission over — retry with the button below or press R.  Ledger [L]"
	elif battle.action_mode == "move":
		help_label.text = "MOVE: Click a highlighted tile. Esc cancels."
	elif battle.action_mode == "target":
		var chosen: Ability = battle.selected_ability
		help_label.text = "TARGET: %s — click a highlighted valid target. Esc cancels." % chosen.display_name
	elif battle.command_menu == "skills":
		help_label.text = "SKILLS: Choose an ability or Back."
	else:
		help_label.text = "Choose: Move | Attack | Skills | Item | Interact | Wait    •    Ledger [L]"

func _on_move_pressed() -> void:
	if battle != null:
		battle.begin_move_mode()

func _on_attack_pressed() -> void:
	if battle != null:
		battle.begin_normal_attack_mode()

func _on_skills_pressed() -> void:
	if battle != null:
		battle.open_skills_menu()

func _on_item_pressed() -> void:
	if battle != null:
		battle.show_item_message()

func _on_interact_pressed() -> void:
	if battle != null and battle.selected_unit != null:
		battle.try_collect_evidence(battle.selected_unit)

func _on_wait_pressed() -> void:
	if battle != null:
		battle.end_current_turn()

func _on_skill_pressed() -> void:
	if battle != null:
		battle.begin_special_skill_mode()

func _on_skill_back_pressed() -> void:
	if battle != null:
		battle.close_skills_menu()

func _on_retry_pressed() -> void:
	if battle != null:
		battle.retry_battle()
