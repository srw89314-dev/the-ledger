# The Ledger — Demo 1 Scope

## Player-facing flow

Main Menu → Pre-Mission Dialogue → Tactical Mission → Mission Results → Post-Mission Dialogue → End of Demo

No step should lead to an unexplained blank screen.

## Tactical mission

### Map

- Logical grid: 12 columns × 10 rows
- Presentation: isometric diamond layout
- Display tile size: 64 × 32 pixels
- Demo elevation: all tiles at elevation 0
- Terrain: open, half cover, full cover, difficult, blocked
- Objective features: evidence locations and extraction area

### Crew

- Knox
- Vic
- Dom

The recovered prototype statistics may be used as initial balancing values, not permanent character canon.

### Opposition

The recovered demo uses six CSD agents. Development may begin with three agents for faster testing, then expand to six after the turn loop is stable.

### Primary objective

Secure the required evidence and reach extraction with at least one eligible crew member.

### Secondary outcomes

- Number of enemies downed
- Crew members downed or revived
- Evidence secured
- Optional surrender or recruitment events
- Heat generated
- Turns taken

Defeating every enemy is not required for primary mission success.

### Failure conditions

The demo fails when the crew can no longer complete the evidence and extraction objective. Exact edge cases must be covered by tests before the mission is considered complete.

## Required gameplay systems

- Grid placement and occupancy
- Four-direction movement
- Weighted pathfinding
- Turn order
- Basic attack
- Two abilities per crew member
- HP and GRIT
- Cover and line of sight
- Status effects used by demo abilities
- Downed and revival rules
- Simplified enemy AI
- Evidence interaction
- Extraction
- Victory/failure evaluation
- Results summary

## Required interface

- Turn-order indicator
- Selected-unit information
- Movement highlighting
- Action menu
- Ability list with cost/range
- Valid-target highlighting
- Objective tracker
- Damage/heal/GRIT feedback
- Mission-complete and mission-failed panels

## Dialogue requirements

- Speaker name and text
- Spacebar/click progression
- Typewriter display with skip-to-complete
- Pre-mission sequence
- Post-mission sequence
- Text-only operation must always work

Voice audio is optional polish. Missing audio must never prevent dialogue playback.

## Demo content boundaries

The demo does not require a full crew-management screen, campaign map, economy, complete equipment system, long-term save campaign, or final progression tree.

## Completion gate

Demo 1 is complete only after:

- Three consecutive full runs produce no Godot errors.
- The mission can be completed without defeating every enemy.
- Retry and replay work.
- A first-time tester understands the objective without developer explanation.
- A Windows desktop build runs outside the editor.
