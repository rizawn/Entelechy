extends "res://tests/era5_case.gd"
## Teaching a robot points and arranging an operator screen: both write lines of the program that really runs.


func test_bones_end_at_the_tool() -> void:
	for kind: String in RobotArm.KINDS:
		var n: int = 0
		for x in range(-8, 9):
			for y in range(-8, 9):
				var at: Vector3 = Vector3(x * 0.4, y * 0.4, 1.0)
				var r: Dictionary = RobotArm.solve(kind, at)
				if r.has("j"):
					n += 1
					check(RobotArm.bones(kind, r["j"])[-1].distance_to(at) < 0.001, "%s at %s" % [kind, at])
		check(n > 10, "%s reaches %d places" % [kind, n])


func test_a_point_is_written_changed_and_refused() -> void:
	var t: Array = RobotTeach.write("", "scara", "ABOVE", Vector3(1.2, -0.5, 1.0), 0.0, 90.0, true)
	eq(t, ["arm scara\npoint ABOVE 1.2 -0.5 1.0 turn 90.0\nmove ABOVE", ""], "a program from nothing")
	var p: RobotText = RobotText.read_robot(t[0])
	eq([p.faults, p.points["ABOVE"][0]], [[], Vector3(1.2, -0.5, 1.0)], "the robot reads it")
	t = RobotTeach.write("arm scara\npoint ABOVE 1.2 0 1.1   // over the belt\nhome\nmove ABOVE", "scara", "ABOVE", Vector3(1.0, 0.5, 1.0))
	eq(t[0], "arm scara\npoint ABOVE 1.0 0.5 1.0   // over the belt\nhome\nmove ABOVE", "the old line is changed")
	t = RobotTeach.write(t[0], "scara", "ASIDE", Vector3(1.0, 1.0, 1.0))
	check(t[0].contains("// over the belt\npoint ASIDE 1.0 1.0 1.0\nhome"), t[0])
	check(RobotTeach.write(t[0], "scara", "FAR", Vector3(4.0, 0.0, 1.0))[1].contains("too far"), "out of reach is refused")
	check(RobotTeach.write("arm scara\nplace A crate 1 0", "scara", "A", Vector3(1.0, 0.0, 1.0))[1].contains("twice"), "a name is given once")
	eq(RobotTeach.write("x", "scara", "NO GOOD", Vector3.ONE), ["x", "It needs a name of letters"], "a name is a word")


const PLC: String = """in LEVEL 1.1 analog
out PUMP 2.1
switch AUTO "Auto"   // by hand or not
bar LEVEL 0..1000 "Tank"
lamp PUMP "Pump"
PUMP = AUTO & LEVEL < 900
alarm HIGH if LEVEL > 950 "Too full"
"""


func test_a_screen_is_arranged_in_the_text() -> void:
	var t: String = ScreenEdit.arrange(PLC, 0)
	var p: PlcText = PlcText.read(t)
	eq(p.faults, [], t)
	eq(p.code, PlcText.read(PLC).code, "the orders are the same")
	check(p.screen.size() == 4 and p.screen.all(func(w: Array) -> bool: return w[3].has("at")), "all have a place")
	for a: Array in p.screen:
		for b: Array in p.screen:
			check(a == b or not (a[3]["at"] as Rect2i).intersects(b[3]["at"]), "%s and %s stand apart" % [a[1], b[1]])
	check(t.contains("   // by hand or not"), "the remark stays")
	var moved: String = ScreenEdit.put(t, 3, Rect2i(5, 9, 3, 2))
	check(moved.contains("switch AUTO \"Auto\" at 5 9 3 2   // by hand or not"), moved)
	eq(moved.count(" at "), 4, "one place each")
	eq(PlcText.read(moved).screen[0][3]["at"], Rect2i(5, 9, 3, 2), "moved")
	check(PlcText.read(ScreenEdit.put(t, 7, Rect2i(1, 9, 6, 1))).screen.any(func(w: Array) -> bool: return w[0] == "alarm" and w[3]["at"] == Rect2i(1, 9, 6, 1)), "an alarm as well")
	eq(RungEdit.line_of(RungEdit.rung_at(PlcText.read(t), 7)), t.split("\n")[6], "and the ladder leaves it there")
	check(not PlcText.read(ScreenEdit.put(PLC, 5, Rect2i(10, 1, 6, 1))).good(), "off the glass is refused")
	eq(ScreenEdit.held(Rect2i(11, 12, 6, 1)), Rect2i(7, 10, 6, 1), "what is drawn over the edge stays on it")


func test_new_things_on_a_screen_are_bound() -> void:
	var t: Array = ScreenEdit.add(PLC, 0, "trend", "LEVEL", "Level")
	eq(t[1], "", "a curve")
	check(PlcText.read(t[0]).good() and t[0].contains("trend LEVEL \"Level\" at "), t[0])
	check(ScreenEdit.add(PLC, 0, "show", "NOBODY", "x")[1].contains("nobody knows"), "a name has to be known")
	t = ScreenEdit.add(PLC, 0, "key", "STOP", "Stop\" // x")
	check(PlcText.read(t[0]).tags["STOP"]["k"] == "key" and t[0].contains("key STOP \"Stop  x\" at"), t[0])
	eq(ScreenEdit.add(PLC, 0, "switch", "AUTO", "")[0], PLC, "a name is given once")
	check(ScreenEdit.names(PlcText.read(PLC), "lamp").has("PUMP") and not ScreenEdit.names(PlcText.read(PLC), "lamp").has("LEVEL"), "a lamp shows a yes or no")
	var st: String = "PROGRAM X\nVAR\n N : INT;\nEND_VAR\nN := N + 1;\nEND_PROGRAM"
	t = ScreenEdit.add(st, 0, "show", "N", "Rounds")
	check(t[1] == "" and PlcText.read(t[0]).good() and t[0].contains("END_VAR\n# show N \"Rounds\" at 1 1 4 1"), t[0])


## Arranging the screen of a controller that runs does not stop it nor lose what it counted.
func test_arranging_does_not_stop_the_controller() -> void:
	var at: Vector2i = _put("plc_cpu", 3, 3)
	s.buildings[at]["text"] = "num N\nshow N \"Rounds\"\nN = N + 1\n"
	var u: PlcUnit = PlcUnit.new(sim.plant, at)
	u.core.scan(1)
	u.core.scan(1)
	eq(u.deploy(ScreenEdit.arrange(u.b["text"], 0)), "", "taken while it runs")
	check(u.b["text"].contains(" at 1 1 4 1"), u.b["text"])
	u.core.scan(1)
	eq(u.core.get_("N"), 3, "it counts on")
	eq(u.deploy("num N\nN = N + 2\n"), "Stop it first: a program is not changed while machines run by it", "other orders still need a stop")
