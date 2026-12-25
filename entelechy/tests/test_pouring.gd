extends "res://tests/era5_case.gd"
## Wet concrete on its way: out of a mixer over belts, hoppers, pump and hose or on rails into formwork. Every piece is
## counted, nothing but concrete goes that way, and a pour that ran short goes on where it stopped.


func _site(lo: Vector2i, hi: Vector2i, form: bool = true) -> Dictionary:
	var plan: Dictionary = Concrete.outline(bm, "concrete_foundation", lo, hi, 0, 0)
	check(plan["ok"], "marked: %s" % plan["reason"])
	var key: Vector3i = Concrete.mark(s, "concrete_foundation", plan, 0)
	if form:
		Concrete.set_formwork(s.sites[key])
	return s.sites[key]


func _wet(c: Vector2i) -> int:
	return int(Logistics.crate_items(s.buildings[c]).get("wet_concrete", 0))


func test_a_hopper_fills_what_is_in_reach() -> void:
	var h: Vector2i = _put("concrete_hopper", 0, 0)
	eq(Logistics.crate_room(s.buildings[h], "sand"), 0, "nothing but wet concrete goes in")
	eq(Logistics.crate_room(s.buildings[h], "wet_concrete"), 60, "sixty of it")
	Logistics.crate_items(s.buildings[h])["wet_concrete"] = 20
	var far: Dictionary = _site(Vector2i(8, 0), Vector2i(9, 1))
	_run(5.0)
	eq([_wet(h), far["poured"]], [20, 0], "eight metres are too far: %s" % sim.diagnose(h))
	var bare: Dictionary = _site(Vector2i(0, 3), Vector2i(1, 4), false)
	_run(3.0)
	eq(bare["poured"], 0, "without formwork nothing is poured")
	Concrete.set_formwork(bare)
	_run(1.0)
	check(int(bare["poured"]) > 0 and int(bare["poured"]) < 8, "it runs, piece by piece: %d" % bare["poured"])
	check(sim.diagnose(h).begins_with("PROCESSING"), sim.diagnose(h))
	_run(10.0)
	eq([bare["poured"], _wet(h)], [8, 12], "what is full takes no more, the rest stays")
	var big: Dictionary = _site(Vector2i(-3, -4), Vector2i(1, -2))
	_run(12.0)
	eq([big["poured"], _wet(h)], [12, 0], "a delivery that was too small")
	check(sim.diagnose(h).begins_with("WAITING FOR INPUT"), sim.diagnose(h))
	_reload()
	big = s.sites[s.site_cells[BuildParts.key_of("concrete_foundation", Vector2i(-3, -4), 0, 0)]]
	eq(big["poured"], 12, "is still there after loading")
	Logistics.crate_items(s.buildings[h])["wet_concrete"] = 30
	_run(15.0)
	eq([big["poured"], _wet(h)], [30, 12], "and the next one goes on where it stopped")


func test_a_pump_needs_hose_current_and_concrete() -> void:
	var p: Vector2i = _put("concrete_pump", -4, 0)
	var boom: Vector2i = _put("pouring_boom", 3, 0)
	Logistics.crate_items(s.buildings[p])["wet_concrete"] = 60
	var t: Dictionary = _site(Vector2i(6, -2), Vector2i(10, 2))
	var go: Callable = func(sec: float, on: bool = true) -> void:
		for _i in roundi(sec * 10.0):
			s.buildings[p]["heat"] = 9000.0 if on else 0.0
			_run(0.1)
	go.call(3.0)
	eq([_wet(p), t["poured"]], [60, 0], "no hose: %s" % sim.diagnose(p))
	check(Ports.link_problem(s.buildings, p, boom, "water_hose") != "", "a water hose does not fit")
	eq(Ports.link_problem(s.buildings, p, boom, "concrete_hose"), "", "a concrete hose does")
	s.buildings[p]["links"] = [{"to": boom, "item": "concrete_hose", "n": 7, "fill": 0.0}]
	bm.buildings_changed.emit()
	sim.refresh()
	go.call(3.0, false)
	eq(_wet(p), 60, "no current: %s" % sim.diagnose(p))
	var u: PumpUnit = sim.plant.boards.runs[p]
	u.put_tag("ENABLE", 0)
	go.call(2.0)
	eq(_wet(p), 60, "told to stand")
	u.put_tag("ENABLE", 1)
	u.put_tag("N_WANT", 10)
	go.call(8.0)
	eq([_wet(p), _wet(boom) + int(t["poured"])], [50, 10], "ten were asked for: %s" % u.state())
	u.put_tag("N_WANT", -1)
	go.call(4.0)
	eq(_wet(p) + _wet(boom) + int(t["poured"]), 60, "none is lost, none is made")
	go.call(20.0)
	eq([t["poured"], _wet(boom) + _wet(p)], [50, 10], "full, and the rest is still there: %s" % u.state())
	var through: int = u.tag("N_MADE")
	check(through > 50, "it pumped %d" % through)
	u.put_tag("SLOW", 1)
	_reload()
	sim.refresh()
	_run(0.1)
	u = sim.plant.boards.runs[p]
	eq([_wet(p) + _wet(boom), u.tag("N_MADE"), u.tag("SLOW"), u.ends()], [10, through, 1, [boom]], "all of it and the hose are there after loading")


