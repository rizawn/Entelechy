class_name FluidCore
extends RefCounted
## One circuit of oil or air: what is written in FluidText, or what hoses join in the world, worked out by the native
## core (genesis/fluid.h). It also knows what its rods do with goods: press, hold, shove, sort and lift them.
##
## Whoever has goods is the host: look(place) -> item or "", take(place, item) -> bool, room(place) -> bool,
## put(place, item) -> bool, drops(item), many(place, item) and spare(place) -> int.

const BAR: float = 1.0e5
const LPM: float = 1.0e-3 / 60.0
const RANGE: Array = [250.0, 10.0] # bar that a gauge calls 100 %, oil and air
const HOSE: Array = [2.0e-4, 1.0e-4] # m3 that one line holds, oil and air
const COLD: float = 20.0
const HOT: float = 70.0
const NEVER: float = 1.0e6
const PIECE_KG: float = 5.0

enum {PUMP, LINE, CHECK, RELIEF, REDUCER, FLOW, STORE, CYLINDER, MOTOR, LEAK}

var air: bool = false
var nodes: Array[String] = []
var p: PackedFloat64Array = [] # Pa above the open air
var vol: PackedFloat64Array = [] # m3
var rows: Array[PackedFloat64Array] = [] # kind, a, b, 8 values, told, x: what the native core reads
var out: PackedFloat64Array = [] # 7 for each of them: flow, speed, force, J given, J lost, flags, x
var things: Dictionary = {} # name -> {k, row, n, ...}
var room: float = 0.05 # m3 of the reservoir
var tank: float = 0.0
var lost: float = 0.0
var temp: float = COLD
var held: float = 0.0
var err: float = 0.0
var host: Object = null
var sum: Dictionary = {"in": 0.0, "out": 0.0, "heat": 0.0} # J since it was built
var ok: bool = true

var _began: float = -1.0 # m3 there were at first


func _init(of_air: bool, litres: float = 50.0) -> void:
	air = of_air
	room = litres / 1000.0
	tank = 0.0 if air else room * 0.8
	node("AIR" if air else "TANK")


static func written(text: String, of_air: bool, litres: float) -> FluidCore:
	var c: FluidCore = FluidCore.new(of_air, litres)
	for r: Dictionary in FluidText.read(text, of_air)["rows"]:
		c.put(r)
	return c


func node(name: String) -> int:
	var i: int = nodes.find(name)
	if i < 0:
		i = nodes.size()
		nodes.append(name)
		p.append(0.0)
		vol.append(HOSE[int(air)] if i > 0 else 0.0)
	return i


## k of an opening that lets through so much: oil at a loss of 5 bar, air from 6 to 5 bar.
func opening(lpm: float) -> float:
	return lpm * LPM / (sqrt(6.0 * BAR * BAR) if air else sqrt(5.0 * BAR))


func row(kind: int, a: int, b: int, values: Array, told: float = 1.0, x: float = 0.0) -> int:
	var r: PackedFloat64Array = PackedFloat64Array([kind, a, b])
	for i in 8:
		r.append(float(values[i]) if i < values.size() else 0.0)
	r.append_array([told, x])
	rows.append(r)
	return rows.size() - 1


