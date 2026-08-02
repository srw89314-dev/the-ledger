# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

"The Ledger" is a Final Fantasy Tactics-inspired tactical RPG set in a modern gangster world, built in Godot 4.7 (GDScript). The protagonist, Beckett "Knox" Willis, assembles a crew to expose the corrupt Calloway Industrial Holdings. The win condition is exposure of the company, not combat victory — combat is a means to that end, not the objective itself. Keep this distinction in mind when designing or implementing mission/battle systems: victory states, mission scoring, and objectives should be framed around evidence/exposure, not kill counts.

Godot install: `C:\Godot\Godot_v4.7.1-stable_win64.exe` (not on PATH — invoke by full path, or use `Godot_v4.7.1-stable_win64_console.exe` for console output when running headless/CLI operations).

## Working with the creative director

The user is the creative director and does not write code. They will feed design doc content to you task-by-task rather than all at once (there are 30+ design documents and a 24-task/6-phase demo build plan behind this project, held outside the repo). Practical implications:

- Don't assume undocumented systems exist yet — ask or wait for the relevant design doc excerpt rather than inventing mechanics.
- Keep explanations and confirmations simple and non-technical; avoid assuming the user can read a diff or debug GDScript themselves.
- Since work arrives incrementally, prefer additive, low-churn changes that fit into the existing structure over large speculative refactors.
- When a task is done, describe what changed and how to see/test it in the Godot editor, not just in code terms.

## Running / testing the game

There are no automated tests yet. To verify changes, run the project in the Godot editor:

```
& "C:\Godot\Godot_v4.7.1-stable_win64.exe" --path "C:\Users\srw89\OneDrive\Desktop\The Ledger"
```

Add `-e` to force-open the editor instead of running the main scene, or `--headless` for CLI-only operations (e.g. import/export scripting) with the console build.

## Architecture

The project is data-driven: gameplay entities (abilities, units, factions, missions, dialogue) are meant to be defined as Godot `Resource` (`.tres`) instances backed by custom `Resource` script classes, not hardcoded into scene logic. This keeps content additions (a new ability, a new enemy) as data changes rather than code changes, which matters given content will arrive from design docs incrementally.

Folder layout and intent:

- `autoload/` — global singletons registered in `project.godot` under `[autoload]` (e.g. `GameManager.gd` for global game state). Add new cross-scene systems here (turn manager, event bus, save system) only when they genuinely need to be globally addressable.
- `scripts/resources/` — custom `Resource` subclasses that define data schemas (e.g. an `Ability` resource, a `Unit` resource, a `Faction` resource). These are the classes that `.tres` files in `data/` will be instances of.
- `data/` — the actual content instances (`.tres` resource files) organized by system: `abilities/`, `units/`, `factions/`, `missions/`, `dialogue/`. This is where design-doc content lands once translated into Godot resources.
- `scripts/core/` — core systems logic not tied to a specific scene (e.g. grid/tile logic, turn order resolution).
- `scripts/battle/` — battle-scene-specific logic (combat resolution, ability execution, AI).
- `scripts/ui/` — UI-specific logic.
- `scenes/main/` — top-level/bootstrap scenes (`Main.tscn` is the entry point set as `run/main_scene`).
- `scenes/battle/`, `scenes/characters/`, `scenes/ui/`, `scenes/levels/` — scene trees for each respective system, with scripts colocated on their nodes where logic is scene-specific (Godot convention — prefer colocating a script next to the scene it drives over routing everything through `scripts/`).
- `assets/` — art (`characters/`, `environment/`, `ui/`), `audio/` (`music/`, `sfx/`), and `fonts/`.
- `docs/design/` — landing spot for design doc excerpts/notes as they're fed in during development, so context persists in-repo rather than only in chat history.

Renderer is set to GL Compatibility mode in `project.godot` for broad hardware support; change only if the demo build plan calls for a feature that requires the Forward+ renderer.
