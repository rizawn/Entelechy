class_name WorldGen
extends RefCounted
## Deterministic, seed-based terrain and resource placement. Pure functions of
## (seed, coordinates): no state is stored per chunk, so the world is unbounded and
## any chunk can be regenerated identically after it was evicted.

const CHUNK_SIZE: int = 32
const STEP: float = 1.0
const VERTS: int = 33 # CHUNK_SIZE / STEP + 1

## Spawn plateau: perfectly flat inside FLAT_R, blends into hills until BLEND_R.
const PLATEAU_H: float = 2.0
const FLAT_R: float = 30.0
const BLEND_R: float = 72.0
## No gatherable or decoration inside this radius of the world origin (the spawn).
const SAFE_R: float = 5.0
const CHUNK_MARGIN: float = 1.5
const MIN_SPACING: float = 2.2

## Terrain recipe. Saves store the version they were made with, because buildings, harvested
## resource ids and the player's position only make sense on the terrain they were made on.
## 1 = rolling hills. 2 = adds mountain ranges, valleys and lakes. 3 = adds flowing rivers
## with level terraces. Never edit a released recipe: add a new version instead.
const VERSION: int = 3
const TREE_LINE: float = 85.0
## Lake surface (version 2 only).
const WATER_Y: float = -7.0

## Rivers (version 3): channels at lake level that wind roughly north-south, one in every
## RIVER_SPACING metres. water.gdshaderinc repeats _river_offset() with the same numbers.
const RIVER_X: float = 150.0
const RIVER_SPACING: float = 6000.0
const RIVER_SHIFT: float = 5171.0
const RIVER_HALF: float = 3.75
const RIVER_BED: float = -7.95
const TERRACE_Y: float = -6.5
const TERRACE_W: float = 20.0
const RIVER_BLEND: float = 90.0

var world_seed: int = 1
var version: int = VERSION
## Chunks without open patches (Deposits): where an older world was already lived in. The second
## list is for the patches that came with v0.4.0.
var no_deposits: Dictionary = {}
var no_deposits_2: Dictionary = {}
var no_fields: Dictionary = {} # chunks of a world from before v1.0.1 that stay as they were
var worked: Dictionary = {} # Fields.used() of those that were dug in; never changed, only replaced, for threads read it
## Ground the player reshaped: grid vertex -> height. Shared with GameSession.terrain. Only the main
## thread changes it, and only while no chunk is being computed (ChunkManager.reshape).
var edits: Dictionary = {}
var level: bool = false # a laboratory: flat to the river, nothing grows and nothing lies there
var ore: float = 1.0 # how much the fields hold against the usual
var _base: FastNoiseLite = FastNoiseLite.new()
var _hills: FastNoiseLite = FastNoiseLite.new()
var _detail: FastNoiseLite = FastNoiseLite.new()
var _forest: FastNoiseLite = FastNoiseLite.new()
var _rocky: FastNoiseLite = FastNoiseLite.new()
var _soil: FastNoiseLite = FastNoiseLite.new()
var _range: FastNoiseLite = FastNoiseLite.new()
var _ridge: FastNoiseLite = FastNoiseLite.new()
var _fields: Dictionary = {} # chunk -> its fields, asked for by several threads
var _lock: Mutex = Mutex.new()
var _phase: Vector2 = Vector2.ZERO # river meander


func _init(seed_value: int = 1, gen_version: int = VERSION) -> void:
	world_seed = seed_value
	version = gen_version
	_setup(_base, 11, 0.0045)
	_setup(_hills, 23, 0.018)
	_setup(_detail, 37, 0.09)
	_setup(_forest, 41, 0.012)
	_setup(_rocky, 53, 0.010)
	_setup(_soil, 67, 0.02)
	_setup(_range, 79, 0.0011)
	_range.fractal_octaves = 2
	_setup(_ridge, 97, 0.0017)
	_ridge.fractal_octaves = 3
	_ridge.fractal_gain = 0.38
	_phase = Vector2(fmod(world_seed * 0.7391, TAU), fmod(world_seed * 1.9173, TAU))


func _setup(n: FastNoiseLite, salt: int, freq: float) -> void:
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed = int((world_seed * 7919 + salt * 104729) % 2147483647)
	n.frequency = freq


static func chunk_of(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x / CHUNK_SIZE), floori(pos.z / CHUNK_SIZE))


static func chunk_origin(c: Vector2i) -> Vector2:
	return Vector2(c.x * CHUNK_SIZE, c.y * CHUNK_SIZE)


