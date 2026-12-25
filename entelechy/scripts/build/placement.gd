class_name Placement
extends RefCounted
## Where machines and workshop parts may stand, and why not.

var build: BuildManager = null
var session: GameSession = null
var chunks: ChunkManager = null
var rules: BuildParts = null


func _init(b: BuildManager) -> void:
	build = b
	session = b.session
	chunks = b.chunks
	rules = b.rules


static func _no(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}


func _stock(kind: String) -> Dictionary:
	if not session.is_creative() and session.inventory.count(kind) < 1:
		return _no("You have no %s (craft one)" % BuildingDB.display_name(kind))
	return {"ok": true, "reason": ""}


## The machine in this cell is an older version of the same thing: the new one takes over its place,
## its direction and all it holds.
func replaces(kind: String, cell: Vector2i) -> bool:
	if not BuildingDB.is_kind(kind) or not session.buildings.has(cell):
		return false
	var old: Dictionary = session.buildings[cell]
	if BuildingDB.digs(kind) and BuildingDB.digs(old["kind"]):
		return _not_better(kind, cell) == ""
	if Belts.better(kind, old["kind"]):
		return true
	return BuildingDB.like(kind) == old["kind"] and kind != old["kind"] \
		and BuildingDB.cells_of(cell, old) == BuildingDB.cells_of(cell, {"kind": kind, "rot": old["rot"]}) \
		and BuildingDB.INFO[kind].get("ports", []) == BuildingDB.INFO[old["kind"]].get("ports", [])


## Why this drill cannot take the place of the one that stands there; "" when it can.
func _not_better(kind: String, cell: Vector2i) -> String:
	var old: Dictionary = session.buildings[cell]
	var vein: String = RecipeDB.RECIPES[session.crusher_entry(cell)["recipe"]]["vein"]
	var name_: String = BuildingDB.display_name(kind).to_lower()
	if Drills.tier(old["kind"]) == 0 or Drills.tier(kind) <= Drills.tier(old["kind"]):
		return "The %s here is no lesser drill" % BuildingDB.display_name(old["kind"]).to_lower()
	if not RecipeDB.at(kind).any(func(id: String) -> bool: return RecipeDB.RECIPES[id]["vein"] == vein):
		return "A %s works ore-bearing ground, not a cleared deposit" % name_
	var size: int = BuildingDB.INFO[kind].get("covers", []).size() + 1
	if BuildingDB.cells_of(cell, old) != BuildingDB.cells_of(cell, {"kind": kind, "rot": old["rot"]}):
		return "A %s stands on %d cells, this one on %d. Take the old one away and place it anew" % [name_, size, BuildingDB.cells_of(cell, old).size()]
	if EraThree.el_of(kind).get("posts", []) != EraThree.el_of(old["kind"]).get("posts", []) and session.buildings.values().any(func(b: Dictionary) -> bool:
		return (b.get("links", []) as Array).any(func(l: Dictionary) -> bool: return is_same(b, old) or l["to"] == cell)):
		return "Take the cables off first: a %s has other posts" % name_
	return ""


