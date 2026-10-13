# The Ledger — Playable v0.1 Gray-Box Map

## Coordinate convention

- Grid is 12×10: x = 0–11, y = 0–9.
- Crew deploys in the southwest.
- Extraction occupies the southwest edge but is not a crew spawn tile.
- Evidence sits toward the northeast, forcing traversal through contested space.

## Special tiles

Crew spawns:
- Knox: (1, 8)
- Vic: (2, 8)
- Dom: (1, 7)

Enemy spawns:
- CSD-1: (7, 5)
- CSD-2: (9, 3)
- CSD-3: (10, 6)

Evidence:
- EVIDENCE_A: (9, 1)

Extraction:
- (0, 8)
- (0, 9)
- (1, 9)

Blocked:
- (5, 3), (5, 4), (5, 5)
- (8, 7)

Difficult:
- (3, 5), (4, 5), (6, 6), (7, 6)

Half cover:
- (4, 3), (6, 3), (7, 5), (9, 5)

Full cover:
- (7, 2), (8, 2), (8, 5)

## Design intent

The central blocked strip creates two practical routes toward the evidence. Difficult terrain makes the lower route more expensive, while cover creates tactical positions near the opposition. The evidence is deliberately separated from extraction so the player must secure it and return rather than win by simply reaching one tile.

This layout is provisional until Godot runtime playtesting confirms readability, pathing, and pacing.
