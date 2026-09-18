# The Ledger — Development Backlog

Last reconciled: September 18, 2026

## Working rules

- Completed work is committed to `master` at Sean's request.
- Current design lives in `docs/design/`.
- Recovered files are historical sources and must be reconciled before use.
- Netlify is not used for the current desktop build.

## Completed recovery work

- [x] Preserve the recovered demo plan, roadmap, tasks, and code snapshots.
- [x] Verify that the smaller archive is an exact subset of the complete archive.
- [x] Establish the game foundation.
- [x] Establish Demo 1 scope.
- [x] Establish BattleGrid rules.
- [x] Establish battle-system rules.
- [x] Record confirmed and unknown story material.
- [x] Correct the repository guidance.
- [x] Create the development roadmap.

## Current sprint — playable foundation

### LED-001 — Implement BattleGrid

- [ ] Add `scripts/core/BattleGrid.gd`.
- [ ] Use a 12×10 logical grid.
- [ ] Implement safe placement/removal.
- [ ] Implement weighted movement range and pathfinding.
- [ ] Charge full path cost.
- [ ] Implement directional cover and line of sight.
- [ ] Implement evidence and extraction queries.
- [ ] Keep demo elevation at zero.
- [ ] Make knockback collision-safe.

### LED-002 — Add foundation tests

- [ ] Grid bounds
- [ ] Terrain costs
- [ ] Cheapest path
- [ ] Occupancy and allied traversal
- [ ] Cover and line of sight
- [ ] Evidence collection
- [ ] Extraction
- [ ] Knockback collisions
- [ ] Ability validation
- [ ] Status duration and removal
- [ ] Turn ordering

### LED-003 — Integrate TurnManager

- [ ] Repair the recovered implementation.
- [ ] Remove its invalid GameData property dependency.
- [ ] Connect signals before the first turn.
- [ ] Handle empty battles and round transitions.
- [ ] Keep downed units out of turns.

### LED-004 — Validate existing battle code

- [ ] Run Godot parser/import validation.
- [ ] Run the dialogue scene.
- [ ] Exercise BattleUnit and status effects.
- [ ] Exercise AbilitySystem with the completed grid.
- [ ] Fix errors before beginning visual battle work.

## Next sprint — gray-box battle

- [ ] Create BattleGrid scene and isometric visualization.
- [ ] Create BattleUnit scene with placeholder sprite, labels, HP, and GRIT.
- [ ] Create BattleScene.
- [ ] Spawn Knox, Vic, Dom, and three test enemies.
- [ ] Add camera and coordinate conversion.
- [ ] Add movement highlighting and click-to-move.
- [ ] Add basic attack and targeting.
- [ ] Add action menu and selected-unit HUD.
- [ ] Add simplified enemy AI.
- [ ] Expand to six enemies after the loop is stable.

## Objective sprint

- [ ] Evidence interaction
- [ ] Extraction area
- [ ] Objective tracker
- [ ] Evidence-based mission success
- [ ] Failure when objective completion becomes impossible
- [ ] Results screen
- [ ] Minimal CODE/morale integration
- [ ] Optional surrender/recruitment if schedule permits

## Content sprint

- [ ] Unit Resource schema and demo unit data
- [ ] Ability Resource instances
- [ ] Mission Resource schema
- [ ] Faction Resource schema
- [ ] Two abilities per crew member
- [ ] Pre-mission dialogue
- [ ] Outcome-aware post-mission dialogue

## Demo flow sprint

- [ ] Main menu
- [ ] Improved dialogue UI
- [ ] Pre-mission scene
- [ ] Battle transition
- [ ] Results transition
- [ ] Post-mission scene
- [ ] End-of-demo screen
- [ ] Retry, replay, quit, and pause

## Presentation and release

- [ ] Character and environment art
- [ ] UI theme
- [ ] Animation and combat feedback
- [ ] Music and sound
- [ ] Optional voice integration
- [ ] Controller and accessibility support
- [ ] Windows export
- [ ] Three clean end-to-end runs
- [ ] Trusted-circle playtest
- [ ] itch.io package
