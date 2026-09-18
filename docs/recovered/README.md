# Recovered Ledger Materials

These files were recovered from prior Claude conversations and supplied by Sean on September 18, 2026.

## Preservation policy

- Files in this directory are historical source material.
- They are intentionally preserved without editing.
- They are not automatically authoritative or production-ready.
- Recovered code must be reviewed and reconciled with the current implementation before being copied into runtime folders.
- Authoritative, current specifications belong in `docs/design/`.

## Important context

The recovered demo build plan describes itself as reconstructed from a July 22 conversation. It says "24 tasks," but the numbered plan contains 29 original tasks, plus a later voice-audio task. Several referenced companion documents were not recovered, including the Godot Technical Foundation, Demo Unit Specs, Enemy AI document, Dialogue System document, Story Scene material, Mechanical Specifications, Map document, and visual-design notes.

The older recovered BattleUnit, AbilitySystem, and status-effect code predates fixes already applied to the live project. Do not overwrite the current runtime files with these snapshots.

## Source archive

The complete source archive supplied for this recovery was `files2.zip`. The earlier `files.zip` was verified as an exact subset.

## Godot import safety

Recovered GDScript snapshots use the extension `.gd.txt`. This is intentional: it preserves the source while preventing Godot from importing duplicate `class_name` declarations as live project scripts.
