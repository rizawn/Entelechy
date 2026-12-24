extends "res://tests/era3_case.gd"
## Track and wagons without any current, as the electric railway needs them first.


## A straight track along x, with a buffer at each end.
func _track(x0: int, x1: int, z: int = 0) -> void:
	_put("rail_buffer", x0, z, 2)
	for x in range(x0 + 1, x1):
		_put("rail", x, z)
	_put("rail_buffer", x1, z, 0)


func _trains() -> Trains:
	return sim.plant.trains


func _car(kind: String, x: int, z: int = 0) -> Dictionary:
	eq(_trains().put_problem(kind, Vector2i(x, z)), "", "%s fits on the rails at %d" % [kind, x])
	var t: Dictionary = _trains().put(kind, Vector2i(x, z))
	_run(0.1)
	return t


func _x(t: Dictionary, i: int = 0) -> float:
	return _trains().rails.point(t["cars"][i]["at"]).x


func test_pieces_join_where_their_ends_meet() -> void:
	_pad(-3, -3, 12, 12)
	for x in range(0, 4):
		_put("rail", x, 0, 2 if x == 1 else 0) # a rail has no direction
	_put("rail_curve", 4, 0)
	_put("rail", 6, 3, 1)
	_put("rail", 9, 9)
	_run(0.1)
	var r: Rails = _trains().rails
	eq(r.group[Vector2i(0, 0)], r.group[Vector2i(6, 3)], "round the curve it is one track")
	check(r.group[Vector2i(0, 0)] != r.group[Vector2i(9, 9)], "one that lies apart is another")
	var at: Array = [Vector2i(0, 0), 0, 0.0, 1]
	near(r.walk(at, 100.0), 100.0 - 5.0 - Rails.RADIUS * PI / 2.0, 0.001, "metres missing past the end")
	eq(at[0], Vector2i(6, 3), "on the last piece")
	near(r.point(at).z, 4.0, 0.001, "at its far edge")
	r.walk(at, -100.0)
	near(r.point(at).x, 0.0, 0.001, "and all the way back")
	var last: Vector3 = r.point(at)
	var jump: float = 0.0
	for i in 88:
		r.walk(at, 0.1)
		jump = maxf(jump, last.distance_to(r.point(at)))
		last = r.point(at)
	near(jump, 0.1, 0.002, "no jump between two pieces")


func test_every_piece_joins_in_every_direction() -> void:
	_pad(-8, -8, 8, 8)
	for kind: String in Rails.PIECES:
		for rot in 4:
			var c: Vector2i = _put(kind, 0, 0, rot)
			var before: Vector2i = -BuildingDB.dir_of(rot)
			_put("rail", before.x, before.y, rot)
			_run(0.1)
			var r: Rails = _trains().rails
			for way in (Rails.PIECES[kind] as Array).size():
				s.buildings[c]["on"] = way == 1
				var at: Array = [before, 0, 0.5, 1 if r.ahead([before, 0, 0.9, 1], 0.2)["at"][0] == c else -1]
				var far: float = r.walk(at, 50.0)
				eq(at[0], c, "%s turned %d, way %d: reached" % [kind, rot, way])
				near(50.0 - far - 0.5, Rails.PIECES[kind][way][2], 0.001, "its length")
				var end: Vector2 = Vector2(r.point(at).x - 0.5, r.point(at).z - 0.5).rotated(-rot * PI / 2.0)
				var goal: Vector2 = {"rail": Vector2(0.5, 0), "rail_buffer": Vector2(0.1, 0), "rail_curve": Vector2(2, 2.5), "rail_switch": [Vector2(2.5, 0), Vector2(2, 2.5)][way], "rail_switch_left": [Vector2(2.5, 0), Vector2(2, -2.5)][way]}[kind]
				near(end.distance_to(goal), 0.0, 0.001, "ends at %s" % goal)
			for at: Vector2i in [c, before]:
				check(bm.remove(at)["ok"], "taken away")