## Adds one thing as FluidText reads it: {k, name, at, v, more}.
func put(r: Dictionary) -> void:
	var v: Dictionary = r["v"]
	var at: Array = (r["at"] as Array).map(func(n: String) -> int: return node(n))
	var t: Dictionary = {"k": r["k"], "row": rows.size(), "at": at}
	var lpm: float = v.get("l/min", [60.0])[0]
	match String(r["k"]):
		"pump", "compressor":
			row(PUMP, at[0], at[1], [lpm * LPM, v["bar"][0] * BAR, 0.65 if air else 0.85, v["kW"][0] * 1000.0], 0.0)
			t["lpm"] = lpm
			t["share"] = 1.0
		"relief":
			row(RELIEF, at[0], at[1], [v["bar"][0] * BAR, 60.0 * LPM / (0.1 * v["bar"][0] * BAR) * (10.0 if air else 1.0)])
		"check":
			row(CHECK, at[0], at[1], [opening(lpm)])
		"reducer":
			row(REDUCER, at[0], at[1], [v["bar"][0] * BAR, opening(400.0 if air else 80.0), (0.2 if air else 3.0) * BAR])
		"flow":
			row(FLOW, at[0], at[1], [lpm * LPM, opening(400.0 if air else 80.0)])
			t["lpm"] = lpm
		"line", "filter", "cooler", "meter":
			row(LINE, at[0], at[1], [opening(lpm)])
			t["lpm"] = lpm
			t["wide"] = opening(lpm)
			if r["k"] == "filter":
				t["dirt"] = 0.0
				row(RELIEF, at[0], at[1], [(1.5 if air else 5.0) * BAR, 60.0 * LPM / BAR]) # a full filter is passed by
			elif r["k"] == "cooler":
				t["kw"] = v["kW"][0]
				t["water"] = 1
		"valve":
			var k: float = opening(lpm if v.has("l/min") else 800.0 if air else 40.0)
			for way: Array in [[0, 2], [3, 1], [0, 3], [2, 1]]: # P-A, B-T, P-B, A-T
				row(LINE, at[way[0]], at[way[1]], [k], 0.0)
			t["middle"] = r["more"][0] if not (r["more"] as Array).is_empty() else "shut"
			if t["middle"] == "idle":
				row(LINE, at[0], at[1], [k], 0.0)
			t["coils"] = [0, 0]
			things[r["name"]] = t
			_spool(t)
		"valve3":
			var k: float = opening(lpm if v.has("l/min") else 800.0 if air else 40.0)
			row(LINE, at[0], at[2], [k], 0.0)
			row(LINE, at[2], at[1], [k], 1.0)
			t["coils"] = [0, 0]
		"gauge":
			pass
		"store":
			row(STORE, at[0], 0, [v["l"][0] / 1000.0, v["bar"][0] * BAR + 101325.0])
		"vessel":
			vol[at[0]] += v["l"][0] / 1000.0
		"motor":
			row(MOTOR, at[0], at[1], [v["cm3"][0] * 1.0e-6 / TAU, 0.9 if not air else 0.75, v["N*m"][0], v.get("N*m*s", [0.01])[0], 600.0])
		"leak":
			row(LEAK, at[0], 0, [0.0])
			t["wide"] = lpm * LPM / (sqrt(100.0 * BAR) if not air else 0.5 * 7.0 * BAR)
		"cylinder":
			var mm: Array = v["mm"]
			var a1: float = PI / 4.0 * mm[0] * mm[0] * 1.0e-6
			row(CYLINDER, at[0], at[1], [a1, a1 - PI / 4.0 * mm[1] * mm[1] * 1.0e-6, mm[2] / 1000.0, 0.0, 0.0, NEVER])
			t["load"] = 0.0
		"load":
			things[r["name"]]["load"] = v["kN"][0] * 1000.0
			rows[things[r["name"]]["row"]][6] = v["kN"][0] * 1000.0
			return
		"spring":
			rows[things[r["name"]]["row"]][7] = v["N/mm"][0] * 1000.0
			return
		"wall", "work":
			var c: PackedFloat64Array = rows[things[r["name"]]["row"]]
			c[8] = v["mm"][0] / 1000.0
			c[9] = v["kN"][0] * 1000.0 if r["k"] == "work" else -1.0
			c[10] = v["mm"][1] / 1000.0 if r["k"] == "work" else 0.0
			return
		_:
			t.merge({"rod": r["more"][0], "places": (r["more"] as Array).slice(1), "has": {}, "done": 0, "bar": v.get("bar", [3.0])[0], "most": int(v.get("n", [10])[0]), "on": 1})
			if r["k"] == "press":
				var e: Dictionary = RecipeDB.RECIPES[r["more"][3]]
				var c: PackedFloat64Array = rows[things[t["rod"]]["row"]]
				t["recipe"] = r["more"][3]
				t["mm"] = float(e.get("mm", 5.0))
				t["at_mm"] = (c[8] if c[8] < c[5] else c[5] * 0.8) * 1000.0
				c[9] = -1.0
				c[10] = 0.0
	t["n"] = rows.size() - int(t["row"])
	things[r["name"]] = t


