extends "res://tests/plant_case.gd"
## 1.0.1: one test for every fault that the audit of 1.0.0 found (docs/refinement/DEFECT_LEDGER.md).


## A-03: an arm that never had current waits for it; one that loses it at work stands until somebody resets it.
func test_a_robot_without_current_from_the_start_only_waits() -> void:
	var id: String = "BP-109"
	var text: String = PlanBook.text(id, PlanBook.values(id, {}))
	var r: Dictionary = CellBench.check(PlanBook.of(id)["sort"], text, "power=0 FROM=copper_plate*3 RUN=1 wait=30 ARM?works power=1 wait=80 TO?3 FROM?0 lost?0")
	check(r["ok"], "it starts by itself when the current comes: %s" % r["why"])
	r = CellBench.check(PlanBook.of(id)["sort"], text, "FROM=copper_plate*3 RUN=1 wait=6 HELD?copper_plate power=0 wait=5 ARM?fault HELD?copper_plate power=1 wait=20 ARM?fault TO?0 RESET=1 RESET=0 wait=70 TO?3 lost?0")
	check(r["ok"], "a loss at work is a fault and the piece stays: %s" % r["why"])


## A-07: a text is whole or refused, never cut without a word.
func test_an_alarm_says_its_whole_text() -> void:
	var says: String = "A train waits and there is nothing for it in the racks of the store"
	var p: PlcText = PlcText.read("in HOT 1.1\nalarm OVER if HOT \"%s\"" % says)
	eq(p.faults, [], "a sentence is allowed")
	eq((p.screen[-1] as Array).slice(0, 3), ["alarm", "OVER", says], "all of it")
	check(not PlcText.read("in HOT 1.1\nalarm OVER if HOT \"%s\"" % "x".repeat(PlcText.ALARM_LONG + 1)).faults.is_empty(), "a longer one is a mistake with a line")


## A-02: what turns in the simulation turns in the picture.
func test_every_shaft_is_seen_turning() -> void:
	var mv: RefCounted = load("res://visuals/machines.gd").new()
	for kind: String in ["hydraulic_motor", "machine_stand"]:
		var m: Node3D = mv.make(kind)
		eq((m.get_meta("spin_pivots", []) as Array).size(), 1, "%s has a shaft" % kind)
		m.free()


## A-06: from far above a river is one band: the ground beside it lies flat, and the shader paints the same line.
func test_far_rivers_have_no_steps() -> void:
	var g: WorldGen = WorldGen.new(42)
	for grain: float in [16.0, 64.0, 256.0]:
		for z in range(-2000, 2001, 250):
			var x: float = 0.0
			while g.river_distance(x, z) > 0.0:
				x += 1.0
			near(g.height(x, z, grain), WorldGen.TERRACE_Y, 0.01, "no bed at %d m" % grain)
	var code: String = (load("res://visuals/shaders/terrain.gdshader") as Shader).code
	for n: float in [WorldGen.RIVER_X, WorldGen.RIVER_SPACING, WorldGen.RIVER_SHIFT]:
		check(code.contains("%.1f" % n), "the shader knows %s" % n)


## A-04: no two buttons of one screen have the same words.
func test_the_workbench_has_one_drawing_page() -> void:
	check(not (LabView.DESK as Array).has("Drawing") and (LabView.DESK as Array).has("Circuit drawings"), str(LabView.DESK))


## R-12: an axis wrote how far it had gone over the column it stands on: a world with one was not saved, or it stood
## somewhere else afterwards.
func test_an_axis_stays_where_it_stands() -> void:
	var fresh: Vector2i = _put("linear_axis", 9, 0)
	var gone: Vector2i = _put("stepper_axis", -9, 4)
	var table: Vector2i = _put("indexing_table", 9, 6)
	s.buildings[gone].merge({"x": 0.4, "off": 0.1, "homed": true}, true)
	s.buildings[table]["x"] = 3.0
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	if not check(r["ok"], r["error"]):
		return
	var b: Dictionary = r["session"].buildings
	eq([b.has(fresh), b.has(gone), b.has(table)], [true, true, true], "all three where they were")
	near(b[fresh].get("x", 0.0), 0.0, 0.0001, "the new one has not moved")
	near(b[gone]["x"], 0.4, 0.0001, "the other stands where it was")
	near(b[table]["x"], 3.0, 0.0001, "and so does the table")