func test_a_wagon_rolls_stops_and_couples() -> void:
	_pad(-8, -2, 20, 2)
	_track(0, 16)
	var a: Dictionary = _car("ore_wagon", 3)
	var b: Dictionary = _car("ore_wagon", 9)
	check(_trains().put_problem("ore_wagon", Vector2i(10, 0)) != "", "not into another")
	check(_trains().put_problem("ore_wagon", Vector2i(1, 0)) != "", "not past the end")
	check(not bm.remove(Vector2i(3, 0))["ok"], "the rail under it stays")
	eq(_trains().shove(a["cars"][0]["id"], Vector3(0.0, 0.0, 0.5)), "", "a push")
	_run(1.0)
	check(_x(a) > 3.6, "it rolls away from who pushes: %.2f" % _x(a))
	_run(20.0)
	eq(a["v"], 0.0, "and comes to rest")
	var rest: float = _x(a)
	for i in 6:
		_trains().shove(a["cars"][0]["id"], Vector3(0.0, 0.0, 0.5))
		_run(2.0)
	eq(s.trains.size(), 1, "coupled")
	var t: Dictionary = s.trains[0]
	eq(t["cars"].size(), 2, "one train of two")
	near(absf(_x(t, 0) - _x(t, 1)), 2.6, 0.02, "buffer to buffer")
	check(rest < 9.0 and _x(t, 0) > _x(t, 1), "in their order")
	_trains().shove(t["cars"][0]["id"], Vector3(0.0, 0.0, 0.5))
	for i in 12:
		_run(1.0)
		_trains().shove(t["cars"][0]["id"], Vector3(0.0, 0.0, 0.5))
	near(_x(t, 0), 16.6 - 1.3, 0.02, "the buffer stops it")
	near(absf(_x(t, 0) - _x(t, 1)), 2.6, 0.02, "still together")
	check(not _trains().uncouple(t["cars"][0]["id"]) or t["v"] == 0.0, "only at rest")
	_run(5.0)
	eq(s.trains.size(), 1 if t["cars"].size() == 2 else 2, "")
	if t["cars"].size() == 2:
		check(_trains().uncouple(t["cars"][0]["id"]), "parted")
	eq(s.trains.size(), 2, "two again")
	check(b != null, "")


func test_cargo_in_and_out() -> void:
	_pad(-8, -3, 20, 3)
	_track(0, 16)
	var from: Vector2i = _put("rail_station", 4, 1, 3)
	var to: Vector2i = _put("rail_station", 12, 1, 3)
	s.buildings[from]["items"] = {"ore": 230}
	s.buildings[to]["set"] = 1
	_run(0.1)
	eq(_trains().rails.stations.size(), 2, "both face the rail")
	var t: Dictionary = _car("ore_wagon", 4)
	_run(21.0)
	eq(Trains.load_of(t["cars"][0]), 200, "a full wagon")
	eq(int(s.buildings[from]["items"]["ore"]), 30, "the rest stays")
	near(Trains.mass_of(t["cars"][0]), 1800.0, 0.1, "it is heavier now")
	var n: int = 0
	while _x(t) + pow(t["v"], 2.0) / 3.72 < 12.4 and n < 200:
		if _x(t) < 11.0 or t["v"] < 0.2:
			_trains().shove(t["cars"][0]["id"], Vector3(0.0, 0.0, 0.5))
		_run(0.1)
		n += 1
	t["brake"] = true
	_run(24.0)
	eq(Trains.load_of(t["cars"][0]), 0, "empty at %.2f" % _x(t))
	eq(int(s.buildings[to]["items"].get("ore", 0)), 200, "all of it is there")
	eq(int(s.stats.get("hauled", 0)), 0, "by hand it does not count")


