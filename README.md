> **Current Chapter One build (October 13, 2026):** A connected three-mission development build is implemented and validated in Godot 4.7.1. See [Current Chapter One build](docs/CHAPTER_ONE_STATUS.md) for actual status, test evidence and remaining acceptance work. The older demo milestones below predate this integration.

# The Ledger

The Ledger is a single-player, turn-based tactical RPG built in Godot 4.7. It combines isometric, grid-based combat with a modern organized-crime story.

Beckett "Knox" Willis assembles a crew to expose the corrupt Calloway Industrial Holdings. Missions are built around evidence, leverage, rescue, and extraction. Combat is a means to accomplish those objectives—not the ultimate measure of success.

## Current status

The project is in playable-foundation development.

Implemented or partially implemented:

- Godot project scaffold
- Global game-data and dialogue autoloads
- Minimal dialogue playback and UI
- BattleUnit model
- Ability data model and execution foundation
- Status-effect model and factory
- BattleGrid with weighted pathfinding, occupancy, cover, line of sight, evidence, extraction, and knockback
- Deterministic TurnManager
- Ability range and line-of-sight validation
- Automated foundation tests for grid, abilities, and turn order
- Reconciled design foundation and demo scope

Current milestone:

- Validate the foundation in Godot
- Build the first gray-box tactical battle
- Connect visible unit selection, movement, combat, turns, enemy behavior, evidence, and extraction

The project is not yet a playable demo.

## Demo goal

The first complete demo will provide:

Main Menu → Pre-Mission Dialogue → Evidence-Focused Tactical Mission → Results → Post-Mission Dialogue

See:

- [Game foundation](docs/design/GAME_FOUNDATION.md)
- [Demo scope](docs/design/DEMO_SCOPE.md)
- [Playable v0.1](docs/design/PLAYABLE_V01.md)
- [Battle grid](docs/design/BATTLE_GRID.md)
- [Battle system](docs/design/BATTLE_SYSTEM.md)
- [Story baseline](docs/design/STORY_AND_CHARACTERS.md)
- [Roadmap](docs/ROADMAP.md)
- [Backlog](docs/BACKLOG.md)

Historical recovered material is preserved under [docs/recovered](docs/recovered/) and is not automatically production-ready.

## Requirements

- Godot 4.7.1
- Windows is the primary development and demo target
- Git for source control

Sean's current Godot installation is documented as:

`C:\\Godot\\Godot_v4.7.1-stable_win64.exe`

## Run locally

Open PowerShell and run:

```powershell
& "C:\\Godot\\Godot_v4.7.1-stable_win64.exe" --path "C:\\Users\\srw89\\OneDrive\\Desktop\\The Ledger"
```

For console/headless validation, use the matching Godot console executable with `--headless`.

## Repository structure

- `autoload/` — global game services
- `scripts/core/` — grid, turn, mission, and other reusable systems
- `scripts/battle/` — units, abilities, effects, and battle execution
- `scripts/resources/` — data schemas for Godot Resource content
- `scripts/ui/` — reusable interface scripts
- `data/` — units, abilities, factions, missions, and dialogue content
- `scenes/` — main, battle, character, level, and UI scenes
- `assets/` — art, audio, and fonts
- `docs/design/` — authoritative current design
- `docs/recovered/` — historical source material
- `docs/BACKLOG.md` — implementation work queue

## Development rules

- Sean is the creative director and final decision-maker.
- Use current `docs/design/` files before recovered documents.
- Preserve the evidence/exposure identity.
- Keep content data-driven.
- Validate changes in Godot before marking runtime work complete.
- Do not overwrite newer repaired code with older recovered snapshots.
- Netlify is not part of the current desktop game build. It may be considered later for a website or browser export.
