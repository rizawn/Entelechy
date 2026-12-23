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
const NAME_MAX: int = 40
const MAX_MARKERS: int = 100

var world_seed: int = 1
## Terrain recipe this world was made with (WorldGen.VERSION for new worlds).
var world_version: int = WorldGen.VERSION
var mode: String = MODE_SURVIVAL
var inventory: Inventory = Inventory.new()
## Vector2i cell -> {kind: String, rot: int} plus, where they apply: on: bool (clutch, brake),
## gear: int (gearbox), link: Vector2i (belt), items (crates, movers; see Logistics), limit: int
## (crates), turn: int (splitter, merger), filter: String (sorter)
var buildings: Dictionary = {}
## "cx:cz:index" -> remaining gather hits (0 = exhausted). Absent = untouched.
var depleted: Dictionary = {}
## Every processing machine: Vector2i cell -> what it works on, see Processing.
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
## MechNetwork.key(cell, half) -> Vector2(speed rad/s, angle rad): turning machines keep turning.
var spin: Dictionary = {}
## Workshop parts: Vector3i(cell x, cell z, slot) -> {kind, rot, y} and open: true. See BuildParts.
var structures: Dictionary = {}
## Lifetime counters that quests read, name -> int.
var stats: Dictionary = {}
## Finished quest goals, goal id -> true.
var goals: Dictionary = {}
## Creative worlds: what the nine hotbar slots build (item ids, "" = empty).
var hotbar: PackedStringArray = ["crank", "shaft", "gears", "load", "crusher", "", "", "", ""]
## Marked places on the map: [{name, x, z, color}], and the one that is followed (-1 for none).
var markers: Array = []
var waypoint: int = -1
var world_name: String = "World"
var dirty: bool = false


func is_creative() -> bool:
	return mode == MODE_CREATIVE


static func create_new(seed_value: int, mode_value: String) -> GameSession:
	var s: GameSession = GameSession.new()
	s.world_seed = clampi(seed_value, 0, SEED_MAX)
	s.mode = mode_value if mode_value == MODE_CREATIVE else MODE_SURVIVAL
	s.dirty = true
	return s


## What a hotbar slot holds, "" for nothing.
func quick_id(slot: int) -> String:
	return hotbar[slot] if is_creative() else inventory.id_at(slot)


func count_stat(stat: String, amount: int) -> void:
	stats[stat] = int(stats.get(stat, 0)) + amount


static func resource_id(chunk: Vector2i, index: int) -> String:
	return "%d:%d:%d" % [chunk.x, chunk.y, index]