## The same world without what the player did to the ground, for threads that draw the distance.
func untouched() -> WorldGen:
	var g: WorldGen = WorldGen.new(world_seed, version)
	g.no_deposits = no_deposits
	g.no_deposits_2 = no_deposits_2
	g.no_fields = no_fields
	g.worked = worked
	g.level = level
	g.ore = ore
	g._fields = _fields
	g._lock = _lock
	return g


## Height of the ground as it is now.
func height(x: float, z: float, grain: float = 0.0) -> float:
	if edits.is_empty():
		return raw(x, z, grain)
	if grain > 1.0: # the coarse land far away: what was dug there shows on its grid points
		var at: Vector2i = Vector2i(roundi(x), roundi(z))
		return edits[at] if grain <= 16.0 and edits.has(at) else raw(x, z, grain)
	var v: Vector2i = Vector2i(floori(x), floori(z))
	var fx: float = x - v.x
	var fz: float = z - v.y
	if fx == 0.0 and fz == 0.0:
		return edits[v] if edits.has(v) else raw(x, z)
	if not (edits.has(v) or edits.has(v + Vector2i(1, 0)) or edits.has(v + Vector2i(0, 1)) or edits.has(v + Vector2i(1, 1))):
		return raw(x, z)
	return lerpf(lerpf(height(v.x, v.y), height(v.x + 1, v.y), fx), lerpf(height(v.x, v.y + 1), height(v.x + 1, v.y + 1), fx), fz)


## Height the seed alone gives. What grows where is decided on it, so that a spade never renumbers
## a resource. `grain` is the sampling distance of a coarse far-terrain mesh: narrow channels widen and
## deepen with it so that a river does not break up or turn to sand between its vertices.
func raw(x: float, z: float, grain: float = 0.0) -> float:
	var h: float = PLATEAU_H + _base.get_noise_2d(x, z) * 16.0 \
		+ _hills.get_noise_2d(x, z) * 4.5 + _detail.get_noise_2d(x, z) * 0.35
	if version >= 2:
		h += _relief(x, z)
	var d: float = sqrt(x * x + z * z)
	var t: float = smoothstep(FLAT_R, BLEND_R, d)
	h = lerpf(PLATEAU_H, h, 0.0 if level else t)
	if version >= 3:
		var off: float = absf(_river_offset(x, z))
		if off < RIVER_HALF + TERRACE_W + RIVER_BLEND:
			var half: float = maxf(RIVER_HALF, minf(grain, 32.0) * 0.6)
			h = lerpf(TERRACE_Y, h, smoothstep(half + TERRACE_W, half + TERRACE_W + RIVER_BLEND, off))
			var bed: float = RIVER_BED - grain * 0.4
			if grain >= 8.0:
				return h # too coarse for a bed: terrain.gdshader paints the water, see `paint_river`
			if grain > 1.0: # an even slope two cells wide with its water edge at `half`: no saw teeth on the 4 m mesh
				bed -= grain
				h = lerpf(bed, h, clampf((off - half) / (2.0 * grain) + (WATER_Y - bed) / (TERRACE_Y - bed), 0.0, 1.0))
			else:
				h = lerpf(bed, h, smoothstep(half, half + 1.0, off))
	return h


func _meander(z: float) -> float:
	return 700.0 * (sin(z / 2900.0 + _phase.x) - sin(_phase.x)) + smoothstep(60.0, 300.0, absf(z)) * (60.0 * sin(z / 310.0 + _phase.x) + 22.0 * sin(z / 97.0 + _phase.y))


## Signed distance (metres, + = east) from the centre line of the nearest river.
func _river_offset(x: float, z: float) -> float:
	var k: float = roundf((x - RIVER_X) / RIVER_SPACING)
	z += k * RIVER_SHIFT # every river winds differently
	var slope: float = _meander(z + 0.5) - _meander(z - 0.5)
	return (x - RIVER_X - k * RIVER_SPACING - _meander(z)) / sqrt(1.0 + slope * slope)


## Water velocity (x, z in m/s): along the channel, fastest in the middle, zero anywhere else
## (lakes stand still, and worlds before version 3 have no rivers).
func flow(x: float, z: float) -> Vector2:
	if version < 3:
		return Vector2.ZERO
	var off: float = absf(_river_offset(x, z)) / RIVER_HALF
	if off >= 1.0:
		return Vector2.ZERO
	z += roundf((x - RIVER_X) / RIVER_SPACING) * RIVER_SHIFT
	var along: Vector2 = Vector2(_meander(z + 0.5) - _meander(z - 0.5), 1.0).normalized()
	return along * (1.9 + 0.25 * sin(z / 211.0 + _phase.x)) * (1.0 - 0.35 * off * off)


