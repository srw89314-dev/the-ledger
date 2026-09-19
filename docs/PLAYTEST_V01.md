# Playable v0.1 — First Godot Playtest

This checklist is for the first local run of the `playable-v01` branch. Do not mark implementation complete from code review alone.

## Before Play

- Confirm the local repository is on `playable-v01`.
- Pull the latest branch changes.
- Open `project.godot` in Godot 4.7.x.
- Allow imports to finish.
- Check the editor Output/Debugger for parser or scene-load errors.

## First launch

Press **F6/F5 only after imports finish**. The current development main scene should launch the gray-box battle directly.

Expected first screen:

- 12×10 isometric diamond grid.
- Three blue crew markers: Knox, Vic, Dom.
- Three red CSD markers.
- Green extraction tiles in the southwest.
- Gold evidence tile toward the northeast.
- HUD showing round, current unit, HP, GRIT, movement, objective, and controls.

## Controls

- Mouse: select current crew unit / choose highlighted movement tile.
- **A**: enter basic-attack targeting, then click an enemy.
- **F**: interact/collect evidence while standing on its tile.
- **E**: end current turn.
- **R**: retry after mission success/failure.

## Required smoke test

1. Confirm Knox begins as the first player-controlled unit.
2. Move Knox to a highlighted legal tile.
3. End turns until an enemy acts automatically.
4. Get a crew unit within three tiles and line of sight of an enemy.
5. Press A and click that enemy.
6. Confirm HP changes when the attack hits.
7. Reach the evidence tile and confirm HUD changes to SECURED.
8. Return an eligible crew member to a green extraction tile.
9. Confirm MISSION SUCCESS appears without requiring every enemy to be defeated.
10. Press R and confirm the battle restarts.

## What to capture if something fails

Send the first red error from Godot's Debugger/Output, including the file name and line number. A screenshot is fine. Fix the earliest error first because later errors may be cascading symptoms.

## Verification gate

Playable v0.1 remains **implemented / unverified** until:
- the project launches without blocking parser/runtime errors;
- the smoke test completes;
- three manual battle runs complete without a blocking issue.