func crusher_entry(cell: Vector2i) -> Dictionary:
	if not crushers.has(cell):
		var st: PackedInt64Array = PackedInt64Array()
		st.resize(CRUSHER_STATE_SIZE)
		crushers[cell] = {"state": st, "recipe": RecipeDB.at(buildings[cell]["kind"])[0], "done": 0, "in": {}, "out": {}}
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
		var b: Dictionary = buildings[c]
		var row: Dictionary = {"x": c.x, "z": c.y, "kind": b["kind"], "rot": b["rot"]}
		for prop: String in ["on", "gear", "items", "limit", "turn", "filter"]:
			if b.has(prop):
				row[prop] = b[prop]
		if b.has("link"):
			row["link"] = [(b["link"] as Vector2i).x, (b["link"] as Vector2i).y]
		blds.append(row)
	var parts: Array = []
	var part_keys: Array = structures.keys()
	part_keys.sort()
	for k: Vector3i in part_keys:
		parts.append({"x": k.x, "z": k.y, "slot": k.z, "kind": structures[k]["kind"], "rot": structures[k]["rot"], "y": structures[k]["y"], "open": structures[k].get("open", false)})
	var spins: Dictionary = {}
	for k: String in spin:
		spins[k] = [(spin[k] as Vector2).x, (spin[k] as Vector2).y]
	var crs: Array = []
	for c: Vector2i in cells:
		if crushers.has(c):
			var e: Dictionary = crushers[c]
			var st: Array = []
			for v: int in e["state"]:
				st.append(v)
			crs.append({"x": c.x, "z": c.y, "state": st, "recipe": e["recipe"], "done": e["done"], "in": e["in"].duplicate(), "out": e["out"].duplicate()})
	return {
		"seed": world_seed,
		"world_version": world_version,
		"mode": mode,
		"name": world_name,
		"slots": inventory.slots.duplicate(true),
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
		"structures": parts,
		"spin": spins,
		"stats": stats.duplicate(),
		"goals": goals.keys(),
		"hotbar": Array(hotbar),
		"markers": markers.duplicate(true),
		"waypoint": waypoint,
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
		var prop_err: String = _read_props(e, s.buildings[cell])
		if prop_err != "":
			return _bad(prop_err)
	for cell: Vector2i in s.buildings:
		if s.buildings[cell].has("link") and not s.buildings.has(s.buildings[cell]["link"]):
			return _bad("belt leads to a missing pulley")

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
		if not s.buildings.has(ccell) or not BuildingDB.is_station(s.buildings[ccell]["kind"]):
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
		var err: String = _read_work(ce, s.crusher_entry(ccell), s.buildings[ccell]["kind"])
		if err != "":
			return _bad(err)
		s.crushers[ccell]["state"] = arr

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

	var extra_err: String = _read_v3(d, s)
	if extra_err != "":
		return _bad(extra_err)
	return {"ok": true, "session": s, "error": ""}


## Optional controls and contents of one building. Returns "" or what is wrong.
static func _read_props(e: Dictionary, b: Dictionary) -> String:
	if e.has("on"):
		if typeof(e["on"]) != TYPE_BOOL:
			return "machine switch is not a boolean"
		b["on"] = e["on"]
	if e.has("gear"):
		var gear: Variant = _int_in(e["gear"], 0, BuildingDB.GEARBOX.size() - 1)
		if gear == null:
			return "gear out of range"
		b["gear"] = gear
	if e.has("link"):
		var l: Variant = e["link"]
		if b["kind"] != "pulley" or typeof(l) != TYPE_ARRAY or (l as Array).size() != 2 \
				or _int_in(l[0], -COORD_LIMIT, COORD_LIMIT) == null or _int_in(l[1], -COORD_LIMIT, COORD_LIMIT) == null:
			return "invalid belt"
		b["link"] = Vector2i(int(l[0]), int(l[1]))
	if e.has("items"):
		var items: Variant = e["items"]
		if BuildingDB.is_crate(b["kind"]):
			if Inventory.validate(items) != "":
				return "crate: " + Inventory.validate(items)
			b["items"] = {}
			for id: String in items:
				b["items"][id] = int(items[id])
			if Logistics.crate_total(b) > int(BuildingDB.CRATES[b["kind"]]):
				return "crate holds too much"
		elif BuildingDB.MOVERS.has(b["kind"]):
			if typeof(items) != TYPE_ARRAY or (items as Array).size() > int(Logistics.CAPACITY[b["kind"]]):
				return "invalid items on a conveyor"
			b["items"] = []
			for it: Variant in items:
				if typeof(it) != TYPE_ARRAY or (it as Array).size() != 2 or typeof(it[0]) != TYPE_STRING \
						or not ItemDB.is_item(it[0]) or _int_in(it[1], 0, Logistics.FULL) == null:
					return "invalid item on a conveyor"
				(b["items"] as Array).append([String(it[0]), int(it[1])])
		else:
			return "items in a machine that holds none"
	for prop: Array in [["limit", 1, 9999], ["turn", 0, 3]]:
		if e.has(prop[0]):
			b[prop[0]] = _int_in(e[prop[0]], prop[1], prop[2])
			if b[prop[0]] == null:
				return "%s out of range" % prop[0]
	if e.has("filter"):
		if typeof(e["filter"]) != TYPE_STRING or not ItemDB.is_item(e["filter"]):
			return "sorter set to an unknown item"
		b["filter"] = e["filter"]
	return ""


## What a processing machine holds. Up to version 2 it was one number in, one number out.
static func _read_work(e: Dictionary, into: Dictionary, kind: String) -> String:
	var recipe: Variant = e.get("recipe", into["recipe"])
	if typeof(recipe) != TYPE_STRING or not RecipeDB.at(kind).has(recipe):
		return "machine works on an unknown recipe"
	into["recipe"] = recipe
	var r: Dictionary = RecipeDB.RECIPES[recipe]
	var done: Variant = _int_in(e.get("done", 0), 0, 1000)
	if done == null:
		return "machine progress out of range"
	into["done"] = done
	if e.has("hopper") or e.has("output"):
		e["in"] = {r["in"].keys()[0]: e.get("hopper")} if e.get("hopper") != 0 else {}
		e["out"] = {r["out"].keys()[0]: e.get("output")} if e.get("output") != 0 else {}
	for side: String in ["in", "out"]:
		if typeof(e.get(side)) != TYPE_DICTIONARY:
			return "machine buffer is not an object"
		for id: Variant in e[side]:
			var n: Variant = _int_in(e[side][id], 1, Processing.BUFFER_MAX)
			if n == null or not (r[side] as Dictionary).has(id):
				return "machine buffer out of range"
			into[side][String(id)] = n
	return ""


## Fields added with save version 2; all absent in older saves.
static func _read_v3(d: Dictionary, s: GameSession) -> String:
	var parts: Variant = d.get("structures", [])
	if typeof(parts) != TYPE_ARRAY or (parts as Array).size() > BuildParts.MAX_STRUCTURES:
		return "structures is not a valid list"
	for entry: Variant in parts:
		if typeof(entry) != TYPE_DICTIONARY:
			return "structure entry is not an object"
		var kind: Variant = entry.get("kind")
		var x: Variant = _int_in(entry.get("x"), -COORD_LIMIT, COORD_LIMIT)
		var z: Variant = _int_in(entry.get("z"), -COORD_LIMIT, COORD_LIMIT)
		var rot: Variant = _int_in(entry.get("rot"), 0, 3)
		var y: Variant = entry.get("y")
		if typeof(kind) != TYPE_STRING or not BuildingDB.is_structure(kind) or x == null or z == null or rot == null \
				or not _number(y, 10000.0):
			return "invalid structure"
		var level: Variant = _int_in(entry.get("slot", 0), 0, BuildParts.LEVELS * BuildParts.SLOT_COUNT - 1)
		if level == null:
			return "invalid storey"
		var key: Vector3i = Vector3i(x, z, BuildParts.slot_of(kind, rot) + level / BuildParts.SLOT_COUNT * BuildParts.SLOT_COUNT)
		if s.structures.has(key):
			return "two structures share one place"
		s.structures[key] = {"kind": kind, "rot": rot, "y": float(y)}
		if entry.get("open") == true:
			s.structures[key]["open"] = true
	var spins: Variant = d.get("spin", {})
	if typeof(spins) != TYPE_DICTIONARY or (spins as Dictionary).size() > 2 * BuildingDB.MAX_BUILDINGS:
		return "spin is not an object"
	for k: Variant in spins:
		var v: Variant = spins[k]
		if typeof(k) != TYPE_STRING or typeof(v) != TYPE_ARRAY or (v as Array).size() != 2 \
				or not _number(v[0], 1.0e4) or not _number(v[1], 7.0):
			return "invalid machine speed"
		s.spin[k] = Vector2(float(v[0]), float(v[1]))
	var st: Variant = d.get("stats", {})
	if typeof(st) != TYPE_DICTIONARY or (st as Dictionary).size() > 1000:
		return "stats is not an object"
	for k: Variant in st:
		if typeof(k) != TYPE_STRING or _int_in(st[k], 0, 9_000_000_000_000) == null:
			return "invalid counter"
		s.stats[k] = int(st[k])
	var gl: Variant = d.get("goals", null)
	if gl == null:
		Quests.grant_legacy(s) # a world from before the roadmap keeps every machine it could build
	elif typeof(gl) != TYPE_ARRAY:
		return "goals is not a list"
	else:
		for g: Variant in gl:
			if typeof(g) == TYPE_STRING and Quests.is_goal(g):
				s.goals[g] = true
	var hb: Variant = d.get("hotbar", Array(s.hotbar))
	if typeof(hb) != TYPE_ARRAY or not (hb as Array).size() in [9, 10]: # the tenth slot went in version 3
		return "hotbar has the wrong size"
	for i in s.hotbar.size():
		if typeof(hb[i]) != TYPE_STRING or (hb[i] != "" and not BuildingDB.is_placeable(hb[i])):
			return "unknown item in the hotbar"
		s.hotbar[i] = hb[i]
	return _read_v4(d, s)


## Fields added with save version 3 (v0.3.5).
static func _read_v4(d: Dictionary, s: GameSession) -> String:
	if d.has("slots"):
		var why: String = Inventory.validate_slots(d["slots"])
		if why != "":
			return why
		s.inventory = Inventory.from_slots(d["slots"])
	else:
		var why: String = Inventory.validate(d.get("inventory"))
		if why != "":
			return why
		s.inventory = Inventory.from_dict(d["inventory"], s.hotbar)
		Quests.grant_new_goals(s)
	var called: Variant = d.get("name", "World")
	if typeof(called) != TYPE_STRING:
		return "world name is not text"
	s.world_name = String(called).left(NAME_MAX)
	var ms: Variant = d.get("markers", [])
	if typeof(ms) != TYPE_ARRAY or (ms as Array).size() > MAX_MARKERS:
		return "markers is not a valid list"
	for m: Variant in ms:
		if typeof(m) != TYPE_DICTIONARY or typeof(m.get("name")) != TYPE_STRING or not _number(m.get("x"), POS_LIMIT) \
				or not _number(m.get("z"), POS_LIMIT) or _int_in(m.get("color"), 0, 5) == null:
			return "invalid marker"
		s.markers.append({"name": String(m["name"]).left(NAME_MAX), "x": float(m["x"]), "z": float(m["z"]), "color": int(m["color"])})
	var way: Variant = _int_in(d.get("waypoint", -1), -1, s.markers.size() - 1)
	if way == null:
		return "invalid waypoint"
	s.waypoint = way
	return ""


static func _number(v: Variant, limit: float) -> bool:
	return (typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT) and is_finite(float(v)) and absf(float(v)) <= limit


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