func _spool(t: Dictionary) -> void:
	var way: int = int(t["coils"][0]) - int(t["coils"][1])
	var i: int = t["row"]
	if t["k"] == "valve3":
		rows[i][11] = float(t["coils"][0])
		rows[i + 1][11] = 1.0 - rows[i][11]
		return
	if t["middle"] == "spring":
		way = 1 if t["coils"][0] == 1 else -1
	for k in 4:
		rows[i + k][11] = float(way == (1 if k < 2 else -1))
	if way == 0 and t["middle"] == "vent":
		rows[i + 1][11] = 1.0
		rows[i + 3][11] = 1.0
	elif t["middle"] == "idle":
		rows[i + 4][11] = float(way == 0)


# ---------------------------------------------------------------- orders and readings

## Tells one thing something; "" or why it does not take that.
func tell(tag: String, v: float) -> String:
	var name: String = tag.get_slice(".", 0)
	var f: String = tag.get_slice(".", 1) if tag.contains(".") else ""
	if name == "TANK" and not air:
		tank = maxf(v, 0.0) / 1000.0
		_began = -1.0
		return ""
	if name == "TEMP":
		temp = v
		return ""
	var t: Dictionary = things.get(name, {})
	if t.is_empty():
		return "there is no %s" % name
	var r: PackedFloat64Array = rows[t["row"]] if t["n"] > 0 else PackedFloat64Array()
	match [String(t["k"]), f]:
		["pump", ""], ["compressor", ""]:
			t["on"] = int(v != 0.0)
			r[11] = t["share"] * float(t["on"])
		["pump", "SPEED"], ["compressor", "SPEED"]:
			t["share"] = clampf(v / 1000.0, 0.0, 1.0)
			r[11] = t["share"] * float(t.get("on", 0))
		["valve", "A"], ["valve", "B"], ["valve3", "A"], ["valve3", ""], ["valve", ""]:
			t["coils"][1 if f == "B" else 0] = int(v != 0.0)
			_spool(t)
		["relief", "SET"], ["reducer", "SET"]:
			r[3] = maxf(v, 0.0) * BAR
		["flow", "SET"]:
			r[3] = maxf(v, 0.0) * LPM
		["flow", "OPEN"]:
			r[11] = clampf(v / 1000.0, 0.0, 1.0)
		["line", "OPEN"]:
			r[11] = clampf(v / 1000.0, 0.0, 1.0)
		["line", ""]:
			r[11] = float(v != 0.0)
		["filter", "DIRT"]:
			t["dirt"] = clampf(v / 1000.0, 0.0, 1.0)
		["cooler", "WATER"]:
			t["water"] = int(v != 0.0)
		["leak", ""]:
			r[3] = t["wide"] * float(v != 0.0)
		["vessel", "BAR"]: # as if it had been filled before
			p[t["at"][0]] = clampf(v, 0.0, 16.0) * BAR
			_began = -1.0
		["motor", "LOAD"]:
			r[5] = maxf(v, 0.0)
		["cylinder", "LOAD"]:
			t["load"] = v * 1000.0
			r[6] = v * 1000.0
		["press", ""], ["jaws", ""], ["push", ""], ["gate", ""], ["lift", ""]:
			t["on"] = int(v != 0.0)
		_:
			return "%s takes no %s" % [name, f]
	return ""


