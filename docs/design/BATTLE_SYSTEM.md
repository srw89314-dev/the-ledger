# The Ledger — Demo Battle System

## Turn structure

Turn order is sorted by SPD from highest to lowest at the start of each round.

A normal unit turn allows:

1. One explicit Move command, which may be used before or after the action.
2. One non-reaction action.
3. Wait to end the turn.

The playable command menu is modeled after classic tactical-RPG command flow:

- Move
- Attack
- Skills
- Item
- Interact
- Wait

Attack is always the unit's normal weapon attack. Skills are chosen separately from a skill submenu and may spend GRIT. Item is present in the interface before inventory content is implemented so the final command structure is established early.

When Attack or a Skill enters target mode, the battlefield shows the full geometric min/max range for that ability. Tiles containing currently valid targets are emphasized more strongly. Cancelling or changing commands clears the preview.

The interface must never offer actions that the unit cannot legally perform.

## Ability validation order

Before an ability spends GRIT or starts a cooldown:

1. User is active and eligible.
2. Ability is not on cooldown.
3. User has enough GRIT.
4. Primary target type is valid.
5. Target is within minimum/maximum range.
6. Required line of sight exists.
7. Area targeting resolves at least one valid target.

If validation fails, no resource or action is consumed.

## Ability results

Execution returns a structured result containing:

- success
- affected targets
- hit/miss per target
- damage
- healing
- CODE damage
- GRIT restored
- statuses applied
- critical hits
- failure reason when unsuccessful

## HP and downed state

- HP reaching zero marks a unit downed.
- Downed units cannot move, act, react, block a destination, or take a normal turn.
- Healing does not automatically revive unless an ability explicitly supports revival.
- Revival updates HP and emits both HP and revival signals.

## GRIT

- Abilities may spend GRIT.
- Units recover their documented amount at the configured turn timing.
- GRIT remains within 0 and the unit maximum.
- Failed abilities never spend GRIT.

## Status effects

- Status definitions use general `prevents_action` and `prevents_movement` properties.
- One-turn disabling effects must block one applicable turn before expiring.
- Reapplying the same status refreshes duration unless a later design specifies stacking.
- Sleep ends immediately when damage is received.
- Unknown status identifiers are rejected safely.
- Stat modifiers must restore the exact applied value when removed.

## Hit and damage

- Aim establishes the base hit chance.
- Directional cover applies a hit penalty unless pierced.
- Demo elevation contributes zero.
- Hit chance is clamped from 0 to 100.
- Critical chance begins at the recovered prototype value of 10 percent and remains a balancing constant.
- Demo cover does not also reduce damage.

## CODE, morale, and recruitment

The current prototype uses CODE values from 1 to 10 and a morale threshold. Recruitment becomes possible when an eligible non-crew unit reaches the threshold.

The full persuasion, surrender, immunity, and narrative-consequence rules are not yet authoritative. Demo implementation should remain minimal and data-driven.

## Mission resolution

Primary success is evidence acquisition plus extraction. Combat totals are secondary results.

BattleScene reports state to a mission controller. BattleGrid and AbilitySystem do not decide mission victory.

## Enemy AI baseline

Demo AI may:

1. Identify crew members capable of completing the objective.
2. Attack a valid high-priority target in range.
3. Otherwise move toward a useful blocking or attacking position.
4. End its turn reliably.

AI must use the same range, pathfinding, line-of-sight, cover, and resource rules as the player.
