class_name Fields
extends RefCounted
## Ground that carries ore. A field is a stain of mineral ground with a stable number, a kind, a quality and a finite
## store in three layers; everything about it but what is left follows from the seed. The loose pieces of Deposits lie on
## it for whoever comes with a pick. What is left of a layer is written into GameSession.depleted under its number:
##
##   "x:z:3000" surface   "x:z:3001" intermediate   "x:z:3002" deep      "x:z:3010".. the second field of the chunk
##
## A drill knows the field by the number of its surface.

const FIRST: int = 3000
const PER_CHUNK: int = 10 # numbers of one field
const REACH: float = 20.0 # metres a field may stretch from its middle, below the side of a chunk
const LAYERS: PackedStringArray = ["surface", "intermediate", "deep"]
const MOST: int = 30_000_000 # in one layer, in a world with five times the ore
## Class -> [least and most radius, least and most of what is near the surface, part of that in the first layer, chance and least and most of the deep layer].
const CLASSES: Dictionary = {
	"seam": [5.5, 7.0, 10_000, 30_000, 1.0, 0.0, 0, 0],
	"small": [7.5, 10.0, 60_000, 180_000, 0.5, 0.0, 0, 0],
	"standard": [10.0, 14.0, 240_000, 600_000, 0.4, 0.5, 1_200_000, 3_000_000],
	"rich": [14.0, 17.0, 600_000, 1_500_000, 0.35, 1.0, 2_000_000, 6_000_000],
}
const NAMES: Dictionary = {"seam": "open seam", "small": "small field", "standard": "field", "rich": "rich field"}
const COLORS: Dictionary = {
	"coal": Color(0.13, 0.13, 0.14), "iron_ore": Color(0.47, 0.27, 0.19), "copper_ore": Color(0.26, 0.46, 0.38),
	"clay": Color(0.56, 0.40, 0.29), "sand": Color(0.76, 0.64, 0.40), "limestone": Color(0.72, 0.70, 0.62),
	"gravel_patch": Color(0.42, 0.41, 0.39), "tin_ore": Color(0.37, 0.37, 0.39), "silica": Color(0.80, 0.78, 0.73),
	"fireclay": Color(0.64, 0.51, 0.37),
}
const SPENT: Color = Color(0.24, 0.20, 0.16)


static func is_id(id: String) -> bool:
	return int(id.get_slice(":", 2)) >= FIRST


## The fields whose middle lies in this chunk. Same answer from any thread, at any time.
static func of(gen: WorldGen, c: Vector2i) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gen.no_fields.has(c):
		return out
	for n in 2:
		var kind: String = Deposits.kind_of(gen, c) if n == 0 else Deposits.kind_2_of(gen, c)
		if Deposits.is_patch(kind):
			var f: Dictionary = _make(gen, c, n, kind)
			if not f.is_empty():
				out.append(f)
	return out


static func _make(gen: WorldGen, c: Vector2i, n: int, kind: String) -> Dictionary:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = gen.chunk_seed(c) ^ (0x51ED270B + n * 0x2F0B4C47 + c.x * 0x9E3779B1 + c.y * 0x5BD1E995 * 7)
	var ring: int = maxi(absi(c.x), absi(c.y))
	var home: bool = ring == (Deposits.HOME if n == 0 else Deposits.HOME_2)
	var dice: float = rng.randf()
	var far: float = clampf((ring - 4) / 12.0, 0.0, 1.0) # the further from the start, the more there is
	var cls: String = "seam" if home or dice < lerpf(0.30, 0.10, far) else "small" if dice < lerpf(0.75, 0.40, far) else "standard" if dice < lerpf(0.96, 0.80, far) else "rich"
	var x: Array = CLASSES[cls]
	var r: float = rng.randf_range(x[0], x[1])
	var origin: Vector2 = WorldGen.chunk_origin(c)
	var best: Vector2 = Vector2.INF
	var most: int = 0
	for _try in 10: # the spot with the most even, dry ground
		var p: Vector2 = origin + Vector2(rng.randf_range(5.0, 27.0), rng.randf_range(5.0, 27.0))
		if not Deposits._fits(gen, kind, p):
			continue
		var good: int = 1
		var y: float = gen.raw(p.x, p.y)
		for k in 6:
			var e: Vector2 = p + Vector2.from_angle(k * TAU / 6.0) * r * 0.6
			var h: float = gen.raw(e.x, e.y)
			good += int(absf(h - y) < r * 0.25 and h > gen.water_level() + 0.4)
		if good > most:
			most = good
			best = p
			if good == 7:
				break
	if best == Vector2.INF:
		return {}
	var near_top: int = rng.randi_range(x[2], x[3]) / 100 * 100
	var top: int = int(near_top * float(x[4])) / 100 * 100
	var deep: int = rng.randi_range(x[6], x[7]) / 1000 * 1000 if rng.randf() < float(x[5]) else 0
	var good_: float = rng.randf()
	near_top = int(near_top * gen.ore)
	top = int(top * gen.ore)
	deep = int(deep * gen.ore)
	return {"id": GameSession.resource_id(c, FIRST + n * PER_CHUNK), "kind": kind, "pos": best, "r": r, "class": cls,
		"quality": 1.0 if home else 1.5 if good_ < 0.25 or cls == "rich" and good_ < 0.5 else 0.5 if good_ > 0.75 and cls != "rich" else 1.0,
		"store": [top, near_top - top, deep], "turn": rng.randf_range(0.0, 100.0)}