## Placement rules of a machine; `free` skips the check of the player's stock (blueprints pay at once).
func machine(kind: String, cell: Vector2i, rot: int, free: bool = false) -> Dictionary:
	if not BuildingDB.is_kind(kind):
		return _no("Unknown machine")
	if rot < 0 or rot > 3:
		return _no("Bad rotation")
	if replaces(kind, cell):
		var need: int = BuildingDB.INFO[kind].get("base", 0)
		if rules.bears(BuildingDB.ground(cell), BuildingDB.storey_of(cell)) < need:
			return _no("Needs %s under every cell" % BuildParts.CLASSES[need])
		if free: # part of a plan: it is paid later, and there the direction matters
			return {"ok": true, "reason": ""} if int(session.buildings[cell]["rot"]) == rot else _no("The %s here points another way" % BuildingDB.display_name(session.buildings[cell]["kind"]).to_lower())
		if not session.is_creative() and session.inventory.count(kind) > 1 and not session.inventory.fits({session.buildings[cell]["kind"]: 1}): # the last one frees its own slot
			return _no("No room in your inventory for the old one")
		return _stock(kind)
	if BuildingDB.digs(kind) and session.buildings.has(cell) and BuildingDB.digs(session.buildings[cell]["kind"]):
		return _no(_not_better(kind, cell))
	if session.buildings.size() >= BuildingDB.MAX_BUILDINGS:
		return _no("Building limit reached")
	var cells: Array[Vector2i] = BuildingDB.cells_of(cell, {"kind": kind, "rot": rot})
	for c: Vector2i in cells:
		var why: String = _cell_problem(kind, c)
		if why != "":
			return _no(why)
		if absf(rules.base_y(c) - rules.base_y(cell)) > 0.001:
			return _no("The ground under it is not level (a foundation levels it)")
	var special: String = _special(kind, cell, rot, cells)
	if special != "":
		return _no(special)
	var y: float = rules.base_y(cell)
	for c: Vector2i in cells:
		for step: Vector2i in BuildingDB.DIRS:
			var next: Vector2i = session.covers.get(c + step, c + step)
			if session.buildings.has(next) and absf(rules.base_y(c + step) - y) > (Rails.STEP_MAX if Rails.is_track(kind) or Rails.is_track(session.buildings[next]["kind"]) else 0.001):
				return _no("Not level with the neighbouring machine")
	return _stock(kind) if not free else {"ok": true, "reason": ""}


func _cell_problem(kind: String, cell: Vector2i) -> String:
	var g: Vector2i = BuildingDB.ground(cell)
	var storey: int = BuildingDB.storey_of(cell)
	if maxi(absi(g.x), absi(g.y)) >= GameSession.COORD_LIMIT or storey < 0 or storey >= BuildParts.LEVELS:
		return "Too far out"
	if session.buildings.has(cell) or session.covers.has(cell):
		return "Cell is occupied"
	if build.wheel_cells.has(cell):
		return "A waterwheel turns here"
	if session.site_cells.has(Vector3i(g.x, g.y, BuildParts.SLOT_COUNT * storey)):
		return "Concrete is being cast here"
	if session.structures.has(Vector3i(g.x, g.y, BuildParts.SLOTS["step"] + BuildParts.SLOT_COUNT * storey)):
		return "Stairs are in the way"
	if not chunks.has_chunk(WorldGen.chunk_of(Vector3(g.x + 0.5, 0.0, g.y + 0.5))):
		return "Terrain not loaded here"
	if storey > 0:
		if rules._at(g, 0, storey).is_empty():
			return "Needs a floor on this storey"
		if (BuildingDB.turns(kind) or BuildingDB.INFO[kind].has("fire")) and not BuildingDB.MOVERS.has(kind) \
				and rules.bears(g, storey) < 1 and rules._at(g, BuildParts.SLOTS["mount"], storey).is_empty():
			return "Too heavy for a bare floor: put a machine floor mount here first"
	var base: int = BuildingDB.INFO[kind].get("base", 0)
	if rules.bears(g, storey) < base:
		return "Needs %s under every cell" % BuildParts.CLASSES[base]
	if storey > 0:
		return ""
	if kind == "tree_tap":
		return ""
	var digs: bool = BuildingDB.digs(kind)
	if kind != "drill" and chunks.gen.cell_relief(g) > BuildParts.MAX_RELIEF and not session.structures.has(Vector3i(g.x, g.y, 0)):
		return "Ground is too uneven (a foundation levels it)"
	if rules.base_y(cell) < chunks.gen.water_level():
		return "Under water"
	if chunks.blocks_cell(g, digs):
		return "Blocked by a tree, rock or bush"
	return ""


