class_name BattleUnit
extends Node2D

# ── Identity ───────────────────────────────────
@export var unit_id: String = ""
@export var display_name: String = ""
@export var faction: String = "crew"
@export var unit_type: String = "standard"

# ── Base Stats (set per unit in Inspector) ─────
@export var base_hp: int = 200
@export var base_grit: int = 10
@export var base_atk: int = 25
@export var base_def: int = 20
@export var base_spd: int = 25
@export var base_aim: int = 30
@export var base_edge: int = 20
@export var base_mov: int = 4

# ── Current Stats (runtime, modified by buffs) ─
var current_hp: int
var max_hp: int
var current_grit: int
var max_grit: int
var atk: int
var def: int
var spd: int
var aim: int
var edge: int
var mov: int

# ── Hidden Stats ───────────────────────────────
var code_value: int = 7
var heat_value: int = 3
var morale_threshold: int = 5

# ── Position ───────────────────────────────────
var grid_position: Vector2i = Vector2i(-1, -1)

# ── Role ───────────────────────────────────────
@export var current_role: String = "enforcer"
var role_level: int = 1
var available_abilities: Array = []
var ability_cooldowns: Dictionary = {}

# ── Status Effects ─────────────────────────────
var active_status_effects: Array = []

# ── Turn State ─────────────────────────────────
var has_moved_this_turn: bool = false
var has_acted_this_turn: bool = false
var movement_remaining: int = 0

# ── Flags ──────────────────────────────────────
var is_downed: bool = false
var is_recruited: bool = false
var is_surrendered: bool = false
var recruitment_immune_turns: int = 0

# ── Equipment ──────────────────────────────────
var equipped_weapon = null
var equipped_fit = null
var belt_items: Array = []  # Max 3

# ── Signals ────────────────────────────────────
signal hp_changed(old_val: int, new_val: int)
signal grit_changed(old_val: int, new_val: int)
signal code_changed(old_val: int, new_val: int)
signal status_applied(effect)
signal status_removed(effect)
signal unit_downed()
signal unit_revived(hp: int)
signal turn_started()
signal turn_ended()

func _ready() -> void:
    initialize_stats()

func initialize_stats() -> void:
    max_hp = base_hp; max_grit = base_grit
    atk = base_atk; def = base_def; spd = base_spd
    aim = base_aim; edge = base_edge; mov = base_mov
    current_hp = max_hp; current_grit = max_grit
    movement_remaining = mov

# ── HP ─────────────────────────────────────────
func take_damage(amount: int) -> void:
    if amount <= 0 or is_downed:
        return
    _remove_status_if_present("sleep")  # Sleep breaks immediately on damage
    var old = current_hp
    current_hp = max(0, current_hp - max(1, amount))
    hp_changed.emit(old, current_hp)
    if current_hp == 0 and not is_downed:
        is_downed = true; has_acted_this_turn = true
        has_moved_this_turn = true; unit_downed.emit()

func heal(amount: int) -> void:
    if is_downed or amount <= 0:
        return
    var old = current_hp
    current_hp = min(max_hp, current_hp + amount)
    hp_changed.emit(old, current_hp)

func revive(hp_pct: float = 0.25) -> void:
    var old = current_hp
    is_downed = false
    current_hp = clampi(int(max_hp * hp_pct), 1, max_hp)
    hp_changed.emit(old, current_hp)
    unit_revived.emit(current_hp)

# ── GRIT ───────────────────────────────────────
func spend_grit(amount: int) -> bool:
    if amount < 0 or current_grit < amount:
        return false
    var old_grit = current_grit
    current_grit -= amount
    grit_changed.emit(old_grit, current_grit)
    return true

func restore_grit(amount: int) -> void:
    var old_grit = current_grit
    current_grit = clampi(current_grit + maxi(0, amount), 0, max_grit)
    grit_changed.emit(old_grit, current_grit)

func get_grit_recovery_rate() -> int:
    var base = 2  # All units recover 2 GRIT per turn
    # Equipment bonuses added here when equipment system is built
    return base