func test_a_switch_leads_the_other_way() -> void:
	_pad(-8, -3, 14, 12)
	for x in range(-4, 3):
		_put("rail", x, 0)
	var sw: Vector2i = _put("rail_switch", 3, 0)
	for x in range(6, 12):
		_put("rail", x, 0)
	for z in range(3, 9):
		_put("rail", 5, z, 1)
	var t: Dictionary = _car("ore_wagon", 0)
	s.buildings[sw]["on"] = true
	for i in 12:
		_trains().shove(t["cars"][0]["id"], _trains().rails.point(_trains().rails.ahead(t["cars"][0]["at"], -1.0 if i > 0 or t["cars"][0]["at"][3] > 0 else 1.0)["at"]))
		_run(1.0)
	var p: Vector3 = _trains().rails.point(t["cars"][0]["at"])
	near(p.x, 5.5, 0.01, "it took the branch")
	check(p.z > 3.0, "down to %.1f" % p.z)


func test_trains_survive_a_save_and_bad_ones_are_refused() -> void:
	_pad(-8, -2, 20, 2)
	_track(0, 16)
	var t: Dictionary = _car("ore_wagon", 4)
	t["cars"][0]["items"] = {"ore": 17, "coal": 3}
	_trains().shove(t["cars"][0]["id"], Vector3.ZERO)
	_run(0.5)
	var was: String = JSON.stringify(TrainIo.write(s))
	var data: Dictionary = JSON.parse_string(JSON.stringify(s.to_payload(), "", true, true))
	var r: Dictionary = GameSession.from_payload(data)
	check(r["ok"], "read: %s" % r["error"])
	eq(JSON.stringify(TrainIo.write(r["session"])), was, "the same")
	for bad: Array in [["v", NAN], ["cars", []], ["rev", 0], ["notch", 9]]:
		var d: Dictionary = data.duplicate(true)
		d["trains"][0][bad[0]] = bad[1]
		check(not GameSession.from_payload(d)["ok"], "refused: %s" % [bad])
	for bad: Array in [["kind", "crate"], ["at", [4, 1, 0, 0.5, 1]], ["at", [4, 0, 3, 0.5, 1]], ["at", [4, 0, 0, 9.0, 1]], ["items", {"ore": 500}], ["items", {"nothing": 1}], ["heat", -5]]:
		var d: Dictionary = data.duplicate(true)
		d["trains"][0]["cars"][0][bad[0]] = bad[1]
		check(not GameSession.from_payload(d)["ok"], "refused: %s" % [bad])


# ---------------------------------------------------------------- with current

## Track along x with masts every six metres from x0 on, fed by a substation at its left end.
## `gap`: the wire is left out after this mast. Returns {station cells}.
func _railway(x1: int = 48, gap: int = -1) -> Dictionary:
	_pad(-9, -6, x1 + 2, 6)
	_track(0, x1)
	var g: Vector2i = _mains("three_phase_alternator", -5, -5)
	var sub: Vector2i = _put("traction_substation", 0, -4)
	_cable(g, sub, "three_core_cable")
	var feeder: Vector2i = _put("rail_feeder", 2, -1, 1)
	_cable(sub, feeder, "railway_cable", 1)
	var masts: Array = []
	for x in range(3, x1, 6):
		masts.append(_put("catenary_mast", x, -1, 1))
	_cable(feeder, masts[0], "contact_wire")
	for i in range(1, masts.size()):
		if i - 1 != gap:
			_cable(masts[i - 1], masts[i], "contact_wire")
	_go(20.0)
	return {"sub": sub, "feeder": feeder, "masts": masts, "source": g}


