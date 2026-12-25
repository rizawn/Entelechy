class_name PlantSim
extends RefCounted
## Water, steam, fires and current, ten times a second. This class only decides what is
## connected to what and keeps the amounts in the buildings; every flow, boiling, burning and
## current comes from SimBridge.plant_step (genesis/plant.h).
## Connected pipes of one line form one vessel. Water pipes act as a standpipe: how full the line
## is tells its pressure as a height. Steam pressure is a fill fraction, a game value.

const STEP: float = 0.1
const TICKS: int = 6
const PIPE_SPAN: float = 20.0
const LINES: Dictionary = {"water": ["water_pipe", "fluid_junction", "water_valve", "siphon_valve", "solenoid_valve", "drain_valve", "water_meter"],
	"steam": ["steam_pipe", "steam_elbow", "steam_junction", "steam_valve", "steam_relief", "steam_gauge", "steam_exhaust", "steam_main", "steam_main_junction", "isolation_valve", "steam_solenoid_valve"]}
const VALVES: PackedStringArray = ["water_valve", "siphon_valve", "solenoid_valve", "steam_valve", "isolation_valve", "steam_solenoid_valve"]
const STEAM_W: float = 2400.0 # through one port
const SEGMENT_LOSS_W: float = 4.0
const VENT_W: float = 3000.0
const LIMIT: float = 0.9 # fill at which a relief opens
const STEAM_EFF: float = 0.2 # shaft work from steam; the rest leaves with the exhaust
const HAND_PUMP_L: float = 0.4 # per second
const BEAM_L: float = 0.5 # per turn
const STEAM_PUMP_L: float = 0.6 # per second
const STEAM_PUMP_EFF: float = 0.2
const DRAIN_L: float = 2.0 # per second
const PUMP_EFF: float = 0.6
const HOSE_L: float = 0.5 # per metre
const LATEX_S: float = 40.0 # seconds per piece
const CUP: int = 8

var sim: MechSim = null
var session: GameSession = null
var current: Circuits = Circuits.new(self)
var trains: Trains = null
var pouring: Pouring = null
var boards: Electronics = null
var fluids: FluidNet = null
## Joules a machine has drawn from its store since the last step (shaft work, not yet converted).
var drawn: Dictionary = {}
## Torque that pumps and dynamos ask of their shaft, N*m.
var loads: Dictionary = {}
## What the last step found, per cell, for texts and pictures.
var seen: Dictionary = {}

var _nets: Dictionary = {} # medium -> {of: {cell: vessel}, cells: [[...]], edges: [[a, b, kind, crest, volume, link]]}
var _fires: Array[Vector2i] = []
var _pumps: Array = [] # [cell, water vessel behind, in front]
var _taps: Array[Vector2i] = []
var heat: WasteHeat = WasteHeat.new(self)


func _init(s: MechSim) -> void:
	sim = s
	session = s.session
	trains = Trains.new(self)
	pouring = Pouring.new(self)
	boards = Electronics.new(self)
	fluids = FluidNet.new(self)


func count(entry: String, amount: float) -> void:
	session.ledger[entry] = float(session.ledger.get(entry, 0.0)) + amount


static func has(kind: String, medium: String) -> bool:
	return BuildingDB.INFO[kind].has(medium)


static func capacity(b: Dictionary, medium: String) -> float:
	return float(BuildingDB.INFO[b["kind"]].get("litres" if medium == "water" else "joules", 0.0))


## Pressure of the steam in a machine or line, 0..1.
static func pressure(b: Dictionary) -> float:
	return float(b.get("steam", 0.0)) / maxf(capacity(b, "steam"), 1.0)


static func band(p: float) -> String:
	return "empty" if p < 0.02 else "low" if p < 0.2 else "nominal" if p < LIMIT else "at its limit"


# ---------------------------------------------------------------- what is connected

