# The Ledger — Game Foundation

## Purpose

The Ledger is a single-player tactical role-playing game built in Godot 4.7. It combines Final Fantasy Tactics-inspired positioning and turn-based combat with a modern organized-crime story.

Beckett "Knox" Willis assembles a crew to expose Calloway Industrial Holdings. Combat is a means of creating access, protecting allies, controlling danger, and escaping with evidence. Defeating every opponent is not the defining objective.

## Creative authority

Sean is the creative director and final decision-maker. Technical implementation may use documented defaults, but uncertain narrative or system decisions must be labeled rather than presented as established canon.

## Structural north star

The Ledger uses the campaign architecture of classic tactical RPGs such as Final Fantasy Tactics as inspiration: extensive dialogue, tactical missions, job progression, equipment, shops, money, generic recruits, unique story recruits, and between-mission party management.

The setting and fiction remain original: a modern, sophisticated organized-crime family/network built around leverage, evidence, finance, law, intelligence, loyalty, and disciplined violence.

## Core pillars

1. **Evidence over extermination** — Mission success is primarily tied to information, exposure, rescue, leverage, or extraction.
2. **Readable tactical choices** — Movement, cover, range, objectives, and consequences must be understandable before the player commits.
3. **A crew worth protecting** — Named characters, relationships, morale, and recruitment should make units feel like people rather than disposable pieces.
4. **Modern criminal pressure** — Heat, reputation, compromised institutions, and corporate power distinguish the setting from fantasy tactics games.
5. **Data-driven growth** — Units, abilities, factions, missions, and dialogue should be authored as data rather than hardcoded scene behavior.

## Current named foundation

- **Beckett "Knox" Willis** — protagonist and crew leader.
- **Vic** — demo crew member; detailed characterization is not yet authoritative.
- **Dom** — demo crew member; detailed characterization is not yet authoritative.
- **Calloway Industrial Holdings** — central corrupt corporate power.
- **CSD agents** — demo opposition; the full meaning and organizational details require later definition.

## Current mechanical language

- **HP** — physical battle endurance.
- **GRIT** — spendable ability resource that recovers during battle.
- **CODE** — current morale/recruitment value on a 1–10 scale in the prototype.
- **Heat** — tracked pressure/consequence value; its full campaign rules are not yet defined.
- **Evidence** — mission-critical information that advances exposure of Calloway.
- **Exposure** — long-term progress toward the story’s central victory condition.

These definitions are sufficient for the demo. Full-game formulas and campaign consequences remain open design work.

## Technical foundation

- Engine: Godot 4.7
- Language: GDScript
- Renderer: GL Compatibility
- Primary target: Windows desktop
- Presentation: 2D isometric tactical map
- Content architecture: Godot Resource data backed by reusable system scripts
- Source control: GitHub repository `srw89314-dev/the-ledger`; current active development branch `playable-v01`

## Demo definition of success

The first demo is successful when a player can:

1. Launch from a main menu.
2. Watch or advance pre-mission dialogue.
3. Command Knox's crew on an isometric grid.
4. Move, use abilities, and understand cover and turn order.
5. Secure mission evidence.
6. Reach extraction or otherwise complete the evidence objective.
7. See an outcome-aware results sequence.
8. Replay or quit without using the Godot editor.

## Explicit non-goals for Demo 1

- Full campaign progression
- Complete economy and equipment UI (campaign foundations may exist)
- Final art for every character
- Large ability library
- Branching narrative campaign
- Online multiplayer
- Netlify deployment
- Steam release
- Mandatory voice acting

## Source hierarchy

When sources disagree, use this order:

1. Sean's latest explicit decision
2. Current files in `docs/design/`
3. Current runtime code and tests
4. `docs/BACKLOG.md`
5. Historical material in `docs/recovered/`
6. Old chat summaries or comments

Recovered material is evidence of prior intent, not automatic authority.
