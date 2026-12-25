class_name FluidNet
extends RefCounted
## Oil and air in the world. Hoses join the ports of machines (INFO "fluid"); everything that hangs together is one
## FluidCore, the same one the bench of the plans uses. The net only says what is joined, what power and orders there
## are, and what lies before and behind a machine.
##
## building: oil: litres in a hydraulic unit;  fl: {p: pressure at each port, x: of each of its parts, t: what these
##   remember} since it was filled;  feed: {item: n} that came from behind;  tray: what fell down;  dirt goes with fl

const HOSES: Dictionary = {"hydraulic_hose": "oil", "air_hose": "air"}
const DT: float = 0.1
const CAN_L: float = 10.0
const HOUSE_LEAST: float = 200.0 # J that a pump wants to have in hand

var plant: PlantSim = null
var circuits: Array[Dictionary] = [] # {core, air, of: {cell: {n, ports: [node], from, to}}, units: [cells], short}
var at: Dictionary = {} # cell -> its circuit

var _held: Dictionary = {} # machines that a loose clamp holds now


func _init(p: PlantSim) -> void:
	plant = p


static func ports(kind: String) -> Array:
	return BuildingDB.INFO[kind]["fluid"]["ports"]


## Places a hose can end on, as EraThree.ways_of says it for cables.
static func ways(kind: String) -> Array:
	var all: Array = ports(kind)
	return range(all.size()).map(func(i: int) -> Array: return [all[i], [i]])


static func words(b: Dictionary, name: String, e: Dictionary = {}) -> String:
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	var sets: Array = info.get("sets", [""])
	var text: String = info["fluid"]["text"]
	if info.has("tray_of"): # a press: what lies under it is what it is set to make
		text += "\npress {n}G {n} {n}_FROM {n}_TO %s" % e["recipe"]
	return text.replace("{set}", str(sets[int(b.get("set", 0)) % sets.size()])).replace("{n}", name)


# ---------------------------------------------------------------- what is joined

func refresh(cells: Array) -> void:
	keep()
	var s: GameSession = plant.session
	circuits.clear()
	at.clear()
	var all: Array = cells.filter(func(c: Vector2i) -> bool: return BuildingDB.INFO[s.buildings[c]["kind"]].has("fluid"))
	var up: Dictionary = {} # [cell, port] -> the one it is joined to
	var side: Dictionary = {} # cell -> cell, whatever hangs together
	for c: Vector2i in all:
		side[c] = c
		for i in ports(s.buildings[c]["kind"]).size():
			up[[c, i]] = [c, 0] if BuildingDB.INFO[s.buildings[c]["kind"]]["fluid"].get("same", false) else [c, i]
	var air: Dictionary = {}
	for c: Vector2i in all:
		for l: Dictionary in s.buildings[c].get("links", []):
			if HOSES.has(l["item"]) and side.has(l["to"]):
				var a: Array = _root(up, [c, mini(int(l.get("a", 0)), ports(s.buildings[c]["kind"]).size() - 1)])
				up[a] = _root(up, [l["to"], mini(int(l.get("b", 0)), ports(s.buildings[l["to"]]["kind"]).size() - 1)])
				side[_root(side, c)] = _root(side, l["to"])
				air[c] = l["item"] == "air_hose"
				air[l["to"]] = air[c]
	var groups: Dictionary = {}
	for c: Vector2i in all:
		(groups.get_or_add(_root(side, c), []) as Array).append(c)
	for g: Array in groups.values():
		var medium: String = ""
		for c: Vector2i in g:
			medium = BuildingDB.INFO[s.buildings[c]["kind"]]["fluid"]["of"] if medium == "" else medium
		_build(g, medium == "air" or medium == "" and g.any(func(c: Vector2i) -> bool: return air.get(c, false)), up)


static func _root(up: Dictionary, k: Variant) -> Variant:
	while up[k] != k:
		k = up[k]
	return k