func _special(kind: String, cell: Vector2i, rot: int, cells: Array[Vector2i]) -> String:
	if BuildingDB.storey_of(cell) > 0 and (BuildingDB.like(kind) in ["waterwheel", "tree_tap", "water_intake"] or BuildingDB.digs(kind)):
		return "This one only works on the ground"
	if BuildingDB.digs(kind):
		var vein: String = vein_at(cell)
		if vein == "":
			return "Nothing to drill here. Stand it on coloured, ore-bearing ground, or on the place of a cleared rock or ore deposit."
		var f: Dictionary = Fields.at(chunks.gen, BuildingDB.ground(cell))
		if not f.is_empty() and Fields.within(f, chunks.depleted, Drills.depth(kind)) <= 0:
			return "This field holds nothing more that this drill can reach: %s" % Fields.stock(f, chunks.depleted)
		if not RecipeDB.at(kind).any(func(id: String) -> bool: return RecipeDB.RECIPES[id]["vein"] == vein):
			return "It cannot dig this. It breaks stone, limestone and gravel."
	match BuildingDB.like(kind):
		"waterwheel":
			return _wheel_problem(cell, rot)
		"tree_tap":
			if vein_id(cell, ["latex_tree"]) == "":
				return "A tap needs a living latex tree: aim at the trunk"
		"water_intake":
			if not beside_water(cell):
				return "It has to stand right at the edge of a lake or river"
		"inclined_conveyor":
			for c: Vector2i in cells:
				var g: Vector2i = BuildingDB.ground(c)
				if not rules._at(g, 0, BuildingDB.storey_of(c) + 1).is_empty():
					return "There is a floor above it: leave three cells of the next storey open"
			if BuildingDB.storey_of(cell) + 1 >= BuildParts.LEVELS:
				return "There is no storey above"
	return ""


func beside_water(cell: Vector2i) -> bool:
	for d: Vector2i in BuildingDB.DIRS:
		for n in [1, 2]:
			var p: Vector2 = Vector2(cell + d * n) + Vector2(0.5, 0.5)
			if chunks.gen.height(p.x, p.y) < chunks.gen.water_level() - 0.3:
				return true
	return false


func _wheel_problem(cell: Vector2i, rot: int) -> String:
	if chunks.gen.version < 3:
		return "This world was made before v0.3.0 and has no flowing rivers. Start a new world for water power."
	if absf(MechSim.wheel_flow(chunks.gen, cell, rot)) < BuildingDB.WHEEL_MIN_FLOW:
		return "The wheel (behind the shaft) must hang over flowing river water. Stand on the bank and turn it with R."
	var dir: Vector2i = BuildingDB.dir_of(rot)
	for i in [1, 2, 3]:
		if session.buildings.has(cell - dir * i) or build.wheel_cells.has(cell - dir * i):
			return "Something is in the way of the wheel"
	for c: Vector2i in session.buildings:
		if BuildingDB.like(session.buildings[c]["kind"]) == "waterwheel" and maxi(absi(c.x - cell.x), absi(c.y - cell.y)) < BuildingDB.WHEEL_SPACING:
			return "Too close to another waterwheel (%d m apart at least)" % BuildingDB.WHEEL_SPACING
	return ""


## Placement rules of a workshop part. With `y` its height is already known.
func part(kind: String, cell: Vector2i, rot: int, level: int, free: bool = false, y: Variant = null) -> Dictionary:
	if rot < 0 or rot > 3:
		return _no("Bad rotation")
	if maxi(absi(cell.x), absi(cell.y)) >= GameSession.COORD_LIMIT:
		return _no("Too far out")
	if session.structures.size() >= BuildParts.MAX_STRUCTURES:
		return _no("Building limit reached")
	if session.structures.has(BuildParts.key_of(kind, cell, rot, level)):
		return _no("There is already a part here")
	if session.site_cells.has(BuildParts.key_of(kind, cell, rot, level)):
		return _no("Concrete is being cast here")
	if not chunks.has_chunk(WorldGen.chunk_of(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))):
		return _no("Terrain not loaded here")
	if chunks.blocks_cell(cell):
		return _no("Blocked by a tree, rock or bush")
	if y == null:
		y = rules.stand(kind, cell, rot, level)
	if y is String:
		return _no(y)
	var slot: String = BuildingDB.STRUCTURES[kind]["slot"]
	if slot in ["floor", "step"]:
		if machine_on(cell, level) != null:
			return _no("A machine stands here")
		var below: Variant = machine_on(cell, level - 1)
		if slot == "floor" and below != null and session.buildings[below]["kind"] == "inclined_conveyor":
			return _no("An inclined conveyor comes up here")
	if float(y) < chunks.gen.water_level():
		return _no("Under water")
	return _stock(kind) if not free else {"ok": true, "reason": ""}


