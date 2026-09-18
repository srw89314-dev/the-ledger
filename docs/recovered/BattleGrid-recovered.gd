class_name BattleGrid
extends Node2D

const TILE_SIZE = 64
enum TileType { OPEN, COVER_HALF, COVER_FULL, DIFFICULT, RESTRICTED,
	FIRE, WATER, OIL, ELEV_1, ELEV_2, ELEV_3, ELEV_4, INTERACTABLE, BLOCKED }

@export var width: int = 14
@export var height: int = 10
var tiles: Array = []  # [x][y] → Dictionary

func _ready() -> void:
	_init_tiles()

func _init_tiles() -> void:
	tiles.clear()
	for x in width:
		var col = []
		for y in height:
			col.append({
				"type": TileType.OPEN, "elevation": 0,
				"cover_dirs": [],   # Vector2i directions that provide cover
				"hazard": false, "interactable": "",
				"evidence_id": "", "unit": null,
			})
		tiles.append(col)

# ── Queries ────────────────────────────────────
func get_tile(pos: Vector2i) -> Dictionary:
	if not valid(pos): return {}
	return tiles[pos.x][pos.y]

func valid(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < width and pos.y >= 0 and pos.y < height

func passable(pos: Vector2i, mover: BattleUnit = null) -> bool:
	var t = get_tile(pos)
	if t.is_empty() or t.type == TileType.BLOCKED: return false
	var occ = t.get("unit")
	if occ != null:
		return mover != null and occ.faction == mover.faction  # Pass through allies only
	return true

func elevation(pos: Vector2i) -> int:
	# DEMO NOTE: all tiles are elevation 0 for the demo, so this naturally returns 0.
	return get_tile(pos).get("elevation", 0)

# ── Cover ──────────────────────────────────────
func cover_value(pos: Vector2i) -> float:
	match get_tile(pos).get("type", TileType.OPEN):
		TileType.COVER_HALF: return 0.25
		TileType.COVER_FULL: return 0.50
		_: return 0.0

func get_cover_penalty(from_pos: Vector2i, to_pos: Vector2i) -> float:
	var t = get_tile(to_pos)
	var dir = Vector2i((from_pos - to_pos).sign())
	if dir in t.get("cover_dirs", []): return cover_value(to_pos) * 100.0
	return 0.0

# ── Elevation bonus ────────────────────────────
func get_elevation_bonus(from_pos: Vector2i, to_pos: Vector2i) -> float:
	# DEMO NOTE: all tiles are elevation 0, so this always evaluates to 0.0 in the demo.
	var diff = elevation(from_pos) - elevation(to_pos)
	if diff > 0: return 10.0
	if diff < 0: return -10.0
	return 0.0

# ── Line of Sight ──────────────────────────────
func los(from_pos: Vector2i, to_pos: Vector2i) -> bool:
	var dx = to_pos.x - from_pos.x
	var dy = to_pos.y - from_pos.y
	var steps = max(abs(dx), abs(dy))
	if steps == 0: return true
	for i in range(1, steps):
		var p = Vector2i(roundi(from_pos.x + dx*float(i)/steps),
						 roundi(from_pos.y + dy*float(i)/steps))
		var typ = get_tile(p).get("type", TileType.OPEN)
		if typ == TileType.BLOCKED or typ == TileType.COVER_FULL: return false
	return true

# ── Movement ───────────────────────────────────
func movement_range(unit: BattleUnit) -> Array:
	var out = []
	var queue = [{"pos": unit.grid_position, "mov": unit.movement_remaining}]
	var visited = {unit.grid_position: true}
	while queue.size() > 0:
		var cur = queue.pop_front()
		out.append(cur.pos)
		if cur.mov <= 0: continue
		for d in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
			var nxt = cur.pos + d
			if not valid(nxt) or visited.has(nxt) or not passable(nxt, unit): continue
			var cost = move_cost(cur.pos, nxt)
			if cur.mov >= cost:
				visited[nxt] = true
				queue.append({"pos": nxt, "mov": cur.mov - cost})
	return out

func move_cost(from_pos: Vector2i, to_pos: Vector2i) -> int:
	var t = get_tile(to_pos)
	var cost = 2 if t.get("type") == TileType.DIFFICULT else 1
	return cost + abs(elevation(to_pos) - elevation(from_pos))

func move_unit(unit: BattleUnit, to_pos: Vector2i) -> void:
	var cost = move_cost(unit.grid_position, to_pos)
	place_unit(unit, to_pos)
	unit.movement_remaining -= cost
	unit.has_moved_this_turn = true

func place_unit(unit: BattleUnit, pos: Vector2i) -> void:
	if unit.grid_position.x >= 0:
		var old = get_tile(unit.grid_position)
		if not old.is_empty(): old["unit"] = null
	unit.grid_position = pos
	var new_t = get_tile(pos)
	if not new_t.is_empty(): new_t["unit"] = unit

# ── Knockback + Fall Damage ────────────────────
# DEMO NOTE: apply_knockback() exists but is not called in the demo (AbilitySystem
# skips the knockback call per Task 2.3). Kept here so the method signature exists.
func apply_knockback(unit: BattleUnit, away_from: Vector2i, tiles: int) -> void:
	var dir = Vector2i((unit.grid_position - away_from).sign())
	var cur = unit.grid_position
	for _i in range(tiles):
		var nxt = cur + dir
		if not valid(nxt) or get_tile(nxt).get("type") == TileType.BLOCKED:
			unit.take_damage(10)  # Wall collision: 10 damage, flat
			return
		var drop = elevation(cur) - elevation(nxt)
		if drop > 0: unit.take_damage(drop * 15)  # 15 per elevation level dropped
		place_unit(unit, nxt)
		cur = nxt

# ── Evidence ───────────────────────────────────
func has_evidence(pos: Vector2i) -> bool:
	return get_tile(pos).get("evidence_id", "") != ""

func collect_evidence(pos: Vector2i) -> String:
	var t = get_tile(pos)
	var ev = t.get("evidence_id", "")
	if ev != "": t["evidence_id"] = ""
	return ev