func _build(g: Array, air: bool, up: Dictionary) -> void:
	var s: GameSession = plant.session
	var units: Array = g.filter(func(c: Vector2i) -> bool: return BuildingDB.INFO[s.buildings[c]["kind"]].has("oil_l"))
	var core: FluidCore = FluidCore.new(air, maxf(units.reduce(func(n: float, c: Vector2i) -> float: return n + float(BuildingDB.INFO[s.buildings[c]["kind"]]["oil_l"]), 0.0), 1.0))
	var x: Dictionary = {"core": core, "air": air, "of": {}, "units": units, "short": 0.0, "places": {}}
	var node: Dictionary = {} # joined ports -> name of their line
	for c: Vector2i in g: # the tank first: a line that ends in it is no line
		for i in ports(s.buildings[c]["kind"]).size():
			if ports(s.buildings[c]["kind"])[i] == "TANK":
				node[_root(up, [c, i])] = "TANK"
	var amount: PackedFloat64Array = PackedFloat64Array() # Pa * m3 in each line
	var fresh: float = 0.0 # litres that lines and chambers want which had none before
	var first: Dictionary = {} # line -> what its first machine calls it
	for n in g.size():
		var c: Vector2i = g[n]
		var b: Dictionary = s.buildings[c]
		var own: Dictionary = {"cell": c, "n": "m%d" % n, "nodes": [], "row": core.rows.size()}
		var names: Dictionary = {}
		for i in ports(b["kind"]).size():
			var r: Array = _root(up, [c, i])
			if not node.has(r):
				node[r] = "L%d" % node.size()
				first[node[r]] = "%s %s" % [BuildingDB.display_name(b["kind"]), ports(b["kind"])[i]]
			names[ports(b["kind"])[i]] = node[r]
			var k: int = core.node(node[r])
			own["nodes"].append(k)
			if k > 0 and i > 0:
				core.vol[k] += FluidCore.HOSE[int(air)]
		var before: PackedFloat64Array = core.vol.duplicate()
		for r: Dictionary in FluidText.read(words(b, own["n"], s.crusher_entry(c) if BuildingDB.is_station(b["kind"]) else {}), air)["rows"]:
			r["at"] = (r["at"] as Array).map(func(p: String) -> String: return names.get(p, p))
			core.put(r)
		own["rows"] = core.rows.size() - int(own["row"])
		var fl: Dictionary = b.get("fl", {})
		if not fl.is_empty():
			_again(core, own, fl)
		amount.resize(core.nodes.size())
		for i in (own["nodes"] as Array).size():
			var k: int = own["nodes"][i]
			var has: float = FluidCore.HOSE[int(air)] + maxf(core.vol[k] - before[k], 0.0) + _chamber(core, own, k)
			if fl.is_empty():
				fresh += has if k > 0 else 0.0
			elif i < (fl["p"] as Array).size():
				amount[k] += float(fl["p"][i]) * has
			own["v%d" % i] = has
		x["of"][c] = own
		at[c] = x
		x["places"][own["n"]] = c
	for k in range(1, core.nodes.size()):
		var all: float = 0.0
		for c: Vector2i in g:
			var own: Dictionary = x["of"][c]
			for i in (own["nodes"] as Array).size():
				if own["nodes"][i] == k:
					all += own["v%d" % i]
		core.p[k] = clampf(amount[k] / maxf(all, 1.0e-9), -0.9e5, 1.0e8) if k < amount.size() else 0.0
	core.host = Goods.new(self, x)
	if not air:
		var there: float = units.reduce(func(n: float, c: Vector2i) -> float: return n + float(s.buildings[c].get("oil", 0.0)), 0.0) / 1000.0
		core.temp = units.reduce(func(t: float, c: Vector2i) -> float: return maxf(t, float(s.buildings[c].get("oil_t", FluidCore.COLD))), FluidCore.COLD)
		x["short"] = maxf(fresh - there, 0.0) * 1000.0 if not units.is_empty() else 1.0
		core.tank = maxf(there - fresh, 0.0) if x["short"] == 0.0 else there
	x["lines"] = first
	circuits.append(x)


