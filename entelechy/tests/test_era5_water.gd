extends "res://tests/era5_case.gd"
## Water under the hand of a board when something goes wrong: a sensor is cut off, a pipe is gone, a tank is empty, the
## current fails, the board is taken out. Nothing may look like a reading that is none, and no water may come from nowhere.

var house: Vector2i
var board: Vector2i # operator panel: KEY1 AUTO, KEY2 STOP, LAMP1 low, LAMP2 fault
var from: Vector2i
var pump: Vector2i
var valve: Vector2i
var to: Vector2i
var eye: Vector2i
var bar: Vector2i


## Tank, pump, valve, tank, and BP-024 that keeps the second one between three and eight tenths.
func _station() -> void:
	var g: Vector2i = _supply()
	house = _house(3, 3, _battery(0, 3))
	_on_board(house, _made("BP-024"))
	from = _put("water_tank", 3, 7)
	pump = _put("electric_pump", 4, 7)
	valve = _put("water_valve", 5, 7)
	to = _put("water_tank", 6, 7)
	eye = _sense("level_sensor", Vector2i(7, 7), to, house, "BP-024", "TANK_LEVEL")
	board = _put("operator_panel", 6, 3)
	_keys(board, house, "BP-024", ["AUTO", "STOP"])
	_wire(house, str(_screw("BP-024", "LOW_WARNING")), board, "LAMP1")
	_wire(house, str(_screw("BP-024", "FAULT")), board, "LAMP2")
	bar = _bar(g, [[2, 6]])
	_over(bar, house, 1, pump)
	_fill(200.0, 30.0)
	_press(board, 1)
	_go(4.0)
	check(_closed(house, 1) and _in(to) > 31.0, "the pump runs: %.1f l; %s" % [_in(to), sim.diagnose(pump)])


func _fill(a: float, b: float) -> void:
	s.buildings[from]["water"] = a
	s.buildings[to]["water"] = b


func _in(c: Vector2i) -> float:
	return float(s.buildings.get(c, {}).get("water", 0.0))


func _all() -> float:
	return _in(from) + _in(pump) + _in(valve) + _in(to)


func _lamp(n: int) -> bool:
	return int(s.buildings[board].get("lit", 0)) >> (n - 1) & 1 == 1


## Takes every cable between two machines off. What was there.
func _cut(a: Vector2i, b: Vector2i) -> Array:
	var was: Array = []
	for x: Array in [[a, b], [b, a]]:
		var links: Array = s.buildings[x[0]].get("links", [])
		was.append(links.duplicate(true))
		bm.configure(x[0], "links", links.filter(func(l: Dictionary) -> bool: return l["to"] != x[1]))
	return was


func _join(a: Vector2i, b: Vector2i, was: Array) -> void:
	bm.configure(a, "links", was[0])
	bm.configure(b, "links", was[1])


## A pump without current turns on for some seconds by its own weight, and pumps with it.
func _stands() -> void:
	var took: float = _until(60.0, func() -> bool: return absf(sim.rpm_of(pump)) < 0.5)
	check(took < 60.0, "the pump runs out in %.0f s" % took)
	_go(0.5)


func test_a_sensor_without_a_cable_is_no_reading() -> void:
	_station()
	for level: float in [30.0, 100.0, 195.0]: # nearly empty, half full, full
		_fill(200.0, level)
		_go(1.0)
		var was: Array = _cut(eye, house)
		_go(1.0)
		check(_lamp(2), "at %.0f l: FAULT is lit; %s" % [level, _volts(house)])
		check(not _lamp(1), "it does not pretend to know a low level")
		check(not _closed(house, 1), "and lets the pump go")
		_stands()
		var had: float = _in(to)
		_go(3.0)
		near(_in(to), had, 0.5, "nothing flows")
		_join(eye, house, was)
		_go(1.5)
		check(not _lamp(2), "the cable is back: no fault any more")
		eq(_closed(house, 1), level < 60.0, "and it does what the level asks for at %.0f l" % level)
	# the boards of a boiler and of two tanks say so as well
	for x: Array in [["BP-025", "ENABLE", "SOURCE_LEVEL", "DESTINATION_LEVEL", "FAULT", "PUMP_REQUEST"], ["BP-026", "ENABLE", "WATER_LEVEL", "PRESSURE", "WARNING", "FUEL_FEED"]]:
		var h: Vector2i = _house(12, 3, _battery(9, 3)) if x[0] == "BP-025" else _house(12, 9, _battery(9, 9))
		_on_board(h, _made(x[0]))
		var k: Vector2i = _put("operator_panel", 15, 3 if x[0] == "BP-025" else 9)
		_keys(k, h, x[0], [x[1]])
		_wire(h, str(_screw(x[0], x[4])), k, "LAMP1")
		_press(k, 1)
		_go(2.0)
		eq(int(s.buildings[k].get("lit", 0)) & 1, 1, "%s without any sensor says %s: %s" % [x[0], x[4], _volts(h)])
		check((_run_of(h) as ElHouse).screw(1 + _screw(x[0], x[5])) < 3.0, "and asks for no %s" % x[5])