func test_a_mixer_wagon_brings_it_and_pours() -> void:
	for x in range(0, 26):
		_put("rail_buffer" if x in [0, 25] else "rail", x, 0, 2 if x == 0 else 0)
	sim.refresh()
	var trains: Trains = sim.plant.trains
	eq(trains.put_problem("mixer_wagon", Vector2i(4, 0)), "", "it stands on the rails")
	var t: Dictionary = trains.put("mixer_wagon", Vector2i(4, 0))
	var car: Dictionary = t["cars"][0]
	car["items"] = {"wet_concrete": 40}
	var site: Dictionary = _site(Vector2i(14, 2), Vector2i(17, 4))
	_run(3.0)
	eq([Trains.load_of(car), site["poured"]], [40, 0], "too far away")
	for _k in 60: # pushed by hand
		if rails_x(car) > 14.0:
			break
		trains.shove(car["id"], trains.pose(car).origin + Vector3(-1.0, 0.0, 0.0))
		_run(1.0)
	t["brake"] = true
	check(rails_x(car) > 12.0, "pushed to %.1f" % rails_x(car))
	_run(20.0)
	eq(Trains.load_of(car) + int(site["poured"]), 40, "all of it is somewhere")
	eq(site["poured"], 24, "the formwork is full: %s" % trains.state(t, car))
	_reload()
	eq(Trains.load_of(s.trains[0]["cars"][0]), 16, "the rest is in the drum after loading")
	var bad: Dictionary = JSON.parse_string(JSON.stringify(s.to_payload()))
	bad["trains"][0]["cars"][0]["items"] = {"sand": 5}
	check(not GameSession.from_payload(bad)["ok"], "a file with sand in the drum is refused")


func rails_x(car: Dictionary) -> float:
	return sim.plant.trains.pose(car).origin.x


## From cement, sand, gravel and water to a floor that carries a machine.
func test_from_the_mixer_to_the_floor() -> void:
	var m: Vector2i = _put("concrete_mixer", 0, 0)
	s.crusher_entry(m)["recipe"] = "wet_concrete"
	s.crusher_entry(m)["in"] = {"cement": 4, "sand": 8, "gravel": 12}
	s.buildings[m]["water"] = 40.0
	_put("conveyor", 1, 0)
	_put("conveyor", 2, 0)
	var h: Vector2i = _put("concrete_hopper", 3, 0)
	var t: Dictionary = _site(Vector2i(4, -1), Vector2i(6, 2))
	sim.refresh()
	for _i in 1200:
		Processing.step(s, s.crusher_entry(m), 90.0, 6, Callable())
		for c: Vector2i in [Vector2i(1, 0), Vector2i(2, 0)]:
			sim._driven[c] = true
		_run(0.1)
	eq(s.crusher_entry(m)["in"], {}, "four runs, all used")
	near(s.buildings[m]["water"], 0.0, 0.01, "forty litres as well")
	var on_way: int = int(s.crusher_entry(m)["out"].get("wet_concrete", 0)) + _wet(h) + Logistics.items_of(s.buildings[Vector2i(1, 0)]).size() + Logistics.items_of(s.buildings[Vector2i(2, 0)]).size()
	eq(on_way + int(t["poured"]), 24, "twenty-four pieces, wherever they are (%d in the formwork)" % t["poured"])
	t["poured"] = 24
	Concrete.smooth(t)
	check(float(t["left"]) <= 180.0 and float(t["left"]) >= 5.0, "cures in %.0f s" % t["left"])
	check(not Concrete.strip(bm, s.sites.keys()[0])["ok"], "not before it is hard")
	Concrete.tick(s, 200.0)
	check(Concrete.strip(bm, s.sites.keys()[0])["ok"], "then the formwork comes off")
	eq(bm.check_place("ball_mill", Vector2i(5, 0), 0)["reason"], "", "and a machine stands on it")