## m3 of the chambers of this machine's cylinders and bladders at a line.
static func _chamber(core: FluidCore, own: Dictionary, k: int) -> float:
	var v: float = 0.0
	for i in range(int(own["row"]), int(own["row"]) + int(own["rows"])):
		var r: PackedFloat64Array = core.rows[i]
		if r[0] == FluidCore.CYLINDER:
			v += (r[3] * r[12] if int(r[1]) == k else 0.0) + (r[4] * (r[5] - r[12]) if int(r[2]) == k else 0.0)
	return v


## Gives a machine's parts back what they remembered.
static func _again(core: FluidCore, own: Dictionary, fl: Dictionary) -> void:
	for i in mini(own["rows"], (fl["x"] as Array).size()):
		core.rows[int(own["row"]) + i][12] = float(fl["x"][i])
	for end: String in fl["t"]:
		if core.things.has(own["n"] + end):
			core.back(own["n"] + end, fl["t"][end])


## Writes everything into the buildings: before a save and before anything is joined anew.
func keep() -> void:
	var s: GameSession = plant.session
	for x: Dictionary in circuits:
		var core: FluidCore = x["core"]
		for c: Vector2i in x["units"]:
			if s.buildings.has(c) and x["short"] == 0.0:
				s.buildings[c]["oil"] = core.tank * 1000.0 * float(BuildingDB.INFO[s.buildings[c]["kind"]]["oil_l"]) / (core.room * 1000.0)
				s.buildings[c]["oil_t"] = core.temp
		if x["short"] > 0.0:
			continue
		for c: Vector2i in x["of"]:
			if not s.buildings.has(c) or not BuildingDB.INFO[s.buildings[c]["kind"]].has("fluid"):
				continue
			var own: Dictionary = x["of"][c]
			var t: Dictionary = {}
			for name: String in core.things:
				if name.trim_suffix("G") == own["n"]:
					t[name.trim_prefix(own["n"])] = core.kept(name)
			s.buildings[c]["fl"] = {"p": (own["nodes"] as Array).map(func(k: int) -> float: return core.p[k]),
				"x": range(int(own["row"]), int(own["row"]) + int(own["rows"])).map(func(i: int) -> float: return fmod(core.rows[i][12], 90.0)), "t": t}


# ---------------------------------------------------------------- a tenth of a second

func step() -> void:
	var s: GameSession = plant.session
	var hold: Dictionary = {}
	for x: Dictionary in circuits:
		var core: FluidCore = x["core"]
		for c: Vector2i in x["of"]:
			_orders(x, c)
		if x["short"] == 0.0 and not _rests(x):
			core.step(DT)
			s.dirty = true
		for c: Vector2i in x["of"]:
			_answers(x, c, hold)
	for c: Vector2i in _held:
		if not hold.has(c) and s.buildings.has(c):
			s.buildings[c].erase("loose")
	for c: Vector2i in hold:
		s.buildings[c]["loose"] = true
	_held = hold


## Whether nothing can change: no pressure, no pump, no goods waiting.
func _rests(x: Dictionary) -> bool:
	var core: FluidCore = x["core"]
	for t: Dictionary in core.things.values():
		if t["k"] in ["pump", "compressor"] and core.rows[t["row"]][11] > 0.0 or t["k"] == "motor" and absf(float(core.read_("%s.RPM" % core.things.find_key(t)))) > 0.01:
			return false
		if t.has("places") and (not (t["has"] as Dictionary).is_empty() or t["k"] in ["push", "gate", "lift"]):
			return false
	for v: float in core.p:
		if absf(v) > 2000.0:
			return false
	return core.temp < FluidCore.COLD + 0.5