## Fields that may reach into this part of the ground.
static func near(gen: WorldGen, lo: Vector2, hi: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cz in range(floori((lo.y - REACH) / WorldGen.CHUNK_SIZE), floori((hi.y + REACH) / WorldGen.CHUNK_SIZE) + 1):
		for cx in range(floori((lo.x - REACH) / WorldGen.CHUNK_SIZE), floori((hi.x + REACH) / WorldGen.CHUNK_SIZE) + 1):
			for f: Dictionary in gen.fields_in(Vector2i(cx, cz)):
				if Rect2(lo, hi - lo).grow(REACH).has_point(f["pos"]):
					out.append(f)
	return out


## How far inside the field a point lies: 1 in its middle, 0 at its ragged edge, less outside.
static func inside(gen: WorldGen, f: Dictionary, x: float, z: float) -> float:
	var d: Vector2 = Vector2(x, z) - (f["pos"] as Vector2)
	if maxf(absf(d.x), absf(d.y)) > REACH:
		return -1.0
	return 1.0 - d.length() / (float(f["r"]) * (1.0 + 0.55 * gen.ragged(x + float(f["turn"]), z - float(f["turn"]))))


## The field a cell of ground belongs to, {} for none. Where two lie over each other the one that is deeper inside wins,
## unless `kind` asks for one of them.
static func at(gen: WorldGen, cell: Vector2i, kind: String = "") -> Dictionary:
	var p: Vector2 = Vector2(cell) + Vector2(0.5, 0.5)
	var best: Dictionary = {}
	var most: float = 0.0
	for f: Dictionary in near(gen, p, p):
		var v: float = inside(gen, f, p.x, p.y)
		if v > most and (kind == "" or f["kind"] == kind):
			most = v
			best = f
	return best


static func find(gen: WorldGen, id: String) -> Dictionary:
	var p: PackedStringArray = id.split(":")
	if p.size() == 3:
		for f: Dictionary in gen.fields_in(Vector2i(int(p[0]), int(p[1]))):
			if (int(String(f["id"]).get_slice(":", 2)) - FIRST) / PER_CHUNK == (int(p[2]) - FIRST) / PER_CHUNK:
				return f
	return {}


static func layer_id(f: Dictionary, layer: int) -> String:
	var p: PackedStringArray = String(f["id"]).split(":")
	return "%s:%s:%d" % [p[0], p[1], int(p[2]) + layer]


## What is left in a layer.
static func left(f: Dictionary, depleted: Dictionary, layer: int) -> int:
	return int(depleted.get(layer_id(f, layer), f["store"][layer]))


## What a drill of this depth (1 to 3 layers) can still reach.
static func within(f: Dictionary, depleted: Dictionary, depth: int) -> int:
	var sum: int = 0
	for k in depth:
		sum += left(f, depleted, k)
	return sum


## The layer such a drill works in now, -1 when it reaches nothing more.
static func working(f: Dictionary, depleted: Dictionary, depth: int) -> int:
	for k in depth:
		if left(f, depleted, k) > 0:
			return k
	return -1


## Takes up to n pieces from the top down. The answer is what was really there.
static func take(f: Dictionary, depleted: Dictionary, n: int, depth: int) -> int:
	var got: int = 0
	for k in depth:
		var here: int = mini(left(f, depleted, k), n - got)
		if here > 0:
			depleted[layer_id(f, k)] = left(f, depleted, k) - here
			got += here
	return got


## Part of a field that is gone, in tenths: often enough for the look of the ground.
static func used(f: Dictionary, depleted: Dictionary) -> float:
	var all: int = 0
	var now: int = 0
	for k in LAYERS.size():
		all += int(f["store"][k])
		now += left(f, depleted, k)
	return 1.0 if now <= 0 else floorf((1.0 - float(now) / all) * 10.0) / 10.0


## Colour of the ground and, in alpha, how much of it shows. `worked` is id -> used().
static func paint(gen: WorldGen, fields: Array[Dictionary], x: float, z: float) -> Color:
	var out: Color = Color(0, 0, 0, 0)
	for f: Dictionary in fields:
		var v: float = inside(gen, f, x, z)
		if v > 0.0 and v > out.a / 3.0:
			var gone: float = gen.worked.get(f["id"], 0.0)
			out = Color((COLORS[f["kind"]] as Color).lerp(SPENT, gone * 0.85), minf(v * 3.0, 1.0) * (0.72 if f["quality"] < 1.0 else 1.0))
	return out


## One line for the inspector: "Iron ore, rich field, quality 1.5".
static func title(f: Dictionary) -> String:
	return "%s, %s, quality %.1f" % [ItemDB.item_name(ItemDB.RESOURCES[f["kind"]]["item"]), NAMES[f["class"]], f["quality"]]


## What is left of it, layer by layer.
static func stock(f: Dictionary, depleted: Dictionary) -> String:
	var parts: PackedStringArray = []
	for k in LAYERS.size():
		if int(f["store"][k]) > 0:
			parts.append("%s %s" % [LAYERS[k], many(left(f, depleted, k)) if left(f, depleted, k) > 0 else "empty"])
	return ", ".join(parts)


static func many(n: int) -> String:
	return "%.1f million" % (n / 1.0e6) if n >= 1_000_000 else "%d %03d" % [n / 1000, n % 1000] if n >= 1000 else str(n)
