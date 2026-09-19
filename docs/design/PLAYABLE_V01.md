# The Ledger — Playable v0.1 Specification

## Purpose

Playable v0.1 is the shortest path from the existing tested gameplay foundations to a battle Sean can actually launch and play. It is a gray-box integration milestone, not the finished Demo 1.

## Player experience

The player launches directly into one tactical test mission.

The mission must allow the player to:

1. See the 12×10 isometric battlefield.
2. See Knox, Vic, Dom, and three opposing test agents.
3. Select an eligible crew unit.
4. See legal movement destinations.
5. Click a legal destination and move there.
6. Use a basic attack against a valid target.
7. End a turn and observe turn/round progression.
8. Experience simplified enemy movement and attacks.
9. Secure required evidence.
10. Reach extraction with an eligible crew member.
11. Receive an unmistakable success or failure result.

## Gray-box map

- Logical size: 12×10.
- Display: 64×32 isometric diamond tiles.
- Elevation: zero everywhere.
- Terrain: mostly OPEN with a small number of BLOCKED, DIFFICULT, COVER_HALF, and COVER_FULL tiles.
- Crew starts on the southwest side.
- Opposition starts toward the center/east.
- At least one evidence location requires leaving the starting area.
- Extraction is visually distinct and is not the same tile as the evidence.
- The map must provide at least two plausible movement routes so pathfinding and cover matter.

Exact tile coordinates may be adjusted during runtime validation without changing the milestone.

## Units

Crew:
- Knox
- Vic
- Dom

Opposition:
- Three temporary CSD test agents.

Placeholder shapes, labels, or simple sprites are acceptable. Readability is more important than art.

## Turn rules

- Existing TurnManager determines order.
- Speed breaks normal ordering; existing deterministic tie-breaking remains authoritative.
- Only the current eligible unit may act.
- A player unit may move and use one action according to BattleUnit state.
- End Turn advances immediately.
- Enemy turns execute automatically.

## Combat

Playable v0.1 requires one reliable basic attack.

The attack must:
- use Ability/AbilitySystem rather than duplicate combat math in the scene;
- obey minimum/maximum range;
- obey line of sight when configured;
- respect directional cover through the existing grid API;
- spend any configured GRIT cost;
- apply damage and down units normally;
- give visible feedback that an attack occurred.

Additional abilities are deferred until the basic loop is stable.

## Enemy AI

Enemy AI is intentionally simple:

1. If a valid crew target is attackable, attack a reasonable target.
2. Otherwise move toward the nearest eligible crew unit using BattleGrid pathfinding.
3. If movement creates a valid attack opportunity and the unit can still act, attack.
4. End turn.

The AI does not need advanced flanking, teamwork, personality, or long-horizon planning for v0.1.

## Evidence and extraction

- At least one evidence tile is required.
- An eligible crew member can secure the evidence through an explicit interaction or a clearly documented temporary proximity rule.
- Collected evidence must be tracked outside the tile after BattleGrid clears it.
- Primary success requires the required evidence plus an eligible crew member on extraction.
- Defeating all enemies is not required.
- If all eligible crew members are downed and success is impossible, the mission fails.

## Minimum HUD

The screen must show:

- current round;
- current unit/turn;
- selected unit name;
- HP;
- GRIT;
- remaining movement;
- Move/Attack/Interact/End Turn controls or equivalent context actions;
- mission objective state;
- clear success/failure panel.

## Input

Mouse is the first supported input for v0.1.

Required:
- click unit to select;
- click highlighted tile to move;
- click Attack then a valid enemy, or equivalent two-step targeting;
- click End Turn.

Keyboard shortcuts and controller support are later milestones.

## Architecture rules

- BattleGrid remains the authority for logical grid state.
- Visual positions are derived from logical coordinates.
- BattleScene coordinates systems but does not reimplement their rules.
- BattleUnit remains the authority for unit runtime state.
- AbilitySystem remains the authority for attack execution.
- TurnManager remains the authority for initiative and turn advancement.
- Objective state belongs to battle/mission logic, not BattleGrid.
- Placeholder data may be hard-coded only where needed to reach the integration milestone; the later data-driven milestone removes it.

## Definition of done

Playable v0.1 is complete only when:

- the project launches into the gray-box battle without parser/runtime errors;
- all six units spawn on valid tiles;
- player selection works;
- legal movement highlighting agrees with BattleGrid;
- click-to-move deducts correct movement cost;
- basic attacks obey range, LOS, cover, HP, and downing rules;
- turns and rounds advance without deadlock;
- enemies complete their turns automatically;
- evidence can be secured;
- extraction can produce victory without defeating every enemy;
- impossible continuation produces failure;
- restart/retry is possible during development;
- foundation tests still pass;
- at least three manual battle runs complete without a blocking error.

## Explicitly deferred

Playable v0.1 does not require:

- final character art;
- final environment art;
- six enemies;
- two polished abilities per crew member;
- campaign progression;
- equipment management;
- advanced AI;
- final CODE/morale behavior;
- recruitment;
- controller support;
- audio polish;
- final menu/dialogue/results flow;
- release packaging.
