class_name BuildParts
extends RefCounted
## Rules and geometry of workshop parts: which slot they take, what holds them, how high they
## stand, where a walker can go and what a ray hits. BuildManager owns the nodes.
##
## Key of a part in session.structures: Vector3i(cell x, cell z, slot + SLOT_COUNT * storey).

const MAX_STRUCTURES: int = 4096
const MAX_RELIEF: float = 0.35
const STOREY: float = 2.5
const LEVELS: int = 4
## Largest "reach" of a column.
const FAR: int = 4
## First slot number of each layer. Saves store the sum with the storey, so never renumber.
const SLOTS: Dictionary = {"floor": 0, "edge": 1, "post": 5, "beam": 9, "roof": 11, "step": 12, "brace": 13, "mount": 17}
const SLOT_COUNT: int = 20
## A walker climbs this much without jumping, and needs this much head room.
const STEP_UP: float = 0.55
const BODY: float = 1.65
## Load classes of a floor, and how far down a levelling floor may reach.
const CLASSES: PackedStringArray = ["", "a concrete foundation (class 1)", "a reinforced foundation (class 2)", "a heavy machine foundation (class 3)"]
const DEEP: float = 1.5

var session: GameSession = null
var gen: WorldGen = null
var by_cell: Dictionary = {} # Vector2i -> Array[Vector3i], for walking and picking


func _init(s: GameSession, g: WorldGen) -> void:
	session = s
	gen = g
	for k: Vector3i in s.structures:
		index(k)


func index(k: Vector3i) -> void:
	(by_cell.get_or_add(Vector2i(k.x, k.y), []) as Array).append(k)


func unindex(k: Vector3i) -> void:
	(by_cell[Vector2i(k.x, k.y)] as Array).erase(k)


static func slot_of(kind: String, rot: int) -> int:
	var layer: String = BuildingDB.STRUCTURES[kind]["slot"]
	match layer:
		"edge", "post", "brace":
			return int(SLOTS[layer]) + posmod(rot, 4)
		"beam":
			return int(SLOTS[layer]) + posmod(rot, 2)
	return int(SLOTS[layer])


static func key_of(kind: String, cell: Vector2i, rot: int, level: int) -> Vector3i:
	return Vector3i(cell.x, cell.y, slot_of(kind, rot) + SLOT_COUNT * level)


func _at(cell: Vector2i, slot: int, level: int) -> Dictionary:
	return session.structures.get(Vector3i(cell.x, cell.y, slot + SLOT_COUNT * level), {})


## Height machines and parts stand on: the floor of the cell, else the ground.
func base_y(cell: Vector2i) -> float:
	var g: Vector2i = BuildingDB.ground(cell)
	var f: Dictionary = _at(g, 0, BuildingDB.storey_of(cell))
	return float(f["y"]) if not f.is_empty() else gen.cell_height(g) + BuildingDB.storey_of(cell) * STOREY


## Load class of the floor on a cell: 0 for ground, stone and planks, up to 3.
func bears(cell: Vector2i, level: int) -> int:
	var f: Dictionary = _at(cell, 0, level)
	return 0 if f.is_empty() else int(BuildingDB.STRUCTURES[f["kind"]].get("bears", 0))


## Height at which something of the storey below holds a floor on this cell, or null. A strong
## column holds floors several cells away.
func support(cell: Vector2i, level: int, without: Vector3i = Vector3i(0, 0, -1)) -> Variant:
	for x in range(-FAR, FAR + 1):
		for z in range(-FAR, FAR + 1):
			var far: int = maxi(absi(x), absi(z))
			for k: Vector3i in by_cell.get(cell + Vector2i(x, z), []):
				if k == without or k.z / SLOT_COUNT != level - 1 or not _carries(session.structures[k]["kind"]):
					continue
				if absi(x) + absi(z) <= 1 or far <= int(BuildingDB.STRUCTURES[session.structures[k]["kind"]].get("reach", 0)):
					return float(session.structures[k]["y"]) + STOREY
	return null


