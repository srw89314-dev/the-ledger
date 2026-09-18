# CLAUDE.md

Guidance for Claude Code and other coding agents working on The Ledger.

## Project

The Ledger is a single-player tactical RPG built in Godot 4.7 with GDScript. It uses an isometric square grid and a modern organized-crime setting.

Beckett "Knox" Willis assembles a crew to expose Calloway Industrial Holdings. Evidence, leverage, rescue, and extraction are primary mission goals. Combat supports those goals; kill counts are not the central victory condition.

Sean is the creative director and final decision-maker. Explain completed work and testing in plain language.

## Source authority

When information conflicts, use this order:

1. Sean's latest explicit decision
2. Current files in `docs/design/`
3. Current runtime code and tests
4. `docs/BACKLOG.md`
5. Historical files in `docs/recovered/`
6. Old comments or chat summaries

The recovered files include a reconstructed demo plan and older code snapshots. They are reference material, not drop-in replacements. Do not overwrite current BattleUnit, AbilitySystem, or status-effect code with recovered versions.

Do not claim missing companion documents exist. If a design decision is absent, label it and use the documented demo default or ask Sean when the decision would materially affect the game.

## Current milestone

The current milestone is the technical foundation for the first playable gray-box battle:

1. BattleGrid
2. Grid tests
3. TurnManager
4. BattleGrid and BattleUnit scenes
5. Basic player and enemy turns

Read these before implementing battle work:

- `docs/design/GAME_FOUNDATION.md`
- `docs/design/DEMO_SCOPE.md`
- `docs/design/BATTLE_GRID.md`
- `docs/design/BATTLE_SYSTEM.md`
- `docs/BACKLOG.md`

## Development environment

Godot install:

`C:\Godot\Godot_v4.7.1-stable_win64.exe`

Project path documented for Sean's Windows machine:

`C:\Users\srw89\OneDrive\Desktop\The Ledger`

Run:

```powershell
& "C:\Godot\Godot_v4.7.1-stable_win64.exe" --path "C:\Users\srw89\OneDrive\Desktop\The Ledger"
```

Use the matching console executable and `--headless` for CLI validation.

## Architecture

The project is data-driven.

- `autoload/` — global services only when cross-scene access is required
- `scripts/core/` — grid, turns, mission resolution, save logic
- `scripts/battle/` — unit and ability execution
- `scripts/resources/` — Resource schemas
- `data/` — Resource instances and dialogue data
- `scripts/ui/` — reusable UI behavior
- `scenes/` — scene-specific composition and presentation
- `docs/design/` — authoritative design
- `docs/recovered/` — historical reference

Keep gameplay rules out of presentation code when practical. BattleScene coordinates systems; it should not hardcode the full character database.

Renderer: GL Compatibility.

## Implementation expectations

- Prefer small, testable changes.
- Validate inputs before spending resources or mutating state.
- Use explicit success/failure results for grid mutations.
- Add or update tests for rule changes.
- Preserve current fixes when integrating recovered code.
- Do not mark runtime work complete without a Godot validation result.
- Describe how Sean can see or test each player-facing change.

## Netlify

Netlify is not used for the current Godot desktop build. Do not create or deploy a Netlify project unless Sean explicitly requests a Ledger website or browser build.
