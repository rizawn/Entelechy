class_name Blueprints
extends RefCounted
## Plans of factories: what stands where and how it is set, never what it holds.
## A plan: {name, w, d, pieces: [{kind, x, z, level, rot, ...settings}]}, x and z from its corner.
## Settings of a piece: the plain ones in KEEP, recipe, and belt / links as indices of other pieces. "holds" names the
## design of a finished circuit board, "rack" those in a rack with the lines they are led to; they are put in when the
## world has such a design and the bag has a board of it. "fit" lists what is put into a machine when it is built.
## "cast": this concrete is what the works is for: its place is marked once the rest of the plan stands.

const FILE: String = "user://blueprints.json"
const SIDE_MAX: int = 48
const PIECES_MAX: int = 1200
const PLANS_MAX: int = 60
const FILE_MAX: int = 4_000_000
const KEEP: PackedStringArray = ["on", "gear", "limit", "turn", "filter", "drop", "reach", "gears", "set", "board", "bread", "text", "tag", "watch", "mode", "picks", "springs", "zone", "node", "peer", "stop"]


## The plan of everything that stands completely between two corners, or {why}.
static func capture(s: GameSession, a: Vector2i, b: Vector2i, name_: String) -> Dictionary:
	var lo: Vector2i = a.min(b)
	var size: Vector2i = a.max(b) - lo + Vector2i.ONE
	if maxi(size.x, size.y) > SIDE_MAX:
		return {"why": "At most %d by %d cells" % [SIDE_MAX, SIDE_MAX]}
	var area: Rect2i = Rect2i(lo, size)
	var pieces: Array = []
	for key: Vector3i in s.structures:
		if area.has_point(Vector2i(key.x, key.y)):
			var st: Dictionary = s.structures[key]
			pieces.append({"kind": st["kind"], "x": key.x - lo.x, "z": key.y - lo.y, "level": key.z / BuildParts.SLOT_COUNT, "rot": int(st["rot"])})
	var at: Dictionary = {} # machine cell -> piece number
	for cell: Vector2i in s.buildings:
		var m: Dictionary = s.buildings[cell]
		var inside: bool = BuildingDB.cells_of(cell, m).all(func(c: Vector2i) -> bool: return area.has_point(BuildingDB.ground(c)))
		if not inside or m["kind"] == "tree_tap":
			continue
		var g: Vector2i = BuildingDB.ground(cell)
		var p: Dictionary = {"kind": m["kind"], "x": g.x - lo.x, "z": g.y - lo.y, "level": BuildingDB.storey_of(cell), "rot": int(m["rot"])}
		for prop: String in KEEP:
			if m.has(prop):
				p[prop] = Board.copy(m[prop], true) if prop == "board" else ElWork.plan(m[prop]) if prop == "bread" else m[prop].duplicate(true) if m[prop] is Array or m[prop] is Dictionary else m[prop]
		if m.has("made"):
			p["holds"] = Designs.title(m["made"])
		if m.has("rack"):
			p["rack"] = (m["rack"] as Array).map(func(x: Variant) -> Array: return [] if x == null else [Designs.title(x["made"]), x["to"].duplicate()])
		if s.crushers.has(cell) and not BuildingDB.digs(m["kind"]):
			p["recipe"] = s.crushers[cell]["recipe"]
		var has: Array = _fitted(m)
		if not has.is_empty():
			p["fit"] = has
		at[cell] = pieces.size()
		pieces.append(p)
	if pieces.is_empty():
		return {"why": "Nothing stands there"}
	if pieces.size() > PIECES_MAX:
		return {"why": "Too much for one sheet: %d pieces, at most %d" % [pieces.size(), PIECES_MAX]}
	for cell: Vector2i in at: # belts and cables to something outside are left out
		var m: Dictionary = s.buildings[cell]
		if at.has(m.get("link")):
			pieces[at[cell]]["belt"] = at[m["link"]]
		var links: Array = (m.get("links", []) as Array).filter(func(l: Dictionary) -> bool: return at.has(l["to"]))
		if not links.is_empty():
			pieces[at[cell]]["links"] = links.map(func(l: Dictionary) -> Array: return [at[l["to"]], l["item"], int(l.get("a", 0)), int(l.get("b", 0))])
	return {"name": name_, "w": size.x, "d": size.y, "pieces": pieces}