## Height a part would stand at (float), or why nothing holds it (String).
func stand(kind: String, cell: Vector2i, rot: int, level: int) -> Variant:
	match String(BuildingDB.STRUCTURES[kind]["slot"]):
		"floor":
			return _stand_floor(kind, cell, level)
		"beam":
			return _stand_top(cell, level)
		"roof":
			return _stand_roof(kind, cell, rot, level)
		"step":
			return _stand_step(kind, cell, rot, level)
		"mount":
			return _stand_on(cell, level) if level > 0 else "On the ground a foundation carries machines"
	return _stand_on(cell, level, slot_of(kind, rot))


func _stand_on(cell: Vector2i, level: int, slot: int = -1) -> Variant:
	var f: Dictionary = _at(cell, 0, level)
	if not f.is_empty():
		return float(f["y"])
	if level == 0:
		return gen.cell_height(cell) if gen.cell_relief(cell) <= MAX_RELIEF else "Ground is too uneven (a foundation levels it)"
	var below: Dictionary = _at(cell, slot, level - 1) if slot > 0 else {}
	if not below.is_empty() and _carries(below["kind"]):
		return float(below["y"]) + STOREY
	return "Needs a floor on this storey"


## Full-height parts hold what is above them.
static func _carries(kind: String) -> bool:
	var st: Dictionary = BuildingDB.STRUCTURES[kind]
	return st["slot"] in ["post", "beam"] or (st["slot"] == "edge" and (float(st["top"]) >= STOREY or st["top"] == 0.0))


## Height of a levelling floor over several cells poured as one, or why not.
func stand_wide(kind: String, cells: Array[Vector2i], level: int) -> Variant:
	var y: float = -INF
	var low: float = INF
	var why: String = ""
	for c: Vector2i in cells:
		var at: Variant = _stand_floor(kind, c, level)
		if at is String:
			why = at
		else:
			y = maxf(y, at)
		if level == 0:
			for h: float in gen.cell_corners(c):
				low = minf(low, h)
	if y == -INF or (level == 0 and why != ""):
		return why
	return y if level > 0 or y - _raised(kind) - low <= DEEP else "The ground falls %.1f m under it, at most %.1f m: level it with a hoe first" % [y - _raised(kind) - low, DEEP]


func _stand_floor(kind: String, cell: Vector2i, level: int) -> Variant:
	if level > 0:
		if kind != "floor" and not BuildingDB.STRUCTURES[kind].has("hangs"):
			return "Only floors of planks, concrete slabs or steel can hang between storeys"
		var held: Variant = support(cell, level)
		if held != null:
			return held
		for d: Vector2i in BuildingDB.DIRS:
			if not _at(cell + d, 0, level).is_empty():
				return float(_at(cell + d, 0, level)["y"])
		return "Needs a wall, post or beam below, or a floor beside it"
	if not levels(kind):
		return gen.cell_height(cell) if gen.cell_relief(cell) <= MAX_RELIEF else "Ground is too uneven (a foundation levels it)"
	var up: float = _raised(kind)
	var c: PackedFloat32Array = gen.cell_corners(cell)
	var top: float = maxf(maxf(c[0], c[1]), maxf(c[2], c[3]))
	var low: float = minf(minf(c[0], c[1]), minf(c[2], c[3]))
	for d: Vector2i in BuildingDB.DIRS: # continue a neighbour's level when it clears the ground here
		var f: Dictionary = _at(cell + d, 0, 0)
		if not f.is_empty() and _raised(f["kind"]) == up and float(f["y"]) - up >= top - 0.05 and float(f["y"]) - up - low <= DEEP:
			return float(f["y"])
	var y: float = ceilf((top - 0.05) * 4.0) / 4.0
	return y + up if y - low <= DEEP else "Too steep: the foundation would not reach the ground"


static func levels(kind: String) -> bool:
	return kind == "foundation" or BuildingDB.STRUCTURES[kind].has("levels")


