class_name MotionUnit
extends RefCounted
## Axes and tables: a servo or stepper motor that carries pieces from one place to another as its signals ask.
## An axis goes where TARGET says, once it has found its home; a table turns by a quarter while MOVE is high.
##
## building: x: where the carriage is, 0 to 1, or the turn of the table in quarters;  off: steps a stepper lost;
##   homed;  tray: what the carriage carries;  seats: what lies on the four places of a table

const HOLDS: int = 4
const NEAR: float = 0.03
const QUARTER_S: float = 1.6

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var info: Dictionary

var _still: bool = true
var _reset: bool = false


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]
	info = BuildingDB.INFO[b["kind"]]


func setup() -> void:
	pass


func fed() -> bool:
	return float(b.get("heat", 0.0)) > 10.0 and not b.get("tripped", false)


func step(_dt: float) -> void:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	if not fed():
		b["homed"] = false # it does not know where it was pushed meanwhile
		if p != null:
			for x: ElPost in p.posts:
				x.let_go()
		return
	if info["motion"] == "axis":
		_axis(p)
	else:
		_table(p)


static func _in(p: CircuitNet.Part, i: int) -> float:
	return p.posts[i].volts if p != null and i < p.posts.size() else 0.0


static func _out(p: CircuitNet.Part, i: int, v: float) -> void:
	if p != null and i < p.posts.size():
		p.posts[i].net_e = v
		p.posts[i].net_r = ElBrain.OUT_OHM


static func _takes(p: CircuitNet.Part, i: int) -> void:
	if p != null and i < p.posts.size():
		p.posts[i].net_e = 0.0
		p.posts[i].net_r = ElBrain.IN_OHM


func load_kg() -> float:
	return RobotUnit.weight(b)


## Whether there was current for a movement of a tenth of a second.
func _moves(share: float) -> bool:
	var j: float = float(EraThree.el_of(b["kind"])["w"]) * 0.05 * (0.4 + 0.6 * share)
	if float(b["heat"]) < j:
		return false
	b["heat"] = float(b["heat"]) - j
	plant.session.dirty = true
	return true


# ---------------------------------------------------------------- axis

## Posts: TARGET, ENABLE, RESET, POSITION, READY, HOMED, FAULT.
func _axis(p: CircuitNet.Part) -> void:
	for i in 3:
		_takes(p, i)
	var on: bool = _in(p, 1) > ElGadgets.HIGH
	var reset: bool = _in(p, 2) > ElGadgets.HIGH
	if reset and not _reset:
		b.erase("jam")
		b["homed"] = false
	_reset = reset
	var x: float = b.get("x", 0.0)
	var kg: float = load_kg()
	var share: float = kg / float(info["kg"])
	if share > 1.0 and not info.has("open"):
		b["jam"] = true # a servo feels that it is too much and stops
	var v: float = _in(p, 0)
	var goal: float = clampf((v - 1.0) / 8.0, 0.0, 1.0)
	var said: float = x + float(b.get("off", 0.0)) # what it believes
	var by: float = float(info["speed"]) / 4.0 * 0.1 * 10.0 / (1.0 + 0.5 * minf(share, 1.0)) * 0.4
	_still = true
	if on and not b.get("jam", false):
		if not b.get("homed", false):
			if _moves(share):
				x = move_toward(x, 0.0, by * 0.4)
				_still = false
				if x <= 0.0:
					b["homed"] = true
					b["off"] = 0.0
					said = 0.0
		elif v >= 0.5 and absf(goal - said) > 0.002 and _moves(share):
			var to: float = move_toward(said, goal, by)
			var way: float = to - said
			var real: float = way * (0.7 if share > 1.0 else 1.0)
			x = clampf(x + real, 0.0, 1.0)
			b["off"] = float(b.get("off", 0.0)) + way - real
			said = to
			_still = false
			if absf(goal - said) <= 0.002:
				plant.session.count_stat("axis_moves", 1)
	b["x"] = x
	_hand_on(x)
	_out(p, 3, 1.0 + 8.0 * clampf(said, 0.0, 1.0))
	_out(p, 4, EraFour.GIVES * float(on and b.get("homed", false) and not b.get("jam", false) and absf(goal - said) < NEAR))
	_out(p, 5, EraFour.GIVES * float(b.get("homed", false)))
	_out(p, 6, EraFour.GIVES * float(b.get("jam", false)))


## At the far end it hands on what it carries, to whatever stands behind it.
func _hand_on(x: float) -> void:
	if x < 1.0 - NEAR or (b.get("tray", {}) as Dictionary).is_empty():
		return
	for id: String in b["tray"].keys():
		if plant.sim.logistics.give(BuildingDB.ahead_of(cell, b), id, cell):
			Processing._change(b["tray"], id, -1)
			b["sum_out"] = int(b.get("sum_out", 0)) + 1
			return