## The plan turned by a quarter.
static func turned(plan: Dictionary) -> Dictionary:
	var out: Dictionary = plan.duplicate(true)
	out["w"] = plan["d"]
	out["d"] = plan["w"]
	for p: Dictionary in out["pieces"]:
		var x: int = p["x"]
		p["x"] = int(plan["d"]) - 1 - int(p["z"])
		p["z"] = x
		p["rot"] = (int(p["rot"]) + 1) % 4
	return out


static func cell_of(p: Dictionary, at: Vector2i) -> Vector2i:
	var c: Vector2i = at + Vector2i(p["x"], p["z"])
	return c if BuildingDB.is_structure(p["kind"]) else BuildingDB.on_storey(c, p["level"])


## Everything it takes to build it, with cables as long as they are in the plan.
static func cost(plan: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for p: Dictionary in plan["pieces"]:
		if p.get("cast", false):
			continue # its concrete is made there, not carried in
		if not p.get("stands", false):
			_own_cost(p, out)
		for l: Array in p.get("links", []):
			out[l[1]] = int(out.get(l[1], 0)) + Ports.link_length(cell_of(p, Vector2i.ZERO), cell_of(plan["pieces"][l[0]], Vector2i.ZERO))
	return out


static func _own_cost(p: Dictionary, out: Dictionary) -> Dictionary:
	for g: String in [p["kind"]] + Array(p.get("gears", [])) + Array(p.get("fit", [])):
		out[g] = int(out.get(g, 0)) + 1
	Board.contents(p, out)
	ElWork.contents(p, out)
	return out


## The plan at this corner with what is there already marked as standing, and without the cables that hang already.
## So a works too big for one bag is built in several rounds.
static func rest(s: GameSession, plan: Dictionary, at: Vector2i) -> Dictionary:
	var out: Array = []
	for p: Dictionary in plan["pieces"]:
		var cell: Vector2i = cell_of(p, at)
		var is_: Dictionary = s.structures.get(BuildParts.key_of(p["kind"], cell, p["rot"], p["level"]), {}) if BuildingDB.is_structure(p["kind"]) else s.buildings.get(cell, {})
		if is_.get("kind") == p["kind"] and (BuildingDB.is_structure(p["kind"]) or is_["rot"] == p["rot"]):
			p = p.merged({"stands": true}, true)
			if p.has("links"):
				p["links"] = (p["links"] as Array).filter(func(l: Array) -> bool:
					var to: Vector2i = cell_of(plan["pieces"][l[0]], at)
					return not (is_.get("links", []) as Array).any(func(h: Dictionary) -> bool: return h["to"] == to and h["item"] == l[1] and int(h.get("a", 0)) == l[2] and int(h.get("b", 0)) == l[3]))
		out.append(p)
	return plan.merged({"pieces": out}, true)


## Tries the plan at a corner without building anything: {ok, reason, order: [piece numbers in the
## order that works], y: {piece number: height}, stands: [piece numbers that need no building any more]}.
static func trial(build: BuildManager, plan: Dictionary, at: Vector2i) -> Dictionary:
	var s: GameSession = build.session
	var pieces: Array = rest(s, plan, at)["pieces"]
	var left: Array = range(pieces.size()).filter(func(n: int) -> bool: return not pieces[n].get("cast", false))
	var order: Array = []
	var heights: Dictionary = {}
	var reason: String = ""
	var had: Dictionary = {} # what a better machine of the plan takes the place of
	var moved: bool = true
	while moved and not left.is_empty(): # what stands on something else waits for it
		moved = false
		for n: int in left.duplicate():
			var p: Dictionary = pieces[n]
			var cell: Vector2i = cell_of(p, at)
			var part: bool = BuildingDB.is_structure(p["kind"])
			if p.get("stands", false): # cast before, built by hand, or in an earlier round
				heights[n] = float(s.structures[BuildParts.key_of(p["kind"], cell, p["rot"], p["level"])]["y"]) if part else build.base_y(cell)
				left.erase(n)
				moved = true
				continue
			var r: Dictionary = build.where.part(p["kind"], cell, p["rot"], p["level"], true) if part else build.where.machine(p["kind"], cell, p["rot"], true)
			if not r["ok"]:
				reason = "%s: %s" % [BuildingDB.display_name(p["kind"]), r["reason"]]
				continue
			if part:
				var key: Vector3i = BuildParts.key_of(p["kind"], cell, p["rot"], p["level"])
				heights[n] = float(build.rules.stand(p["kind"], cell, p["rot"], p["level"]))
				s.structures[key] = {"kind": p["kind"], "rot": p["rot"], "y": heights[n]}
				build.rules.index(key)
			else:
				heights[n] = build.base_y(cell)
				if s.buildings.has(cell):
					had[cell] = s.buildings[cell]
				s.buildings[cell] = {"kind": p["kind"], "rot": p["rot"]}
				for c: Vector2i in BuildingDB.cells_of(cell, p).slice(1): # one machine more, not the whole world again
					s.covers[c] = cell
			order.append(n)
			left.erase(n)
			moved = true
	if left.is_empty():
		reason = _link_problem(s, pieces, at)
	for n: int in order:
		var cell: Vector2i = cell_of(pieces[n], at)
		if BuildingDB.is_structure(pieces[n]["kind"]):
			var key: Vector3i = BuildParts.key_of(pieces[n]["kind"], cell, pieces[n]["rot"], pieces[n]["level"])
			s.structures.erase(key)
			build.rules.unindex(key)
		else:
			s.buildings.erase(cell)
	s.buildings.merge(had)
	s.index_covers()
	return {"ok": reason == "", "reason": reason, "order": order, "y": heights, "stands": range(pieces.size()).filter(func(n: int) -> bool: return pieces[n].get("stands", false))}


static func _link_problem(s: GameSession, pieces: Array, at: Vector2i) -> String:
	for p: Dictionary in pieces:
		var why: String = ""
		if p.has("belt"):
			why = MechNetwork.belt_problem(s.buildings, cell_of(p, at), cell_of(pieces[p["belt"]], at))
		for l: Array in p.get("links", []):
			why = why if why != "" else Ports.link_problem(s.buildings, cell_of(p, at), cell_of(pieces[l[0]], at), l[1])
		if why != "":
			return "%s: %s" % [BuildingDB.display_name(p["kind"]), why]
	return ""


## Builds all of it or nothing, paid from the bag. With `part` as much of it as the bag pays for, the rest another time.
## {ok, reason, built: [cell or part key, kind], waits: so many pieces and cables are still to come,
## boards: {name of a finished board that was not in the bag: how many are still to be put in}}
static func build_all(build: BuildManager, plan: Dictionary, at: Vector2i, part: bool = false) -> Dictionary:
	var s: GameSession = build.session
	plan = rest(s, plan, at)
	for p: Dictionary in plan["pieces"]:
		if not Quests.unlocked(s, p["kind"]):
			return {"ok": false, "reason": "%s comes later" % BuildingDB.display_name(p["kind"])}
	var need: Dictionary = missing(s, plan)
	if not need.is_empty() and not part:
		return {"ok": false, "reason": "Missing %s" % ItemDB.cost_text(need)}
	var t: Dictionary = trial(build, plan, at)
	if not s.is_creative(): # concrete is not carried around: it is marked, cast, and the rest built on it
		var cast: Dictionary = Concrete.from_plan(build, plan, at, false)
		if int(cast["marked"]) > 0:
			return {"ok": false, "reason": "Marked %d concrete site%s of this plan. Cast them, then place the plan here again for the rest." % [cast["marked"], "" if cast["marked"] == 1 else "s"]}
	if not t["ok"]:
		return t
	var built: Array = []
	var boards: Dictionary = {}
	var waits: int = 0
	var bare: Dictionary = {} # cells whose floor is still to come: nothing may stand there before it
	var storey: int = build.level
	for n: int in t["order"]:
		var p: Dictionary = plan["pieces"][n]
		var cell: Vector2i = cell_of(p, at)
		var on: Array = [cell] if BuildingDB.is_structure(p["kind"]) else BuildingDB.cells_of(cell, p)
		if not need.is_empty() and (not _pays(s, _own_cost(p, {})) or on.any(func(c: Vector2i) -> bool: return bare.has([BuildingDB.ground(c), p["level"]]))):
			waits += 1
			if BuildingDB.is_structure(p["kind"]):
				bare[[cell, p["level"]]] = true
			continue
		build.level = p["level"]
		var r: Dictionary = build.place(p["kind"], cell, p["rot"])
		if not r["ok"] and waits > 0: # it stands on something that is still to come
			waits += 1
			continue
		if not r["ok"]: # cannot happen after the trial; give everything back all the same
			while not built.is_empty():
				var back: Array = built.pop_back()
				@warning_ignore("standalone_ternary")
				build.remove_part(back[0]) if back[0] is Vector3i else build.remove(back[0])
			build.level = storey
			return r
		built.append([BuildParts.key_of(p["kind"], cell, p["rot"], p["level"]) if BuildingDB.is_structure(p["kind"]) else cell, p["kind"]])
		if not BuildingDB.is_structure(p["kind"]):
			for name_: String in _set_up(build, p, at):
				boards[name_] = int(boards.get(name_, 0)) + 1
	build.level = storey
	var laid: int = 0
	for p: Dictionary in plan["pieces"]:
		if not BuildingDB.is_structure(p["kind"]) and s.buildings.has(cell_of(p, at)):
			var hang: Array = _join(build, plan["pieces"], p, at)
			laid += hang[0]
			waits += hang[1]
	if built.is_empty() and laid == 0 and not (plan["pieces"] as Array).is_empty():
		return {"ok": false, "reason": "Missing %s" % ItemDB.cost_text(need) if not need.is_empty() else "It stands here already"}
	if waits == 0:
		Concrete.from_plan(build, plan, at, true)
	s.dirty = true
	return {"ok": true, "reason": "", "built": built, "waits": waits, "boards": boards}


static func _pays(s: GameSession, need: Dictionary) -> bool:
	return s.is_creative() or need.keys().all(func(id: String) -> bool: return s.inventory.count(id) >= int(need[id]))


## Belt and cables of one machine to whatever of the plan stands already: [so many hung, so many still to come].
static func _join(build: BuildManager, pieces: Array, p: Dictionary, at: Vector2i) -> Array:
	var s: GameSession = build.session
	var cell: Vector2i = cell_of(p, at)
	if p.has("belt") and s.buildings.has(cell_of(pieces[p["belt"]], at)) and not s.buildings[cell].has("link"):
		build.configure(cell, "link", cell_of(pieces[p["belt"]], at))
	var new: Array = []
	for l: Array in p.get("links", []):
		var to: Vector2i = cell_of(pieces[l[0]], at)
		var n: int = Ports.link_length(cell, to)
		if s.buildings.has(to) and _pays(s, {l[1]: n}):
			_pay(s, l[1], n)
			new.append(PlantUse._new_link(to, l[1], n, l[2], l[3]))
	if not new.is_empty():
		build.configure(cell, "links", (s.buildings[cell].get("links", []) as Array) + new)
	return [new.size(), (p.get("links", []) as Array).size() - new.size()]


## Sets a new machine as the plan has it. Returns the names of the boards that the bag did not have for it.
static func _set_up(build: BuildManager, p: Dictionary, at: Vector2i) -> Array[String]:
	var lacks: Array[String] = []
	var s: GameSession = build.session
	var cell: Vector2i = cell_of(p, at)
	for prop: String in KEEP:
		if p.has(prop):
			build.configure(cell, prop, p[prop].duplicate(true) if p[prop] is Array or p[prop] is Dictionary else p[prop])
	if p["kind"] == "computer" and p.has("text"):
		s.buildings[cell]["cpu"] = ElExamples.compiled(p["text"])
	for g: String in p.get("gears", []):
		_pay(s, g, 1)
	for g: String in p.get("fit", []):
		_pay(s, g, 1)
		_fit(s, cell, g)
	var board: Dictionary = {}
	Board.contents(p, board)
	ElWork.contents(p, board)
	for id: String in board:
		_pay(s, id, board[id])
	if p.has("holds"):
		if _named(s, p["holds"], func(item: String) -> String: return ElWork.lay_board(s, s.buildings[cell], item)):
			build.configure(cell, "lab", null)
		else:
			lacks.append(p["holds"])
	var rack: Array = p.get("rack", [])
	for i in rack.size():
		if (rack[i] as Array).is_empty():
			continue
		if _named(s, rack[i][0], func(item: String) -> String: return ElRack.put(s, s.buildings[cell], i, item)):
			s.buildings[cell]["rack"][i]["to"] = (rack[i][1] as Array).duplicate()
			build.configure(cell, "lab", null)
		else:
			lacks.append(rack[i][0])
	if p.has("recipe") and Quests.unlocked_recipe(s, p["recipe"]):
		Processing.set_recipe(s, cell, p["recipe"])
	if p.has("makes"):
		_give_order(s, cell, p["makes"][0], p["makes"][1])
	return lacks


## What may be put into a machine together with building it.
static func fits(kind: String, id: String) -> bool:
	var info: Dictionary = BuildingDB.INFO.get(kind, {})
	if info.get("fit", "") == id:
		return id != ""
	if info.has("robot") or kind == "tool_rack":
		return RobotText.TOOLS.has(id)
	if kind == "computer":
		return ElComputer.SLOTS.has(id)
	if kind in ["cnc_lathe", "cnc_mill"]:
		return id == "cutting_fluid" or CncText.TOOLS.has(id) and id != ("end_mill" if kind == "cnc_lathe" else "turning_tool")
	return id == "plc_memory" and kind == "plc_cpu" or id == "hydraulic_oil" and info.has("oil_l") or id == "guided_vehicle" and kind == "agv_stop"


static func _fitted(m: Dictionary) -> Array:
	if m.get("fit", false):
		return [BuildingDB.INFO[m["kind"]]["fit"]]
	if m.get("robot", {}).get("tool", "") != "":
		return [m["robot"]["tool"]]
	if m.get("memory", false) and m["kind"] == "plc_cpu":
		return ["plc_memory"]
	if m.has("slots"):
		var chips: Array = []
		for id: String in m["slots"]:
			for _i in int(m["slots"][id]):
				chips.append(id)
		return chips
	return (m.get("bits", {}) as Dictionary).keys().filter(func(id: String) -> bool: return fits(m["kind"], id))


static func _fit(s: GameSession, cell: Vector2i, id: String) -> void:
	var b: Dictionary = s.buildings[cell]
	if BuildingDB.INFO[b["kind"]].get("fit", "") == id:
		b["fit"] = true
	elif b["kind"] == "tool_rack":
		Processing._change(Logistics.crate_items(b), id, 1)
	elif RobotText.TOOLS.has(id):
		b["robot"] = RobotCore.fresh(BuildingDB.INFO[b["kind"]]["robot"]).merged({"tool": id}, true)
	elif id == "cutting_fluid":
		b["cool"] = ToolUnit.CAN
	elif id == "hydraulic_oil":
		b["oil"] = minf(float(b.get("oil", 0.0)) + FluidNet.CAN_L, float(BuildingDB.INFO[b["kind"]]["oil_l"]))
	elif id == "plc_memory":
		b["memory"] = true
	elif id == "guided_vehicle":
		FleetUnit.put(s, cell)
	elif ElComputer.SLOTS.has(id):
		var in_it: Dictionary = b.get_or_add("slots", {})
		in_it[id] = mini(int(in_it.get(id, 0)) + 1, ElComputer.SLOTS[id])
	else:
		b.get_or_add("bits", {})[id] = 0.0


## Lays a finished board of this name with `lay` (item -> "" or why not). Two designs may have one name.
static func _named(s: GameSession, name_: String, lay: Callable) -> bool:
	for id: String in s.designs:
		if s.designs[id]["name"] == name_ and s.designs[id].get("ok", false) and (s.is_creative() or s.inventory.count("board_" + id) > 0) and lay.call("board_" + id) == "":
			return true
	return false


## Sets a board machine to the released design of this name. One that works by the order gets an order for so many.
static func _give_order(s: GameSession, cell: Vector2i, name_: String, many: int) -> void:
	var kind: String = s.buildings[cell]["kind"]
	if kind == "measuring_station":
		for id: String in s.designs:
			if s.designs[id]["name"] == name_ and ItemDB.is_item("part_" + id):
				s.buildings[cell]["filter"] = "part_" + id
				return
		return
	for id: String in s.designs:
		if s.designs[id]["name"] == name_ and (s.designs[id].get("ok", false) or s.designs[id].get("kind", "") == "plan"):
			var recipe: String = ("machine_" if kind == "machine_bench" else "part_" if JobBook.AT.values().has(kind) else step_for(kind)) + id
			if not RecipeDB.at(kind).has(recipe) or not Quests.unlocked_recipe(s, recipe):
				continue
			if Orders.takes(kind):
				Orders.add(s, cell, recipe, many)
			else:
				Processing.set_recipe(s, cell, recipe)
			return


## What a machine makes of a board design: "etched_", "make_" ..., "" for none.
static func step_for(kind: String) -> String:
	return "make_" if Orders.takes(kind) else str(Designs.MAKERS.find_key(kind)) if Designs.MAKERS.values().has(kind) else ""


## Whether a machine can be set to a design at all: boards, jobs of a machine tool, machines of one's own.
static func by_design(kind: String) -> bool:
	return step_for(kind) != "" or kind in ["machine_bench", "measuring_station"] or JobBook.AT.values().has(kind)


static func _pay(s: GameSession, item: String, n: int) -> void:
	if not s.is_creative():
		s.inventory.remove(item, n)


static func missing(s: GameSession, plan: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var need: Dictionary = cost(plan) if not s.is_creative() else {}
	for id: String in need:
		if s.inventory.count(id) < int(need[id]) and not Concrete.is_cast(id): # cast on the spot, see build_all
			out[id] = int(need[id]) - s.inventory.count(id)
	return out


# ------------------------------------------------------------------ the library on disk

static func save_all(plans: Array, path: String = FILE) -> bool:
	var f: FileAccess = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"entelechy_blueprints": 1, "plans": plans}))
	f.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path)) == OK


