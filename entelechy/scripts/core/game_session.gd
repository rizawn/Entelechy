class_name GameSession
extends RefCounted
## Everything that makes a world different from the pure seed: the player's edits.
## The terrain itself is regenerated from `world_seed`, never stored (ADR 001).

const MODE_SURVIVAL: String = "survival"
const MODE_CREATIVE: String = "creative"
const MODE_LAB: String = "laboratory"
const MODE_CHALLENGE: String = "challenge"
const MODE_CUSTOM: String = "custom"
const SEED_MAX: int = 999_999_999_999
const COORD_LIMIT: int = 1_000_000
const POS_LIMIT: float = 10_000_000.0
const CRUSHER_STATE_SIZE: int = 4
const NAME_MAX: int = 40
const MAX_MARKERS: int = 100
const MAX_FOUND: int = 4096
const MAX_EDITS: int = 200_000

var world_seed: int = 1
## Terrain recipe this world was made with (WorldGen.VERSION for new worlds).
var world_version: int = WorldGen.VERSION
var mode: String = MODE_SURVIVAL
var rules: Dictionary = WorldRules.usual() # differ from the usual in custom worlds only
var challenge: Dictionary = {} # {id, held, done} in a challenge, see Challenges
var inventory: Inventory = Inventory.new()
## Vector2i cell -> {kind: String, rot: int} plus, where they apply: on: bool (clutch, brake),
## gear: int (gearbox), link: Vector2i (belt), items (crates, movers; see Logistics), limit: int
## (crates), turn: int (splitter, merger), filter: String (sorter); what v0.3.6 added is in BuildingIo
var buildings: Dictionary = {}
## Further cells of machines larger than one cell -> the machine's own cell. Derived, not saved.
var covers: Dictionary = {}
## "cx:cz:index" -> remaining gather hits (0 = exhausted). Absent = untouched.
var depleted: Dictionary = {}
## Open patches (Deposits): {version, skip: [[chunk x, chunk z], ...], skip_2: the same for the second layer}.
var deposits: Dictionary = {"version": Deposits.VERSION, "skip": [], "skip_2": [], "skip_3": []}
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
## Ground the player reshaped, grid vertex -> height. The generator shares it.
var terrain: Dictionary = {}
## Concrete being made, first part key -> site, and part key -> site key. See Concrete.
var sites: Dictionary = {}
var site_cells: Dictionary = {}
## What moves on the rails, see Trains.
var trains: Array = []
var vehicles: Array = [] # see FleetUnit
## Lifetime counters that quests read, name -> int.
const COUNTERS: int = 20000 # kinds of them a save may hold; every item counts under several names
var stats: Dictionary = {}
## Where water and energy went, name -> litres or joules (PlantSim).
var ledger: Dictionary = {}
## Finished quest goals, goal id -> true.
var goals: Dictionary = {}
## Circuits, boards, chips and programs of the player, see Designs.
var designs: Dictionary = {}
## The library on the desk: ids of blueprints and designs that are marked, and of those opened last, newest first.
var shelf: Dictionary = {"fav": [], "recent": []}
## Creative worlds: what the nine hotbar slots build (item ids, "" = empty).
var hotbar: PackedStringArray = ["crank", "shaft", "gears", "load", "crusher", "", "", "", ""]
## Marked places on the map: [{name, x, z, color}], and the one that is followed (-1 for none).
var markers: Array = []
var found: Dictionary = {} # chunk -> true, chunks whose deposit is on the map
var waypoint: int = -1
var world_name: String = "World"
var dirty: bool = false
## Writes what electronics have in their heads into the buildings, see Electronics.
var keeper: Callable = Callable()


func make_gen() -> WorldGen:
	var gen: WorldGen = WorldGen.new(world_seed, world_version)
	for c: Array in deposits["skip"]:
		gen.no_deposits[Vector2i(c[0], c[1])] = true
	for c: Array in deposits["skip_2"]:
		gen.no_deposits_2[Vector2i(c[0], c[1])] = true
	for c: Array in deposits["skip_3"]:
		gen.no_fields[Vector2i(c[0], c[1])] = true
	gen.edits = terrain
	gen.level = mode == MODE_LAB
	gen.ore = rules["ore"]
	return gen


func is_creative() -> bool:
	return mode in [MODE_CREATIVE, MODE_LAB]


## `setup`: the rules of a custom world, or {"id": ...} of a challenge.
static func create_new(seed_value: int, mode_value: String, setup: Dictionary = {}) -> GameSession:
	var s: GameSession = GameSession.new()
	s.world_seed = clampi(seed_value, 0, SEED_MAX)
	s.mode = mode_value if WorldRules.NAMES.has(mode_value) else MODE_SURVIVAL
	s.dirty = true
	Designs.open(s)
	if s.mode == MODE_CUSTOM:
		var own: Variant = WorldRules.read(setup)
		s.rules = own if own != null else WorldRules.usual()
		WorldRules.know(s, int(s.rules["start"]))
	if s.mode == MODE_CHALLENGE:
		Challenges.open(s, setup.get("id", Challenges.LIST.keys()[0]))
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
		crushers[cell] = {"state": st, "recipe": RecipeDB.at(buildings[cell]["kind"])[0], "done": 0, "in": {}, "out": {}, "host": buildings[cell]}
		if BuildingDB.INFO[buildings[cell]["kind"]].has("orders"):
			crushers[cell]["left"] = 0
	return crushers[cell]


