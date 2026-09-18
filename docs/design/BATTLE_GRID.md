# The Ledger — Battle Grid Specification

## Purpose

BattleGrid owns logical tile state, unit occupancy, movement reachability, paths, cover queries, line of sight, and objective locations. Visual rendering belongs to the battle scene and TileMap; game rules must not depend on sprite positions.

## Coordinate model

- Logical coordinates use `Vector2i(x, y)`.
- Demo bounds are 12 × 10.
- Display is isometric, but logical movement uses a square grid.
- Cardinal neighbors only: north, south, east, west.
- Grid distance is Manhattan distance: `abs(dx) + abs(dy)`.
- Demo elevation is zero everywhere. Elevation APIs remain available for future expansion.

## Tile data

Each tile stores:

- terrain type
- elevation
- directional cover
- occupying unit or null
- evidence identifier or empty
- extraction flag
- optional interactable identifier
- hazard flag

Supported terrain types may retain the recovered enum, but Demo 1 only requires:

- OPEN
- COVER_HALF
- COVER_FULL
- DIFFICULT
- BLOCKED

## Occupancy

- A unit may end movement only on an unoccupied, passable tile.
- Allied units may be traversed if the movement rules permit, but their tile may not be a destination.
- Enemy-occupied tiles block traversal and destination.
- Placement must reject invalid, blocked, or occupied destinations.
- Moving a unit must clear its old tile exactly once.
- Knockback must not overwrite another unit.

## Movement

- Open terrain costs 1 movement point.
- Difficult terrain costs 2 movement points.
- Future elevation cost is additive and disabled in Demo 1.
- Reachability must use a weighted search that preserves the lowest known cost.
- A returned movement range contains valid destination tiles, not merely traversable intermediate tiles.
- `find_path()` returns the actual ordered route.
- Moving to a non-adjacent destination charges the cost of the complete path.

## Cover

Recovered code defines:

- Half cover: 25
- Full cover: 50

For Demo 1 these values are centralized as percentage-point hit penalties when directional cover protects the defender. Whether cover also reduces damage is a balancing decision; the initial authoritative rule is **accuracy protection only** to avoid applying cover twice.

Abilities with `pierces_cover` ignore the hit penalty.

## Line of sight

- BLOCKED and COVER_FULL tiles between attacker and target block line of sight.
- The origin and target tiles are not treated as intervening blockers.
- COVER_HALF does not fully block line of sight.
- Abilities that do not require line of sight skip this test.

## Evidence and extraction

- Evidence is stored by identifier on a tile.
- Collecting evidence returns the identifier and clears it from the tile.
- Extraction is a tile flag and may cover multiple tiles.
- Mission rules—not BattleGrid—decide who may collect evidence and when extraction completes.

## Required public API

- `valid(pos)`
- `get_tile(pos)`
- `grid_distance(from_pos, to_pos)`
- `is_traversable(pos, mover)`
- `is_valid_destination(pos, mover)`
- `movement_range(unit)`
- `find_path(unit, destination)`
- `path_cost(path)`
- `place_unit(unit, pos)`
- `move_unit(unit, destination)`
- `remove_unit(unit)`
- `get_cover_value(pos)`
- `get_cover_penalty(from_pos, to_pos)`
- `get_elevation_bonus(from_pos, to_pos)`
- `has_line_of_sight(from_pos, to_pos)`
- `has_evidence(pos)`
- `collect_evidence(pos)`
- `is_extraction(pos)`
- `apply_knockback(unit, away_from, distance)`

Mutating methods return success/failure or a result object; they must not fail silently.

## Test requirements

Tests must cover:

- bounds
- blocked terrain
- occupied destinations
- allied traversal
- enemy blocking
- difficult-terrain costs
- cheapest-path selection
- complete movement-point deduction
- directional half/full cover
- line-of-sight blockers
- evidence collection once only
- extraction detection
- knockback collision safety