static func _raised(kind: String) -> float:
	return BuildingDB.STRUCTURES[kind].get("raised", 0.0)


## Beams and roofs keep the height of the storey they cover; their models sit STOREY above it.
func _stand_top(cell: Vector2i, level: int) -> Variant:
	var best: float = INF
	for d: Vector2i in [Vector2i.ZERO] + BuildingDB.DIRS:
		for k: Vector3i in by_cell.get(cell + d, []):
			var kind: String = session.structures[k]["kind"]
			if k.z / SLOT_COUNT == level and (_carries(kind) or BuildingDB.STRUCTURES[kind]["slot"] == "roof"):
				best = minf(best, float(session.structures[k]["y"]))
	return best if best < INF else "Needs a post, wall or beam next to it"


func _stand_roof(kind: String, cell: Vector2i, rot: int, level: int) -> Variant:
	if kind == "roof_slope":
		var behind: Dictionary = _at(cell - BuildingDB.dir_of(rot), SLOTS["roof"], level)
		if not behind.is_empty() and behind["kind"] == kind and int(behind["rot"]) == rot:
			return float(behind["y"]) + float(BuildingDB.STRUCTURES[kind]["rise"])
	elif kind == "roof_ridge":
		for d: int in 4: # sits on top of a slope that rises towards it
			var side: Dictionary = _at(cell - BuildingDB.DIRS[d], SLOTS["roof"], level)
			if not side.is_empty() and side["kind"] == "roof_slope" and int(side["rot"]) == d:
				return float(side["y"]) + float(BuildingDB.STRUCTURES["roof_slope"]["rise"])
	return _stand_top(cell, level)


func _stand_step(kind: String, cell: Vector2i, rot: int, level: int) -> Variant:
	var rise: float = BuildingDB.STRUCTURES[kind]["rise"]
	var back: Vector2i = -BuildingDB.dir_of(rot)
	var n: int = 0
	while n < 8:
		var st: Dictionary = _at(cell + back * (n + 1), SLOTS["step"], level)
		if st.is_empty() or int(st["rot"]) != rot or BuildingDB.STRUCTURES[st["kind"]]["rise"] != rise:
			break
		n += 1
	if n == 0:
		return _stand_on(cell, level)
	return float(_at(cell + back, SLOTS["step"], level)["y"]) + rise if n * rise < STOREY - 0.01 else "The climb has reached the next storey"


# ---------------------------------------------------------------- walking

## Height of a stair or ramp under (x, z).
static func step_y(st: Dictionary, x: float, z: float) -> float:
	var dir: Vector2 = Vector2(BuildingDB.dir_of(st["rot"]))
	var along: float = (Vector2(x - floorf(x), z - floorf(z)) - Vector2(0.5, 0.5)).dot(dir) + 0.5
	return float(st["y"]) + along * float(BuildingDB.STRUCTURES[st["kind"]]["rise"])


## The surface a walker with feet at height `feet` stands on: terrain, floor, stairs or ramp.
func walk_y(x: float, z: float, feet: float = INF) -> float:
	var best: float = gen.height(x, z)
	for k: Vector3i in by_cell.get(Vector2i(floori(x), floori(z)), []):
		var slot: int = k.z % SLOT_COUNT
		if slot == 0 or slot == int(SLOTS["step"]):
			var st: Dictionary = session.structures[k]
			var y: float = float(st["y"]) if slot == 0 else step_y(st, x, z)
			if y <= feet + STEP_UP:
				best = maxf(best, y)
	return best


## Kind of floor, stair or ramp under the feet, "" on bare ground.
func floor_kind(x: float, z: float, feet: float) -> String:
	for k: Vector3i in by_cell.get(Vector2i(floori(x), floori(z)), []):
		var y: float = session.structures[k]["y"]
		if (k.z % SLOT_COUNT == SLOTS["step"] and feet > y - 0.1 and feet < y + 1.0) or (k.z % SLOT_COUNT == 0 and absf(y - feet) < 0.2):
			return session.structures[k]["kind"]
	return ""


