# Battle Environment Integration

The BattleScene now includes two dedicated art layers:

- `EnvironmentFloor` — floor/base artwork rendered behind the tactical grid.
- `EnvironmentProps` — walls, desks, crates, shelving, vehicles, and other environment objects rendered behind units.

BattleGrid remains the source of truth for movement, occupancy, cover, evidence, and extraction. Art layers must visually represent those rules rather than replacing them.

This structure allows the gray-box board to remain playable while environment art is introduced incrementally.