## Cell of the machine that stands on this cell and storey, or null.
func machine_on(ground: Vector2i, level: int) -> Variant:
	var c: Vector2i = BuildingDB.on_storey(ground, level)
	c = session.covers.get(c, c)
	return c if session.buildings.has(c) else null


## Why a part has to stay, "" when it may go.
func held_part(key: Vector3i) -> String:
	var cell: Vector2i = Vector2i(key.x, key.y)
	var level: int = key.z / BuildParts.SLOT_COUNT
	var slot: int = key.z % BuildParts.SLOT_COUNT
	if slot == 0 or slot == int(BuildParts.SLOTS["mount"]):
		return "A machine stands on it. Remove the machine first." if machine_on(cell, level) != null else ""
	if not BuildParts._carries(session.structures[key]["kind"]) or level + 1 >= BuildParts.LEVELS:
		return ""
	var far: int = BuildingDB.STRUCTURES[session.structures[key]["kind"]].get("reach", 1)
	for x in range(-far, far + 1):
		for z in range(-far, far + 1):
			var at: Vector2i = cell + Vector2i(x, z)
			if not rules._at(at, 0, level + 1).is_empty() and not _platform_held(at, level + 1, key):
				return "It is the last support of a floor with a machine on it"
	return ""


## False when a connected floor carries a machine and nothing but `without` holds it up.
func _platform_held(from: Vector2i, level: int, without: Vector3i) -> bool:
	var seen: Dictionary = {from: true}
	var open: Array[Vector2i] = [from]
	var loaded: bool = false
	while not open.is_empty():
		var c: Vector2i = open.pop_back()
		loaded = loaded or machine_on(c, level) != null
		if rules.support(c, level, without) != null:
			return true
		for d: Vector2i in BuildingDB.DIRS:
			if not seen.has(c + d) and not rules._at(c + d, 0, level).is_empty():
				seen[c + d] = true
				open.append(c + d)
	return not loaded


# ---------------------------------------------------------------- what lies under a machine

## Resource a drill reaches here: a field of ore, an open patch, or a cleared older deposit. "" for nothing.
func vein_at(cell: Vector2i) -> String:
	var f: Dictionary = Fields.at(chunks.gen, BuildingDB.ground(cell))
	if not f.is_empty():
		return f["kind"]
	var id: String = vein_id(cell, Array(Deposits.PATCHES))
	if id != "":
		return chunks.get_resource(id)["kind"]
	for r: Dictionary in _around(cell):
		if r["kind"] in ["rock", "ore"]:
			return r["kind"]
	return ""


## What a drill would stand on, for the hint while it is placed.
func ore_text(cell: Vector2i) -> String:
	var f: Dictionary = Fields.at(chunks.gen, BuildingDB.ground(cell))
	return "" if f.is_empty() else "%s: %s" % [Fields.title(f), Fields.stock(f, chunks.depleted)]


## Id of the field, or else of the nearest standing resource, of one of these kinds on this cell, "" for none.
func vein_id(cell: Vector2i, kinds: Array) -> String:
	var f: Dictionary = Fields.at(chunks.gen, BuildingDB.ground(cell), kinds[0]) if kinds.size() == 1 else Fields.at(chunks.gen, BuildingDB.ground(cell))
	if not f.is_empty() and kinds.has(f["kind"]):
		return f["id"]
	for r: Dictionary in _around(cell, 2.0):
		if kinds.has(r["kind"]) and int(chunks.depleted.get(r["id"], 1)) > 0:
			return r["id"]
	return ""


func _around(cell: Vector2i, reach: float = 1.2) -> Array:
	var at: Vector2 = Vector2(cell.x + 0.5, cell.y + 0.5)
	var seen: Dictionary = {}
	var out: Array = []
	for off: Vector2 in [Vector2(-reach, -reach), Vector2(reach, reach), Vector2(reach, -reach), Vector2(-reach, reach)]:
		var c: Vector2i = WorldGen.chunk_of(Vector3(at.x + off.x, 0.0, at.y + off.y))
		if seen.has(c):
			continue
		seen[c] = true
		for r: Dictionary in chunks.gen.chunk_resources(c):
			var d: float = Vector2(r["pos"].x, r["pos"].z).distance_to(at)
			if d < reach:
				out.append([d, r])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return out.map(func(a: Array) -> Dictionary: return a[1])