func _orders(x: Dictionary, c: Vector2i) -> void:
	var b: Dictionary = plant.session.buildings[c]
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	var core: FluidCore = x["core"]
	var n: String = x["of"][c]["n"]
	var p: CircuitNet.Part = plant.current.by_cell.get(c)
	var el: Dictionary = info.get("el", {})
	if el.get("type", "") == "housing":
		var heat: float = float(b.get("heat", 0.0))
		if (el["posts"] as Array).has("ON"):
			var post: int = (el["posts"] as Array).find("ON")
			var told: bool = not _wired(c, post) or p != null and ElGadgets.at(p, post) > ElGadgets.HIGH
			var on: bool = told and heat > HOUSE_LEAST and x["short"] == 0.0
			core.tell(n, float(on))
			core.tell(n + ".SPEED", clampf(heat / maxf(float(el["w"]) * 0.1, 1.0), 0.0, 1.0) * 1000.0)
			b["on"] = on
		else:
			core.tell(n + ".WATER", float(heat > 10.0))
			b["heat"] = maxf(heat - float(el["w"]) * 0.1, 0.0)
	elif el.get("posts", []) == EraEight.COILS["posts"]:
		core.tell(n + ".A", float(ElGadgets.at(p, 2) > ElGadgets.HIGH))
		if core.things[n]["middle"] != "spring":
			core.tell(n + ".B", float(ElGadgets.at(p, 3) > ElGadgets.HIGH))
	elif core.things.get(n, {}).get("k", "") == "motor":
		_turned(x, c)


## Whether a cable ends on this post.
func _wired(c: Vector2i, post: int) -> bool:
	for owner: Vector2i in plant.session.buildings:
		for l: Dictionary in plant.session.buildings[owner].get("links", []):
			if EraThree.CABLES.has(l["item"]) and (owner == c or l["to"] == c):
				if (EraThree.posts_of(plant.session.buildings[c]["kind"], int(l.get("a" if owner == c else "b", 0)), EraThree.CABLES[l["item"]]["cores"]) as Array).has(post):
					return true
	return false


func _answers(x: Dictionary, c: Vector2i, hold: Dictionary) -> void:
	var b: Dictionary = plant.session.buildings[c]
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	var core: FluidCore = x["core"]
	var n: String = x["of"][c]["n"]
	var p: CircuitNet.Part = plant.current.by_cell.get(c)
	var el: Dictionary = info.get("el", {})
	if el.get("type", "") == "housing" and core.things[n]["k"] in ["pump", "compressor"]:
		if x["short"] == 0.0 and core.rows[core.things[n]["row"]][11] > 0.0:
			b["heat"] = maxf(float(b.get("heat", 0.0)) - float(core.read_(n + ".KW")) * 100.0, 0.0)
		if p != null:
			p.gives.resize(1)
			p.gives[0] = EraFour.GIVES if b.get("on", false) and int(core.read_(n + ".STUCK")) == 0 else 0.0
	elif el.get("type", "") == "gadget" and not (el["gives"] as Array).is_empty():
		var on: bool = ElGadgets.supplied(p)
		if el["posts"][2] == "OUT":
			if p != null:
				p.gives.resize(1)
				p.gives[0] = float(core.read_(n)) / 100.0 if on else 0.0
		elif el["posts"][2] == "TIGHT":
			ElGadgets._give(p, on, [int(core.read_(n + ".TIGHT")) == 1])
		else:
			ElGadgets._give(p, on, [int(core.read_(n + ".HOME")) == 1, int(core.read_(n + ".END")) == 1])
	if info.get("clamps", false) and int(core.read_(n + ".TIGHT")) == 0:
		var next: Vector2i = BuildingDB.ahead_of(c, b)
		next = plant.session.covers.get(next, next)
		if plant.session.buildings.has(next):
			hold[next] = true
	if core.things.has(n + "G") and int(core.things[n + "G"]["done"]) == 1:
		plant.session.count_stat("fluid_moved", 1)
		if core.things[n + "G"]["k"] == "press":
			plant.session.count_stat("pressed", 1)
			plant.sim.finished(c, 1)


# ---------------------------------------------------------------- who asks

## Torque at rest and its fall per rad/s of a hydraulic motor's shaft: what the pressures give it.
func line_of(c: Vector2i) -> Vector2:
	var x: Dictionary = at.get(c, {})
	if x.is_empty() or x["short"] > 0.0:
		return Vector2.ZERO
	var core: FluidCore = x["core"]
	var r: PackedFloat64Array = core.rows[core.things[x["of"][c]["n"]]["row"]]
	var nm: float = (core.p[int(r[1])] - core.p[int(r[2])]) * r[3] * r[4]
	return Vector2(nm, maxf(absf(nm) / 63.0, 0.05))