## Metres from the edge of the nearest river, INF in worlds without rivers.
func river_distance(x: float, z: float) -> float:
	return maxf(absf(_river_offset(x, z)) - RIVER_HALF, 0.0) if version >= 3 else INF


## (phase x, phase y, 1 when this world has rivers) for the water shader.
func river_uniform() -> Vector3:
	return Vector3(_phase.x, _phase.y, 1.0 if version >= 3 else 0.0)


## Version 2: ridged mountains where the range noise is high, broad basins where it is low.
func _relief(x: float, z: float) -> float:
	var region: float = _range.get_noise_2d(x, z)
	var up: float = smoothstep(0.02, 0.55, region)
	var out: float = -9.0 * smoothstep(0.12, 0.5, -region)
	if up > 0.0:
		# Rounded instead of a bare absf(): a knife edge would saw-tooth on the 1 m grid.
		var n: float = _ridge.get_noise_2d(x, z)
		var r: float = 1.05 - sqrt(n * n + 0.001) * 1.6
		var peak: float = maxf(r, 0.0) * r * r
		# Gullies and crags: finer noise, stronger the higher the ground.
		var crag: float = absf(_hills.get_noise_2d(x * 0.5 + 311.0, z * 0.5)) * 16.0 \
			+ absf(_detail.get_noise_2d(x * 0.75, z * 0.75 + 97.0)) * 2.5
		out += up * (22.0 + 125.0 * peak - crag * minf(peak * 1.6 + 0.15, 1.0) * (1.0 - 0.6 * peak))
	return out


## Lake level, or far below everything in worlds without lakes.
func water_level() -> float:
	return WATER_Y if version >= 2 else -100000.0


## Slope of the untouched ground.
func normal(x: float, z: float) -> Vector3:
	var hl: float = raw(x - 1.0, z)
	var hr: float = raw(x + 1.0, z)
	var hd: float = raw(x, z - 1.0)
	var hu: float = raw(x, z + 1.0)
	return Vector3(hl - hr, 2.0, hd - hu).normalized()


## Biome weights for the terrain shader and ground cover:
## r = forest floor, g = dryness, b = bare soil, a = stony ground.
func ground_weights(x: float, z: float, h: float) -> Color:
	if not edits.is_empty() and edits.has(Vector2i(roundi(x), roundi(z))):
		return Color(0.0, 0.4, 1.0, 0.0) # turned over: bare soil
	var forest: float = _forest.get_noise_2d(x, z) * 0.5 + 0.5
	var rocky: float = _rocky.get_noise_2d(x, z) * 0.5 + 0.5
	var dry: float = _hills.get_noise_2d(z * 0.45, x * 0.45) * 0.5 + 0.5
	return Color(
		smoothstep(0.42, 0.68, forest) * (1.0 - smoothstep(TREE_LINE - 20.0, TREE_LINE, h)),
		clampf(dry * 0.75 + maxf(h, 0.0) * 0.004, 0.0, 1.0),
		smoothstep(0.15, 0.45, _soil.get_noise_2d(x, z)) * 0.9,
		clampf(smoothstep(0.55, 0.85, rocky) * 0.8 + smoothstep(TREE_LINE - 30.0, TREE_LINE + 15.0, h), 0.0, 1.0))


## Corner heights of a 1 m grid cell (cell = floor of x, z).
func cell_corners(cell: Vector2i) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	out.append(height(cell.x, cell.y))
	out.append(height(cell.x + 1.0, cell.y))
	out.append(height(cell.x, cell.y + 1.0))
	out.append(height(cell.x + 1.0, cell.y + 1.0))
	return out


## Build height of a grid cell: mean of the corners snapped to 0.25 m.
func cell_height(cell: Vector2i) -> float:
	var c: PackedFloat32Array = cell_corners(cell)
	return snappedf((c[0] + c[1] + c[2] + c[3]) * 0.25, 0.25)


## Largest corner difference of a cell (flatness test for building).
func cell_relief(cell: Vector2i) -> float:
	var c: PackedFloat32Array = cell_corners(cell)
	return maxf(maxf(c[0], c[1]), maxf(c[2], c[3])) - minf(minf(c[0], c[1]), minf(c[2], c[3]))


