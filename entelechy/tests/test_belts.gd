extends "res://tests/plant_case.gd"
## What belts carry in a minute, how a splitter shares, how a merger joins, and that nothing is lost on the way or when
## the end of the line is full.

const MINUTE: int = 600 # steps of the belts


## Steps the belts alone, every shaft at `rpm`; `feed` puts pieces on the cells as fast as they take them.
func _steps(n: int, rpm: float, feed: Array[Vector2i] = []) -> int:
	var given: int = 0
	sim.logistics.refresh()
	for _i in n:
		for c: Vector2i in feed:
			while sim.logistics.give(c, "iron_ore", c - Vector2i(1, 0)):
				given += 1
		sim.logistics.step(func(_c: Vector2i) -> float: return rpm)
	return given


func _on_belts() -> int:
	var n: int = 0
	for c: Vector2i in s.buildings:
		if BuildingDB.MOVERS.has(s.buildings[c]["kind"]):
			n += Logistics.items_of(s.buildings[c]).size()
	return n


func _in(c: Vector2i) -> int:
	return int((s.buildings[c].get("items", {}) as Dictionary).get("iron_ore", 0))


func _line(kind: String, corner: String = "") -> Vector2i:
	for x in 4:
		_put(kind, x, 0)
	if corner != "":
		_put(corner, 4, 0, 1)
		_put(kind, 4, 1, 1)
		return _put("steel_crate", 4, 2, 1)
	return _put("steel_crate", 4, 0)


func test_every_belt_carries_what_it_says() -> void:
	for t: Array in [["conveyor", "conveyor_corner", 7.5, 30], ["conveyor", "conveyor_corner", 15.0, 60], ["conveyor", "conveyor_corner", 30.0, 120], ["conveyor", "conveyor_corner", 60.0, 240],
			["fast_conveyor", "fast_corner", 60.0, 480], ["electric_conveyor", "", 60.0, 480], ["rapid_conveyor", "rapid_corner", 60.0, 720], ["precision_conveyor", "rapid_corner", 60.0, 960], ["heavy_conveyor", "rapid_corner", 60.0, 1200], ["heavy_conveyor", "rapid_corner", 200.0, 1200]]:
		var end: Vector2i = _line(t[0], t[1])
		_steps(200 if t[2] > 20.0 else 900, t[2], [Vector2i.ZERO])
		s.buildings[end]["items"] = {}
		_steps(MINUTE, t[2], [Vector2i.ZERO])
		near(_in(end), t[3], maxf(t[3] * 0.03, 1.0), "%s at %s rpm, a minute" % [t[0], t[2]])
		near(sim.logistics.carries(Vector2i.ZERO), t[3], t[3] * 0.04, "%s says the same" % t[0])
		for c: Vector2i in s.buildings.keys():
			bm.remove(c)


func test_a_splitter_shares_fairly_and_goes_around_a_full_way() -> void:
	_put("fast_conveyor", 0, 0)
	_put("splitter", 1, 0)
	var ends: Array[Vector2i] = [_put("crate", 2, 0), _put("crate", 1, 1, 1), _put("crate", 1, -1, 3)]
	var given: int = _steps(290, 60.0, [Vector2i.ZERO])
	var had: Array = ends.map(_in)
	check(had.max() - had.min() <= 1, "the same for all three: %s" % [had])
	bm.configure(ends[0], "limit", 1)
	given += _steps(300, 60.0, [Vector2i.ZERO])
	eq(_in(ends[0]), had[0], "nothing more into the full one")
	check(absi(_in(ends[1]) - _in(ends[2])) <= 1 and _in(ends[1]) - int(had[1]) > 80, "the other two take it all: %d and %d" % [_in(ends[1]), _in(ends[2])])
	eq(ends.map(_in).reduce(func(a: int, n: int) -> int: return a + n, 0) + _on_belts(), given, "none lost, none new")


func test_a_splitter_names_the_way_that_is_full_and_not_a_shaft_beside_it() -> void:
	_put("fast_conveyor", 0, 0)
	var split: Vector2i = _put("splitter", 1, 0)
	_put("shaft", 1, -1)
	bm.configure(_put("crate", 2, 0), "limit", 1)
	_steps(200, 60.0, [Vector2i.ZERO])
	for turn: int in 3:
		s.buildings[split]["turn"] = turn
		check(sim.diagnose(split).contains("crate ahead cannot take more"), sim.diagnose(split))


func test_a_merger_takes_turns_and_a_full_store_stops_the_line() -> void:
	var ways: Array[Vector2i] = [_put("fast_conveyor", 0, 0), _put("fast_conveyor", 1, 1, 3), _put("fast_conveyor", 1, -1, 1)]
	_put("merger", 1, 0)
	_put("heavy_conveyor", 2, 0)
	var end: Vector2i = _put("steel_crate", 3, 0)
	var each: Array[int] = [0, 0, 0]
	for _i in 300:
		for k in 3:
			while sim.logistics.give(ways[k], "iron_ore", ways[k] - BuildingDB.dir_of(s.buildings[ways[k]]["rot"])):
				each[k] += 1
		_steps(1, 60.0)
	check(each.max() - each.min() <= 6, "turn and turn about: %s" % [each])
	var all: int = each[0] + each[1] + each[2]
	eq(_in(end) + _on_belts(), all, "joined without a loss")
	bm.configure(end, "limit", _in(end) + 5)
	for _i in 100:
		_steps(1, 60.0, [ways[0]])
	var held: int = _in(end)
	eq(_steps(100, 60.0, [ways[0]]), 0, "nothing more goes on")
	eq(_in(end), held, "the store is full")
	check(sim.logistics.diagnose(Vector2i(2, 0)).begins_with("OUTPUT BLOCKED"), sim.logistics.diagnose(Vector2i(2, 0)))


## A stronger belt takes the place of an older one with what lies on it.
func test_a_better_belt_in_its_place() -> void:
	_put("conveyor", 0, 0)
	_put("steel_crate", 1, 0)
	_steps(3, 15.0, [Vector2i.ZERO])
	var lay: Array = Logistics.items_of(s.buildings[Vector2i.ZERO]).duplicate(true)
	for kind: String in ["fast_conveyor", "rapid_conveyor", "precision_conveyor", "heavy_conveyor"]:
		check(bm.place(kind, Vector2i.ZERO, 0)["ok"], "%s takes the place" % kind)
		eq(s.buildings[Vector2i.ZERO]["kind"], kind, "it stands")
	eq(Logistics.items_of(s.buildings[Vector2i.ZERO]), lay, "its load stays")
	check(not bm.check_place("conveyor", Vector2i.ZERO, 0)["ok"], "not backwards")
	check(not bm.check_place("rapid_corner", Vector2i.ZERO, 0)["ok"], "no corner in place of a straight one")