## Tells the oil how fast its motor really turns: at that speed it holds back with just what the shaft takes.
func _turned(x: Dictionary, c: Vector2i) -> void:
	var r: PackedFloat64Array = x["core"].rows[x["core"].things[x["of"][c]["n"]]["row"]]
	var line: Vector2 = line_of(c)
	var w: float = plant.sim.rpm_of(c) * TAU / 60.0
	r[5] = 0.0
	r[6] = lerpf(r[6], maxf(absf(line.x), 1.0) / maxf(absf(w), 0.05), 0.3)


## Pours one can in. "" or why not.
func pour(c: Vector2i) -> String:
	keep()
	var b: Dictionary = plant.session.buildings[c]
	if float(b.get("oil", 0.0)) + CAN_L > float(BuildingDB.INFO[b["kind"]]["oil_l"]) + 0.5:
		return "there is no room for another ten litres"
	b["oil"] = float(b.get("oil", 0.0)) + CAN_L
	plant.count("oil_poured", CAN_L)
	plant.refresh_fluids()
	return ""


## A new filter element.
func clean(c: Vector2i) -> bool:
	var x: Dictionary = at.get(c, {})
	if x.is_empty() or not x["core"].things[x["of"][c]["n"]].has("dirt") or float(x["core"].things[x["of"][c]["n"]]["dirt"]) < 0.05:
		return false
	x["core"].things[x["of"][c]["n"]]["dirt"] = 0.0
	return true


## A machine takes in what comes from behind it: one piece, a lift as many as it carries.
static func room_for(b: Dictionary) -> bool:
	return FluidCore._many(b.get("feed", {})) < (20 if b["kind"] == "hydraulic_lift" else 2)


## Everything that is inside, for whoever takes the machine away.
static func contents(b: Dictionary, out: Dictionary) -> void:
	var boxes: Array = [b.get("feed", {})]
	var g: Dictionary = b.get("fl", {}).get("t", {}).get("G", {})
	if not BuildingDB.is_station(b["kind"]): # what lies in a press is a recipe that went in
		boxes.append(g.get("has", {}))
	elif not (g.get("has", {}) as Dictionary).is_empty():
		boxes.append(RecipeDB.RECIPES[g["has"].keys()[0]]["in"])
	for box: Dictionary in boxes:
		for id: String in box:
			out[id] = int(out.get(id, 0)) + int(box[id])


static func read(e: Dictionary, b: Dictionary) -> String:
	for box: String in ["feed"]:
		if e.has(box):
			if Inventory.validate(e[box]) != "":
				return "invalid %s" % box
			b[box] = {}
			for id: String in e[box]:
				b[box][id] = int(e[box][id])
	for k: String in ["oil", "oil_t"]:
		if e.has(k):
			if not GameSession._number(e[k], 1000.0) or float(e[k]) < 0.0:
				return "invalid amount of oil"
			b[k] = float(e[k])
	if e.has("fl"):
		var fl: Variant = e["fl"]
		if not fl is Dictionary or not fl.get("p") is Array or not fl.get("x") is Array or not fl.get("t") is Dictionary or not (fl["p"] as Array).all(func(v: Variant) -> bool: return GameSession._number(v, 1.0e8)) \
				or not (fl["x"] as Array).all(func(v: Variant) -> bool: return GameSession._number(v, 100.0)):
			return "invalid pressures"
		for one: Variant in (fl["t"] as Dictionary).values():
			if not one is Dictionary or not FluidCore.fits(one):
				return "invalid state of a cylinder"
		b["fl"] = (fl as Dictionary).duplicate(true)
	return ""


static func write(b: Dictionary, row: Dictionary) -> void:
	for k: String in ["oil", "oil_t", "feed", "fl"]:
		if b.has(k):
			row[k] = b[k].duplicate(true) if b[k] is Dictionary else b[k]


# ---------------------------------------------------------------- words