## What a thing says, null when it says no such thing. Numbers in the units they are written with.
func read_(tag: String) -> Variant:
	var name: String = tag.get_slice(".", 0)
	var f: String = tag.get_slice(".", 1) if tag.contains(".") else ""
	match name:
		"TANK":
			return tank * 1000.0 if not air else null
		"TEMP":
			return temp
		"LOST":
			return lost * 1000.0
		"BALANCE": # litres that nobody can account for
			return absf(tank + held + lost - _began) * 1000.0 if _began >= 0.0 else 0.0
		"KJ_IN":
			return sum["in"] / 1000.0
		"KJ_OUT":
			return sum["out"] / 1000.0
		"KJ_HEAT":
			return sum["heat"] / 1000.0
	if not things.has(name):
		return p[nodes.find(name)] / BAR if nodes.has(name) and f in ["", "BAR"] else null
	var t: Dictionary = things[name]
	var i: int = int(t["row"]) * 7
	var o: PackedFloat64Array = out.slice(i, i + 7) if t["n"] > 0 and out.size() >= i + 7 else PackedFloat64Array([0, 0, 0, 0, 0, 0, 0])
	var flags: int = int(o[5])
	match [String(t["k"]), f]:
		["pump", "LPM"], ["compressor", "LPM"], ["line", "LPM"], ["filter", "LPM"], ["cooler", "LPM"], ["meter", "LPM"], ["flow", "LPM"], ["check", "LPM"], ["relief", "LPM"], ["reducer", "LPM"], ["leak", "LPM"]:
			return o[0] / LPM
		["pump", "KW"], ["compressor", "KW"]:
			return -o[3] / 0.1 / 1000.0
		["pump", "DRY"]:
			return int(flags & 16 != 0)
		["pump", "STUCK"], ["compressor", "STUCK"]:
			return int(flags & 8 != 0)
		["pump", ""], ["compressor", ""]:
			return int(rows[t["row"]][11] > 0.0)
		["relief", "OPEN"]:
			return int(o[0] > 0.5 * LPM)
		["valve", "A"], ["valve", "B"], ["valve3", "A"]:
			return t["coils"][1 if f == "B" else 0]
		["valve", "LPM"]: # from P to whichever side is fed
			return (o[0] + out[i + 14]) / LPM if out.size() > i + 14 else 0.0
		["filter", "DIRT"]:
			return roundi(t["dirt"] * 1000.0)
		["filter", "DROP"], ["line", "DROP"], ["cooler", "DROP"]:
			return (p[t["at"][0]] - p[t["at"][1]]) / BAR
		["gauge", "BAR"]:
			return p[t["at"][0]] / BAR
		["gauge", ""]:
			return clampi(roundi(p[t["at"][0]] / BAR / RANGE[int(air)] * 1000.0), 0, 1000)
		["meter", ""]:
			return clampi(roundi(absf(o[0]) / LPM / t["lpm"] * 1000.0), 0, 1000)
		["vessel", "BAR"]:
			return p[t["at"][0]] / BAR
		["store", "L"]:
			return rows[t["row"]][12] * 1000.0
		["store", "KJ"]:
			var r: PackedFloat64Array = rows[t["row"]]
			return (r[4] * r[3] * log(r[3] / maxf(r[3] - r[12], 1.0e-9)) - 101325.0 * r[12]) / 1000.0
		["motor", "RPM"]:
			return o[1] * 60.0 / TAU
		["motor", "NM"]:
			return o[2]
		["motor", "KW"]:
			return o[1] * o[2] / 1000.0
		["motor", "STUCK"]:
			return int(flags & 8 != 0)
		["cylinder", "MM"]:
			return rows[t["row"]][12] * 1000.0
		["cylinder", "MMS"]:
			return o[1] * 1000.0
		["cylinder", "KN"]:
			return o[2] / 1000.0
		["cylinder", "HOME"]:
			return int(rows[t["row"]][12] < 0.002)
		["cylinder", "END"]:
			return int(rows[t["row"]][12] > rows[t["row"]][5] - 0.002)
		["cylinder", "MET"]:
			return int(flags & 4 != 0)
		["cylinder", "TIGHT"]: # it presses with at least half of what the usual pressure would give
			return int(flags & 4 != 0 and o[2] > 0.5 * (5.0 if air else 80.0) * BAR * rows[t["row"]][3])
		["cylinder", "STUCK"]:
			return int(flags & 8 != 0)
		["press", "PART"], ["jaws", "HELD"], ["push", "PART"], ["lift", "PART"]:
			return int(not (t["has"] as Dictionary).is_empty())
		["push", "JAM"]:
			return int(t.get("jam", 0))
		["press", "DONE"], ["jaws", "DONE"], ["push", "DONE"], ["gate", "DONE"], ["lift", "DONE"]:
			return t["done"]
	return null