func test_the_locomotive_runs_on_current_from_the_wire() -> void:
	var w: Dictionary = _railway()
	near(sim.plant.current.between(_part(w["feeder"]), 0, 1), 600.0, 60.0, "the substation gives 600 V")
	var t: Dictionary = _car("electric_locomotive", 6)
	var p: CircuitNet.Part = _trains().part_of(t["cars"][0])
	check(p != null, "its motor is part of the circuit")
	t["brake"] = false
	_go(2.0)
	eq(t["v"], 0.0, "no notch, no movement")
	var made: float = float(s.ledger.get("current_made", 0.0))
	t["notch"] = 1
	_go(4.0)
	var slow: float = t["v"]
	var amps: float = absf(p.amps)
	check(slow > 0.3 and _x(t) > 6.5, "notch 1: %.2f m/s, %.1f A" % [slow, amps])
	for n: int in [2, 3, 4]:
		t["notch"] = n
		_go(2.0)
	check(t["v"] > slow * 2.0, "faster at each notch: %.2f m/s at %.1f A, %.0f V" % [t["v"], p.amps, p.volts])
	print("BENCH locomotive notch 1 %.2f m/s %.1f A; notch 4 %.2f m/s %.1f A %.0f V at x %.1f" % [slow, amps, t["v"], p.amps, p.volts, _x(t)])
	check(float(s.ledger.get("current_made", 0.0)) > made + 5000.0, "the current was generated")
	t["notch"] = 0
	t["brake"] = true
	var from: float = _x(t)
	var v: float = t["v"]
	_go(8.0)
	eq(t["v"], 0.0, "the brake holds")
	near(_x(t) - from, v * v / 3.72, 0.4, "after the metres it needs")
	t["rev"] = -1
	t["notch"] = 2
	t["brake"] = false
	_go(4.0)
	check(t["v"] < -0.5, "and back: %.2f" % t["v"])
	_balanced("railway")


func test_no_wire_no_rail_bond_no_run() -> void:
	var w: Dictionary = _railway(48, 2)
	var t: Dictionary = _car("electric_locomotive", 28)
	var p: CircuitNet.Part = _trains().part_of(t["cars"][0])
	t["brake"] = false
	t["notch"] = 3
	_go(3.0)
	eq(t["v"], 0.0, "no wire here, and it stands")
	check(not t["cars"][0]["under"] or absf(p.volts) < 1.0, "a dead section")
	_trains().take(t["cars"][0]["id"])
	t = _car("electric_locomotive", 7)
	t["brake"] = false
	t["notch"] = 2
	_go(3.0)
	var v: float = t["v"]
	check(v > 0.5, "under the live wire it runs: %.2f" % v)
	var at: Array = _trains().rails.middle(Vector2i(17, 0))
	at[3] = 1
	t["cars"][0]["at"] = at
	_go(0.4)
	near(p.amps if _trains().part_of(t["cars"][0]) == null else _trains().part_of(t["cars"][0]).amps, 0.0, 0.01, "past its end the current stops, it coasts")
	check(t["v"] > 0.0 and t["v"] <= v + 0.4, "slower and slower: %.2f" % t["v"])
	_trains().take(t["cars"][0]["id"])
	check(bm.remove(w["feeder"])["ok"], "without the feeder")
	t = _car("electric_locomotive", 7)
	t["brake"] = false
	t["notch"] = 3
	_go(3.0)
	eq(t["v"], 0.0, "nothing leads the current back")


func test_a_loaded_train_draws_more() -> void:
	_railway()
	var used: Array = []
	for load in [0, 200]:
		var t: Dictionary = _car("ore_wagon", 5)
		if load > 0:
			t["cars"][0]["items"] = {"ore": load}
		var loco: Dictionary = _car("electric_locomotive", 9)
		var cars: Array = loco["cars"] + t["cars"]
		s.trains.clear()
		s.trains.append(Trains.new_train(cars))
		t = s.trains[0]
		t["cars"][1]["at"] = _trains().rails.ahead(t["cars"][0]["at"], -2.9)["at"]
		sim.mark_dirty()
		t["brake"] = false
		t["notch"] = 2
		var before: float = float(s.ledger.get("current_used", 0.0))
		var n: int = 0
		while _x(t) < 25.0 and n < 300:
			_go(0.2)
			n += 1
		used.append([n * 0.2, float(s.ledger["current_used"]) - before, t["v"]])
		near(_x(t, 0) - _x(t, 1), 2.9, 0.02, "the wagon follows")
		s.trains.clear()
		sim.mark_dirty()
		_run(0.1)
	print("BENCH 16 m empty %s, with 1000 kg %s" % [used[0], used[1]])
	check(used[1][0] > used[0][0], "it takes longer")
	check(used[1][1] > used[0][1], "and more energy")