## Reads the library. Plans that are not valid are left out, never run or repaired.
static func load_all(path: String = FILE) -> Array:
	if not FileAccess.file_exists(path) or FileAccess.get_file_as_bytes(path).size() > FILE_MAX:
		return []
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or typeof(json.data) != TYPE_DICTIONARY or typeof(json.data.get("plans")) != TYPE_ARRAY:
		return []
	return (json.data["plans"] as Array).map(func(p: Variant) -> Dictionary: return read(p)).filter(func(p: Dictionary) -> bool: return not p.is_empty()).slice(0, PLANS_MAX)


## A plan from untrusted data, {} when anything in it is wrong.
static func read(v: Variant, side: int = SIDE_MAX) -> Dictionary:
	if typeof(v) != TYPE_DICTIONARY or typeof(v.get("name")) != TYPE_STRING or typeof(v.get("pieces")) != TYPE_ARRAY:
		return {}
	var out: Dictionary = {"name": clean_name(v["name"]), "w": GameSession._int_in(v.get("w"), 1, side), "d": GameSession._int_in(v.get("d"), 1, side), "pieces": []}
	var count: int = (v["pieces"] as Array).size()
	if out["w"] == null or out["d"] == null or count < 1 or count > PIECES_MAX:
		return {}
	for e: Variant in v["pieces"]:
		if typeof(e) != TYPE_DICTIONARY or typeof(e.get("kind")) != TYPE_STRING or not BuildingDB.is_placeable(e["kind"]) or e["kind"] == "tree_tap":
			return {}
		var p: Dictionary = {"kind": String(e["kind"]), "x": GameSession._int_in(e.get("x"), 0, int(out["w"]) - 1), "z": GameSession._int_in(e.get("z"), 0, int(out["d"]) - 1),
			"level": GameSession._int_in(e.get("level"), 0, BuildParts.LEVELS - 1), "rot": GameSession._int_in(e.get("rot"), 0, 3)}
		if p.values().has(null):
			return {}
		if e.get("cast") == true and Concrete.is_cast(p["kind"]):
			p["cast"] = true
		if not BuildingDB.is_structure(p["kind"]) and not _read_settings(e, p, count):
			return {}
		(out["pieces"] as Array).append(p)
	for p: Dictionary in out["pieces"]: # belts and cables end at machines
		for n: int in ([p["belt"]] if p.has("belt") else []) + (p.get("links", []) as Array).map(func(l: Array) -> int: return l[0]):
			if BuildingDB.is_structure(out["pieces"][n]["kind"]):
				return {}
	return out