## Everything one of a kind can be wired to or from.
const TAGS: Dictionary = {"pump": ["", "SPEED", "DRY", "STUCK"], "compressor": ["", "SPEED", "STUCK"], "relief": ["OPEN"], "valve": ["", "A", "B"], "valve3": ["", "A"], "line": ["", "OPEN"], "flow": ["OPEN"],
	"filter": ["DIRT"], "cooler": ["WATER"], "meter": [""], "gauge": [""], "motor": ["STUCK"], "cylinder": ["HOME", "END", "MET", "TIGHT", "STUCK"],
	"press": ["", "PART", "DONE"], "jaws": ["", "HELD", "DONE"], "push": ["", "PART", "JAM", "DONE"], "gate": ["", "DONE"], "lift": ["", "PART", "DONE"], "leak": [""]}


static func tags_of(rows_: Array) -> Array:
	var all: Array = ["TEMP", "TANK"]
	for r: Dictionary in rows_:
		for f: String in TAGS.get(r["k"], []):
			all.append(r["name"] + ("." + f if f != "" else ""))
	return all


# ---------------------------------------------------------------- running

func step(dt: float = 0.1) -> void:
	for name: String in things:
		var t: Dictionary = things[name]
		if t["k"] == "filter":
			rows[t["row"]][3] = t["wide"] * (1.0 - 0.9 * t["dirt"])
		elif t["k"] == "pump": # hot oil slips through
			rows[t["row"]][3] = t["lpm"] * LPM * clampf(1.0 - 0.02 * (temp - HOT + 10.0), 0.3, 1.0)
	var a: PackedFloat64Array = PackedFloat64Array([float(air), nodes.size(), tank, 0.0 if air else room * 0.05, dt, 3 if air else 5])
	for i in nodes.size():
		a.append(p[i])
		a.append(vol[i])
	var b: PackedFloat64Array = PackedFloat64Array()
	for r: PackedFloat64Array in rows:
		b.append_array(r)
	var res: PackedFloat64Array = SimBridge.plant_step(11, a, b)
	ok = res.size() == 4 + nodes.size() + 7 * rows.size()
	if not ok:
		return
	if _began < 0.0:
		_began = tank + _held_now() + lost
	err = res[0]
	tank = res[1]
	lost += res[2]
	held = res[3]
	for i in nodes.size():
		p[i] = res[4 + i]
	out = res.slice(4 + nodes.size())
	var heat: float = 0.0
	for i in rows.size():
		rows[i][12] = out[i * 7 + 6]
		if out[i * 7 + 3] < 0.0 and rows[i][0] == PUMP:
			sum["in"] -= out[i * 7 + 3]
		else:
			sum["out"] += out[i * 7 + 3]
		heat += out[i * 7 + 4]
	sum["heat"] += heat
	if not air:
		var takes: float = maxf(tank, 0.001) * 1000.0 * 0.88 * 1900.0 # J per degree
		var away: float = 12.0 * (temp - COLD)
		for name: String in things:
			var t: Dictionary = things[name]
			if t["k"] == "cooler" and t["water"] == 1:
				away += t["kw"] * 1000.0 * (temp - COLD) / 40.0 * clampf(absf(out[t["row"] * 7]) / LPM / t["lpm"] * 2.0, 0.0, 1.0)
		temp += (heat - away * dt) / takes
	for name: String in things:
		var t: Dictionary = things[name]
		if t["k"] == "filter":
			t["dirt"] = minf(t["dirt"] + absf(out[t["row"] * 7]) * dt / 20.0, 1.0) # full after 20 m3
		elif t.has("places") and host != null:
			_goods(t)


## What the lines, chambers and bladders hold before the first step.
func _held_now() -> float:
	var k: float = 101325.0 if air else 4.0e8
	var v: PackedFloat64Array = vol.duplicate()
	var all: float = 0.0
	for r: PackedFloat64Array in rows:
		if r[0] == CYLINDER:
			v[int(r[1])] += r[3] * r[12]
			v[int(r[2])] += r[4] * (r[5] - r[12])
		elif r[0] == STORE:
			all += r[12]
	for i in nodes.size():
		all += v[i] * (1.0 + p[i] / k)
	return all


