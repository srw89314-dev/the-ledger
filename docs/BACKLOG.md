> **Current Chapter One sprint (October 13, 2026):** A connected three-mission development build is implemented and validated in Godot 4.7.1. See [Current Chapter One sprint](CHAPTER_ONE_STATUS.md) for actual status, test evidence and remaining acceptance work. The older demo milestones below predate this integration.

# The Ledger — Development Backlog

Last reconciled: September 20, 2026

## Working rules

- Active vertical-slice work is committed to `playable-v01`; merge strategy will be decided after validation.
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

- [x] Run Godot parser/import validation — clean editor load verified on Dell Sept. 19, 2026.
- [ ] Run the dialogue scene.
- [ ] Exercise BattleUnit and status effects.
- [ ] Exercise AbilitySystem with the completed grid.
- [ ] Fix errors before beginning visual battle work.

## Next sprint — gray-box battle

Implementation status below means code/scenes exist on `playable-v01`; Godot runtime verification is still pending.

- [x] Create BattleGrid scene and isometric visualization — runtime verified.
- [x] Create BattleUnit scene with placeholder marker and HP visualization — runtime verified.
- [x] Create BattleScene — runtime verified.
- [x] Spawn Knox, Vic, Dom, and three test enemies — runtime verified.
- [x] Add coordinate conversion and screen placement — runtime verified.
- [x] Add movement highlighting and click-to-move — runtime verified.
- [x] Add basic attack and targeting — runtime verified through a resolved attack attempt.
- [x] Add selected-unit HUD and battle feedback — FFT-style command menu runtime verified through completed missions.
- [x] Add simplified enemy AI — runtime verified through automatic enemy turns and round rollover.
- [ ] Add dedicated camera controls if playtesting shows they are needed.
- [x] Allow battlefield clicks through noninteractive HUD — runtime verified.
- [ ] Expand to six enemies after the loop is stable.

## Objective sprint

- [x] Evidence interaction — explicit Interact action runtime verified.
- [x] Extraction area — runtime verified through successful extraction.
- [x] Objective tracker — secured/unsecured states runtime verified.
- [x] Evidence-based mission success — runtime verified through a completed mission.
- [x] Failure when objective completion becomes impossible — runtime verified.
- [x] Results overlay with retry — success/failure results and clickable retry runtime verified.
- [ ] Minimal CODE/morale integration
- [ ] Optional surrender/recruitment if schedule permits

## Command-system refinement

- [x] Separate normal Attack from Skills — runtime verified through completed missions.
- [x] Add explicit Move / Attack / Skills / Item / Interact / Wait commands — runtime verified through completed missions.
- [x] Add one prototype special skill per crew member — runtime verified.
- [ ] Add multiple learnable skills per role and progression rules.
- [ ] Add item inventory and item targeting.
- [x] Add full attack/skill range overlays with stronger valid-target highlighting — runtime verified.
- [ ] Add action/skill confirmation and richer target preview.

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

## Vertical-slice identity

- [x] Define Knox / Vic / Dom prototype visual identities.
- [x] Define Calloway Records Annex as the Mission 1 working environment.
- [x] Create character and environment art integration folders.
- [x] Add optional character sprite hook with prototype marker fallback — runtime verification pending.
- [x] Create first Knox gameplay sprite — first-pass vector sprite implemented; runtime verification pending.
- [x] Create first Vic gameplay sprite — first-pass vector sprite implemented; runtime verification pending.
- [x] Create first Dom gameplay sprite — first-pass vector sprite implemented; runtime verification pending.
- [x] Create CSD enemy gameplay sprite — first-pass vector sprite implemented; runtime verification pending.
- [x] Add first Calloway Records Annex floor pass — implemented; runtime verification pending.
- [x] Add first desk/shelving/wall cover props — implemented; runtime verification pending.
- [x] Add first archive-terminal evidence prop — implemented; runtime verification pending.
- [x] Add first getaway/extraction visual — implemented; runtime verification pending.
- [ ] Add first lighting/color pass.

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


## Campaign architecture sprint

- [x] Define FFT-inspired modern Role/Job system.
- [x] Define generic and unique story recruitment framework.
- [x] Define campaign cash, shop, equipment, and safehouse economy direction.
- [x] Define T-style tone and controlled adult-language guide.
- [x] Create unique-story-recruit framework document.
- [x] Add RoleDefinition resource schema.
- [x] Add ItemDefinition resource schema.
- [x] Add RecruitProfile resource schema.
- [x] Add ShopDefinition resource schema.
- [x] Add first prototype safehouse supplier catalog.
- [x] Add campaign cash / Heat / inventory / roster state to GameData — runtime verification pending.
- [ ] Implement shop UI and purchase flow.
- [ ] Implement equipment/loadout UI.
- [ ] Implement role progression and Expertise earning.
- [ ] Implement recruitment action / post-mission recruit flow.
- [ ] Build broader unique story recruit roster.

## Dialogue / story presentation sprint

- [x] Add Mission 1 pre-battle dialogue content.
- [x] Add Mission 1 briefing scene and title treatment — runtime verification pending.
- [x] Add typewriter dialogue with finish-then-advance input — runtime verification pending.
- [x] Route project startup through pre-battle briefing before battle — runtime verification pending.
- [ ] Add character portraits to dialogue.
- [ ] Add battlefield-triggered mid-mission dialogue.
- [ ] Add outcome-aware post-mission dialogue.
- [ ] Add between-mission safehouse dialogue scenes.


## Ledger / dossier sprint

- [x] Define the Ledger as a campaign intelligence system.
- [x] Define shared portrait pipeline for dialogue and profiles.
- [x] Add DossierEntry resource schema.
- [x] Add OrganizationProfile resource schema for families and organizations.
- [x] Add first data-driven dossier file.
- [x] Add Allies / Enemies / Contacts / Organizations categories.
- [x] Add locked-intel presentation.
- [x] Add story-driven dossier reveal state in GameData.
- [x] Build full-screen Ledger overlay — runtime verification pending.
- [x] Pause gameplay while the Ledger is open — runtime verification pending.
- [x] Add L / Esc open-close flow — runtime verification pending.
- [x] Add Knox / Vic / Dom reusable portrait assets — runtime verification pending.
- [x] Add speaker portraits to Mission 1 pre-battle dialogue — runtime verification pending.
- [x] Add first Reyes and CSD unknown-profile art.
- [x] Add Calloway and Willis organization entries.
- [ ] Add relationship links between dossier entries.
- [ ] Add mission/evidence links.
- [ ] Add profile-update notifications when new intel is revealed.
- [ ] Add unique portraits for named enemy leaders and bosses as they are introduced.
- [ ] Add final main-antagonist profile only after that character is authored.