static func _read_settings(e: Dictionary, p: Dictionary, count: int) -> bool:
	var probe: Dictionary = {"kind": p["kind"]}
	var plain: Dictionary = {}
	for prop: String in KEEP:
		if e.has(prop):
			plain[prop] = e[prop]
	if BuildingIo.read(plain, probe) != "":
		return false
	p.merge(probe)
	if e.get("holds") is String and p["kind"] == "electronics_housing":
		p["holds"] = Designs.clean(e["holds"])
	if e.has("makes"):
		var m: Variant = e["makes"]
		if not by_design(p["kind"]) or not m is Array or (m as Array).size() != 2 or not m[0] is String or GameSession._int_in(m[1], 1, Orders.MOST) == null:
			return false
		p["makes"] = [Designs.clean(m[0]), int(m[1])]
	if e.has("rack"):
		if not BuildingDB.INFO[p["kind"]].has("rack") or not e["rack"] is Array or (e["rack"] as Array).size() != EraFive.RACK:
			return false
		p["rack"] = []
		for x: Variant in e["rack"]:
			if not x is Array or not (x as Array).is_empty() and ((x as Array).size() != 2 or not x[0] is String or not x[1] is Array or (x[1] as Array).size() != ElRack.LINES):
				return false
			var to: Array = [] if (x as Array).is_empty() else (x[1] as Array).map(func(l: Variant) -> Variant: return GameSession._int_in(l, 0, ElRack.LINES))
			if to.has(null):
				return false
			(p["rack"] as Array).append([] if to.is_empty() else [Designs.clean(x[0]), to])
	if e.has("fit"):
		if not e["fit"] is Array or (e["fit"] as Array).size() > 20 or not (e["fit"] as Array).all(func(id: Variant) -> bool: return id is String and fits(p["kind"], id)):
			return false
		p["fit"] = (e["fit"] as Array).duplicate()
	if e.has("recipe"):
		if typeof(e["recipe"]) != TYPE_STRING or not BuildingDB.is_station(p["kind"]) or not RecipeDB.at(p["kind"]).has(e["recipe"]):
			return false
		p["recipe"] = String(e["recipe"])
	if e.has("belt"):
		p["belt"] = GameSession._int_in(e["belt"], 0, count - 1)
		if p["belt"] == null or BuildingDB.like(p["kind"]) != "pulley":
			return false
	if e.has("links"):
		if typeof(e["links"]) != TYPE_ARRAY or (e["links"] as Array).size() > Ports.links_max(p["kind"]):
			return false
		p["links"] = []
		for l: Variant in e["links"]:
			if typeof(l) != TYPE_ARRAY or not (l as Array).size() in [2, 4] or GameSession._int_in(l[0], 0, count - 1) == null or typeof(l[1]) != TYPE_STRING or not BuildingDB.LINKS.has(l[1]):
				return false
			var ways: Array = [GameSession._int_in(l[2], 0, 63), GameSession._int_in(l[3], 0, 63)] if (l as Array).size() == 4 else [0, 0] # plans of 0.4.0 know no posts
			if ways.has(null):
				return false
			(p["links"] as Array).append([int(l[0]), String(l[1])] + ways)
	return true


static func clean_name(text: String) -> String:
	var t: String = text.strip_edges().replace("\n", " ").left(GameSession.NAME_MAX)
	return t if t != "" else "Plan"
