class_name Concrete
extends RefCounted
## Casting concrete on the spot: mark, formwork, rebar, pour, smooth, cure, strip.
##
## A site lies in session.sites under the key of its first part:
##   {kind, rot, level, cells: [Vector2i], y: [height per cell], form: bool, bars: cages laid,
##    poured: pieces of wet concrete, smooth: bool, left: seconds of curing left}
## Until the formwork comes off it is no part of the building. Then every cell becomes one
## (session.structures), and the formwork goes back into the bag.

const SIDE_MAX: int = 20
const HAND_PLAN: int = 25 # cells that can be marked without survey markers
## Seconds of curing by cells of a slab half a metre deep; between the points in a straight line.
const CURE: Array = [[1, 5.0], [2, 10.0], [4, 15.0], [6, 20.0], [9, 25.0], [16, 35.0], [25, 45.0], [64, 75.0], [100, 100.0], [225, 150.0], [400, 180.0]]
const CURE_MIN: float = 5.0
const CURE_MAX: float = 180.0


static func is_cast(kind: String) -> bool:
	return BuildingDB.is_structure(kind) and BuildingDB.STRUCTURES[kind].has("cast")


static func kinds() -> Array:
	return BuildingDB.STRUCTURES.keys().filter(is_cast)


static func wet_of(kind: String) -> int:
	return int(RecipeDB.RECIPES[kind]["in"]["wet_concrete"])


static func bars_of(kind: String) -> int:
	return int(RecipeDB.RECIPES[kind]["in"].get("rebar_cage", 0))


## What breaking a cast part up leaves.
static func rubble(kind: String) -> Dictionary:
	var out: Dictionary = {"gravel": wet_of(kind)}
	if bars_of(kind) > 0:
		out["steel_scrap"] = 1
	return out


## Seconds that `cells` cells of a kind need: more volume, longer.
static func cure_time(kind: String, cells: int) -> float:
	var n: float = cells * float(BuildingDB.STRUCTURES[kind]["cast"]["deep"]) / 0.5
	for i in range(1, CURE.size()):
		if n <= float(CURE[i][0]):
			return clampf(remap(n, CURE[i - 1][0], CURE[i][0], CURE[i - 1][1], CURE[i][1]), CURE_MIN, CURE_MAX)
	return CURE_MAX


## Formwork that holds these cells: panels along every open side, corners, and supports under
## what hangs or stands high.
static func formwork(kind: String, cells: Array, level: int) -> Dictionary:
	var over: String = BuildingDB.STRUCTURES[kind]["cast"]["over"]
	var deep: float = BuildingDB.STRUCTURES[kind]["cast"]["deep"]
	if over == "piece":
		return {"formwork_panel": 2, "formwork_corner": 2, "formwork_support": 1}
	if over == "line":
		return {"formwork_panel": cells.size() * 2, "formwork_corner": 2, "formwork_support": ceili(cells.size() / 2.0)}
	var sides: int = 0
	for c: Vector2i in cells:
		for d: Vector2i in BuildingDB.DIRS:
			sides += 0 if cells.has(c + d) else 1
	var out: Dictionary = {"formwork_panel": sides, "formwork_corner": 4}
	if level > 0 or deep >= 1.0:
		out["formwork_support"] = ceili(cells.size() / 4.0)
	return out


## Everything a site takes: {wet_concrete, rebar_cage, panels, corners, supports}.
static func needs(kind: String, cells: Array, level: int) -> Dictionary:
	var out: Dictionary = {"wet_concrete": wet_of(kind) * cells.size()}
	if bars_of(kind) > 0:
		out["rebar_cage"] = bars_of(kind) * cells.size()
	out.merge(formwork(kind, cells, level))
	return out


