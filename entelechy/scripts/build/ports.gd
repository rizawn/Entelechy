class_name Ports
extends RefCounted
## Every connection point of a placed machine, derived from BuildingDB: where it is, what goes
## through it and which way. Docking lips, the inspector and the tests all read this one list.
##
## Port: {id, kind: "item"|"shaft"|"water"|"steam"|"wire", cell, side (world 0..3), next: the cell it
## faces (with its storey), flow: "in"|"out"|"both", height (m above the floor), at: point in the
## world cell, filter: item ids or [] for any, capacity}

const BELT_Y: float = 0.36
const HEIGHTS: Dictionary = {"shaft": 0.5, "water": 0.3, "steam": 0.3, "wire": 0.9}


static func of(cell: Vector2i, b: Dictionary, e: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	var rot: int = b["rot"]
	for d: int in MechNetwork.ports(b):
		var p: Dictionary = _port("shaft", cell, d, "both")
		_push_out(p, cell, b)
		out.append(p)
	for medium: String in ["water", "steam"]:
		for side: Array in BuildingDB.pipe_sides(cell, b, medium):
			out.append(_port(medium, side[0], side[1], "both"))
	if info.has("wire"):
		out.append(_port("wire", cell, rot, "both"))
	_items(out, cell, b, e)
	for i in out.size():
		out[i]["id"] = "%s_%d" % [out[i]["kind"], i]
	return out


static func _items(out: Array[Dictionary], cell: Vector2i, b: Dictionary, e: Dictionary) -> void:
	var kind: String = b["kind"]
	var rot: int = b["rot"]
	var own: Array[Vector2i] = BuildingDB.cells_of(cell, b)
	var recipe: Dictionary = Processing.recipe_of(e) if not e.is_empty() else {"in": {}, "out": {}}
	if BuildingDB.like(kind) == "steam_inserter":
		for end: Array in [[Arms.pickup(cell, b), "in"], [Arms.target(cell, b), "out"]]:
			var p: Dictionary = _port("item", cell, rot, end[1])
			p["next"] = end[0]
			out.append(p)
		return
	var outs: Array[int] = []
	if BuildingDB.MOVERS.has(kind) or BuildingDB.is_station(kind):
		outs.append(rot)
	if kind == "splitter":
		outs.append_array([posmod(rot + 1, 4), posmod(rot + 3, 4)])
	elif kind == "sorter":
		outs.append(posmod(rot + 1, 4))
	for d: int in outs:
		var p: Dictionary = _port("item", cell, d, "out")
		if kind == "inclined_conveyor":
			p["next"] = BuildingDB.ahead_of(cell, b)
			p["cell"] = own[-1]
			p["height"] += BuildParts.STOREY
			p["at"] += Vector3(BuildingDB.dir_of(rot).x * 2.0, BuildParts.STOREY, BuildingDB.dir_of(rot).y * 2.0)
		else:
			_push_out(p, cell, b)
		p["filter"] = (recipe["out"] as Dictionary).keys()
		out.append(p)
	if not (BuildingDB.MOVERS.has(kind) or BuildingDB.is_station(kind) or BuildingDB.is_crate(kind) or BuildingDB.like(kind) == "boiler"):
		return
	for c: Vector2i in own:
		for d in 4:
			# A hopper only draws from behind; everything else takes from any side it does not push to.
			if own.has(c + BuildingDB.DIRS[d]) or (outs.has(d) and BuildingDB.beyond(cell, b, d) == c + BuildingDB.DIRS[d]) or (kind == "hopper" and d != posmod(rot + 2, 4)) or (kind == "inclined_conveyor" and c != cell):
				continue
			var p: Dictionary = _port("item", c, d, "in")
			p["filter"] = (recipe["in"] as Dictionary).keys() if BuildingDB.is_station(kind) else info_burns(kind) if BuildingDB.like(kind) == "boiler" else []
			p["capacity"] = BuildingDB.FEED_MAX if BuildingDB.is_station(kind) else int(Logistics.CAPACITY.get(kind, BuildingDB.CRATES.get(kind, BuildingDB.FUEL_MAX)))
			out.append(p)


## Moves a port of a large machine from its origin to the edge it really leaves at.
static func _push_out(p: Dictionary, cell: Vector2i, b: Dictionary) -> void:
	var next: Vector2i = BuildingDB.beyond(cell, b, p["side"])
	var off: Vector2i = next - (p["next"] as Vector2i)
	p["next"] = next
	p["cell"] += off
	p["at"] += Vector3(off.x, 0.0, off.y)


static func info_burns(kind: String) -> Array:
	return BuildingDB.INFO[kind].get("burns", BuildingDB.FUELS.keys())


static func _port(kind: String, cell: Vector2i, side: int, flow: String) -> Dictionary:
	var h: float = HEIGHTS.get(kind, BELT_Y)
	var d: Vector2 = Vector2(BuildingDB.DIRS[side]) * 0.5
	return {"id": "", "kind": kind, "cell": cell, "side": side, "next": cell + BuildingDB.DIRS[side], "flow": flow,
		"height": h, "at": Vector3(0.5 + d.x, h, 0.5 + d.y), "filter": [], "capacity": 1}


## True when a port of the machine at `cell` faces `p` and both can pass the same thing on.
static func meets(p: Dictionary, cell: Vector2i, b: Dictionary, e: Dictionary = {}) -> bool:
	for q: Dictionary in of(cell, b, e):
		if q["kind"] == p["kind"] and q["cell"] == p["next"] and BuildingDB.ground(q["next"]) == BuildingDB.ground(p["cell"]) and (q["flow"] != p["flow"] or p["flow"] == "both") \
				and (p["filter"].is_empty() or q["filter"].is_empty() or p["filter"].any(func(id: String) -> bool: return q["filter"].has(id))):
			return true
	return false


# ---------------------------------------------------------------- hoses and cables

static func _spot(c: Vector2i) -> Vector3:
	return Vector3(c.x, BuildingDB.storey_of(c) * BuildParts.STOREY, BuildingDB.ground(c).y)


## Metres of hose or cable between two machines, whole pieces.
static func link_length(a: Vector2i, b: Vector2i) -> int:
	return maxi(ceili(_spot(a).distance_to(_spot(b)) - 0.001), 1)


## [owner, index] of the hose or cable of this kind that already joins two machines, [] for none.
## With posts (way_a, way_b) only one that ends on them.
static func link_between(buildings: Dictionary, a: Vector2i, b: Vector2i, item: String, way_a: int = -1, way_b: int = -1) -> Array:
	for pair: Array in [[a, b], [b, a]]:
		var links: Array = buildings[pair[0]].get("links", [])
		for i in links.size():
			var ways: Array = [way_a, way_b] if pair[0] == a else [way_b, way_a]
			if links[i]["to"] == pair[1] and links[i]["item"] == item and (way_a < 0 or [links[i].get("a", 0), links[i].get("b", 0)] == ways):
				return [pair[0], i]
	return []


## Cables and hoses that may start at one machine.
static func links_max(kind: String) -> int:
	return int(EraThree.el_of(kind).get("links", 8))


## Why a hose or cable cannot join two machines, "" when it can.
static func link_problem(buildings: Dictionary, a: Vector2i, b: Vector2i, item: String) -> String:
	var medium: String = BuildingDB.LINKS[item]
	if a == b:
		return "both ends are the same machine"
	for c: Vector2i in [a, b]:
		if not BuildingDB.INFO[buildings[c]["kind"]].has(medium) or (medium == "water" and BuildingDB.INFO[buildings[c]["kind"]].has("lift")): # a pump sits in the line
			return "the %s has no place for it" % BuildingDB.display_name(buildings[c]["kind"]).to_lower()
		if (buildings[c].get("links", []) as Array).size() >= links_max(buildings[c]["kind"]):
			return "too many ends on one machine"
	if FluidNet.HOSES.has(item):
		for c: Vector2i in [a, b]:
			for l: Array in hoses_at(buildings, c):
				if l[0] != item: # a gauge fits both, but only one at a time
					return "it already hangs on a line of %s" % ("oil" if item == "air_hose" else "air")
	var most: int = EraFour.DATA_SPAN if item == "data_cable" else BuildingDB.LINK_MAX
	if EraThree.CABLES.has(item) and item != "insulated_cable":
		most = mini(EraThree.CABLES[item]["span"], mini(BuildingDB.INFO[buildings[a]["kind"]].get("span", 8), BuildingDB.INFO[buildings[b]["kind"]].get("span", 8)))
		var poles: bool = BuildingDB.like(buildings[a]["kind"]) == "power_pole" and BuildingDB.like(buildings[b]["kind"]) == "power_pole"
		if item == "contact_wire":
			return "contact wire hangs between railway masts and rail feeders" if not [a, b].all(func(c: Vector2i) -> bool: return buildings[c]["kind"] in ["catenary_mast", "rail_feeder"]) \
				else "%d m apart, at most %d m" % [link_length(a, b), most] if link_length(a, b) > most else ""
		if EraThree.CABLES[item].has("bare") and not poles and link_length(a, b) > 8:
			return "bare line hangs between poles; its last 8 m may lead down to a machine"
	if link_length(a, b) > most:
		return "%d m apart, at most %d m" % [link_length(a, b), most]
	return ""


## [item, the machine at its other end] of every hose of oil or air that ends here.
static func hoses_at(buildings: Dictionary, cell: Vector2i) -> Array:
	var out: Array = []
	for c: Vector2i in buildings:
		for l: Dictionary in buildings[c].get("links", []):
			if FluidNet.HOSES.has(l["item"]) and (c == cell or l["to"] == cell):
				out.append([l["item"], l["to"] if c == cell else c])
	return out


## Whether a cable or wire hangs on this post, from this side or from the other.
static func wired(buildings: Dictionary, c: Vector2i, post: int) -> bool:
	for l: Dictionary in buildings[c].get("links", []):
		if int(l.get("a", 0)) == post:
			return true
	return buildings.keys().any(func(o: Vector2i) -> bool: return (buildings[o].get("links", []) as Array).any(func(l: Dictionary) -> bool: return l["to"] == c and int(l.get("b", 0)) == post))