# ── CODE Methods ───────────────────────────────────────────
func modify_code(amount: int) -> void:
    var old_val = code_value
    code_value = clamp(code_value + amount, 1, 10)
    code_changed.emit(old_val, code_value)

func is_in_morale_crisis() -> bool:
    return code_value <= morale_threshold

# ── Turn Methods ───────────────────────────────────────────
func start_turn() -> void:
    # Capture restrictions before ticking durations so a one-turn status
    # still blocks the turn on which it expires.
    var action_prevented = _status_prevents_action()
    var movement_prevented = _status_prevents_movement()

    has_moved_this_turn = false
    has_acted_this_turn = false
    movement_remaining = mov
    restore_grit(get_grit_recovery_rate())
    _tick_status_effects()
    _tick_ability_cooldowns()

    if action_prevented:
        has_acted_this_turn = true
    if movement_prevented:
        movement_remaining = 0

    if recruitment_immune_turns > 0:
        recruitment_immune_turns -= 1
    turn_started.emit()

func end_turn() -> void:
    has_acted_this_turn = true
    has_moved_this_turn = true
    turn_ended.emit()

func can_act() -> bool:
    if is_downed or is_surrendered:
        return false
    if _status_prevents_action():
        return false
    return not has_acted_this_turn

func can_move() -> bool:
    if is_downed or is_surrendered:
        return false
    if _status_prevents_movement():
        return false
    return movement_remaining > 0

# ── Status Effect Methods ──────────────────────────────────
func apply_status(effect: StatusEffect) -> void:
    if effect == null or is_downed:
        return
    # If already has this effect, refresh duration
    for existing in active_status_effects:
        if existing.effect_id == effect.effect_id:
            existing.duration = max(existing.duration, effect.duration)
            return
    active_status_effects.append(effect)
    effect.on_apply(self)
    status_applied.emit(effect)

func _tick_status_effects() -> void:
    var expired = []
    for effect in active_status_effects.duplicate():
        effect.on_tick(self)
        if effect.duration <= 0:
            expired.append(effect)
    for effect in expired:
        effect.on_remove(self)
        active_status_effects.erase(effect)
        status_removed.emit(effect)

func _has_status(effect_id: String) -> bool:
    for effect in active_status_effects:
        if effect.effect_id == effect_id:
            return true
    return false

func _status_prevents_action() -> bool:
    for effect in active_status_effects:
        if effect.prevents_action:
            return true
    return false

func _status_prevents_movement() -> bool:
    for effect in active_status_effects:
        if effect.prevents_movement:
            return true
    return false

func _remove_status_if_present(effect_id: String) -> void:
    for effect in active_status_effects:
        if effect.effect_id == effect_id:
            effect.on_remove(self)
            active_status_effects.erase(effect)
            status_removed.emit(effect)
            return

# ── Ability Methods ────────────────────────────────────────
func is_ability_ready(ability: Ability) -> bool:
    if is_downed or is_surrendered:
        return false
    if ability.ability_type != "reaction" and not can_act():
        return false
    if current_grit < ability.grit_cost:
        return false
    if ability_cooldowns.has(ability.ability_id):
        return false
    return true

func _tick_ability_cooldowns() -> void:
    var expired_keys = []
    for key in ability_cooldowns:
        ability_cooldowns[key] -= 1
        if ability_cooldowns[key] <= 0:
            expired_keys.append(key)
    for key in expired_keys:
        ability_cooldowns.erase(key)

# ── Recruitment Methods ────────────────────────────────────
func set_recruited() -> void:
    is_recruited = true
    faction = "crew"

func set_recruitment_immune(turns: int) -> void:
    recruitment_immune_turns = turns

func can_be_recruited() -> bool:
    if faction == "crew":
        return false
    if is_downed or is_surrendered or is_recruited:
        return false
    if recruitment_immune_turns > 0:
        return false
    return code_value <= morale_threshold