## How far out the rod of a cylinder is, 0 to 1, for what is seen of it.
func out_of(c: Vector2i) -> float:
	var x: Dictionary = at.get(c, {})
	if x.is_empty():
		return 0.0
	var core: FluidCore = x["core"]
	var n: String = x["of"][c]["n"]
	var mm: Variant = core.read_(n + ".MM")
	return clampf(float(mm) / (core.rows[core.things[n]["row"]][5] * 1000.0), 0.0, 1.0) if mm != null else 0.0


## Whether a pump, compressor or fan turns.
func works(c: Vector2i) -> bool:
	var x: Dictionary = at.get(c, {})
	var b: Dictionary = plant.session.buildings[c]
	return not x.is_empty() and (float(b.get("heat", 0.0)) > HOUSE_LEAST if b["kind"] == "oil_cooler" else b.get("on", false))


func say(c: Vector2i) -> String:
	var b: Dictionary = plant.session.buildings[c]
	var x: Dictionary = at.get(c, {})
	if x.is_empty():
		return "READY"
	var core: FluidCore = x["core"]
	var n: String = x["of"][c]["n"]
	var k: String = core.things[n]["k"] if core.things.has(n) else "junction"
	if not x["air"] and (x["units"] as Array).is_empty():
		return "NOT CONNECTED: no hydraulic unit hangs on its hoses"
	if x["short"] > 0.0:
		return "NOT FULL: hoses and cylinders want %d litres more. Pour hydraulic oil into the unit" % ceili(x["short"])
	if core.things.has(n + "G") and not (b.get("tray", {}) as Dictionary).is_empty():
		return "FELL DOWN: something lies before it. Pick it up"
	match k:
		"pump", "compressor":
			if float(b.get("heat", 0.0)) <= HOUSE_LEAST and not b.get("on", false):
				return "NO CURRENT: it wants 400 V"
			if k == "pump" and int(core.read_(n + ".DRY")) == 1:
				return "RUNS DRY: too little oil in its tank"
			if not b.get("on", false):
				return "STANDS: nothing tells it to run"
			return "AT ITS LIMIT: nobody takes what it presses" if int(core.read_(n + ".STUCK")) == 1 else "PUMPS %.1f l/min" % float(core.read_(n + ".LPM"))
		"relief":
			return "LETS GO: %.1f l/min turn into heat" % float(core.read_(n + ".LPM")) if int(core.read_(n + ".OPEN")) == 1 else "SHUT"
		"filter":
			return "FULL: give it a new filter element" if float(core.things[n]["dirt"]) > 0.9 else "CLEAN" if float(core.things[n]["dirt"]) < 0.3 else "HALF FULL"
		"valve":
			return "%s" % ["FEEDS A" if core.rows[core.things[n]["row"]][11] > 0.0 else "FEEDS B" if core.rows[int(core.things[n]["row"]) + 2][11] > 0.0 else "IN THE MIDDLE"]
		"cylinder":
			return "%s at %.0f of %.0f mm, %.1f kN" % ["MEETS SOMETHING" if int(core.read_(n + ".MET")) == 1 else "STANDS" if absf(float(core.read_(n + ".MMS"))) < 1.0 else "MOVES", core.read_(n + ".MM"), core.rows[core.things[n]["row"]][5] * 1000.0, core.read_(n + ".KN")]
		"motor":
			return "TURNS" if absf(core.p[int(core.rows[core.things[n]["row"]][1])]) > 1.0e5 else "NO PRESSURE"
	return "READY"


func lines(c: Vector2i, out: Array[String]) -> void:
	var x: Dictionary = at.get(c, {})
	if x.is_empty():
		return
	var core: FluidCore = x["core"]
	var b: Dictionary = plant.session.buildings[c]
	var own: Dictionary = x["of"][c]
	out.append("%s: %s" % ["Air" if x["air"] else "Oil", ", ".join(range((own["nodes"] as Array).size()).map(func(i: int) -> String: return "%s %.1f bar" % [ports(b["kind"])[i], core.p[own["nodes"][i]] / FluidCore.BAR]))])
	if BuildingDB.INFO[b["kind"]].has("oil_l"):
		out.append("%.0f of %.0f litres of oil, %.0f C" % [core.tank * 1000.0, core.room * 1000.0, core.temp])
	if core.things.has(own["n"]) and core.things[own["n"]].has("dirt"):
		out.append("%.0f %% full of dirt" % (float(core.things[own["n"]]["dirt"]) * 100.0))
	if BuildingDB.INFO[b["kind"]].has("sets"):
		out.append("Set to %s" % CircuitText.setting(b["kind"], b))


