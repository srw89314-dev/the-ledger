# ════════════════════════════════════════════
# StatusEffectFactory.gd — creates all 13 effects
# ════════════════════════════════════════════
class_name StatusEffectFactory
extends Object

static func create(effect_id: String, duration: int = -1) -> StatusEffect:
    var effect = StatusEffect.new()
    effect.effect_id = effect_id
    match effect_id:
        "stagger":
            effect.display_name = "Staggered"
            effect.duration = 1
            effect.prevents_action = true
            effect.icon_id = "icon_stagger"
        "rattled":
            effect.display_name = "Rattled"
            effect.duration = 2
            effect.code_damage_per_turn = 1
            effect.icon_id = "icon_rattled"
        "injured":
            effect.display_name = "Injured"
            effect.duration = 3
            effect.stat_modifiers = {"mov": -2}
            effect.icon_id = "icon_injured"
        "stun":
            effect.display_name = "Stunned"
            effect.duration = 1
            effect.prevents_action = true
            effect.prevents_movement = true
            effect.icon_id = "icon_stun"
        "blind":
            effect.display_name = "Blinded"
            effect.duration = 2
            effect.stat_modifiers = {"aim": -30}
            effect.icon_id = "icon_blind"
        "burning":
            effect.display_name = "Burning"
            effect.duration = 3
            effect.damage_per_turn = 10
            effect.icon_id = "icon_burn"
        "slowed":
            effect.display_name = "Slowed"
            effect.duration = 2
            effect.stat_modifiers = {"spd": -15, "mov": -1}
            effect.icon_id = "icon_slowed"
        "exposed":
            effect.display_name = "Exposed"
            effect.duration = 2
            effect.stat_modifiers = {"def": -10}
            effect.icon_id = "icon_exposed"
        "fortified":
            effect.display_name = "Fortified"
            effect.duration = 2
            effect.stat_modifiers = {"def": 15}
            effect.icon_id = "icon_fortified"
        "focused":
            effect.display_name = "Focused"
            effect.duration = 2
            effect.stat_modifiers = {"aim": 20}
            effect.icon_id = "icon_focused"
        "concealed":
            effect.display_name = "Concealed"
            effect.duration = 3
            effect.stat_modifiers = {"heat_value": -3}
            effect.icon_id = "icon_concealed"
        "boosted":
            effect.display_name = "Boosted"
            effect.duration = 2
            effect.stat_modifiers = {"atk": 15}
            effect.icon_id = "icon_boosted"
        "sleep":
            effect.display_name = "Asleep"
            effect.duration = 2
            effect.prevents_action = true
            effect.prevents_movement = true
            effect.icon_id = "icon_sleep"
            # Sleep breaks on damage — handled in BattleUnit.take_damage()
        _:
            push_warning("Unknown status effect: " + effect_id)
            return null
    if duration > 0:
        effect.duration = duration  # Override default duration if specified
    return effect