## What two marked corners make of a kind: {ok, reason, cells, rot, y}.
static func outline(build: BuildManager, kind: String, a: Vector2i, b: Vector2i, rot: int, level: int) -> Dictionary:
	var over: String = BuildingDB.STRUCTURES[kind]["cast"]["over"]
	var cells: Array[Vector2i] = []
	if over == "line":
		var along_x: bool = absi(a.x - b.x) >= absi(a.y - b.y) if a != b else rot % 2 == 1
		b = Vector2i(b.x, a.y) if along_x else Vector2i(a.x, b.y)
		rot = rot if (rot % 2 == 1) == along_x else (rot + 1) % 4 # a wall runs along its own side
	elif over == "piece":
		a = b
	var lo: Vector2i = a.min(b)
	var hi: Vector2i = a.max(b)
	if hi.x - lo.x >= SIDE_MAX or hi.y - lo.y >= SIDE_MAX:
		return {"ok": false, "reason": "At most %d by %d cells in one pour" % [SIDE_MAX, SIDE_MAX], "cells": [lo], "rot": rot, "y": []}
	for z in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			cells.append(Vector2i(x, z))
	return fit(build, kind, cells, rot, level)


## The heights at which these cells would be cast, or what is in the way.
static func fit(build: BuildManager, kind: String, cells: Array[Vector2i], rot: int, level: int) -> Dictionary:
	var out: Dictionary = {"ok": false, "reason": "", "cells": cells, "rot": rot, "y": []}
	var s: GameSession = build.session
	var wide: bool = BuildingDB.STRUCTURES[kind]["slot"] == "floor" and (level > 0 or BuildParts.levels(kind))
	var one: Variant = build.rules.stand_wide(kind, cells, level) if wide else null
	if s.structures.size() + s.site_cells.size() + cells.size() > BuildParts.MAX_STRUCTURES:
		out["reason"] = "Building limit reached"
		return out
	for c: Vector2i in cells:
		var y: Variant = one if wide else build.rules.stand(kind, c, rot, level)
		if y is String:
			out["reason"] = y
			return out
		var r: Dictionary = build.where.part(kind, c, rot, level, true, y)
		if not r["ok"]:
			out["reason"] = r["reason"]
			return out
		(out["y"] as Array).append(float(y))
	out["ok"] = true
	return out


## Marks a site. `plan` comes from outline() or fit().
static func mark(s: GameSession, kind: String, plan: Dictionary, level: int) -> Vector3i:
	var cells: Array = plan["cells"]
	var key: Vector3i = BuildParts.key_of(kind, cells[0], plan["rot"], level)
	s.sites[key] = {"kind": kind, "rot": plan["rot"], "level": level, "cells": cells, "y": plan["y"], "form": false, "bars": 0, "poured": 0, "smooth": false, "left": 0.0}
	index(s, key)
	s.dirty = true
	return key


static func index(s: GameSession, key: Vector3i) -> void:
	var t: Dictionary = s.sites[key]
	for c: Vector2i in t["cells"]:
		s.site_cells[BuildParts.key_of(t["kind"], c, t["rot"], t["level"])] = key


static func _forget(s: GameSession, key: Vector3i) -> void:
	s.sites.erase(key)
	for k: Vector3i in s.site_cells.keys():
		if s.site_cells[k] == key:
			s.site_cells.erase(k)
	s.dirty = true


static func wet_needed(t: Dictionary) -> int:
	return wet_of(t["kind"]) * (t["cells"] as Array).size()


static func bars_needed(t: Dictionary) -> int:
	return bars_of(t["kind"]) * (t["cells"] as Array).size()


## Where the work stands: planned, formwork, partly, poured, curing or cured.
static func state(t: Dictionary) -> String:
	if not t["form"]:
		return "planned"
	if int(t["poured"]) < wet_needed(t):
		return "formwork" if int(t["poured"]) == 0 else "partly"
	if not t["smooth"]:
		return "poured"
	return "curing" if float(t["left"]) > 0.0 else "cured"


## The tool that gives the surface.
static func finisher(kind: String) -> String:
	return "concrete_float" if BuildingDB.STRUCTURES[kind]["slot"] == "floor" else "trowel"


static func set_formwork(t: Dictionary) -> void:
	t["form"] = true


## Lays cages. Returns how many were taken.
static func lay(t: Dictionary, n: int) -> int:
	if not t["form"] or int(t["poured"]) > 0:
		return 0
	n = mini(n, bars_needed(t) - int(t["bars"]))
	t["bars"] = int(t["bars"]) + n
	return n


