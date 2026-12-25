extends "res://tests/era3_case.gd"
## The drills with a shaft on a real engine, battery, alternator or oil unit: what comes up follows the speed they
## reach, and under full power that is close to what their table says. Those without a shaft are in test_drills.gd.

const Shared: GDScript = preload("res://tests/test_drills.gd")
## kind -> what stands behind it, and the cable
const SOURCES: Dictionary = {"drill": ["steam_engine", ""], "industrial_drill": ["industrial_engine", ""], "dc_drill": ["battery_rack", "insulated_cable"], "geared_drill": ["battery_rack", "insulated_cable"],
	"electric_drill": ["three_phase_alternator", "three_core_cable"], "precision_drill": ["three_phase_alternator", "three_core_cable"], "hydraulic_drill": ["hydraulic_unit", ""]}


func test_drills_with_a_shaft_bring_it_up() -> void:
	for kind: String in Drills.TIERS:
		if BuildingDB.turns(kind):
			_one(kind)


func _one(kind: String) -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
	engines = []
	var on: RefCounted = Shared.new()
	on.cm = cm
	var mid: Vector2i = on._on_field()
	var y: float = bm.base_y(mid) + 0.3
	for z in range(-3, 4):
		for x in range(-12, 5):
			bm.add_part("heavy_foundation", mid + Vector2i(x, z), 0, 0, y)
	_put(kind, mid.x, mid.y)
	var from: String = SOURCES[kind][0]
	var back: Vector2i = mid + Vector2i(-1 - BuildingDB.INFO[kind].get("covers", []).size(), 0)
	var oil: Array = []
	if from.ends_with("engine"):
		_put(from, back.x, back.y)
		engines.append(back)
		s.buildings[back]["set"] = 3
	elif from == "battery_rack":
		_cable(_put(from, mid.x - 6, mid.y), mid, SOURCES[kind][1])
	elif from == "hydraulic_unit":
		oil = [_put(from, mid.x - 5, mid.y + 2)]
		s.buildings[oil[0]]["oil"] = 60.0 # read when the hoses are laid
		_hoses(oil[0], mid)
	else:
		_cable(_mains(from, mid.x - 8, mid.y), mid, SOURCES[kind][1])
	bm.buildings_changed.emit()
	sim.refresh()
	_push(oil, mid, 20.0)
	var before: int = int(s.crusher_entry(mid).get("sum", 0))
	var turns: float = 0.0
	for _i in 240:
		_push(oil, mid, 0.25)
		turns += absf(sim.rpm_of(mid)) / 240.0
	var up: float = int(s.crusher_entry(mid).get("sum", 0)) - before
	var q: float = float(on.field_["quality"])
	print("MEASURED %s %s %.1f %.1f %.0f %.0f" % [kind, from, up / q, turns, Drills.rate(kind), Drills.TIERS[kind][4]])
	near(up, Drills.rate(kind) * q * turns / Drills.TIERS[kind][4], maxf(Drills.TIERS[kind][1] * 2.0, up * 0.06), "%s: what comes up follows its speed" % kind)
	check(up > 0.0, "%s works on a %s: %s" % [kind, from, sim.diagnose(mid)])


## Power and room for ever: here only what the drill makes of them is asked.
func _push(oil: Array, mid: Vector2i, seconds: float) -> void:
	for _i in ceili(seconds * 4.0):
		(s.crusher_entry(mid)["out"] as Dictionary).clear()
		for c: Vector2i in s.buildings:
			if s.buildings[c]["kind"] == "battery_rack":
				_full(c)
			if engines.has(c):
				s.buildings[c]["steam"] = PlantSim.capacity(s.buildings[c], "steam")
		for _k in 5:
			for c: Vector2i in oil:
				s.buildings[c]["heat"] = 975.0 # its store: 0.15 s of full work
			_run(0.05)


func _hoses(unit: Vector2i, m: Vector2i) -> void:
	for p: Array in [["P", "A"], ["TANK", "B"]]:
		(s.buildings[unit].get_or_add("links", []) as Array).append({"to": m, "item": "hydraulic_hose", "n": 5, "fill": 0.0, "a": FluidNet.ports("hydraulic_unit").find(p[0]), "b": FluidNet.ports("hydraulic_drill").find(p[1])})