# ---------------------------------------------------------------- goods before and behind a machine

class Goods:
	extends RefCounted
	var net: FluidNet = null
	var x: Dictionary = {}

	func _init(n: FluidNet, circuit: Dictionary) -> void:
		net = n
		x = circuit

	## [cell of the machine, FROM, TO, LEFT or RIGHT]
	func _of(place: String) -> Array:
		return [x["places"][place.get_slice("_", 0)], place.get_slice("_", 1)]

	func _next(c: Vector2i, side: String) -> Vector2i:
		var b: Dictionary = net.plant.session.buildings[c]
		return BuildingDB.beyond(c, b, int(b["rot"]) + {"FROM": 2, "TO": 0, "LEFT": 3, "RIGHT": 1}[side])

	func _entry(c: Vector2i) -> Dictionary:
		return net.plant.session.crusher_entry(c)

	func look(place: String) -> String:
		var o: Array = _of(place)
		var b: Dictionary = net.plant.session.buildings[o[0]]
		if b.get("halt", false):
			return ""
		if not (b.get("feed", {}) as Dictionary).is_empty():
			return b["feed"].keys()[0]
		var store: Variant = net.plant.sim.logistics.store_of(_next(o[0], o[1]))
		if store == null or (store as Dictionary).is_empty():
			return ""
		var ids: Array = (store as Dictionary).keys()
		ids.sort()
		return ids[0]

	func take(place: String, id: String) -> bool:
		var o: Array = _of(place)
		var b: Dictionary = net.plant.session.buildings[o[0]]
		if BuildingDB.is_station(b["kind"]):
			Processing._change(_entry(o[0])["in"], id, -1)
			return true
		var from: Variant = b["feed"] if not (b.get("feed", {}) as Dictionary).is_empty() else net.plant.sim.logistics.store_of(_next(o[0], o[1]))
		if from == null or int((from as Dictionary).get(id, 0)) < 1:
			return false
		Processing._change(from, id, -1)
		net.plant.session.dirty = true
		return true

	func room(place: String) -> bool:
		var o: Array = _of(place)
		var g: Dictionary = x["core"].things["%sG" % place.get_slice("_", 0)]
		var id: String = g["has"].keys()[0] if not (g["has"] as Dictionary).is_empty() else look(place.get_slice("_", 0) + "_FROM")
		return id != "" and net.plant.sim.logistics.has_place(_next(o[0], o[1]), id, o[0])

	func put(place: String, id: String) -> bool:
		var o: Array = _of(place)
		var b: Dictionary = net.plant.session.buildings[o[0]]
		if BuildingDB.is_station(b["kind"]):
			Processing._change(_entry(o[0])["out"], id, 1)
			_entry(o[0])["sum"] = int(_entry(o[0]).get("sum", 0)) + 1
			return true
		if o[1] == "FROM":
			Processing._change(b.get_or_add("feed", {}), id, 1)
			return true
		return net.plant.sim.logistics.give(_next(o[0], o[1]), id, o[0])

	func drops(id: String) -> void:
		for name: String in x["places"]: # the jaws that hold nothing any more
			var g: Dictionary = x["core"].things.get(name + "G", {})
			if g.get("k", "") == "jaws" and (g["has"] as Dictionary).has(id):
				Processing._change(net.plant.session.buildings[x["places"][name]].get_or_add("tray", {}), id, 1)
				net.plant.session.count_stat("dropped", 1)
				return

	func many(place: String, id: String) -> int:
		var o: Array = _of(place)
		return 0 if net.plant.session.buildings[o[0]].get("halt", false) else int(_entry(o[0])["in"].get(id, 0))

	func spare(place: String) -> int:
		var made: Dictionary = _entry(_of(place)[0])["out"]
		return Processing.BUFFER_MAX - FluidCore._many(made)
