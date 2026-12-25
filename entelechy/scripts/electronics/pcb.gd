class_name Pcb
extends RefCounted
## A made circuit board: a list of parts and nets that is given, and where the player puts the parts and the
## copper. The nets are never changed here: a board is right only when its copper joins exactly them.
##
## design: {parts: [{k, set, text}], nets: [[part, pin], ...] per net, part -1 is the edge connector with a pin for
##   each screw of a housing; w, h, layers, place: [[x, y, r]] or [] per part, tracks: [[layer, x1, y1, x2, y2]], vias: [[x, y]]}
## The grid is half the distance of two pins, so that one track fits between them. Pads are at even places.
## Track layers: 0 the side of the parts, 1 the back.

const EDGE: int = ElExamples.HOUSING
const SIZES: Array = [[36, 24], [48, 32], [64, 44], [84, 56], [110, 76], [150, 110], [200, 140]] # the last only on a reinforced board
const NET_MAX: int = 200
const PART_MAX: int = 100
const PART_MOST: int = 160 # on a reinforced board
const TRACK_MAX: int = 6000
const TRIES: int = 40
const LANES: Array = [1, 4]


## Pads of a part at its own origin, before it is turned: [Vector2i] in the order of its pins.
static func footprint(kind: String) -> Array[Vector2i]:
	var n: int = ElParts.pins(kind).size()
	var out: Array[Vector2i] = []
	if n <= 3:
		var step: int = 2 if n == 3 else 2 if ElParts.of(kind)["as"] in ["led", "c"] else 6
		for i in n:
			out.append(Vector2i(i * step, 0))
		return out
	var side: int = ceili(n / 2.0)
	for i in n:
		out.append(Vector2i(2 * i, 6) if i < side else Vector2i(2 * (n - 1 - i), 0))
	return out


static func turned(v: Vector2i, r: int) -> Vector2i:
	match posmod(r, 4):
		1: return Vector2i(-v.y, v.x)
		2: return -v
		3: return Vector2i(v.y, -v.x)
	return v