## True when a walker with feet at height `feet` would be inside a wall, or under a low ceiling.
func wall_at(x: float, z: float, feet: float) -> bool:
	var c: Vector2i = Vector2i(floori(x), floori(z))
	for k: Vector3i in by_cell.get(c, []):
		var slot: int = k.z % SLOT_COUNT
		if slot == 0 or slot == int(SLOTS["step"]):
			var st: Dictionary = session.structures[k]
			var y: float = float(st["y"]) if slot == 0 else step_y(st, x, z)
			if y > feet + STEP_UP and y < feet + BODY:
				return true
	for rot in 4:
		var f: float = [1.0 - (x - c.x), 1.0 - (z - c.y), x - c.x, z - c.y][rot]
		if f < 0.12 and (_edge_blocks(c, 1 + rot, feet) or _edge_blocks(c + BuildingDB.DIRS[rot], 1 + (rot + 2) % 4, feet)):
			return true # a wall belongs to one cell but blocks both sides
	return false


func _edge_blocks(cell: Vector2i, slot: int, feet: float) -> bool:
	for level in LEVELS:
		var st: Dictionary = _at(cell, slot, level)
		if not st.is_empty() and not st.get("open", false):
			var top: float = BuildingDB.STRUCTURES[st["kind"]]["top"]
			if top > 0.0 and float(st["y"]) + top > feet + STEP_UP and float(st["y"]) < feet + BODY:
				return true
	return false


# ---------------------------------------------------------------- picking

## Distance along the ray to a part's box, -1 for a miss.
func ray(origin: Vector3, d: Vector3, key: Vector3i) -> float:
	var st: Dictionary = session.structures[key]
	var info: Dictionary = BuildingDB.STRUCTURES[st["kind"]]
	var slot: int = key.z % SLOT_COUNT
	var lo: Vector3 = Vector3.ZERO
	var hi: Vector3 = Vector3(1.0, 0.05, 1.0)
	match String(info["slot"]):
		"edge":
			hi.y = info["top"] if info["top"] > 0.0 else STOREY
			match slot - 1:
				0: lo.x = 0.88
				1: lo.z = 0.88
				2: hi.x = 0.12
				3: hi.z = 0.12
		"post", "brace":
			var corner: Vector2 = [Vector2(0.86, 0.86), Vector2(0.0, 0.86), Vector2(0.0, 0.0), Vector2(0.86, 0.0)][(slot - 5) % 4 if slot < 9 else slot - 13]
			lo = Vector3(corner.x, 0.0 if info["slot"] == "post" else 1.7, corner.y)
			hi = Vector3(corner.x + 0.14, STOREY, corner.y + 0.14)
		"beam":
			lo.y = STOREY - 0.2
			hi.y = STOREY
		"roof":
			lo.y = STOREY
			hi.y = STOREY + (0.55 if info.has("rise") else 0.4)
		"step":
			hi.y = info["rise"]
		"mount":
			hi.y = 0.08
		"floor":
			lo.y = -DEEP if levels(st["kind"]) else -0.08
	var base: Vector3 = Vector3(key.x, st["y"], key.y)
	return ray_box(origin, d, base + lo, base + hi)


static func ray_box(o: Vector3, d: Vector3, lo: Vector3, hi: Vector3) -> float:
	var tmin: float = 0.0
	var tmax: float = INF
	for axis in 3:
		var od: float = o[axis]
		var dd: float = d[axis]
		if absf(dd) < 1.0e-9:
			if od < lo[axis] or od > hi[axis]:
				return -1.0
		else:
			var t1: float = (lo[axis] - od) / dd
			var t2: float = (hi[axis] - od) / dd
			tmin = maxf(tmin, minf(t1, t2))
			tmax = minf(tmax, maxf(t1, t2))
			if tmin > tmax:
				return -1.0
	return tmin