## Pours wet concrete. Returns how much found room: nothing before the formwork and all rebar are in.
static func pour(t: Dictionary, n: int) -> int:
	n = mini(n, room(t))
	t["poured"] = int(t["poured"]) + n
	return n


static func room(t: Dictionary) -> int:
	return wet_needed(t) - int(t["poured"]) if t["form"] and int(t["bars"]) >= bars_needed(t) else 0


## The same from a belt or arm that ends over a site; with n = 0 it only tells the room.
static func pour_at(s: GameSession, cell: Vector2i, n: int) -> int:
	if s.site_cells.is_empty():
		return 0
	var g: Vector2i = BuildingDB.ground(cell)
	for slot in BuildParts.SLOT_COUNT:
		var key: Variant = s.site_cells.get(Vector3i(g.x, g.y, slot + BuildParts.SLOT_COUNT * BuildingDB.storey_of(cell)))
		if key != null and room(s.sites[key]) > 0:
			s.dirty = true
			return pour(s.sites[key], n) if n > 0 else room(s.sites[key])
	return 0


static func smooth(t: Dictionary) -> void:
	t["smooth"] = true
	t["left"] = cure_time(t["kind"], (t["cells"] as Array).size())


## Concrete cures while the world runs, near or far. Returns what has finished, in words.
static func tick(s: GameSession, delta: float) -> PackedStringArray:
	var out: PackedStringArray = []
	for key: Vector3i in s.sites:
		var t: Dictionary = s.sites[key]
		if state(t) == "curing":
			t["left"] = maxf(float(t["left"]) - delta, 0.0)
			s.dirty = true
			if float(t["left"]) == 0.0:
				out.append("%s has cured. Take the formwork off with a crowbar." % BuildingDB.display_name(t["kind"]))
	return out


## Takes the formwork off a cured site: its cells become parts of the building.
static func strip(build: BuildManager, key: Vector3i) -> Dictionary:
	var s: GameSession = build.session
	var t: Dictionary = s.sites[key]
	if state(t) != "cured":
		return {"ok": false, "reason": "It has not cured yet"}
	var back: Dictionary = formwork(t["kind"], t["cells"], t["level"])
	if not s.is_creative():
		if not s.inventory.fits(back):
			return {"ok": false, "reason": "No room for the formwork (%s)" % ItemDB.cost_text(back)}
		for id: String in back:
			s.inventory.add(id, int(back[id]))
	_forget(s, key)
	for i in (t["cells"] as Array).size():
		build.add_part(t["kind"], t["cells"][i], t["rot"], t["level"], t["y"][i])
	s.count_stat("cast:" + t["kind"], (t["cells"] as Array).size())
	return {"ok": true, "reason": ""}


## Gives a site up: formwork, cages and concrete that has not set come back.
static func give_up(s: GameSession, key: Vector3i) -> Dictionary:
	var t: Dictionary = s.sites[key]
	if t["smooth"]:
		return {"ok": false, "reason": "It is setting. Wait until it has cured, then take the formwork off."}
	var back: Dictionary = formwork(t["kind"], t["cells"], t["level"]) if t["form"] else {}
	for pair: Array in [["rebar_cage", "bars"], ["wet_concrete", "poured"]]:
		if int(t[pair[1]]) > 0:
			back[pair[0]] = int(t[pair[1]])
	if not s.is_creative():
		if not s.inventory.fits(back):
			return {"ok": false, "reason": "No room for what is in it (%s)" % ItemDB.cost_text(back)}
		for id: String in back:
			s.inventory.add(id, int(back[id]))
	_forget(s, key)
	return {"ok": true, "reason": ""}


