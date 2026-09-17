# The Ledger Development Backlog

This is the implementation backlog for the Godot game project.

## Project boundary

- The Ledger is a standalone Godot project.
- Netlify is not part of this project and must not be used for builds, previews, hosting, or deployment.
- Completed work is committed directly to `master` at the creative director's request.
- Design-dependent systems must follow the existing design documents rather than invented mechanics.

## P0 — Stabilize the foundation

- [ ] **LED-001 — Run a Godot 4.7 baseline audit**
  - Project opens without parser errors.
  - Main scene launches without runtime errors.
- [ ] **LED-002 — Build BattleGrid from its design specification**
  - Coordinates, bounds, occupancy, neighbors, distance, cover, and elevation are available.
  - AbilitySystem no longer references a missing class.
- [ ] **LED-003 — Repair ability execution**
  - Readiness is checked before costs are paid.
  - Invalid or empty target selections do not consume Grit.
  - Damage, healing, and Code-damage results are reported accurately.
- [ ] **LED-004 — Implement ability targeting rules**
  - Minimum/maximum range, line of sight, area shapes, and supported target types are enforced.
- [ ] **LED-005 — Repair status effects**
  - Action and movement restrictions use status properties consistently.
  - Sleep breaks immediately on damage.
  - Blind and Concealed apply the intended modifiers once.
  - Status duration timing is verified in Godot.
  - Unknown status IDs are rejected safely.
- [ ] **LED-006 — Improve BattleUnit state handling**
  - Healing, revival, downed state, and UI-facing signals remain synchronized.
- [ ] **LED-007 — Add battle-system tests**
  - Unit, ability, status, cooldown, recruitment, and grid rules have repeatable checks.
- [ ] **LED-008 — Add project documentation**
  - README covers the concept, setup, controls, current state, and testing.
- [ ] **LED-009 — Preserve design documentation**
  - Relevant approved design excerpts are stored under `docs/design/`.

## P1 — First playable battle

- [ ] **LED-010 — Create a basic battle scene**
- [ ] **LED-011 — Create reusable unit scenes**
- [ ] **LED-012 — Implement grid movement and pathfinding**
- [ ] **LED-013 — Implement turn management**
- [ ] **LED-014 — Build ability-selection and targeting controls**
- [ ] **LED-015 — Build the battle HUD**
- [ ] **LED-016 — Implement basic enemy AI**
- [ ] **LED-017 — Create an evidence-focused mission objective**
- [ ] **LED-018 — Implement victory and failure states**
- [ ] **LED-019 — Connect dialogue to battle**
- [ ] **LED-020 — Create a mission-results screen**
- [ ] **LED-021 — Complete one end-to-end vertical-slice mission**

## P2 — Identity and progression systems

- [ ] **LED-022 — Formalize Code and morale mechanics**
- [ ] **LED-023 — Implement surrender and recruitment**
- [ ] **LED-024 — Implement evidence collection and exposure progress**
- [ ] **LED-025 — Implement Heat and consequences**
- [ ] **LED-026 — Complete cover and elevation rules**
- [ ] **LED-027 — Add faction relationships**
- [ ] **LED-028 — Create data-driven unit resources**
- [ ] **LED-029 — Create data-driven ability resources**
- [ ] **LED-030 — Create data-driven mission resources**
- [ ] **LED-031 — Implement weapons, fits, and belt items**
- [ ] **LED-032 — Implement roles and progression**
- [ ] **LED-033 — Implement crew management**
- [ ] **LED-034 — Implement mission scoring without kill-count dependence**
- [ ] **LED-035 — Implement saving, loading, and version-safe save data**

## P3 — Player experience

- [ ] Title screen and main menu
- [ ] Mission selection
- [ ] Crew and equipment screens
- [ ] Improved dialogue presentation
- [ ] Character portraits and animations
- [ ] Environment and UI artwork
- [ ] Music and sound effects
- [ ] Keyboard, mouse, and controller support
- [ ] Remappable controls
- [ ] Text-size and accessibility options
- [ ] Tutorial and onboarding
- [ ] Settings, pause, and confirmation screens

## P4 — Quality and desktop release preparation

- [ ] Automated regression suite
- [ ] Headless Godot validation
- [ ] Optional GitHub Actions checks
- [ ] Performance profiling
- [ ] Resolution and window-mode testing
- [ ] Save-file recovery
- [ ] Error logging
- [ ] Godot desktop export configuration
- [ ] Credits and asset-license tracking
- [ ] Playtest checklist
- [ ] Demo packaging

## Current implementation order

1. Fix safe, design-independent defects in AbilitySystem, BattleUnit, and status effects.
2. Obtain or add the approved BattleGrid specification.
3. Implement BattleGrid.
4. Validate the foundation in Godot 4.7.
5. Add focused tests.
6. Begin the first visible battle scene.
