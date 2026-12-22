class_name GameSession
extends RefCounted
## Everything that makes a world different from the pure seed: the player's edits.
## The terrain itself is regenerated from `world_seed`, never stored (ADR 001).

const MODE_SURVIVAL: String = "survival"
const MODE_CREATIVE: String = "creative"
const SEED_MAX: int = 999_999_999_999
const COORD_LIMIT: int = 1_000_000
const POS_LIMIT: float = 10_000_000.0
const CRUSHER_STATE_SIZE: int = 4
const HOPPER_MAX: int = 99

var world_seed: int = 1
## Terrain recipe this world was made with (WorldGen.VERSION for new worlds).
var world_version: int = WorldGen.VERSION
var mode: String = MODE_SURVIVAL
var inventory: Inventory = Inventory.new()
## Vector2i cell -> {kind: String, rot: int}
var buildings: Dictionary = {}
## "cx:cz:index" -> remaining gather hits (0 = exhausted). Absent = untouched.
var depleted: Dictionary = {}
## Vector2i cell -> {state: PackedInt64Array (native crusher state), hopper: int, output: int}
var crushers: Dictionary = {}
var focus: Vector3 = Vector3.ZERO
var yaw: float = 0.7853982
## Engineering camera pitch (radians) and orbit distance (metres), first-person look pitch.
## Optional in the file: saves written before they existed load with these defaults.
var pitch: float = 0.8726646
var zoom: float = 22.0
var fp_pitch: float = 0.0
var first_person: bool = false
var play_seconds: float = 0.0
var dirty: bool = false


func is_creative() -> bool:
	return mode == MODE_CREATIVE


static func create_new(seed_value: int, mode_value: String) -> GameSession:
	var s: GameSession = GameSession.new()
	s.world_seed = clampi(seed_value, 0, SEED_MAX)
	s.mode = mode_value if mode_value == MODE_CREATIVE else MODE_SURVIVAL
	s.dirty = true
	return s


static func resource_id(chunk: Vector2i, index: int) -> String:
	return "%d:%d:%d" % [chunk.x, chunk.y, index]


func crusher_entry(cell: Vector2i) -> Dictionary:
	if not crushers.has(cell):
		var st: PackedInt64Array = PackedInt64Array()
		st.resize(CRUSHER_STATE_SIZE)
		crushers[cell] = {"state": st, "hopper": 0, "output": 0}
	return crushers[cell]


## ---------------------------------------------------------------- serialisation

func to_payload() -> Dictionary:
	var blds: Array = []
	var cells: Array[Vector2i] = []
	for c: Vector2i in buildings:
		cells.append(c)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x < b.x or (a.x == b.x and a.y < b.y))
	for c: Vector2i in cells:
		blds.append({"x": c.x, "z": c.y, "kind": buildings[c]["kind"], "rot": buildings[c]["rot"]})
	var crs: Array = []
	for c: Vector2i in cells:
		if crushers.has(c):
			var e: Dictionary = crushers[c]
			var st: Array = []
			for v: int in e["state"]:
				st.append(v)
			crs.append({"x": c.x, "z": c.y, "state": st, "hopper": e["hopper"], "output": e["output"]})
	return {
		"seed": world_seed,
		"world_version": world_version,
		"mode": mode,
		"inventory": inventory.to_dict(),
		"buildings": blds,
		"depleted": depleted.duplicate(),
		"crushers": crs,
		"focus": [focus.x, focus.y, focus.z],
		"yaw": yaw,
		"pitch": pitch,
		"zoom": zoom,
		"fp_pitch": fp_pitch,
		"first_person": first_person,
		"play_seconds": play_seconds,
	}