func mm_of(rod: String) -> float:
	return rows[things[rod]["row"]][12] * 1000.0


func _goods(t: Dictionary) -> void:
	var c: PackedFloat64Array = rows[things[t["rod"]]["row"]]
	var home: bool = c[12] < 0.002
	var end: bool = c[12] > minf(c[5], c[8]) - 0.002
	var from: String = t["places"][0]
	var to: String = t["places"][1]
	var has: Dictionary = t["has"]
	t["done"] = 0
	match String(t["k"]):
		"press":
			if has.is_empty():
				if home and t["on"] == 1 and _all_there(t["recipe"], from) and _room_for(t["recipe"], to):
					for id: String in RecipeDB.RECIPES[t["recipe"]]["in"]:
						for _i in int(RecipeDB.RECIPES[t["recipe"]]["in"][id]):
							host.take(from, id)
					has[t["recipe"]] = 1
					_under(t)
			elif not t.has("made") and c[12] * 1000.0 >= t["at_mm"] + t["mm"] - 0.01:
				t["made"] = true
				t["done"] = 1
			elif t.has("made") and home:
				for id: String in RecipeDB.RECIPES[t["recipe"]]["out"]:
					for _i in int(RecipeDB.RECIPES[t["recipe"]]["out"][id]):
						host.put(to, id)
				t["count"] = int(t.get("count", 0)) + 1
				t.erase("made")
				has.clear()
				c[9] = -1.0
				c[10] = 0.0
		"jaws":
			var bar: float = p[t["at"][0]] / BAR
			if has.is_empty():
				var id: String = host.look(from) if home and bar >= t["bar"] else ""
				if id != "" and host.take(from, id):
					has[id] = 1
			elif bar < t["bar"] * 0.6:
				var id: String = has.keys()[0]
				if not (host.put(from, id) if home else end and host.put(to, id)):
					host.drops(id)
				elif end:
					t["done"] = 1
				has.clear()
			_weigh(t, c, has)
		"push":
			if has.is_empty() and home and t["on"] == 1:
				var id: String = host.look(from)
				if id != "" and host.take(from, id):
					has[id] = 1
			var stuck: bool = not has.is_empty() and not host.room(to)
			t["jam"] = int(stuck and c[12] > 0.01)
			c[8] = maxf(c[5] * 0.25, c[12]) if stuck else NEVER # what cannot go on stops the rod
			c[9] = -1.0
			if end and not has.is_empty() and host.put(to, has.keys()[0]):
				has.clear()
				t["done"] = 1
		"gate":
			t["wait"] = int(t.get("wait", 0)) - 1
			if t["on"] == 1 and t["wait"] <= 0 and (home or end):
				var id: String = host.look(from)
				var side: String = t["places"][1] if home else t["places"][2]
				if id != "" and host.room(side) and host.take(from, id):
					host.put(side, id)
					t["wait"] = 5
					t["done"] = 1
		"lift":
			if home and t["on"] == 1:
				var id: String = host.look(from)
				if id != "" and _many(has) < t["most"] and host.take(from, id):
					has[id] = int(has.get(id, 0)) + 1
			elif end and not has.is_empty():
				var id: String = has.keys()[0]
				if host.put(to, id):
					Processing._change(has, id, -1)
					t["done"] = int(has.is_empty())
			_weigh(t, c, has)


func _weigh(t: Dictionary, c: PackedFloat64Array, has: Dictionary) -> void:
	c[6] = float(things[t["rod"]]["load"]) + _many(has) * PIECE_KG * 9.81


static func _many(has: Dictionary) -> int:
	return has.values().reduce(func(n: int, x: int) -> int: return n + x, 0)


func _all_there(recipe: String, place: String) -> bool:
	return (RecipeDB.RECIPES[recipe]["in"] as Dictionary).keys().all(func(id: String) -> bool: return host.many(place, id) >= int(RecipeDB.RECIPES[recipe]["in"][id]))


func _room_for(recipe: String, place: String) -> bool:
	return (RecipeDB.RECIPES[recipe]["out"] as Dictionary).values().reduce(func(n: int, x: int) -> int: return n + x, 0) <= host.spare(place)