## Whether a cell is where pieces are put on: the near end of an axis, the side behind a table.
static func is_near(cell_: Vector2i, b_: Dictionary, at: Vector2i) -> bool:
	return at == cell_ or BuildingDB.INFO[b_["kind"]]["motion"] == "table" and at == cell_ + BuildingDB.dir_of(int(b_["rot"]) + 1)


## Whether a mover may put a piece on it.
static func takes(b_: Dictionary) -> bool:
	if BuildingDB.INFO[b_["kind"]]["motion"] == "table":
		return b_.get("shut", true) and (b_.get("seats", ["", "", "", ""]) as Array)[_seat(b_, 2)] == ""
	var n: int = 0
	for id: String in b_.get("tray", {}):
		n += int(b_["tray"][id])
	return float(b_.get("x", 0.0)) < NEAR and n < HOLDS


static func put(b_: Dictionary, id: String) -> bool:
	if not takes(b_):
		return false
	if BuildingDB.INFO[b_["kind"]]["motion"] == "table":
		if not b_.has("seats"):
			b_["seats"] = ["", "", "", ""]
		b_["seats"][_seat(b_, 2)] = id
	else:
		Processing._change(b_.get_or_add("tray", {}), id, 1)
	return true


# ---------------------------------------------------------------- table

## Which of the four places stands at a side: 0 in front, 2 behind.
static func _seat(b_: Dictionary, side: int) -> int:
	return posmod(side - roundi(float(b_.get("x", 0.0))), 4)


## Posts: MOVE, LOCK, AT_PLACE, LOCKED, LOADED.
func _table(p: CircuitNet.Part) -> void:
	_takes(p, 0)
	_takes(p, 1)
	var x: float = b.get("x", 0.0)
	var at_place: bool = absf(x - roundf(x)) < 0.001
	var bolt: float = clampf(float(b.get("bolt", 1.0)) + (0.25 if _in(p, 1) > ElGadgets.HIGH and at_place else -0.25), 0.0, 1.0)
	b["bolt"] = bolt
	b["shut"] = bolt >= 1.0
	_still = true
	if bolt <= 0.0 and (_in(p, 0) > ElGadgets.HIGH or not at_place):
		if load_kg() > float(info["kg"]):
			b["jam"] = true
		elif _moves(load_kg() / float(info["kg"])):
			b.erase("jam")
			_still = false
			var to: float = floorf(x + 0.001) + 1.0
			x = move_toward(x, to, 0.1 / QUARTER_S)
			if absf(x - to) < 0.001:
				x = fposmod(to, 4.0)
				plant.session.count_stat("axis_moves", 1)
			b["x"] = x
	if b["shut"] and b.has("seats"):
		var i: int = _seat(b, 0)
		if b["seats"][i] != "" and plant.sim.logistics.give(BuildingDB.ahead_of(cell, b), b["seats"][i], cell):
			b["seats"][i] = ""
	_out(p, 2, EraFour.GIVES * float(at_place))
	_out(p, 3, EraFour.GIVES * float(b["shut"]))
	_out(p, 4, EraFour.GIVES * float((b.get("seats", ["", "", "", ""]) as Array)[_seat(b, 2)] != ""))


func post() -> Array:
	return []


func hear(_from: int, _code: int) -> void:
	pass


func keep() -> void:
	pass


func state() -> String:
	if not fed():
		return "WAITING FOR POWER: it wants 230 V at L and N"
	if b.get("jam", false):
		return "TOO HEAVY: %.0f kg, it moves %.0f" % [load_kg(), info["kg"]]
	if info["motion"] == "table":
		return "TURNS" if not _still else "LOCKED at place %d" % (roundi(float(b.get("x", 0.0))) % 4 + 1) if b.get("shut", true) else "OPEN"
	if not b.get("homed", false):
		return "HAS NO HOME YET: it needs ENABLE to look for it"
	return "%s at %.0f %%" % ["MOVES," if not _still else "STANDS", 100.0 * clampf(float(b.get("x", 0.0)) + float(b.get("off", 0.0)), 0.0, 1.0)]


const KEYS: PackedStringArray = ["x", "off", "homed", "jam", "seats", "bolt"]


static func read(e: Dictionary, b_: Dictionary) -> String:
	for k: Array in [["axis_x", "x"], ["off", "off"], ["bolt", "bolt"]]:
		if e.has(k[0]):
			if not GameSession._number(e[k[0]], 4.0):
				return "invalid place of an axis"
			b_[k[1]] = float(e[k[0]])
	for k: String in ["homed", "jam"]:
		if e.get(k) == true:
			b_[k] = true
	if e.has("seats"):
		if not e["seats"] is Array or (e["seats"] as Array).size() != 4 or not (e["seats"] as Array).all(func(x: Variant) -> bool: return x is String and (x == "" or ItemDB.is_item(x))):
			return "invalid pieces on a table"
		b_["seats"] = (e["seats"] as Array).duplicate()
	return ""