## Validates untrusted payload data. Returns {ok: bool, session: GameSession, error: String}.
## Nothing is applied unless every field is valid.
static func from_payload(data: Variant) -> Dictionary:
	if typeof(data) != TYPE_DICTIONARY:
		return _bad("payload is not an object")
	var d: Dictionary = data
	var s: GameSession = GameSession.new()

	var seed_v: Variant = _int_in(d.get("seed"), 0, SEED_MAX)
	if seed_v == null:
		return _bad("seed missing or out of range")
	s.world_seed = seed_v

	# Saves from before terrain versions keep the original terrain.
	var ver_v: Variant = _int_in(d.get("world_version", 1), 1, WorldGen.VERSION)
	if ver_v == null:
		return _bad("unknown terrain version")
	s.world_version = ver_v

	var mode_v: Variant = d.get("mode")
	if typeof(mode_v) != TYPE_STRING or (mode_v != MODE_SURVIVAL and mode_v != MODE_CREATIVE):
		return _bad("unknown game mode")
	s.mode = mode_v

	var inv_err: String = Inventory.validate(d.get("inventory"))
	if inv_err != "":
		return _bad(inv_err)
	s.inventory = Inventory.from_dict(d["inventory"])

	var bl: Variant = d.get("buildings")
	if typeof(bl) != TYPE_ARRAY:
		return _bad("buildings is not a list")
	if (bl as Array).size() > BuildingDB.MAX_BUILDINGS:
		return _bad("too many buildings")
	for entry: Variant in bl:
		if typeof(entry) != TYPE_DICTIONARY:
			return _bad("building entry is not an object")
		var e: Dictionary = entry
		var x: Variant = _int_in(e.get("x"), -COORD_LIMIT, COORD_LIMIT)
		var z: Variant = _int_in(e.get("z"), -COORD_LIMIT, COORD_LIMIT)
		var rot: Variant = _int_in(e.get("rot"), 0, 3)
		var kind: Variant = e.get("kind")
		if x == null or z == null or rot == null:
			return _bad("building has invalid cell or rotation")
		if typeof(kind) != TYPE_STRING or not BuildingDB.is_kind(kind):
			return _bad("unknown building kind")
		var cell: Vector2i = Vector2i(x, z)
		if s.buildings.has(cell):
			return _bad("two buildings share one cell")
		s.buildings[cell] = {"kind": kind, "rot": rot}

	var dep: Variant = d.get("depleted")
	if typeof(dep) != TYPE_DICTIONARY:
		return _bad("depleted is not an object")
	if (dep as Dictionary).size() > 200_000:
		return _bad("too many depleted entries")
	for key: Variant in dep:
		if typeof(key) != TYPE_STRING or not _valid_resource_id(key):
			return _bad("invalid resource id")
		var hits: Variant = _int_in(dep[key], 0, 99)
		if hits == null:
			return _bad("invalid remaining hits")
		s.depleted[key] = hits

	var cr: Variant = d.get("crushers")
	if typeof(cr) != TYPE_ARRAY:
		return _bad("crushers is not a list")
	for entry: Variant in cr:
		if typeof(entry) != TYPE_DICTIONARY:
			return _bad("crusher entry is not an object")
		var ce: Dictionary = entry
		var cx: Variant = _int_in(ce.get("x"), -COORD_LIMIT, COORD_LIMIT)
		var cz: Variant = _int_in(ce.get("z"), -COORD_LIMIT, COORD_LIMIT)
		if cx == null or cz == null:
			return _bad("crusher has invalid cell")
		var ccell: Vector2i = Vector2i(cx, cz)
		if not s.buildings.has(ccell) or s.buildings[ccell]["kind"] != "crusher":
			return _bad("crusher state without a crusher")
		if s.crushers.has(ccell):
			return _bad("duplicate crusher state")
		var st: Variant = ce.get("state")
		if typeof(st) != TYPE_ARRAY or (st as Array).size() != CRUSHER_STATE_SIZE:
			return _bad("crusher state has wrong size")
		var arr: PackedInt64Array = PackedInt64Array()
		for v: Variant in st:
			var iv: Variant = _int_in(v, 0, 9_000_000_000_000_000)
			if iv == null:
				return _bad("crusher state value out of range")
			arr.append(iv)
		# The native core is the authority on what a legal crusher state is.
		if SimBridge.has_crusher_step() and not SimBridge.crusher_state_valid(arr):
			return _bad("crusher state rejected by the mechanics core")
		var hopper: Variant = _int_in(ce.get("hopper"), 0, HOPPER_MAX)
		var output: Variant = _int_in(ce.get("output"), 0, HOPPER_MAX)
		if hopper == null or output == null:
			return _bad("crusher buffer out of range")
		s.crushers[ccell] = {"state": arr, "hopper": hopper, "output": output}

	var f: Variant = d.get("focus")
	if typeof(f) != TYPE_ARRAY or (f as Array).size() != 3:
		return _bad("focus must have three numbers")
	var comps: Array[float] = []
	for v: Variant in f:
		if (typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT) or not is_finite(float(v)) or absf(float(v)) > POS_LIMIT:
			return _bad("focus value invalid")
		comps.append(float(v))
	s.focus = Vector3(comps[0], comps[1], comps[2])

	var yaw_v: Variant = d.get("yaw")
	if (typeof(yaw_v) != TYPE_FLOAT and typeof(yaw_v) != TYPE_INT) or not is_finite(float(yaw_v)):
		return _bad("yaw invalid")
	s.yaw = float(yaw_v)

	# Camera extras are optional so every earlier version-1 save still loads.
	for opt: Array in [["pitch", -0.2, 1.57], ["zoom", CameraRig.DIST_MIN, CameraRig.DIST_MAX], ["fp_pitch", -1.6, 1.6]]:
		var key: String = opt[0]
		if not d.has(key):
			continue
		var ov: Variant = d[key]
		if (typeof(ov) != TYPE_FLOAT and typeof(ov) != TYPE_INT) or not is_finite(float(ov)):
			return _bad("%s invalid" % key)
		s.set(key, clampf(float(ov), float(opt[1]), float(opt[2])))

	var fp: Variant = d.get("first_person")
	if typeof(fp) != TYPE_BOOL:
		return _bad("first_person is not a boolean")
	s.first_person = fp

	var ps: Variant = d.get("play_seconds")
	if (typeof(ps) != TYPE_FLOAT and typeof(ps) != TYPE_INT) or not is_finite(float(ps)) or float(ps) < 0.0 or float(ps) > 1.0e9:
		return _bad("play time invalid")
	s.play_seconds = float(ps)

	return {"ok": true, "session": s, "error": ""}


static func _bad(reason: String) -> Dictionary:
	return {"ok": false, "session": null, "error": reason}


## Integer in [lo, hi] from a JSON value (ints arrive as floats), else null.
static func _int_in(v: Variant, lo: int, hi: int) -> Variant:
	var n: int = 0
	if typeof(v) == TYPE_INT:
		n = v
	elif typeof(v) == TYPE_FLOAT and is_finite(v) and v == floorf(v) and absf(v) < 9.0e15:
		n = int(v)
	else:
		return null
	if n < lo or n > hi:
		return null
	return n


static func _valid_resource_id(id: String) -> bool:
	var parts: PackedStringArray = id.split(":")
	if parts.size() != 3:
		return false
	for p: String in parts:
		if not p.is_valid_int():
			return false
	return absi(int(parts[0])) <= COORD_LIMIT and absi(int(parts[1])) <= COORD_LIMIT and int(parts[2]) >= 0 and int(parts[2]) < 4096