# ---------------------------------------------------------------- saving

const KEEPS: PackedStringArray = ["on", "share", "dirt", "water", "coils", "has", "made", "count", "load"]


## What one thing remembers.
func kept(name: String) -> Dictionary:
	var one: Dictionary = {}
	for k: String in KEEPS:
		if things[name].has(k):
			one[k] = things[name][k].duplicate() if things[name][k] is Dictionary or things[name][k] is Array else things[name][k]
	return one


## Whether that could be such a thing, for what comes out of a file.
static func fits(one: Dictionary) -> bool:
	for k: String in one:
		var v: Variant = one[k]
		if not KEEPS.has(k) or k == "has" and (not v is Dictionary or not (v as Dictionary).keys().all(func(id: Variant) -> bool: return ItemDB.is_item(String(id)) or RecipeDB.RECIPES.has(String(id))) or not (v as Dictionary).values().all(func(n: Variant) -> bool: return GameSession._int_in(n, 1, 99) != null)) \
				or k == "coils" and (not v is Array or (v as Array).size() != 2 or not (v as Array).all(func(n: Variant) -> bool: return GameSession._int_in(n, 0, 1) != null)) or k == "made" and not v is bool \
				or not k in ["has", "coils", "made"] and not GameSession._number(v, 1.0e9):
			return false
	return true


## Gives one thing its memory back, whatever its text says now about pressures and sizes.
func back(name: String, one: Dictionary) -> void:
	var t: Dictionary = things[name]
	for k: String in one:
		if not t.has(k) and k != "made":
			continue
		if k == "has":
			for id: String in one[k]:
				t["has"][id] = int(one[k][id])
		elif k == "coils":
			t[k] = [int(one[k][0]), int(one[k][1])]
		else:
			t[k] = one[k]
	if t.has("coils"):
		_spool(t)
	if t["k"] == "press" and not (t["has"] as Dictionary).is_empty():
		t["recipe"] = t["has"].keys()[0]
		_under(t)


## Lays a piece under the ram.
func _under(t: Dictionary) -> void:
	var c: PackedFloat64Array = rows[things[t["rod"]]["row"]]
	var e: Dictionary = RecipeDB.RECIPES[t["recipe"]]
	t["mm"] = float(e.get("mm", 5.0))
	c[8] = t["at_mm"] / 1000.0
	c[9] = float(e["kn"]) * 1000.0
	c[10] = t["mm"] / 1000.0


## All that is not said by the text: pressures, rods, coils, goods.
func state() -> Dictionary:
	var its: Dictionary = {}
	for name: String in things:
		its[name] = kept(name)
	return {"p": Array(p), "x": rows.map(func(r: PackedFloat64Array) -> float: return r[12]), "told": rows.map(func(r: PackedFloat64Array) -> Array: return Array(r.slice(3, 12))), "tank": tank, "lost": lost, "temp": temp, "began": _began, "things": its}


## Takes such a state back; false when it does not fit this circuit.
func again(s: Variant) -> bool:
	if not s is Dictionary or not s.get("p") is Array or (s["p"] as Array).size() != p.size() or not s.get("x") is Array or (s["x"] as Array).size() != rows.size() or not s.get("told") is Array or (s["told"] as Array).size() != rows.size():
		return false
	for i in p.size():
		p[i] = clampf(float(s["p"][i]), -1.0e5, 1.0e8)
	for i in rows.size():
		rows[i][12] = float(s["x"][i])
		for k in 9:
			rows[i][3 + k] = float(s["told"][i][k])
	tank = float(s["tank"])
	lost = float(s["lost"])
	temp = float(s["temp"])
	_began = float(s["began"])
	for name: String in things:
		var one: Variant = s["things"].get(name)
		if not one is Dictionary:
			return false
		for k: String in one:
			things[name][k] = one[k]
		if things[name].has("has"):
			for id: String in things[name]["has"]:
				things[name]["has"][id] = int(things[name]["has"][id])
		if things[name].has("coils"):
			things[name]["coils"] = [int(one["coils"][0]), int(one["coils"][1])]
	return true