func chunk_seed(c: Vector2i) -> int:
	var h: int = (world_seed * 0x9E3779B1) ^ (c.x * 0x85EBCA6B) ^ (c.y * 0xC2B2AE35) ^ 0x27D4EB2F
	h = (h ^ (h >> 31)) * 0x7FB5D329728EA185
	h = (h ^ (h >> 27)) * 0x1CE4E5B9
	h = h ^ (h >> 33)
	return h & 0x7FFFFFFFFFFFFFFF


## Gatherable resources and vegetation of one chunk, in a stable order. The index in the
## returned array is the persistent resource id suffix: never reorder placement logic
## without bumping the save version.
## Each entry: {id, kind, index, pos: Vector3, scale: float, yaw: float}
func chunk_resources(c: Vector2i) -> Array[Dictionary]:
	if level:
		return []
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = chunk_seed(c)
	var origin: Vector2 = chunk_origin(c)
	var mid: Vector2 = origin + Vector2(CHUNK_SIZE * 0.5, CHUNK_SIZE * 0.5)
	var forest: float = _forest.get_noise_2d(mid.x, mid.y) * 0.5 + 0.5
	var rocky: float = _rocky.get_noise_2d(mid.x, mid.y) * 0.5 + 0.5
	var near_spawn: bool = absi(c.x) <= 1 and absi(c.y) <= 1

	var plan: Array[Array] = []
	var ore_count: int = 0
	if near_spawn:
		ore_count = 1
	elif rocky > 0.52 and rng.randf() < 0.6:
		ore_count = 1 + (1 if rocky > 0.7 else 0)
	plan.append(["ore", ore_count])
	plan.append(["rock", 2 + int(rocky * 6.0) + (2 if near_spawn else 0)])
	plan.append(["tree", int(lerpf(3.0, 22.0, smoothstep(0.30, 0.75, forest))) + (3 if near_spawn else 0)])
	plan.append(["bush", 6 + int(forest * 14.0)])

	var placed: Array[Vector2] = []
	var out: Array[Dictionary] = []
	for entry: Array in plan:
		var kind: String = entry[0]
		for _n in int(entry[1]):
			for _try in 12:
				var x: float = origin.x + rng.randf_range(CHUNK_MARGIN, CHUNK_SIZE - CHUNK_MARGIN)
				var z: float = origin.y + rng.randf_range(CHUNK_MARGIN, CHUNK_SIZE - CHUNK_MARGIN)
				var sc: float = rng.randf_range(0.8, 1.3)
				var yaw: float = rng.randf_range(0.0, TAU)
				if sqrt(x * x + z * z) < SAFE_R:
					continue
				if not _clear_of(placed, x, z):
					continue
				if normal(x, z).y < 0.80:
					continue
				if version >= 2:
					var y: float = raw(x, z)
					if y < WATER_Y + 0.6 or (y > TREE_LINE and kind != "rock" and kind != "ore"):
						continue
				placed.append(Vector2(x, z))
				var idx: int = out.size()
				out.append({
					"id": GameSession.resource_id(c, idx), "kind": kind, "index": idx,
					"pos": Vector3(x, height(x, z), z), "scale": sc, "yaw": yaw,
				})
				break
	var fields: Array[Dictionary] = []
	if not no_fields.has(c):
		fields = Fields.near(self, origin, origin + Vector2(CHUNK_SIZE, CHUNK_SIZE))
	if not fields.is_empty(): # nothing grows on ore; the numbers of the others stay
		out = out.filter(func(r: Dictionary) -> bool: return not fields.any(func(f: Dictionary) -> bool: return Fields.inside(self, f, r["pos"].x, r["pos"].z) > -0.08))
	out.append_array(Deposits.of_chunk(self, c, placed))
	return out


## Ore in the ground of a chunk, see Fields.
func fields_in(c: Vector2i) -> Array[Dictionary]:
	_lock.lock()
	var known: Variant = _fields.get(c)
	_lock.unlock()
	if known != null:
		return known
	var now: Array[Dictionary] = Fields.of(self, c)
	_lock.lock()
	if _fields.size() > 20000:
		_fields.clear()
	_fields[c] = now
	_lock.unlock()
	return now


## -1 to 1, for edges that nobody drew with a compass.
func ragged(x: float, z: float) -> float:
	return clampf(_detail.get_noise_2d(x * 0.8, z * 0.8) * 1.3 + _hills.get_noise_2d(x * 4.0, z * 4.0) * 0.6, -1.0, 1.0)


func _clear_of(placed: Array[Vector2], x: float, z: float) -> bool:
	for p: Vector2 in placed:
		if (p.x - x) * (p.x - x) + (p.y - z) * (p.y - z) < MIN_SPACING * MIN_SPACING:
			return false
	return true