## Where the pads of a placed part are.
static func pads(kind: String, at: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for v: Vector2i in footprint(kind):
		out.append(Vector2i(at[0], at[1]) + turned(v, at[2]))
	return out


static func edge_pad(i: int) -> Vector2i:
	return Vector2i(4 + 2 * i, 2)


## The room a part takes, one step around its pads.
static func body(kind: String, at: Array) -> Rect2i:
	var p: Array[Vector2i] = pads(kind, at)
	var r: Rect2i = Rect2i(p[0], Vector2i.ZERO)
	for v: Vector2i in p:
		r = r.expand(v)
	return Rect2i(r.position - Vector2i.ONE, r.size + Vector2i.ONE * 3)


## A board from what is wired on a breadboard. Screws that only a workbench has are left out, and nets that
## lead nowhere as well. "" or why it cannot become one.
static func why_not(d: Dictionary) -> String:
	if (d["parts"] as Array).is_empty():
		return "There is nothing on this breadboard"
	if (d["parts"] as Array).size() > PART_MAX:
		return "No more than %d parts on a circuit board" % PART_MAX
	for p: Dictionary in d["parts"]:
		if p.get("burnt", false):
			return "Something on it has burnt out"
	return ""


static func from_bread(d: Dictionary) -> Dictionary:
	var n: Dictionary = Bread.nets(d, ElExamples.SCREWS.size())
	var nets: Dictionary = {}
	for i in EDGE:
		nets.get_or_add(n["strip"][i], []).append([-1, i])
	var parts: Array = []
	for i in (d["parts"] as Array).size():
		var p: Dictionary = {"k": d["parts"][i]["k"]}
		for key: String in ["set", "text", "bits", "on"]:
			if d["parts"][i].has(key):
				p[key] = d["parts"][i][key]
		parts.append(p)
		for k in (n["pins"][i] as PackedInt32Array).size():
			if ElParts.pins(p["k"])[k] != "NC":
				nets.get_or_add(n["pins"][i][k], []).append([i, k])
	var list: Array = nets.values().filter(func(x: Array) -> bool: return x.size() > 1)
	return {"parts": parts, "nets": list, "w": SIZES[1][0], "h": SIZES[1][1], "layers": 2, "place": parts.map(func(_p: Dictionary) -> Array: return []), "tracks": [], "vias": []}


## {pad position: net}, -1 for pads without one.
static func pad_nets(d: Dictionary) -> Dictionary:
	var of: Dictionary = {}
	for i in (d["nets"] as Array).size():
		for x: Array in d["nets"][i]:
			of[x[0] * 100 + x[1]] = i
	var out: Dictionary = {}
	for i in EDGE:
		out[edge_pad(i)] = of.get(-100 + i, -1)
	for i in (d["parts"] as Array).size():
		if not (d["place"][i] as Array).is_empty():
			var at: Array[Vector2i] = pads(d["parts"][i]["k"], d["place"][i])
			for k in at.size():
				out[at[k]] = of.get(i * 100 + k, -1)
	return out


# ---------------------------------------------------------------- checking

## Every rule a board has to keep, in words. Empty: it can be made. spots: where, for the drawing.
static func check(d: Dictionary, spots: Array = []) -> PackedStringArray:
	var out: PackedStringArray = []
	var full: Rect2i = Rect2i(0, 0, d["w"], d["h"])
	var loose: int = 0
	var boxes: Array[Rect2i] = [Rect2i(2, 0, 2 * EDGE + 3, 5)]
	var names: PackedStringArray = ["the edge connector"]
	for i in (d["parts"] as Array).size():
		if (d["place"][i] as Array).is_empty():
			loose += 1
			continue
		var r: Rect2i = body(d["parts"][i]["k"], d["place"][i])
		var name: String = name_of(d, i)
		if not full.encloses(r):
			out.append("%s hangs over the edge" % name)
			spots.append(r.get_center())
		for k in boxes.size():
			if boxes[k].intersects(r):
				out.append("%s and %s take the same place" % [names[k], name])
				spots.append(r.get_center())
		boxes.append(r)
		names.append(name)
	if loose > 0:
		out.append("%d parts are not on the board yet" % loose)
	var stuff: Dictionary = stuff_of(d)
	if SIZES.find([int(d["w"]), int(d["h"])]) < 0 or not d["layers"] in [1, 2]:
		out.append("Boards of this size are not made")
	elif SIZES.find([int(d["w"]), int(d["h"])]) >= int(stuff["size"]):
		out.append("%s boards are not made that large: %d by %d steps are the most" % [stuff["name"], SIZES[int(stuff["size"]) - 1][0], SIZES[int(stuff["size"]) - 1][1]])
	if int(d["layers"]) > int(stuff["layers"]):
		out.append("%s boards have copper on one side only: lay all tracks there" % stuff["name"])
	if (d["parts"] as Array).size() > parts_max(d):
		out.append("%d parts are too many: %s boards carry %d" % [(d["parts"] as Array).size(), String(stuff["name"]).to_lower(), parts_max(d)])
	for pin in 2:
		if not (d["nets"] as Array).any(func(x: Array) -> bool: return x.has([-1, pin])) and (d["parts"] as Array).any(func(p: Dictionary) -> bool: return ElParts.of(p["k"])["as"] == "chip"):
			out.append("Nothing leads to %s of its edge connector: the chips would have no supply" % ["plus", "minus"][pin])
	if not out.is_empty():
		return out
	var pad: Dictionary = pad_nets(d)
	var up: Dictionary = _join(d, pad)
	var net_of: Dictionary = {} # piece of copper -> net
	var open: Dictionary = {}
	for at: Vector2i in pad:
		var c: int = _top(up, _cell(0, at))
		var net: int = pad[at]
		if net_of.has(c) and net_of[c] != net:
			out.append("Copper joins %s and %s, which the circuit keeps apart" % [_net_name(d, net_of[c]), _net_name(d, net)])
			spots.append(at)
			if out.size() > 6:
				return out
		elif net >= 0 and open.has(net) and open[net] != c and not open.get("x%d" % net, false):
			out.append("%s is not joined everywhere" % _net_name(d, net))
			open["x%d" % net] = true
			spots.append(at)
		net_of[c] = net if not net_of.has(c) else net_of[c]
		if net >= 0 and not open.has(net):
			open[net] = c
	for t: Array in d["tracks"]:
		for v: Array in [[t[1], t[2]], [t[3], t[4]]]:
			if not full.grow(-1).has_point(Vector2i(v[0], v[1])):
				out.append("Copper runs over the edge")
				spots.append(Vector2i(v[0], v[1]))
				return out
	return out.slice(0, 8)


static func _cell(layer: int, v: Vector2i) -> int:
	return (layer * 1000 + v.y) * 1000 + v.x


static func _top(up: Dictionary, c: int) -> int:
	while up.has(c) and up[c] != c:
		c = up[c]
	return c


## Pieces of copper: every place belongs to the one it hangs together with.
static func _join(d: Dictionary, pad: Dictionary) -> Dictionary:
	var up: Dictionary = {}
	var tie: Callable = func(a: int, b: int) -> void:
		var x: int = _top(up, a)
		var y: int = _top(up, b)
		up[x] = x
		up[y] = x
	for at: Vector2i in pad:
		tie.call(_cell(0, at), _cell(1, at))
	for v: Array in d["vias"]:
		tie.call(_cell(0, Vector2i(v[0], v[1])), _cell(1, Vector2i(v[0], v[1])))
	for t: Array in d["tracks"]:
		var a: Vector2i = Vector2i(t[1], t[2])
		var b: Vector2i = Vector2i(t[3], t[4])
		var step: Vector2i = (b - a).sign()
		var at: Vector2i = a
		while at != b:
			tie.call(_cell(t[0], at), _cell(t[0], at + step))
			at += step
	return up


static func name_of(d: Dictionary, part: int) -> String:
	return "%s %d" % [ElParts.of(d["parts"][part]["k"])["name"], part + 1] if part >= 0 else "the edge connector"


static func _net_name(d: Dictionary, net: int) -> String:
	if net < 0:
		return "a free pin"
	var x: Array = d["nets"][net][0]
	return "screw %s" % ElExamples.SCREWS[x[1]] if x[0] < 0 else "%s of %s" % [ElParts.pins(d["parts"][x[0]]["k"])[x[1]], name_of(d, x[0])]


# ---------------------------------------------------------------- help for whoever wants it

## Puts every part that has no place yet somewhere free, chips first, near what they are tied to. False when the board is too small.
static func arrange(d: Dictionary, lane: int = 1) -> bool:
	var order: Array = range((d["parts"] as Array).size()).filter(func(i: int) -> bool: return (d["place"][i] as Array).is_empty())
	order.sort_custom(func(a: int, b: int) -> bool:
		var x: int = ElParts.pins(d["parts"][a]["k"]).size()
		var y: int = ElParts.pins(d["parts"][b]["k"]).size()
		return x > y or (x == y and a < b))
	var near: Dictionary = {} # part -> parts it is tied to
	for net: Array in d["nets"]:
		if net.size() < 12:
			for x: Array in net:
				for y: Array in net:
					if x[0] != y[0]:
						near.get_or_add(x[0], []).append(y[0])
	var boxes: Array[Rect2i] = [Rect2i(2, 0, 2 * EDGE + 3, 5)]
	for i in (d["parts"] as Array).size():
		if not (d["place"][i] as Array).is_empty():
			boxes.append(body(d["parts"][i]["k"], d["place"][i]))
	for i: int in order:
		var best: Array = []
		var least: float = INF
		var goal: Vector2 = Vector2.ZERO
		var count: int = 0
		for other: int in near.get(i, []):
			if other < 0 or not (d["place"][other] as Array).is_empty():
				goal += Vector2(4 + EDGE, 2) if other < 0 else Vector2(body(d["parts"][other]["k"], d["place"][other]).get_center())
				count += 1
		goal = goal / count if count > 0 else Vector2(d["w"], d["h"]) * 0.5
		for r in (2 if ElParts.pins(d["parts"][i]["k"]).size() < 4 else 1):
			for y in range(0, int(d["h"]), 2):
				for x in range(0, int(d["w"]), 2):
					var b: Rect2i = body(d["parts"][i]["k"], [x, y, r])
					var far: float = Vector2(b.get_center()).distance_to(goal)
					if far >= least or not Rect2i(1, 1, d["w"] - 2, d["h"] - 2).encloses(b):
						continue
					var room: Rect2i = b.grow(lane) # for copper between two parts
					if boxes.all(func(o: Rect2i) -> bool: return not o.intersects(room)):
						least = far
						best = [x, y, r]
		if best.is_empty():
			return false
		d["place"][i] = best
		boxes.append(body(d["parts"][i]["k"], best))
	return true


## Lays the copper that is missing, one step away from the edge. Returns how many connections found no way, -1 when the board cannot be laid at all.
static func route(d: Dictionary) -> int:
	var pad: Dictionary = pad_nets(d)
	var given: PackedFloat64Array = []
	var up: Dictionary = _join(d, pad)
	var net_of: Dictionary = {}
	for at: Vector2i in pad:
		if pad[at] >= 0:
			net_of[_top(up, _cell(0, at))] = pad[at]
	var tracks: Array = []
	var vias: Array = []
	for t: Array in d["tracks"]: # copper that hangs on nothing is taken away
		var net: int = net_of.get(_top(up, _cell(t[0], Vector2i(t[1], t[2]))), -1)
		if net >= 0:
			tracks.append(t)
			given.append_array([t[0], t[1] - 1, t[2] - 1, t[3] - 1, t[4] - 1, net])
	for v: Array in d["vias"]:
		var net: int = net_of.get(_top(up, _cell(0, Vector2i(v[0], v[1]))), -1)
		if net >= 0:
			vias.append(v)
			given.append_array([-1, v[0] - 1, v[1] - 1, 0, 0, net])
	var a: PackedFloat64Array = [d["w"] - 2, d["h"] - 2, d["layers"], (d["nets"] as Array).size(), pad.size(), given.size() / 6]
	for at: Vector2i in pad:
		a.append_array([at.x - 1, at.y - 1, pad[at]])
	a.append_array(given)
	var r: PackedFloat64Array = SimBridge.plant_step(10, a, PackedFloat64Array([TRIES]))
	if r.is_empty():
		return -1
	d["tracks"] = tracks
	d["vias"] = vias
	for i in int(r[2]):
		var at: int = 3 + 6 * i
		if r[at] < 0:
			d["vias"].append([int(r[at + 1]) + 1, int(r[at + 2]) + 1])
		else:
			d["tracks"].append([int(r[at]), int(r[at + 1]) + 1, int(r[at + 2]) + 1, int(r[at + 3]) + 1, int(r[at + 4]) + 1])
	return int(r[0])


## Smallest board on which everything finds room and a way. The design is changed; false when there is none.
static func make_all(d: Dictionary) -> bool:
	d["layers"] = mini(int(d["layers"]), int(stuff_of(d)["layers"]))
	for lane: int in LANES: # parts stand close together on a large board too, so many wires need them further apart
		for s: Array in SIZES.slice(0, int(stuff_of(d)["size"])):
			d["w"] = s[0]
			d["h"] = s[1]
			d["place"] = (d["parts"] as Array).map(func(_p: Dictionary) -> Array: return [])
			d["tracks"] = []
			d["vias"] = []
			if arrange(d, lane) and route(d) == 0:
				return true
	return false


# ---------------------------------------------------------------- the running circuit

## Nodes of the pins as the copper joins them, with no look at the nets: {pins, strip, count}.
static func nodes(d: Dictionary) -> Dictionary:
	var pad: Dictionary = pad_nets(d)
	var up: Dictionary = _join(d, pad)
	var node: Dictionary = {}
	var out: Dictionary = {"pins": [], "strip": PackedInt32Array()}
	for i in EDGE:
		out["strip"].append(node.get_or_add(_top(up, _cell(0, edge_pad(i))), node.size()))
	for i in (d["parts"] as Array).size():
		var on: PackedInt32Array = []
		for v: Vector2i in pads(d["parts"][i]["k"], d["place"][i]):
			on.append(node.get_or_add(_top(up, _cell(0, v)), node.size()))
		out["pins"].append(on)
	out["count"] = node.size()
	return out


## What it takes to fill one board: {item: n}.
static func bill(d: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for p: Dictionary in d["parts"]:
		out[p["k"]] = int(out.get(p["k"], 0)) + 1
	return out


## What it is made of, see EraFive.STUFFS.
static func stuff_of(d: Dictionary) -> Dictionary:
	return EraFive.STUFFS[d.get("stuff", "")]


static func parts_max(d: Dictionary) -> int:
	return PART_MOST if d.get("stuff", "") == "strong" else PART_MAX


## Square centimetres, for what a blank board costs.
static func area(d: Dictionary) -> int:
	return int(d["w"]) * int(d["h"]) / 64


## A design out of a save, or {} when it makes no sense.
static func read(v: Variant) -> Dictionary:
	if not v is Dictionary or not v.get("parts") is Array or not v.get("nets") is Array or not v.get("place") is Array or not v.get("tracks") is Array or not v.get("vias") is Array:
		return {}
	var d: Dictionary = {"parts": [], "nets": [], "place": [], "tracks": [], "vias": [], "layers": 1 if v.get("layers") == 1 else 2, "w": SIZES[1][0], "h": SIZES[1][1]}
	for s: Array in SIZES:
		if v.get("w") == s[0] and v.get("h") == s[1]:
			d["w"] = s[0]
			d["h"] = s[1]
	if v.get("stuff") is String and v["stuff"] != "" and EraFive.STUFFS.has(v["stuff"]):
		d["stuff"] = v["stuff"]
	if (v["parts"] as Array).size() > PART_MOST or (v["nets"] as Array).size() > NET_MAX or (v["place"] as Array).size() != (v["parts"] as Array).size() or (v["tracks"] as Array).size() > TRACK_MAX or (v["vias"] as Array).size() > TRACK_MAX:
		return {}
	for raw: Variant in v["parts"]:
		var p: Dictionary = Bread.read_part(raw)
		if p.is_empty():
			return {}
		p.erase("h")
		d["parts"].append(p)
	for net: Variant in v["nets"]:
		if not net is Array:
			return {}
		var own: Array = []
		for x: Variant in net:
			var n: Array = _whole(x, 2)
			if n.is_empty() or n[0] < -1 or n[0] >= (d["parts"] as Array).size() or n[1] < 0 or n[1] >= (EDGE if n[0] < 0 else ElParts.pins(d["parts"][n[0]]["k"]).size()):
				return {}
			own.append(n)
		d["nets"].append(own)
	for x: Variant in v["place"]:
		var n: Array = _whole(x, 3) if x is Array and not x.is_empty() else []
		d["place"].append([n[0], n[1], posmod(n[2], 4)] if not n.is_empty() else [])
	for x: Variant in v["tracks"]:
		var n: Array = _whole(x, 5)
		if n.is_empty() or not n[0] in [0, 1] or (n[1] != n[3] and n[2] != n[4]):
			return {}
		d["tracks"].append(n)
	for x: Variant in v["vias"]:
		var n: Array = _whole(x, 2)
		if n.is_empty():
			return {}
		d["vias"].append(n)
	return d


static func _whole(x: Variant, n: int) -> Array:
	if not x is Array or x.size() != n:
		return []
	var out: Array = []
	for v: Variant in x:
		if not (v is int or v is float) or absf(float(v)) > 1000.0 or not is_finite(float(v)):
			return []
		out.append(int(v))
	return out