func test_a_flow_that_is_stopped() -> void:
	_station()
	# a closed valve
	bm.configure(valve, "on", false)
	_go(2.0)
	var had: float = _in(to)
	var all: float = _all()
	_go(5.0)
	check(_closed(house, 1), "the board still asks for the pump")
	near(_in(to), had, 0.5, "but behind a closed valve nothing arrives: %s" % sim.diagnose(pump))
	near(_all(), all, 0.5, "and nothing is lost")
	bm.configure(valve, "on", true)
	_go(4.0)
	check(_in(to) > had + 1.0, "open again it flows: %.1f, then %.1f l" % [had, _in(to)])
	# an empty source
	_fill(0.0, 40.0)
	s.buildings[pump]["water"] = 0.0
	s.buildings[valve]["water"] = 0.0
	_go(5.0)
	near(_in(to), 40.0, 0.5, "an empty source gives nothing: %s" % sim.diagnose(pump))
	check(_closed(house, 1) and _lamp(1), "the board asks on and says that it is low")
	near(_all(), 40.0, 0.5, "forty litres are forty litres")
	# a full tank behind it
	var most: float = PlantSim.capacity(s.buildings[to], "water")
	_fill(200.0, most)
	all = _all()
	_go(4.0)
	check(not _closed(house, 1) and _in(to) <= most + 0.01, "a full tank takes no more: %.1f of %.1f l" % [_in(to), most])
	near(_all(), all, 0.5, "nothing runs over")
	# a pipe that is gone
	_fill(200.0, 30.0)
	_go(3.0)
	var there: Dictionary = {"valve": _in(valve)}
	check(bm.remove(valve)["ok"], "the valve is taken out")
	_go(1.0)
	had = _in(to)
	all = _in(from) + _in(pump) + _in(to)
	_go(5.0)
	near(_in(to), had, 0.5, "a gap in the pipe: nothing arrives, %.1f l were in the valve; %s" % [there["valve"], sim.diagnose(pump)])
	near(_in(from) + _in(pump) + _in(to), all, 0.5, "nothing runs away either")
	valve = _put("water_valve", 5, 7)
	_go(4.0)
	check(_in(to) > had + 1.0, "with a new valve it flows")
	_balanced("stopped flows")


func test_without_current_or_board_the_pump_stands() -> void:
	_station()
	# the line of the pump is dead, the board still lives from its battery
	var was: Array = _cut(bar, pump)
	_stands()
	var had: float = _in(to)
	_go(4.0)
	near(_in(to), had, 0.5, "without current nothing is pumped: %s" % sim.diagnose(pump))
	check(_closed(house, 1) and not _lamp(2), "the board cannot know, it goes on asking")
	_join(bar, pump, was)
	_go(4.0)
	check(_in(to) > had + 1.0, "with current it goes on")
	# too little current: a lamp in series with the pump would do; here a long thin supply that is overloaded
	var lamps: Array[Vector2i] = []
	for i in 6:
		lamps.append(_put("arc_floodlight", 4 + i, 11))
		_cable(bar if i == 0 else lamps[i - 1], lamps[i], "reinforced_cable")
	_go(3.0)
	var weak: float = _in(to)
	_go(4.0)
	var slow: float = _in(to) - weak
	check(slow >= 0.0 and slow < 6.0, "an overloaded line pumps no more than a good one: %.2f l in 4 s, %s" % [slow, sim.diagnose(pump)])
	for c: Vector2i in lamps:
		check(bm.remove(c)["ok"], "the lamps are gone again")
	_go(3.0)
	# the board is taken out while the pump runs
	check(_closed(house, 1), "it still pumps")
	eq(ElWork.take_board(s, s.buildings[house]), "", "the board comes out")
	bm.buildings_changed.emit()
	_go(1.0)
	_stands()
	had = _in(to)
	check(not _closed(house, 1), "a housing without a board lets go")
	_go(4.0)
	near(_in(to), had, 0.5, "and the pump stands")
	_balanced("pump without current and without board")
