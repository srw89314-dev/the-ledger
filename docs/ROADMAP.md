> **Current milestone (October 13, 2026):** A connected three-mission development build is implemented and validated in Godot 4.7.1. See [Current milestone](CHAPTER_ONE_STATUS.md) for actual status, test evidence and remaining acceptance work. The older demo milestones below predate this integration.

# The Ledger — Demo Development Roadmap

## Milestone 0 — Recovery and authority

- [x] Preserve recovered plans and code snapshots.
- [x] Establish the authoritative game foundation.
- [x] Define Demo 1 scope.
- [x] Define battle and grid rules.
- [x] Record known and unknown story material.
- [x] Replace misleading repository guidance.
- [x] Create an accurate backlog and README.

**Gate:** The project has one documented source of truth.

## Milestone 1 — Technical foundation

- [x] Implement BattleGrid from the authoritative specification.
- [x] Add grid rule tests.
- [x] Integrate TurnManager.
- [x] Add turn-order tests.
- [x] Complete range and line-of-sight validation.
- [ ] Validate current ability and status systems in Godot.
- [ ] Resolve all parser/runtime errors.

**Gate:** Units can be placed, moved, targeted, affected, and advanced through turns reliably.

## Milestone 2 — Gray-box battle / Playable v0.1

- [ ] Create the isometric 12×10 BattleGrid scene.
- [ ] Create reusable BattleUnit scene.
- [ ] Create BattleScene.
- [ ] Add camera and grid-to-screen conversion.
- [ ] Spawn Knox, Vic, Dom, and three test enemies.
- [ ] Select a crew unit with clear visual feedback.
- [ ] Highlight movement destinations.
- [ ] Implement click-to-move.
- [ ] Implement a basic attack using the existing AbilitySystem.
- [ ] Implement action menu and basic HUD.
- [ ] Connect End Turn and visible turn/round state.
- [ ] Add reliable simplified enemy turns.
- [ ] Add evidence interaction and extraction to the v0.1 loop.
- [ ] Add unmistakable mission success/failure feedback.

**Gate:** A player can launch a gray-box mission, make tactical choices through several rounds, secure evidence, extract, and receive a clear result using placeholder graphics.

## Milestone 3 — Ledger identity

- [ ] Expand evidence locations and interaction.
- [ ] Expand extraction rules.
- [ ] Add objective tracking.
- [ ] Add evidence-based victory and failure edge cases.
- [ ] Add minimal CODE/morale behavior.
- [ ] Add surrender/recruitment only if stable enough for Demo 1.
- [ ] Add results that separate objective success from combat performance.

**Gate:** The mission can be won without defeating every enemy.

## Milestone 4 — Data-driven content

- [ ] Add unit Resource schemas and instances.
- [ ] Add ability Resource instances.
- [ ] Add mission and faction schemas.
- [ ] Remove demo statistics and positions from scene code.
- [ ] Give each crew member two documented abilities.
- [ ] Validate resource loading.

**Gate:** New units, abilities, and missions can be added without rewriting BattleScene.

## Milestone 5 — Complete demo flow

- [ ] Main menu
- [ ] Pre-mission dialogue
- [ ] Tactical mission
- [ ] Mission results
- [ ] Outcome-aware post-mission dialogue
- [ ] End-of-demo screen
- [ ] Retry, replay, and quit paths
- [ ] Pause and basic settings

**Gate:** The entire demo runs from launch to ending outside the editor.

## Milestone 5.5 — Vertical-slice identity

- [x] Define prototype visual direction for Knox, Vic, and Dom.
- [x] Define Mission 1 environment direction.
- [x] Create art integration folders and sprite hook.
- [ ] Produce first approved gameplay sprites for the crew.
- [ ] Replace gray-box floor/cover with first environment art pass.
- [ ] Add evidence and extraction props.
- [ ] Apply first cohesive UI theme pass.

**Gate:** A screenshot of Mission 1 reads as The Ledger rather than a generic gray-box tactics prototype.

## Milestone 6 — Presentation and accessibility

- [ ] Replace critical placeholder art.
- [ ] Add readable cover/evidence/extraction visuals.
- [ ] Add animation and combat feedback.
- [ ] Add sound and music.
- [ ] Add optional voice playback after text flow is stable.
- [ ] Add controller support and remapping.
- [ ] Add text, volume, flashing, and screen-shake options.

**Gate:** Presentation improves a stable game rather than hiding incomplete gameplay.

## Milestone 7 — Validation and release

- [ ] Three consecutive clean full-demo runs.
- [ ] Windows export.
- [ ] Test on Sean's Dell.
- [ ] Trusted-circle playtest.
- [ ] Resolve critical bugs and confusion.
- [ ] Package an itch.io demo.
- [ ] Evaluate interest before Steamworks.

**Gate:** A first-time player can download, understand, complete, and replay the demo.

## Netlify

Netlify is not required for the Godot desktop demo. It may be evaluated later for a Ledger website or browser export.