func test_an_automatic_train_carries_ore() -> void:
	_railway(54)
	var from: Vector2i = _put("rail_station", 8, 1, 3)
	var to: Vector2i = _put("rail_station", 44, 1, 3)
	s.buildings[from]["items"] = {"ore": 60}
	s.buildings[to]["set"] = 1
	_car("ore_wagon", 5)
	var t: Dictionary = _car("electric_locomotive", 9)
	t["cars"].append(s.trains[0]["cars"][0])
	t["cars"][1]["at"] = _trains().rails.ahead(t["cars"][0]["at"], -2.9)["at"]
	s.trains.remove_at(0)
	sim.mark_dirty()
	t["auto"] = true
	var top: float = 0.0
	for i in 600:
		_go(0.5)
		top = maxf(top, absf(t["v"]))
		if int(s.buildings[to].get("items", {}).get("ore", 0)) == 60:
			break
	print("BENCH shuttle top %.2f m/s, x %.1f, said %s, cargo %d" % [top, _x(t), _trains().said, Trains.load_of(t["cars"][1])])
	eq(int(s.buildings[to].get("items", {}).get("ore", 0)), 60, "all the ore is at the other end")
	eq(int(s.stats.get("hauled", 0)), 60, "and it was counted")
	check(top > 1.5 and top < 6.0, "at a train's speed")
	_balanced("shuttle")


func test_a_signal_without_current_stops_the_train() -> void:
	var w: Dictionary = _railway()
	var signal_at: Vector2i = _put("rail_signal", 30, 1, 3)
	var small: Vector2i = _put("control_transformer", 26, 3)
	_cable(_mains("alternator", 22, 5), small)
	var t: Dictionary = _car("electric_locomotive", 6)
	t["auto"] = true
	_go(25.0)
	eq(t["v"], 0.0, "it waits")
	near(_x(t) + 1.6, 29.5, 0.6, "in front of the signal")
	check(String(_trains().said.values()[0]).contains("signal"), "and says why")
	_cable(small, signal_at, "insulated_cable", 1)
	_go(14.0)
	check(Circuits.runs(s.buildings[signal_at]), "clear")
	check(_x(t) > 31.0, "it goes on: %.1f" % _x(t))
	check(w["masts"].size() > 5, "")


func test_a_rail_switch_reports_the_train() -> void:
	_pad(-8, -3, 20, 3)
	_track(0, 16)
	var limit: Vector2i = _put("limit_switch", 8, 1, 3)
	_run(0.2)
	check(not Sensors.reads(sim.plant, limit, s.buildings[limit], false), "open")
	var t: Dictionary = _car("ore_wagon", 8)
	_run(0.5)
	check(Sensors.reads(sim.plant, limit, s.buildings[limit], false), "closed while a car stands on the rail before it")
	_trains().take(t["cars"][0]["id"])
	_run(0.5)
	check(not Sensors.reads(sim.plant, limit, s.buildings[limit], false), "open again")


func test_a_block_wired_from_a_limit_switch() -> void:
	_railway()
	var light: Vector2i = _put("rail_signal", 23, 1, 3)
	var limit: Vector2i = _put("limit_switch", 30, 1, 3) # feels a car beyond the signal
	var small: Vector2i = _put("control_transformer", 26, 3)
	_cable(_mains("alternator", 22, 5), small)
	_cable(small, limit, "control_wire", 2, 0)
	_cable(limit, light, "control_wire", 2, 0) # 11-12 is closed while nothing stands there
	_cable(small, light, "control_wire", 3, 1)
	var other: Dictionary = _car("ore_wagon", 30)
	var t: Dictionary = _car("electric_locomotive", 6)
	t["auto"] = true
	_go(20.0)
	check(not Circuits.runs(s.buildings[light]), "a car in the block: danger")
	eq(t["v"], 0.0, "it waits")
	check(_x(t) < 23.0, "before the signal: %.1f" % _x(t))
	_trains().take(other["cars"][0]["id"])
	_go(14.0)
	check(_x(t) > 24.0, "the block is free and it goes on: %.1f" % _x(t))


