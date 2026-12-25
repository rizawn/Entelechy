class_name PanelUnit
extends RefCounted
## An operator screen. In the row of a controller it belongs to that one; anywhere else it asks the controller with
## the address it was given over the data cable. It shows what the program of the controller says is to be shown, and
## its keys only ask: the program decides.
##
## building: peer: address of its controller, 0 for the first it finds

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var talk: PlcTalk = PlcTalk.new()
var trend: Dictionary = {} # name -> last values, one a second

var _n: int = 0
var _last: Dictionary = {} # name -> step it was written down in


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]


func setup() -> void:
	pass


func on() -> bool:
	return float(b.get("heat", 0.0)) > 10.0 if EraThree.el_of(b["kind"])["type"] == "housing" else ElGadgets.supplied(plant.current.by_cell.get(cell))


func fed() -> bool:
	return on()


## The pages its program wrote: [[title, entries], ...], one without a title when there are none.
static func pages(p: PlcText) -> Array:
	var out: Array = [["", []]]
	for w: Array in p.screen:
		if w[0] == "page":
			out.append([w[2], []])
		else:
			out[-1][1].append(w)
	return out.filter(func(x: Array) -> bool: return not x[1].is_empty())


## Names behind an entry whose values it needs.
static func names(p: PlcText, w: Array) -> Array:
	match String(w[0]):
		"plot":
			return range(1, int(p.tags[w[1]]["n"]) + 1).map(func(k: int) -> String: return "%s.%d" % [w[1], k])
		"trend":
			return [w[1], w[3]["with"]] if w[3].has("with") else [w[1]]
		"alarm":
			return [w[1], w[1] + ".new"]
	return [w[1]]


## A value with its unit, as a screen writes it.
static func show(_p: PlcText, w: Array, v: Variant) -> String:
	return "?" if v == null else "%d%s" % [v, " " + w[3]["unit"] if w.size() > 3 and w[3].has("unit") else ""]


## The controller it shows, or null.
func unit() -> PlcUnit:
	for r: Object in plant.boards.runs.values():
		if r is PlcUnit and (r.row["all"] as Array).has(cell):
			return r
	var best: PlcUnit = null
	for n: Vector2i in plant.boards.data.reach(cell) if plant.boards.data.has(cell) else {}:
		var r: PlcUnit = plant.boards.runs.get(n) as PlcUnit
		if r != null and (int(b.get("peer", 0)) == int(r.b.get("node", 0)) or int(b.get("peer", 0)) == 0 and (best == null or int(r.b["node"]) < int(best.b["node"]))):
			best = r
	return best


func near(u: PlcUnit) -> bool:
	return (u.row["all"] as Array).has(cell)


func step(_dt: float) -> void:
	_n += 1
	var u: PlcUnit = unit() if on() else null
	if u == null:
		talk = PlcTalk.new()
		return
	var a: int = u.b.get("node", 0)
	if not near(u):
		var all: Array = []
		for w: Array in u.core.prog.screen:
			if w[0] != "page":
				all.append_array(names(u.core.prog, w))
		talk.asks = {a: {}} # what does not fit into one question comes with the next ones
		for i in mini(all.size(), PlcTalk.MOST):
			talk.asks[a][all[(i + _n / PlcTalk.EVERY * PlcTalk.MOST) % all.size()]] = true
	if _n % 10 == 0:
		for w: Array in u.core.prog.screen:
			for name: String in names(u.core.prog, w) if w[0] in ["show", "bar", "trend"] else []:
				if value(u, name) != null and _last.get(name, -1) != _n:
					_last[name] = _n
					var t: Array = trend.get_or_add(name, [])
					t.append(value(u, name))
					if t.size() > 120:
						t.pop_front()


## What stands behind a name now, null when nobody knows.
func value(u: PlcUnit, name: String) -> Variant:
	if near(u):
		return u.tag(name) if u.runs() else null
	var a: int = u.b.get("node", 0)
	return talk.known.get(a, {}).get(name) if talk.alive(a) else null


## A key, switch or set point.
func say(name: String, v: int) -> void:
	var u: PlcUnit = unit() if on() else null
	if u == null:
		return
	plant.session.count_stat("panel_used", 1)
	if near(u):
		u.put_tag(name, v)
	else:
		(talk.once.get_or_add(int(u.b.get("node", 0)), {}) as Dictionary)[name] = v


func tag(_name: String) -> Variant:
	return null


func put_tag(_name: String, _v: int) -> bool:
	return false


func post() -> Array:
	return talk.post() if on() else []


func hear(_from: int, _code: int) -> void:
	pass


func hear_frame(from: int, frame: Dictionary) -> void:
	if on():
		talk.hear(from, frame, self)


func keep() -> void:
	pass


func state() -> String:
	if not on():
		return "NO SUPPLY: put it into the row of a controller or lead 10 V to it" if b["kind"] == "hmi_panel" else "WAITING FOR POWER: it wants 230 V"
	var u: PlcUnit = unit()
	if u == null:
		return "NOBODY TO SHOW: it stands in no row and no controller hangs on its data cable"
	if not u.runs():
		return "ITS CONTROLLER DOES NOT RUN"
	return "SHOWS %d lines" % u.core.prog.screen.size() if near(u) or talk.alive(u.b.get("node", 0)) else "NO ANSWER from address %d" % u.b.get("node", 0)
