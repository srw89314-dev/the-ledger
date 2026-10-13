class_name AbilitySystem
extends Node

const CRITICAL_CHANCE := 0.10
const CRITICAL_MULTIPLIER := 1.5


static func execute(
	user: BattleUnit,
	ability: Ability,
	primary_target,
	grid: BattleGrid,
	all_units: Array
) -> Dictionary:
	var result := _new_result()

	if user == null or ability == null or grid == null:
		result["failure_reason"] = "missing_execution_input"
		return result
	if not user.is_ability_ready(ability):
		result["failure_reason"] = "ability_not_ready"
		return result

	var target_position_result := _target_position(primary_target)
	if not bool(target_position_result.get("success", false)):
		result["failure_reason"] = "invalid_primary_target"
		return result

	var target_position: Vector2i = target_position_result["position"]
	var distance: int = grid.grid_distance(user.grid_position, target_position)
	if distance < ability.range_min or distance > ability.range_max:
		result["failure_reason"] = "target_out_of_range"
		return result
	if ability.requires_line_of_sight and not grid.has_line_of_sight(
		user.grid_position,
		target_position
	):
		result["failure_reason"] = "line_of_sight_blocked"
		return result

	var targets := _get_targets(user, ability, primary_target, grid, all_units)
	if targets.is_empty():
		result["failure_reason"] = "no_valid_targets"
		return result

	if not user.spend_grit(ability.grit_cost):
		result["failure_reason"] = "insufficient_grit"
		return result

	for target in targets:
		var target_result := _apply(user, ability, target, grid)
		result["targets_hit"].append({"unit": target, "result": target_result})
		result["damage"] += int(target_result.get("damage", 0))
		result["code_damage"] += int(target_result.get("code_damage", 0))
		result["healed"] += int(target_result.get("healed", 0))
		result["grit_restored"] += int(target_result.get("grit_restored", 0))
		if bool(target_result.get("critical", false)):
			result["critical_hits"] += 1

	if ability.cooldown_turns > 0 and ability.ability_id != "":
		user.ability_cooldowns[ability.ability_id] = ability.cooldown_turns

	user.has_acted_this_turn = true
	result["success"] = true
	result["failure_reason"] = ""
	return result


static func _new_result() -> Dictionary:
	return {
		"success": false,
		"failure_reason": "",
		"damage": 0,
		"code_damage": 0,
		"healed": 0,
		"grit_restored": 0,
		"critical_hits": 0,
		"targets_hit": [],
	}


static func _target_position(primary_target) -> Dictionary:
	if primary_target is BattleUnit:
		return {"success": true, "position": primary_target.grid_position}
	if primary_target is Vector2i:
		return {"success": true, "position": primary_target}
	return {"success": false}


static func _get_targets(
	user: BattleUnit,
	ability: Ability,
	primary,
	grid: BattleGrid,
	all_units: Array
) -> Array:
	var targets: Array = []

	match ability.area_type:
		"single":
			if primary is BattleUnit and _valid_target(user, ability, primary):
				targets.append(primary)
		"area_2", "area_3":
			var target_position_result := _target_position(primary)
			if not bool(target_position_result.get("success", false)):
				return targets
			var center: Vector2i = target_position_result["position"]
			var radius: int = 2 if ability.area_type == "area_2" else 3
			for candidate in all_units:
				if not candidate is BattleUnit:
					continue
				if (
					grid.grid_distance(candidate.grid_position, center) <= radius
					and _valid_target(user, ability, candidate)
				):
					targets.append(candidate)
		"adjacent_all":
			for candidate in all_units:
				if not candidate is BattleUnit:
					continue
				if (
					grid.grid_distance(user.grid_position, candidate.grid_position) == 1
					and _valid_target(user, ability, candidate)
				):
					targets.append(candidate)

	return targets


static func _valid_target(
	user: BattleUnit,
	ability: Ability,
	candidate: BattleUnit
) -> bool:
	if candidate == null or candidate.is_downed or candidate.is_surrendered:
		return false

	match ability.targets:
		"enemy":
			return candidate.faction != user.faction
		"ally":
			return candidate.faction == user.faction and candidate != user
		"self":
			return candidate == user
		"any":
			return true
	return false


static func _apply(
	user: BattleUnit,
	ability: Ability,
	target: BattleUnit,
	grid: BattleGrid
) -> Dictionary:
	var result := {
		"hit": true,
		"damage": 0,
		"code_damage": 0,
		"healed": 0,
		"grit_restored": 0,
		"critical": false,
		"status_applied": "",
		"knockback": {},
	}

	if target.faction != user.faction and not _hit(user, target, ability, grid):
		result["hit"] = false
		return result

	match ability.effect_type:
		"damage":
			var damage_result: Dictionary = _calculate_damage(user, target, ability)
			var damage: int = damage_result["damage"]
			if not ability.is_lethal:
				damage = mini(damage, maxi(0, target.current_hp - 1))
			result["damage"] = damage
			result["critical"] = bool(damage_result["critical"])
			if damage > 0:
				target.take_damage(damage)
				if ability.knockback_tiles > 0 and not target.is_downed:
					result["knockback"] = grid.apply_knockback(
						target,
						user.grid_position,
						ability.knockback_tiles
					)
		"code_damage":
			var code_damage: int = maxi(1, ability.base_power + int(user.edge * 0.3))
			result["code_damage"] = code_damage
			target.modify_code(-code_damage)
		"heal":
			var healing: int = maxi(0, ability.base_power + int(user.edge * 0.2))
			result["healed"] = healing
			target.heal(healing)
		"grit_restore":
			var grit_before: int = target.current_grit
			target.restore_grit(maxi(0, ability.base_power))
			result["grit_restored"] = target.current_grit - grit_before
		"status":
			if _apply_status(target, ability.status_effect_id, ability.status_duration):
				result["status_applied"] = ability.status_effect_id

	if (
		ability.effect_type == "damage"
		and ability.status_effect_id != ""
		and bool(result["hit"])
		and _apply_status(target, ability.status_effect_id, ability.status_duration)
	):
		result["status_applied"] = ability.status_effect_id

	return result


static func _apply_status(
	target: BattleUnit,
	effect_id: String,
	duration: int
) -> bool:
	if effect_id == "":
		return false
	var effect := StatusEffectFactory.create(effect_id, duration)
	if effect == null:
		return false
	target.apply_status(effect)
	return true


static func _hit(
	user: BattleUnit,
	target: BattleUnit,
	ability: Ability,
	grid: BattleGrid
) -> bool:
	var chance: float = float(user.aim)
	if not ability.pierces_cover:
		chance -= grid.get_cover_penalty(user.grid_position, target.grid_position)
	chance += grid.get_elevation_bonus(user.grid_position, target.grid_position)
	return randf() * 100.0 < clampf(chance, 0.0, 100.0)


static func _calculate_damage(
	user: BattleUnit,
	target: BattleUnit,
	ability: Ability
) -> Dictionary:
	var stat_value: Variant = user.get(ability.stat_scaling)
	var scale: int = int(stat_value) if stat_value != null else user.atk
	var damage: int = ability.base_power + int(scale * ability.scaling_factor)
	damage = maxi(1, damage - int(target.def * 0.3))

	var critical: bool = ability.can_crit and randf() < CRITICAL_CHANCE
	if critical:
		damage = int(damage * CRITICAL_MULTIPLIER)

	return {"damage": maxi(1, damage), "critical": critical}
