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

- [x] Add `scripts/core/BattleGrid.gd`.
- [x] Use a 12×10 logical grid.
- [x] Implement safe placement/removal.
- [x] Implement weighted movement range and pathfinding.
- [x] Charge full path cost.
- [x] Implement directional cover and line of sight.
- [x] Implement evidence and extraction queries.
- [x] Keep demo elevation at zero.
- [x] Make knockback collision-safe.

### LED-002 — Add foundation tests

- [x] Grid bounds — test written
- [x] Terrain costs — test written
- [x] Cheapest path infrastructure — test expansion pending
- [x] Occupancy and allied traversal — test written
- [x] Cover and line of sight — test written
- [x] Evidence collection — test written
- [x] Extraction — test written
- [x] Knockback collisions — test written
- [x] Ability validation — test written
- [ ] Status duration and removal
- [x] Turn ordering — test written

### LED-003 — Integrate TurnManager

- [x] Repair the recovered implementation.
- [x] Remove its invalid GameData property dependency.
- [x] Document caller requirement to connect signals before initialization.
- [x] Handle empty battles and round transitions.
- [x] Keep downed units out of turns.

### LED-004 — Validate existing battle code

- [ ] Run all three headless test scripts on Sean's Dell.
- [ ] Record the output and fix any parser/runtime failures.

- [ ] Run Godot parser/import validation.
- [ ] Run the dialogue scene.
- [ ] Exercise BattleUnit and status effects.
- [ ] Exercise AbilitySystem with the completed grid.
- [ ] Fix errors before beginning visual battle work.

## Next sprint — gray-box battle

Implementation status below means code/scenes exist on `playable-v01`; Godot runtime verification is still pending.

- [x] Create BattleGrid scene and isometric visualization — implemented, unverified.
- [x] Create BattleUnit scene with placeholder marker and HP visualization — implemented, unverified.
- [x] Create BattleScene — implemented, unverified.
- [x] Spawn Knox, Vic, Dom, and three test enemies — implemented, unverified.
- [x] Add coordinate conversion and screen placement — implemented, unverified.
- [x] Add movement highlighting and click-to-move — implemented, unverified.
- [x] Add basic attack and targeting — implemented, unverified.
- [x] Add selected-unit HUD and battle feedback — implemented, unverified.
- [x] Add simplified enemy AI — implemented, unverified.
- [ ] Add dedicated camera controls if playtesting shows they are needed.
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