## Marks sites for all cast parts of a plan that do not stand yet. {marked: how many, reason}
## `later`: only for those the works itself is to cast, or only for the others.
static func from_plan(build: BuildManager, plan: Dictionary, at: Vector2i, later: bool) -> Dictionary:
	var groups: Dictionary = {} # [kind, rot, level] -> cells
	for p: Dictionary in plan["pieces"]:
		if is_cast(p["kind"]) and p.get("cast", false) == later:
			var key: Vector3i = BuildParts.key_of(p["kind"], Blueprints.cell_of(p, at), p["rot"], p["level"])
			if not build.session.structures.has(key) and not build.session.site_cells.has(key):
				(groups.get_or_add([p["kind"], int(p["rot"]), int(p["level"])], []) as Array).append(Blueprints.cell_of(p, at))
	var out: Dictionary = {"marked": 0, "reason": ""}
	for g: Array in groups:
		var left: Array = groups[g]
		while not left.is_empty():
			var cells: Array[Vector2i] = [left.pop_back()]
			var i: int = 0
			while i < cells.size() and BuildingDB.STRUCTURES[g[0]]["cast"]["over"] != "piece": # all that hangs together is one pour
				for d: Vector2i in BuildingDB.DIRS:
					if left.has(cells[i] + d):
						left.erase(cells[i] + d)
						cells.append(cells[i] + d)
				i += 1
			var r: Dictionary = fit(build, g[0], cells, g[1], g[2])
			if r["ok"]:
				mark(build.session, g[0], r, g[2])
				out["marked"] += 1
			else:
				out["reason"] = "%s: %s" % [BuildingDB.display_name(g[0]), r["reason"]]
	return out


# ---------------------------------------------------------------- saving

static func write(s: GameSession) -> Array:
	return s.sites.values().map(func(t: Dictionary) -> Dictionary:
		var row: Dictionary = t.duplicate()
		row["cells"] = (t["cells"] as Array).map(func(c: Vector2i) -> Array: return [c.x, c.y])
		return row)


## Strict reading from an untrusted file. Returns "" or what is wrong.
static func read(v: Variant, s: GameSession) -> String:
	if typeof(v) != TYPE_ARRAY or (v as Array).size() > BuildParts.MAX_STRUCTURES:
		return "sites is not a valid list"
	for e: Variant in v:
		if typeof(e) != TYPE_DICTIONARY or typeof(e.get("kind")) != TYPE_STRING or not is_cast(e["kind"]) or typeof(e.get("cells")) != TYPE_ARRAY or typeof(e.get("y")) != TYPE_ARRAY:
			return "invalid concrete site"
		var t: Dictionary = {"kind": String(e["kind"]), "rot": GameSession._int_in(e.get("rot"), 0, 3), "level": GameSession._int_in(e.get("level"), 0, BuildParts.LEVELS - 1), "cells": [], "y": []}
		var n: int = (e["cells"] as Array).size()
		if t["rot"] == null or t["level"] == null or n < 1 or n > SIDE_MAX * SIDE_MAX or (e["y"] as Array).size() != n:
			return "invalid concrete site"
		for i in n:
			var c: Variant = BuildingIo.cell(e["cells"][i])
			if c == null or BuildingDB.storey_of(c) != 0 or not GameSession._number(e["y"][i], 10000.0):
				return "invalid cell of a concrete site"
			var key: Vector3i = BuildParts.key_of(t["kind"], c, t["rot"], t["level"])
			if s.structures.has(key) or s.site_cells.has(key) or (t["cells"] as Array).has(c):
				return "two concrete parts share one place"
			(t["cells"] as Array).append(c)
			(t["y"] as Array).append(float(e["y"][i]))
		t["form"] = e.get("form") == true
		t["smooth"] = e.get("smooth") == true
		t["bars"] = GameSession._int_in(e.get("bars"), 0, bars_needed(t))
		t["poured"] = GameSession._int_in(e.get("poured"), 0, wet_needed(t))
		if t["bars"] == null or t["poured"] == null or not GameSession._number(e.get("left"), CURE_MAX) or float(e["left"]) < 0.0 \
				or (not t["form"] and int(t["bars"]) + int(t["poured"]) > 0) or (int(t["poured"]) > 0 and int(t["bars"]) < bars_needed(t)) or (t["smooth"] and int(t["poured"]) < wet_needed(t)):
			return "concrete site in an impossible state"
		t["left"] = float(e["left"])
		var first: Vector3i = BuildParts.key_of(t["kind"], t["cells"][0], t["rot"], t["level"])
		s.sites[first] = t
		index(s, first)
	return ""