## Call when buildings or links changed.
func refresh() -> void:
	_fires.clear()
	_pumps.clear()
	_taps.clear()
	seen.clear()
	loads.clear()
	var cells: Array = session.buildings.keys()
	cells.sort()
	for c: Vector2i in cells:
		var info: Dictionary = BuildingDB.INFO[session.buildings[c]["kind"]]
		if info.has("fire"):
			_fires.append(c)
		if session.buildings[c]["kind"] == "tree_tap":
			_taps.append(c)
	heat.refresh(cells)
	trains.refresh()
	pouring.refresh()
	current.refresh(cells)
	boards.refresh(cells)
	fluids.refresh(cells)
	for medium: String in LINES:
		_nets[medium] = _connect(medium, cells)


## After oil was poured in.
func refresh_fluids() -> void:
	var cells: Array = session.buildings.keys()
	cells.sort()
	fluids.refresh(cells)


func _connect(medium: String, cells: Array) -> Dictionary:
	var of: Dictionary = {}
	var groups: Array = []
	for c: Vector2i in cells:
		var kind: String = session.buildings[c]["kind"]
		if not has(kind, medium) or of.has(c) or (medium == "water" and has(kind, "lift")):
			continue
		of[c] = groups.size()
		var group: Array[Vector2i] = [c]
		groups.append(group)
		if not _is_line(c, medium):
			continue
		var i: int = 0
		while i < group.size():
			for n: Vector2i in _mates(group[i], medium):
				if not of.has(n) and _is_line(n, medium) and _bore(n) == _bore(c): # a wide main is its own vessel
					of[n] = groups.size() - 1
					group.append(n)
			i += 1
	var edges: Array = []
	for c: Vector2i in cells:
		var b: Dictionary = session.buildings[c]
		if not has(b["kind"], medium):
			continue
		if (medium == "water" and has(b["kind"], "lift")):
			var ends: Array = [-1, -1]
			for i in 2:
				var side: Vector2i = c + BuildingDB.dir_of(int(b["rot"])) * (1 if i == 1 else -1)
				var n: Vector2i = session.covers.get(side, side)
				if _mates(c, medium).has(n) and of.has(n):
					ends[i] = of[n]
			_pumps.append([c, ends[0], ends[1]])
			continue
		if shut(b):
			continue
		for n: Vector2i in _mates(c, medium):
			if of.has(n) and of[n] > of[c] and not shut(session.buildings[n]):
				edges.append([of[c], of[n], 0, 0.0, 0.0, null, minf(_bore(c), _bore(n)), _one_way(c, n)])
		for l: Dictionary in b.get("links", []):
			if BuildingDB.LINKS[l["item"]] == medium and of[l["to"]] != of[c] and not shut(session.buildings[l["to"]]):
				edges.append([of[c], of[l["to"]], 1 if medium == "water" else 0, _crest(c, l["to"]), hose_litres(l), l, 1.0, 0])
	return {"of": of, "cells": groups, "edges": edges}


static func hose_litres(l: Dictionary) -> float:
	return HOSE_L * int(l["n"])


## Size of a machine's steam ports, 1 for ordinary pipe.
func _bore(c: Vector2i) -> float:
	return float(BuildingDB.INFO[session.buildings[c]["kind"]].get("flow", 1.0))


## A check valve passes water from its back to its front: 1 when that is a to b, -1 for b to a.
func _one_way(a: Vector2i, b: Vector2i) -> int:
	for pair: Array in [[a, b, 1], [b, a, -1]]:
		var v: Dictionary = session.buildings[pair[0]]
		if v["kind"] == "check_valve":
			return int(pair[2]) if (pair[0] as Vector2i) + BuildingDB.dir_of(v["rot"]) == session.covers.get(pair[1], pair[1]) else -int(pair[2])
	return 0


static func shut(b: Dictionary) -> bool:
	return VALVES.has(b["kind"]) and not b.get("on", not EraThree.el_of(b["kind"]).get("opens", false)) # a magnetic one is shut until its coil lifts it


func _is_line(c: Vector2i, medium: String) -> bool:
	return LINES[medium].has(session.buildings[c]["kind"]) and not shut(session.buildings[c])


