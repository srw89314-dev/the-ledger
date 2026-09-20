class_name BattleHUD
extends CanvasLayer

@onready var status_label: Label = $Panel/Margin/VBox/Status
@onready var objective_label: Label = $Panel/Margin/VBox/Objective
@onready var help_label: Label = $Panel/Margin/VBox/Help
@onready var attack_button: Button = $Panel/Margin/VBox/Actions/Attack
@onready var interact_button: Button = $Panel/Margin/VBox/Actions/Interact
@onready var end_turn_button: Button = $Panel/Margin/VBox/Actions/EndTurn

var battle

func _ready() -> void:
	attack_button.pressed.connect(_on_attack_pressed)
	interact_button.pressed.connect(_on_interact_pressed)
	end_turn_button.pressed.connect(_on_end_turn_pressed)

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
		selected_text = "%s  HP %d/%d  GRIT %d/%d  MOV %d" % [
			selected.display_name,
			selected.current_hp,
			selected.max_hp,
			selected.current_grit,
			selected.max_grit,
			selected.movement_remaining
		]

	status_label.text = "Round %d | Turn: %s\n%s" % [
		battle.turn_manager.round_number,
		current_name,
		selected_text
	]

	var evidence: String = "SECURED" if battle.secured_evidence.has("EVIDENCE_A") else "NOT SECURED"
	objective_label.text = "OBJECTIVE: Secure evidence [%s] and return to green extraction.\n%s" % [
		evidence,
		battle.last_message
	]

	var player_turn: bool = current != null and current.faction == "crew" and not battle.battle_finished
	attack_button.disabled = not player_turn or selected == null or not selected.can_act()
	interact_button.disabled = not player_turn or selected == null
	end_turn_button.disabled = not player_turn

	if battle.battle_finished:
		help_label.text = "MISSION %s — Press R to retry" % battle.mission_result.to_upper()
	else:
		help_label.text = "Mouse: move/target | Buttons or A/F/E: actions"

func _on_attack_pressed() -> void:
	if battle != null:
		battle.begin_attack_mode()

func _on_interact_pressed() -> void:
	if battle != null and battle.selected_unit != null:
		battle.try_collect_evidence(battle.selected_unit)

func _on_end_turn_pressed() -> void:
	if battle != null:
		battle.end_current_turn()
