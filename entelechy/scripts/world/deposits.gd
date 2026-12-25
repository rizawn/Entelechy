class_name Deposits
extends RefCounted
## Open patches of coal, iron, copper, clay and sand, and groves of latex trees. They are an
## overlay on the terrain recipe: the older resources keep their order and ids, deposits are
## numbered from FIRST on. Worlds from before v0.3.6 get none where the player already was. The
## patches of Era II are a second layer with numbers of its own, for worlds from before v0.4.0 likewise.
## Since v1.0.1 they are the loose pieces on a field of ore, see Fields, and there are fewer and larger places.

const VERSION: int = 3
const FIRST: int = 1000
const KINDS: PackedStringArray = ["coal", "iron_ore", "copper_ore", "clay", "sand", "latex_tree"]
const FIRST_2: int = 2000
const KINDS_2: PackedStringArray = ["limestone", "gravel_patch", "tin_ore", "silica", "fireclay"]
const HOME_2: int = 3
const PATCHES: PackedStringArray = ["coal", "iron_ore", "copper_ore", "clay", "sand", "limestone", "gravel_patch", "tin_ore", "silica", "fireclay"]
const CHANCE: float = 0.14 # of a patch, per chunk
const PIECES: int = 5
const SPREAD: float = 4.5
const HOME: int = 2 # chunks from the start to the ring where one patch of every kind is certain


static func is_patch(kind: String) -> bool:
	return PATCHES.has(kind)


## The kind a chunk carries, "" for most.
static func kind_of(gen: WorldGen, c: Vector2i) -> String:
	if gen.level or gen.no_deposits.has(c):
		return ""
	if maxi(absi(c.x), absi(c.y)) == HOME: # sixteen chunks around the start, every kind twice
		var ring: int = (c.x + HOME) * 5 + c.y + HOME
		var order: Array = [0, 1, 2, 3, 4, 5, 9, 10, 14, 15, 19, 20, 21, 22, 23, 24]
		var turn: int = (order.find(ring) + gen.world_seed) % order.size()
		return KINDS[turn % KINDS.size()] if turn < KINDS.size() * 2 else ""
	if maxi(absi(c.x), absi(c.y)) < HOME:
		return ""
	var h: int = gen.chunk_seed(c) ^ 0x5DEECE66D
	var kind: String = KINDS[(h >> 20) % KINDS.size()] if (h >> 8) % 1000 < CHANCE * 1000.0 else ""
	return kind if kind == "latex_tree" or gen.no_fields.has(c) or (h >> 32) % 2 == 0 else ""


## The same for the second layer.
static func kind_2_of(gen: WorldGen, c: Vector2i) -> String:
	var ring: int = maxi(absi(c.x), absi(c.y))
	if gen.level or gen.no_deposits_2.has(c) or ring < HOME_2:
		return ""
	if ring == HOME_2: # twenty-four chunks, every kind three times
		var n: int = 0
		for z in range(-HOME_2, HOME_2 + 1):
			for x in range(-HOME_2, HOME_2 + 1):
				if Vector2i(x, z) == c:
					n = (n * 7 + gen.world_seed) % 24
					return KINDS_2[n % KINDS_2.size()] if n < 15 else ""
				if maxi(absi(x), absi(z)) == HOME_2:
					n += 1
	var h: int = gen.chunk_seed(c) ^ 0x3C6EF372FE94
	return KINDS_2[(h >> 20) % KINDS_2.size()] if (h >> 8) % 1000 < CHANCE * 1000.0 and (gen.no_fields.has(c) or (h >> 32) % 2 == 0) else ""


## Entries like those of WorldGen.chunk_resources; `placed` are the spots already taken.
static func of_chunk(gen: WorldGen, c: Vector2i, placed: Array[Vector2]) -> Array[Dictionary]:
	var out: Array[Dictionary] = _patch(gen, c, placed, kind_of(gen, c), FIRST, 0x2545F491)
	var taken: Array[Vector2] = placed.duplicate()
	for r: Dictionary in out:
		taken.append(Vector2(r["pos"].x, r["pos"].z))
	out.append_array(_patch(gen, c, taken, kind_2_of(gen, c), FIRST_2, 0x6A09E667))
	return out


static func _patch(gen: WorldGen, c: Vector2i, placed: Array[Vector2], kind: String, first: int, salt: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if kind == "":
		return out
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = gen.chunk_seed(c) ^ salt
	var origin: Vector2 = WorldGen.chunk_origin(c)
	var best: Array[Vector2] = []
	var field: Dictionary = Fields._make(gen, c, 0 if first == FIRST else 1, kind) if is_patch(kind) and not gen.no_fields.has(c) else {}
	for _try in 8: # the spot where most of the patch finds room
		var mid: Vector2 = origin + Vector2(rng.randf_range(6.5, 25.5), rng.randf_range(6.5, 25.5))
		if not field.is_empty():
			mid = field["pos"]
		var spots: Array[Vector2] = []
		for _n in PIECES * 4:
			if spots.size() == PIECES:
				break
			var p: Vector2 = mid + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * (SPREAD if field.is_empty() else float(field["r"]) * 0.8)
			if (Fields.inside(gen, field, p.x, p.y) > 0.15 if not field.is_empty() else gen._clear_of(placed, p.x, p.y)) and gen._clear_of(spots, p.x, p.y) and _fits(gen, kind, p):
				spots.append(p)
		if spots.size() > best.size():
			best = spots
	for i in best.size():
		out.append({"id": GameSession.resource_id(c, first + i), "kind": kind, "index": first + i,
			"pos": Vector3(best[i].x, gen.height(best[i].x, best[i].y), best[i].y),
			"scale": rng.randf_range(0.9, 1.2) if field.is_empty() else rng.randf_range(0.45, 0.7), "yaw": rng.randf_range(0.0, TAU)})
	return out


static func _fits(gen: WorldGen, kind: String, p: Vector2) -> bool:
	var y: float = gen.raw(p.x, p.y)
	return gen.normal(p.x, p.y).y > 0.86 and y > gen.water_level() + 0.6 and (y < WorldGen.TREE_LINE or kind != "latex_tree")


## Where the resource with this id stands, or null. Works for chunks that are not loaded.
static func find(gen: WorldGen, id: String) -> Dictionary:
	var p: PackedStringArray = id.split(":")
	if p.size() == 3:
		for r: Dictionary in gen.chunk_resources(Vector2i(int(p[0]), int(p[1]))):
			if r["id"] == id:
				return r
	return {}


## Chunks of an older world that stay as they are: where something was harvested or built, the
## chunks next to those, and the surroundings of the player.
static func touched(s: GameSession) -> Array:
	var out: Dictionary = {}
	var mark: Callable = func(c: Vector2i, r: int) -> void:
		for z in range(-r, r + 1):
			for x in range(-r, r + 1):
				out[c + Vector2i(x, z)] = true
	mark.call(Vector2i.ZERO, 1)
	mark.call(WorldGen.chunk_of(s.focus), 2)
	for c: Vector2i in s.found:
		mark.call(c, 1)
	for id: String in s.depleted:
		mark.call(Vector2i(int(id.get_slice(":", 0)), int(id.get_slice(":", 1))), 1)
	for cell: Vector2i in s.buildings:
		mark.call(WorldGen.chunk_of(Vector3(cell.x, 0.0, cell.y)), 1)
	for k: Vector3i in s.structures:
		mark.call(WorldGen.chunk_of(Vector3(k.x, 0.0, k.y)), 1)
	return out.keys().map(func(c: Vector2i) -> Array: return [c.x, c.y])