## Machines whose port of this medium meets one of this machine's.
func _mates(c: Vector2i, medium: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for side: Array in BuildingDB.pipe_sides(c, session.buildings[c], medium):
		var at: Vector2i = side[0] + BuildingDB.DIRS[side[1]]
		var n: Vector2i = session.covers.get(at, at)
		if session.buildings.has(n) and not out.has(n) \
				and BuildingDB.pipe_sides(n, session.buildings[n], medium).has([at, (int(side[1]) + 2) % 4]):
			out.append(n)
	return out


## A neighbour that carries the other medium, or no port on this side: what the player should know.
func misfit(c: Vector2i) -> String:
	for medium: String in LINES:
		for side: Array in BuildingDB.pipe_sides(c, session.buildings[c], medium):
			var at: Vector2i = side[0] + BuildingDB.DIRS[side[1]]
			var n: Vector2i = session.covers.get(at, at)
			if session.buildings.has(n) and not heat.serves(c, n) and not BuildingDB.pipe_sides(n, session.buildings[n], medium).has([at, (int(side[1]) + 2) % 4]):
				for other: String in LINES:
					if other != medium and BuildingDB.pipe_sides(n, session.buildings[n], other).has([at, (int(side[1]) + 2) % 4]):
						return "%s next to it carries %s, this port carries %s" % [BuildingDB.display_name(session.buildings[n]["kind"]), other, medium]
	return ""


## Highest point a hose has to pass between two machines.
func _crest(a: Vector2i, b: Vector2i) -> float:
	var top: float = maxf(_foot(a), _foot(b))
	for i in range(1, BuildingDB.LINK_MAX):
		var p: Vector2 = Vector2(a).lerp(Vector2(b), float(i) / BuildingDB.LINK_MAX)
		top = maxf(top, _foot(Vector2i(p.round())))
	return top + 0.3


func _foot(c: Vector2i) -> float:
	return sim.build.model_position(c).y


## [base, span, may give, may take] of a machine's water.
func _water_shape(c: Vector2i, kind: String) -> Array:
	var y: float = _foot(c)
	match kind:
		"water_intake":
			return [sim.build.chunks.gen.water_level(), 0.0, true, false]
		"fill_funnel":
			return [y + 0.5, 0.4, true, false]
		"water_tank":
			return [y + 0.1, 0.9, true, true]
		"industrial_tank":
			return [y + 0.1, 2.4, true, true]
		"condenser":
			return [y + 0.3, 0.4, true, false]
	if not LINES["water"].has(kind) and kind != "check_valve": # boilers and machines that use it up
		return [y + 0.5, 0.4, false, true]
	return [y + 0.2, PIPE_SPAN, true, true]


# ---------------------------------------------------------------- one step

func step() -> void:
	_settle_drawn()
	_burn()
	_flow("water")
	_flow("steam")
	trains.step()
	pouring.step(STEP)
	boards.step()
	fluids.step()
	current.step()
	boards.begin()
	_tap()


## Turns the shaft work of the last ticks into steam or charge taken from the machine's store.
func _settle_drawn() -> void:
	for c: Vector2i in drawn:
		if not session.buildings.has(c):
			continue
		var b: Dictionary = session.buildings[c]
		var work: float = drawn[c]
		match BuildingDB.like(b["kind"]):
			"steam_crank", "steam_engine":
				heat.condense(c, use_steam(b, work / float(BuildingDB.INFO[b["kind"]].get("eff", STEAM_EFF))), work)
				count("shaft_from_steam", work)
			_:
				current.settle(c, work)
	drawn.clear()


## Takes up to `joules` of steam out of a machine; what it did not turn into work is exhaust.
func use_steam(b: Dictionary, joules: float) -> float:
	var n: float = minf(joules, float(b.get("steam", 0.0)))
	b["steam"] = float(b.get("steam", 0.0)) - n
	count("steam_used", n)
	return n


## Pushes the next piece of fuel into the fire when it needs one.
func _feed(b: Dictionary) -> void:
	if float(b.get("fuel", 0.0)) >= 500.0 * size_of(b) or Logistics.fuel_count(b) == 0:
		return
	var id: String = (b["coals"] as Dictionary).keys()[0]
	Processing._change(b["coals"], id, -1)
	b["fuel"] = float(b.get("fuel", 0.0)) + BuildingDB.FUELS[id]
	count("fuel", BuildingDB.FUELS[id])


static func size_of(b: Dictionary) -> float:
	return float(BuildingDB.INFO[b["kind"]].get("scale", 1.0))


func _burn() -> void:
	for c: Vector2i in _fires:
		var b: Dictionary = session.buildings[c]
		var fuel: float = 0.0
		var size: float = size_of(b)
		if BuildingDB.like(b["kind"]) == "boiler":
			var open: bool = b.get("on", true)
			if open and float(b.get("water", 0.0)) >= size and pressure(b) < 0.99:
				_feed(b)
			var r: PackedFloat64Array = SimBridge.plant_step(1, PackedFloat64Array([b.get("water", 0.0), b.get("heat", 0.0), b.get("steam", 0.0), b.get("fuel", 0.0)]), PackedFloat64Array([float(open), size]))
			if r.size() != 7:
				continue
			b["water"] = r[0]
			b["heat"] = r[1]
			b["steam"] = r[2]
			b["fuel"] = r[3]
			fuel = r[4]
			count("lost", r[5] - heat.catch_from(c, r[5]))
			count("boiled", r[6])
			seen[c] = {"burn": r[4] / STEP}
		else:
			var e: Dictionary = session.crusher_entry(c)
			var wants: bool = Processing.can_work(e) and fitted(b)
			if wants:
				_feed(b)
			elif float(b.get("heat", 0.0)) <= 0.0:
				seen[c] = {"burn": 0.0}
				continue
			var r: PackedFloat64Array = SimBridge.plant_step(2, PackedFloat64Array([b.get("fuel", 0.0), b.get("heat", 0.0)]), PackedFloat64Array([float(wants), size]))
			if r.size() != 5:
				continue
			b["fuel"] = r[0]
			b["heat"] = r[1] if r[1] > 1.0 else 0.0
			fuel = r[2]
			count("fire_work", r[3])
			count("lost", r[4] - heat.catch_from(c, r[4]) + (r[1] if r[1] <= 1.0 else 0.0))
			seen[c] = {"burn": r[2] / STEP}
			e["joule"] = float(e.get("joule", 0.0)) + r[3]
			var runs: int = 0
			while float(e["joule"]) >= float(Processing.recipe_of(e)["heat"]) and Processing.can_work(e):
				e["joule"] = float(e["joule"]) - float(Processing.recipe_of(e)["heat"])
				Processing.drink(session, e)
				Processing.finish(e)
				runs += 1
			if runs > 0:
				sim.finished(c, runs)
		session.dirty = session.dirty or fuel > 0.0
		if (BuildingDB.INFO[b["kind"]].get("burns", [""]) as Array).is_empty():
			continue # glowing wire leaves no ash
		b["burnt"] = float(b.get("burnt", 0.0)) + fuel
		if float(b["burnt"]) >= BuildingDB.ASH_J:
			b["burnt"] = float(b["burnt"]) - BuildingDB.ASH_J
			Processing._change(b.get_or_add("tray", {}) if BuildingDB.like(b["kind"]) == "boiler" else session.crusher_entry(c)["out"], "ash", 1)
	heat.boil()


static func fitted(b: Dictionary) -> bool:
	return not BuildingDB.INFO[b["kind"]].has("fit") or b.get("fit", false)


func _flow(medium: String) -> void:
	var net: Dictionary = _nets[medium]
	var groups: Array = net["cells"]
	if groups.is_empty():
		return
	var v: PackedFloat64Array = PackedFloat64Array()
	var rules: Array = [] # per vessel: level, may give, may take
	for g: Array in groups:
		var b: Dictionary = session.buildings[g[0]]
		var cap: float = 0.0
		var amount: float = 0.0
		for c: Vector2i in g:
			cap += capacity(session.buildings[c], medium)
			amount += float(session.buildings[c].get(medium, 0.0))
		amount = minf(amount, cap)
		var shape: Array = [0.0, 1.0, BuildingDB.like(b["kind"]) in ["boiler", "steam_buffer"] or b["kind"] == "heat_exchanger" or LINES[medium].has(b["kind"]), BuildingDB.like(b["kind"]) != "boiler" and b["kind"] != "heat_exchanger"]
		var leak: float = 0.0
		if medium == "water":
			shape = _water_shape(g[0], b["kind"])
			for c: Vector2i in g:
				if session.buildings[c]["kind"] == "drain_valve" and session.buildings[c].get("on", false):
					leak += DRAIN_L * cap / maxf(amount, 0.01) # the core leaks by how full a line is
		elif LINES[medium].has(b["kind"]):
			leak = SEGMENT_LOSS_W * g.size()
			for c: Vector2i in g:
				var k: String = session.buildings[c]["kind"]
				if (k == "steam_relief" and amount > LIMIT * cap) or (k == "steam_exhaust" and session.buildings[c].get("on", false)):
					leak += VENT_W
		v.append_array([cap, amount, shape[0], shape[1], leak])
		rules.append([shape[0] + (shape[1] * amount / cap if cap > 0.0 else 0.0), shape[2], shape[3]])
	var e: PackedFloat64Array = PackedFloat64Array()
	for d: Array in net["edges"]:
		var high: int = d[0] if rules[d[0]][0] >= rules[d[1]][0] else d[1]
		var open: bool = (int(d[7]) == 0 or (high == d[0]) == (int(d[7]) > 0)) and rules[high][1] and rules[d[1] if high == d[0] else d[0]][2]
		var rate: float = 0.0 if not open else 40000.0 * d[6] if medium == "steam" else 0.5 if d[2] == 1 else 2.0
		e.append_array([d[0], d[1], d[2], rate, STEAM_W * d[6] if medium == "steam" else 0.6 if d[2] == 1 else 2.0, d[3], d[4], minf(d[5]["fill"], d[4]) if d[2] == 1 else 0.0])
	if medium == "water":
		for p: Array in _pumps:
			if p[1] >= 0 and p[2] >= 0 and p[1] != p[2]:
				e.append_array([p[1], p[2], 2, _pump_litres(p[0]), BuildingDB.INFO[session.buildings[p[0]]["kind"]]["lift"], 0.0, 0.0, 0.0])
	var r: PackedFloat64Array = SimBridge.plant_step(0, v, e)
	if r.size() != 2 * groups.size() + e.size() / 8 * 3:
		AppLog.error("plant", "the core refused a %s step" % medium)
		return
	for i in groups.size():
		var cap: float = v[i * 5]
		if cap <= 0.0:
			continue
		count("steam_lost" if medium == "steam" else "spilled", r[i * 2 + 1])
		for c: Vector2i in groups[i]:
			session.buildings[c][medium] = r[i * 2] * capacity(session.buildings[c], medium) / cap
	var through: Array[float] = []
	through.resize(groups.size())
	var at: int = groups.size() * 2
	for d: Array in net["edges"]:
		if d[2] == 1:
			d[5]["fill"] = r[at + 1]
			d[5]["flow"] = r[at] / STEP
			if r[at + 2] > 0.0:
				count("spilled", r[at + 2])
		if medium == "water" and v[d[0] * 5] <= 0.0:
			count("drawn_water", r[at] + (r[at + 1] - e[(at - groups.size() * 2) / 3 * 8 + 7] if d[2] == 1 else 0.0))
		for i in 2:
			through[d[i]] += absf(r[at]) / STEP * 0.5
		at += 3
	if medium == "water":
		for p: Array in _pumps:
			var moved: float = 0.0
			var lift: float = 0.0
			if p[1] >= 0 and p[2] >= 0 and p[1] != p[2]:
				moved = r[at]
				lift = r[at + 2]
				for i in 2:
					through[p[i + 1]] += moved / STEP * 0.5
				if v[p[1] * 5] <= 0.0:
					count("drawn_water", moved)
				at += 3
			seen[p[0]] = {"flow": moved / STEP, "lift": lift, "joined": p[1] >= 0 and p[2] >= 0}
			var pump: Dictionary = session.buildings[p[0]]
			if pump["kind"] == "steam_pump":
				use_steam(pump, 9.81 * moved * lift / STEAM_PUMP_EFF)
			elif BuildingDB.turns(pump["kind"]):
				loads[p[0]] = 9.81 * _stroke(pump) * lift / (TAU * PUMP_EFF) if moved > 0.0 else 0.0
	for i in groups.size():
		for c: Vector2i in groups[i]:
			if not (BuildingDB.like(session.buildings[c]["kind"]) == "boiler" or session.buildings[c]["kind"] == "steam_pump") if medium == "steam" else LINES["water"].has(session.buildings[c]["kind"]):
				seen[c] = {"flow": through[i]}


func _pump_litres(c: Vector2i) -> float:
	if session.buildings[c]["kind"] == "hand_water_pump":
		return HAND_PUMP_L * STEP if sim.is_crank_driven(c) else 0.0
	if session.buildings[c]["kind"] == "steam_pump":
		return STEAM_PUMP_L * STEP * minf(pressure(session.buildings[c]) / 0.25, 1.0)
	return _stroke(session.buildings[c]) * absf(sim.rpm_of(c)) / 60.0 * STEP


## Litres a turning pump lifts per turn.
static func _stroke(b: Dictionary) -> float:
	return float(BuildingDB.INFO[b["kind"]].get("stroke", BEAM_L))


## The boiler, tank or lake that would fill a hose, highest first: for priming by hand.
func prime(cell: Vector2i) -> String:
	for d: Array in _nets["water"]["edges"]:
		if d[2] != 1:
			continue
		var ends: Array = [_nets["water"]["cells"][d[0]][0], _nets["water"]["cells"][d[1]][0]]
		if not (_nets["water"]["cells"][d[0]].has(cell) or _nets["water"]["cells"][d[1]].has(cell)):
			continue
		var need: float = float(d[4]) - float(d[5]["fill"])
		if need <= 0.001:
			return "The hose is already full of water"
		for c: Vector2i in ends:
			var b: Dictionary = session.buildings[c]
			if b["kind"] == "water_intake":
				count("drawn_water", need)
			elif float(b.get("water", 0.0)) >= need and BuildingDB.like(b["kind"]) == "water_tank":
				b["water"] = float(b["water"]) - need
			else:
				continue
			d[5]["fill"] = d[4]
			session.dirty = true
			return ""
		return "Neither end stands in enough water to fill the hose"
	return "There is no open hose on this machine"


# ---------------------------------------------------------------- latex, inputs

func _tap() -> void:
	for c: Vector2i in _taps:
		var b: Dictionary = session.buildings[c]
		if not b.get("fit", false) or int(session.depleted.get(b.get("vein", ""), 1)) <= 0 or int(b.get("tray", {}).get("latex", 0)) >= CUP:
			continue
		b["ooze"] = float(b.get("ooze", 0.0)) + STEP / LATEX_S
		if float(b["ooze"]) >= 1.0:
			b["ooze"] = 0.0
			Processing._change(b.get_or_add("tray", {}), "latex", 1)
			session.count_stat("made:latex", 1)
			session.dirty = true


## What a machine of one's own gives a shaft.
func stand_line(cell: Vector2i) -> Vector2:
	return (boards.runs[cell] as StandUnit).line() if boards.runs.get(cell) is StandUnit else Vector2.ZERO


## What drives a steam engine right now, 0..1.
func input_of(cell: Vector2i) -> float:
	var b: Dictionary = session.buildings[cell]
	var held: Array = BuildingDB.INFO[b["kind"]].get("govern", [0])
	var goal: float = b.get("asked", float(held[int(b.get("set", 0)) % held.size()]))
	if b.has("asked") and goal < 1.0: # a governor drive holds it shut
		return 0.0
	# the governor closes the steam over the last 4 % of its speed
	var open: float = clampf((1.02 - absf(sim.rpm_of(cell)) / goal) / 0.04, 0.0, 1.0) if goal > 0.0 else 1.0
	return minf(pressure(b) / 0.25, 1.0) * open if b.get("on", true) else 0.0


## All water (litres) and stored heat (joules) in the world, for the books.
func stocks() -> Dictionary:
	var out: Dictionary = {"water": 0.0, "energy": 0.0}
	for c: Vector2i in session.buildings:
		var b: Dictionary = session.buildings[c]
		out["water"] += float(b.get("water", 0.0))
		for l: Dictionary in b.get("links", []):
			out["water"] += float(l["fill"])
		out["energy"] += float(b.get("steam", 0.0)) + float(b.get("fuel", 0.0))
		if BuildingDB.INFO[b["kind"]].has("scale") or BuildingDB.INFO[b["kind"]].has("fire"):
			out["energy"] += float(b.get("heat", 0.0))
	return out