## Rebuilds `covers`. False when two machines share a cell.
func index_covers() -> bool:
	covers.clear()
	for c: Vector2i in buildings:
		if BuildingDB.INFO[buildings[c]["kind"]].has("covers"):
			for n: Vector2i in BuildingDB.cells_of(c, buildings[c]).slice(1):
				if buildings.has(n) or covers.has(n):
					return false
				covers[n] = c
	return true


## ---------------------------------------------------------------- serialisation

func to_payload() -> Dictionary:
	if keeper.is_valid():
		keeper.call()
	var blds: Array = []
	var cells: Array = buildings.keys()
	cells.sort()
	for c: Vector2i in cells:
		var b: Dictionary = buildings[c]
		var row: Dictionary = {"x": c.x, "z": c.y, "kind": b["kind"], "rot": b["rot"]}
		BuildingIo.write(b, row)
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
			var row: Dictionary = {"x": c.x, "z": c.y, "state": Array(e["state"]), "recipe": e["recipe"], "done": e["done"], "in": e["in"].duplicate(), "out": e["out"].duplicate(), "joule": e.get("joule", 0.0)}
			Orders.write(e, row)
			crs.append(row)
	return {
		"seed": world_seed,
		"world_version": world_version,
		"mode": mode,
		"rules": rules.duplicate(),
		"challenge": challenge.duplicate(),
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
		"ledger": ledger.duplicate(),
		"deposits": deposits.duplicate(true),
		"goals": goals.keys(),
		"hotbar": Array(hotbar),
		"markers": markers.duplicate(true),
		"found": found.keys().map(func(c: Vector2i) -> Array: return [c.x, c.y]),
		"waypoint": waypoint,
		"terrain": terrain.keys().map(func(v: Vector2i) -> Array: return [v.x, v.y, terrain[v]]),
		"sites": Concrete.write(self),
		"trains": TrainIo.write(self),
		"vehicles": FleetUnit.write(self),
		"designs": Designs.write(self),
		"shelf": shelf.duplicate(true),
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
	if typeof(mode_v) != TYPE_STRING or not WorldRules.NAMES.has(mode_v):
		return _bad("unknown game mode")
	s.mode = mode_v
	if s.mode == MODE_CUSTOM:
		var own_rules: Variant = WorldRules.read(d.get("rules", {}))
		if own_rules == null:
			return _bad("unknown rules")
		s.rules = own_rules
	if s.mode == MODE_CHALLENGE:
		var task: Variant = Challenges.read(d.get("challenge"))
		if task == null:
			return _bad("unknown challenge")
		s.challenge = task

	var own: String = Designs.read(d.get("designs"), s) # items in the world may come from them
	if own != "":
		return _bad(own)
	SheetDesigns.read_shelf(d.get("shelf"), s)
	Designs.find_lost(s, [d.get("buildings"), d.get("crushers"), d.get("inventory"), d.get("trains"), d.get("hotbar")])

	var bl: Variant = d.get("buildings")
	if typeof(bl) != TYPE_ARRAY:
		return _bad("buildings is not a list")
	if (bl as Array).size() > BuildingDB.MAX_BUILDINGS:
		return _bad("too many buildings")
	for entry: Variant in bl:
		if typeof(entry) != TYPE_DICTIONARY:
			return _bad("building entry is not an object")
		var e: Dictionary = entry
		var at: Variant = BuildingIo.cell([e.get("x"), e.get("z")])
		var rot: Variant = _int_in(e.get("rot"), 0, 3)
		var kind: Variant = e.get("kind")
		if at == null or rot == null:
			return _bad("building has invalid cell or rotation")
		if typeof(kind) != TYPE_STRING or not BuildingDB.is_kind(kind):
			return _bad("unknown building kind")
		var cell: Vector2i = at
		if s.buildings.has(cell):
			return _bad("two buildings share one cell")
		s.buildings[cell] = {"kind": kind, "rot": rot}
		var prop_err: String = BuildingIo.read(e, s.buildings[cell])
		if prop_err != "":
			return _bad(prop_err)
		if s.mode != MODE_LAB:
			s.buildings[cell].erase("fixture")
	for cell: Vector2i in s.buildings:
		if s.buildings[cell].has("link") and not s.buildings.has(s.buildings[cell]["link"]):
			return _bad("belt leads to a missing pulley")
		for l: Dictionary in s.buildings[cell].get("links", []):
			if not s.buildings.has(l["to"]):
				return _bad("cable or hose leads to a missing machine")
	if not s.index_covers():
		return _bad("two machines stand on one cell")

	var dep: Variant = d.get("depleted")
	if typeof(dep) != TYPE_DICTIONARY:
		return _bad("depleted is not an object")
	if (dep as Dictionary).size() > 200_000:
		return _bad("too many depleted entries")
	for key: Variant in dep:
		if typeof(key) != TYPE_STRING or not _valid_resource_id(key):
			return _bad("invalid resource id")
		var hits: Variant = _int_in(dep[key], 0, Fields.MOST if Fields.is_id(key) else 99)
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
		var ccell: Variant = BuildingIo.cell([ce.get("x"), ce.get("z")])
		if ccell == null:
			return _bad("crusher has invalid cell")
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
		var err: String = BuildingIo.read_work(ce, s.crusher_entry(ccell), s.buildings[ccell]["kind"])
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
	if typeof(st) != TYPE_DICTIONARY or (st as Dictionary).size() > COUNTERS:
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
		if typeof(hb[i]) != TYPE_STRING or (hb[i] != "" and not ItemDB.is_item(hb[i])):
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
	var fl: Variant = d.get("found", [])
	if typeof(fl) != TYPE_ARRAY or (fl as Array).size() > MAX_FOUND:
		return "found deposits are not a valid list"
	for c: Variant in fl:
		if BuildingIo.cell(c) == null:
			return "invalid found deposit"
		s.found[BuildingIo.cell(c)] = true
	var ms: Variant = d.get("markers", [])
	if typeof(ms) != TYPE_ARRAY or (ms as Array).size() > MAX_MARKERS:
		return "markers is not a valid list"
	for m: Variant in ms:
		if typeof(m) != TYPE_DICTIONARY or typeof(m.get("name")) != TYPE_STRING or not _number(m.get("x"), POS_LIMIT) \
				or not _number(m.get("z"), POS_LIMIT) or _int_in(m.get("color"), 0, 5) == null:
			return "invalid marker"
		s.markers.append({"name": String(m["name"]).left(NAME_MAX), "x": float(m["x"]), "z": float(m["z"]), "color": int(m["color"])})
	return _read_v5(d, s)


## Fields added with save version 4 (v0.3.6).
static func _read_v5(d: Dictionary, s: GameSession) -> String:
	var led: Variant = d.get("ledger", {})
	if typeof(led) != TYPE_DICTIONARY or (led as Dictionary).size() > 100:
		return "ledger is not an object"
	for k: Variant in led:
		if typeof(k) != TYPE_STRING or not _number(led[k], 1.0e15):
			return "invalid ledger entry"
		s.ledger[k] = float(led[k])
	if not d.has("deposits"): # a world from before v0.3.6
		s.deposits["skip"] = Deposits.touched(s)
		s.deposits["skip_2"] = s.deposits["skip"].duplicate(true)
		s.deposits["skip_3"] = s.deposits["skip"].duplicate(true)
	else:
		var dep: Variant = d["deposits"]
		if typeof(dep) != TYPE_DICTIONARY or _int_in(dep.get("version"), 1, Deposits.VERSION) == null or typeof(dep.get("skip")) != TYPE_ARRAY:
			return "invalid deposits"
		if not dep.has("skip_2"): # a world from before v0.4.0
			dep["skip_2"] = Deposits.touched(s)
		if not dep.has("skip_3"): # a world from before v1.0.1 keeps the patches it knows
			dep["skip_3"] = Deposits.touched(s)
		for list: String in ["skip", "skip_2", "skip_3"]:
			if typeof(dep[list]) != TYPE_ARRAY:
				return "invalid deposits"
			for c: Variant in dep[list]:
				if BuildingIo.cell(c) == null:
					return "invalid deposit chunk"
				(s.deposits[list] as Array).append([int(c[0]), int(c[1])])
	var way: Variant = _int_in(d.get("waypoint", -1), -1, s.markers.size() - 1)
	if way == null:
		return "invalid waypoint"
	s.waypoint = way
	var ground: Variant = d.get("terrain", [])
	if typeof(ground) != TYPE_ARRAY or (ground as Array).size() > MAX_EDITS:
		return "reshaped ground is not a valid list"
	for v: Variant in ground:
		if typeof(v) != TYPE_ARRAY or (v as Array).size() != 3 or BuildingIo.cell([v[0], v[1]]) == null or not _number(v[2], 1000.0):
			return "invalid ground height"
		s.terrain[Vector2i(int(v[0]), int(v[1]))] = float(v[2])
	var why: String = Concrete.read(d.get("sites", []), s)
	if why == "":
		why = TrainIo.read(d.get("trains", []), s)
	return why if why != "" else FleetUnit.read(d.get("vehicles", []), s)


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