func test_a_hill_costs_work_and_gives_it_back() -> void:
	_pad(-2, -3, 40, 3)
	_track(0, 30)
	var r: Rails = _trains().rails
	var flat: Callable = r.height
	r.height = func(c: Vector2i) -> float: return flat.call(c) + 0.1 * clampi(c.x - 10, 0, 10)
	r.refresh()
	var t: Dictionary = _car("ore_wagon", 16)
	t["brake"] = false
	_go(6.0)
	check(_x(t) < 14.0, "it rolls down by itself: %.1f" % _x(t))
	check(float(t["v"]) <= 0.0, "and not up")


## The driver of an automatic train on real ground: down a step, and to a wire that ends before the track.
func test_an_automatic_train_stops_beside_a_step_and_turns_where_the_wire_ends() -> void:
	for mast: Vector2i in _railway(54)["masts"]:
		if mast.x > 39:
			check(bm.remove(mast)["ok"], "no wire over the last metres")
	var r: Rails = _trains().rails
	var flat: Callable = r.height
	r.height = func(c: Vector2i) -> float: return flat.call(c) - 0.25 * float(c.x > 29)
	var from: Vector2i = _put("rail_station", 8, 1, 3)
	var to: Vector2i = _put("rail_station", 31, 1, 3)
	s.buildings[from]["items"] = {"ore": 200}
	s.buildings[to]["set"] = 1
	_car("ore_wagon", 5)
	var t: Dictionary = _car("electric_locomotive", 9)
	t["cars"].append(s.trains[0]["cars"][0])
	t["cars"][1]["at"] = r.ahead(t["cars"][0]["at"], -2.9)["at"]
	s.trains.remove_at(0)
	sim.mark_dirty()
	t["auto"] = true
	var far: float = 0.0
	var passed: float = 0.0
	for i in 240:
		_go(0.5)
		far = maxf(far, _x(t))
		if Trains.load_of(t["cars"][1]) == 200:
			passed = maxf(passed, _x(t, 1))
	print("BENCH shuttle over a step: %d at the other end, wagon full up to %.1f, locomotive up to %.1f, %s" % [int(s.buildings[to].get("items", {}).get("ore", 0)), passed, far, _trains().state(t, t["cars"][0])])
	eq(int(s.buildings[to].get("items", {}).get("ore", 0)), 200, "brought")
	check(passed < 32.0, "it stopped at the platform at once: %.1f" % passed)
	check(far > 34.5 and far < 40.1, "it turned at the end of the wire: %.1f" % far)


## The ground has steps of 25 cm: a full train has to get over one, and two in a row have to be levelled.
func test_a_loaded_train_climbs_a_step_of_the_ground() -> void:
	for steps: int in [1, 5]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		engines = []
		_railway()
		var r: Rails = _trains().rails
		var flat: Callable = r.height
		r.height = func(c: Vector2i) -> float: return flat.call(c) + 0.25 * clampi(c.x - 23, 0, steps)
		_car("ore_wagon", 7)["cars"][0]["items"] = {"copper_ore": 200}
		_car("electric_locomotive", 12)["rev"] = -1
		s.trains[1]["brake"] = false
		s.trains[1]["notch"] = 1
		_go(10.0)
		if not eq(s.trains.size(), 1, "coupled"):
			return
		var t: Dictionary = s.trains[0]
		var loco: Dictionary = t["cars"].filter(func(c: Dictionary) -> bool: return c["kind"] == "electric_locomotive")[0]
		var wagon: Dictionary = t["cars"].filter(func(c: Dictionary) -> bool: return c != loco)[0]
		t["brake"] = false
		t["rev"] = -int(t["rev"])
		var last: String = ""
		for n in 60:
			t["notch"] = mini(n / 3 + 1, 4)
			_go(1.0)
			if _trains().state(t, loco).begins_with("TOO"):
				last = _trains().state(t, loco)
		var x: float = r.point(wagon["at"]).x
		print("BENCH step x %d: wagon at %.1f, %.2f m/s, %s" % [steps, x, t["v"], last])
		check(x > 26.0 if steps == 1 else x < 26.0 and last.begins_with("TOO STEEP"), "%d steps: wagon at %.1f, %s" % [steps, x, last])
