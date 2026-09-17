class_name AbilitySystem
extends Node

static func execute(user: BattleUnit, ability: Ability,
        primary_target, grid: BattleGrid, all_units: Array) -> Dictionary:
    var result = {"success":false,"damage":0,"code_damage":0,"healed":0,"targets_hit":[]}

    if not user.is_ability_ready(ability):
        return result

    var targets = _get_targets(user, ability, primary_target, grid, all_units)
    if targets.is_empty():
        return result

    if not user.spend_grit(ability.grit_cost):
        return result

    for target in targets:
        var r = _apply(user, ability, target, grid)
        result.targets_hit.append({"unit": target, "result": r})
        result.damage += r.get("damage", 0)
        result.code_damage += r.get("code_damage", 0)
        result.healed += r.get("healed", 0)

    if ability.cooldown_turns > 0:
        user.ability_cooldowns[ability.ability_id] = ability.cooldown_turns

    user.has_acted_this_turn = true
    result.success = true
    return result

static func _get_targets(user, ability, primary, grid, all_units) -> Array:
    var out = []
    match ability.area_type:
        "single":
            if primary is BattleUnit and _valid(user, ability, primary):
                out.append(primary)
        "area_2", "area_3":
            var center
            if primary is BattleUnit:
                center = primary.grid_position
            elif primary is Vector2i:
                center = primary
            else:
                return out

            var radius = 2 if ability.area_type == "area_2" else 3
            for candidate in all_units:
                if not candidate is BattleUnit:
                    continue
                if candidate.grid_position.distance_to(center) <= radius                         and _valid(user, ability, candidate):
                    out.append(candidate)
        "adjacent_all":
            for candidate in all_units:
                if not candidate is BattleUnit:
                    continue
                if user.grid_position.distance_to(candidate.grid_position) == 1                         and _valid(user, ability, candidate):
                    out.append(candidate)
    return out

static func _valid(user, ability, candidate) -> bool:
    if not candidate is BattleUnit:
        return false

    match ability.targets:
        "enemy": return candidate.faction != user.faction
        "ally":  return candidate.faction == user.faction and candidate != user
        "self":  return candidate == user
        "any":   return true
    return false

static func _apply(user: BattleUnit, ability: Ability,
        target: BattleUnit, grid: BattleGrid) -> Dictionary:
    var r = {"damage":0,"code_damage":0,"healed":0}
    if ability.targets == "enemy" or ability.targets == "any":
        if not _hit(user, target, ability, grid):
            return r

    match ability.effect_type:
        "damage":
            r.damage = _calc_dmg(user, target, ability, grid)
            target.take_damage(r.damage)
            # DEMO NOTE: knockback implementation intentionally skipped per Task 2.3 (demo scope).
            # Full version would call: grid.apply_knockback(target, user.grid_position, ability.knockback_tiles)
        "code_damage":
            r.code_damage = max(1, ability.base_power + int(user.edge * 0.3))
            target.modify_code(-r.code_damage)
        "heal":
            r.healed = ability.base_power + int(user.edge * 0.2)
            target.heal(r.healed)
        "grit_restore":
            target.restore_grit(ability.base_power)
        "status":
            if ability.status_effect_id != "":
                _apply_status(target, ability.status_effect_id, ability.status_duration)

    # Secondary status (e.g. damage ability that also staggers)
    if ability.effect_type == "damage" and ability.status_effect_id != "":
        _apply_status(target, ability.status_effect_id, ability.status_duration)
    return r

static func _apply_status(target: BattleUnit, effect_id: String, duration: int) -> void:
    var effect = StatusEffectFactory.create(effect_id, duration)
    if effect != null:
        target.apply_status(effect)

static func _hit(user, target, ability, grid) -> bool:
    # Blind already changes the unit's Aim through its status modifier.
    var chance = float(user.aim)
    if not ability.pierces_cover:
        chance -= grid.get_cover_penalty(user.grid_position, target.grid_position)
    chance += grid.get_elevation_bonus(user.grid_position, target.grid_position)
    return randf() * 100.0 < clampf(chance, 0.0, 100.0)

static func _calc_dmg(user, target, ability, grid) -> int:
    var stat_value = user.get(ability.stat_scaling)
    var scale = stat_value if stat_value != null else user.atk
    var base = ability.base_power + int(scale * ability.scaling_factor)
    base = max(1, base - int(target.def * 0.3))
    var cover = grid.get_cover_value(target.grid_position)
    base = int(base * (1.0 - cover))
    if ability.can_crit and randf() < 0.10:
        base = int(base * 1.5)
    return max(1, base)
