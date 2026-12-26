extends "res://tests/era5_control.gd"
## Era VI in survival, from the end of era5_control.gd: what Era V still asks, a controller with its row and a template in it, plans proved,
## a screen, an axis, a robot with the templates right to front, left to front and both sides in turn and with a program
## changed by hand, everything the same after loading. Args: shots dir, first phase, last phase (1 to 6).
## The phases build on each other's files; see docs/refinement/SURVIVAL_PLAYTEST_REPORT.md for what it does not cover.

const AUTOMATION: String = "Automation hall"
const PIECE: String = "copper_plate"


func _from() -> String:
	return "user://era5_phases/9.json"


func _era() -> String:
	return "era6"


func note(what: String) -> void:
	print("DRY " if dry else "", "ERA6 ", what)


func ah(x: int, z: int) -> Vector2i:
	return _mark(AUTOMATION) + Vector2i(x, z)


## A template chosen, set and taken over at the pages of a device, then loaded there. "" or what is wrong.
func template(c: Vector2i, id: String, set_: Dictionary = {}) -> String:
	var v: LabView = await sit(c)
	v.show_page("Templates")
	v.starters.choose(id)
	for k: String in set_:
		for _i in 60:
			if v.starters.values[k] == set_[k]:
				break
			v.starters.change(k, signi(int(set_[k]) - int(v.starters.values[k])))
	v.starters.take()
	return await _load(c, id)


## A text written at the page of a device.
func write(c: Vector2i, text: String) -> String:
	var v: LabView = await sit(c)
	v.show_page("Control")
	v.unit.take(text)
	return await _load(c, "own program")


func _load(c: Vector2i, name_: String) -> String:
	var u: UnitPage = app.lab.unit
	if not s.buildings[c].get("paused", false):
		u.hold(true)
	await machines(3.0) # a robot ends the move it is in
	u.load_it()
	var said_: String = u._said.text
	u.hold(false)
	await rise()
	check("loaded.%s" % name_, said_.begins_with("Loaded"), said_)
	return said_


## An official plan copied at the desk, tried and closed.
func proved(official: String) -> void:
	if int(s.stats.get("verified:" + official, 0)) > 0:
		return
	var v: LabView = await sit(desk5())
	v.show_page("Plans")
	v.plans.open(official)
	v.plans.copy()
	v.plans.freeze()
	check("proved.%s" % official, int(s.stats.get("verified:" + official, 0)) > 0, "%s: %s" % [PlanBook.all()[official]["name"], v.plans.note])
	await rise()


func plc() -> PlcUnit:
	return w.sim.plant.boards.runs.get(ah(4, 6)) as PlcUnit


func arm() -> RobotUnit:
	return w.sim.plant.boards.runs.get(ah(9, 7)) as RobotUnit


func box(name_: String) -> Vector2i:
	return {"FRONT": ah(11, 7), "RIGHT": ah(10, 8), "LEFT": ah(10, 6)}[name_]


func lies(name_: String) -> int:
	return int(Logistics.crate_items(s.buildings[box(name_)]).get(PIECE, 0))


## Pieces in the three crates and in the hand of the robot.
func pieces() -> int:
	return lies("LEFT") + lies("RIGHT") + lies("FRONT") + (int(arm().core.s["many"]) if arm().core.s["held"] == PIECE else 0)


## So many pieces in each crate, the rest goes back to the bag.
func share(left: int, right: int, front: int) -> void:
	await go(w.build.model_position(ah(9, 7)))
	var want: Dictionary = {"LEFT": left, "RIGHT": right, "FRONT": front}
	for name_: String in want:
		if lies(name_) > want[name_]:
			stock(box(name_), PIECE, want[name_] - lies(name_))
	for name_: String in want:
		if lies(name_) < want[name_]:
			stock(box(name_), PIECE, want[name_] - lies(name_))
	check("share", lies("LEFT") == left and lies("RIGHT") == right and lies("FRONT") == front, "left %d, right %d, front %d" % [lies("LEFT"), lies("RIGHT"), lies("FRONT")])


# ------------------------------------------------------------------ 1: the two stages Era V still has

## An official circuit copied at the desk, tested and closed.
func proved_circuit(official: String) -> void:
	if int(s.stats.get("verified:" + official, 0)) == 0:
		await close(await copy_of(official))
		await rise()


func _phase_1() -> void:
	if dry:
		for t in range(Quests.tier(s), 43):
			for g: Dictionary in Quests.goals_of(s, t, w.sim):
				s.goals[g["key"]] = true
	check("era5.so_far", Quests.tier(s) in [43, 44], "stage %d: %s" % [Quests.tier(s), HudText.quest_text(s, w.sim)]) # 44 when it goes on from the middle of this chapter
	await keep_fire()
	for id: String in ["BP-032", "BP-031", "BP-041", "BP-043", "BP-046"]:
		await proved_circuit(id)
	await stage_done(43)
	await _held_arm()
	await _governed()
	for id: String in ["BP-051", "BP-060", "BP-064", "BP-070"]:
		await proved_circuit(id)
	await stage_done(44)


## The board that finds jams holds the arm before the belt as well.
func _held_arm() -> void:
	site = _mark(HALL)
	var hold_: Vector2i = ch(2, 12)
	if not s.buildings.has(hold_):
		hold_ = await against("machine_interface", hold_, ch(2, 11))
		await feed_from(ch(9, 11), hold_)
		await lead(ch(9, 11), screw_of(JAM, "READY"), hold_, "ENABLE")
	for _i in 5:
		await press_key(ch(8, 12), 1)
		await machines(2.0)
	check("arm.held_by_a_board", int(s.stats.get("arm_switched", 0)) >= 4, "%d times; %s" % [int(s.stats.get("arm_switched", 0)), why(hold_)])
	save_ready()


## Speed of the steam turbine, told by a board that feels it.
func _governed() -> void:
	var engine: Vector2i = s.buildings.keys().filter(func(c: Vector2i) -> bool: return kind_at(c) == "steam_turbine")[0]
	if int(s.stats.get("governed", 0)) >= 60:
		return
	site = engine
	await go(w.build.model_position(engine))
	var had: Array = s.designs.keys().filter(func(id: String) -> bool: return s.designs[id]["kind"] == "board" and s.designs[id]["ok"] and String(s.designs[id]["name"]).begins_with("Generator control"))
	var item: String = "board_" + had[0] if not had.is_empty() else await control("BP-058")
	await order(item, 1)
	site = engine
	await go(w.build.model_position(engine))
	var beside: Array = []
	for c: Vector2i in BuildingDB.cells_of(engine, s.buildings[engine]):
		for d: Vector2i in BuildingDB.DIRS:
			if not beside.any(func(x: Array) -> bool: return x[0] == c + d) and w.build.where.machine("speed_sensor", c + d, 0, true)["ok"]:
				beside.append([c + d, c])
	if not check("governor.room", beside.size() >= 2, "%s free beside the turbine; %s, %.0f rpm" % [beside, why(engine), w.sim.rpm_of(engine)]):
		return
	var lows: Array = s.buildings.keys().filter(func(c: Vector2i) -> bool: return kind_at(c) == "control_transformer" and volts(c) > 180.0)
	lows.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(engine) < b.distance_squared_to(engine))
	await make("electronics_housing", 1)
	await make("operator_panel", 1)
	var near_: Vector2i = _free_near("electronics_housing", (lows[0] + engine) / 2) - site
	var h: Vector2i = await housing(lows[0], near_.x, near_.y, item)
	await sense("speed_sensor", beside[-1][0], beside[-1][1], h, "BP-058", "SPEED")
	var p: Vector2i = _free_near("operator_panel", h) - site
	var k: Vector2i = await panel(h, p.x, p.y, "BP-058", ["ENABLE"], ["AT_SPEED", "LIMIT"])
	await lead(k, "KEY2", h, screw_of("BP-058", "LOAD")) # nothing measures the load here: the key stays off
	# the drive last, with its wires at hand: until the board asks for a speed it holds the turbine still, and with it the works
	var far: int = Ports.link_length(h, beside[0][0])
	var wires: Dictionary = {"insulated_cable": far, "control_wire": 2 * far}
	await have_ready(wires)
	var drive: Vector2i = await against("governor_drive", beside[0][0], beside[0][1])
	let_go(wires)
	await feed_from(h, drive)
	await lead(h, screw_of("BP-058", "GOVERNOR"), drive, "SPEED")
	await lead(drive, "STEAM", h, screw_of("BP-058", "READY"))
	await press_key(k, 1)
	await until(300.0, func() -> bool: return int(s.stats.get("governed", 0)) >= 60)
	check("governor.holds", int(s.stats.get("governed", 0)) >= 60, "%d s at speed, %.0f rpm; %s; %s; %s" % [int(s.stats.get("governed", 0)), w.sim.rpm_of(engine), why(drive), why(engine), screws(h)])
	# the grid wants all 300 rpm of this turbine and the board holds 240 at most: its hand setting counts again
	await go(w.build.model_position(drive))
	remove(drive)
	await until(120.0, func() -> bool: return absf(w.sim.rpm_of(engine)) > 285.0)
	check("governor.taken_away", absf(w.sim.rpm_of(engine)) > 285.0, "%.0f rpm by its own governor" % w.sim.rpm_of(engine))
	save_ready()


# ------------------------------------------------------------------ 2: a controller with its row

func _phase_2() -> void:
	await keep_fire()
	if _mark(AUTOMATION) == Vector2i.ZERO:
		await site_near(_mark(HALL) + Vector2i(11, 7), 16, 14, AUTOMATION)
	site = _mark(AUTOMATION)
	await hall(ch(1, 2), [Vector2i(1, 3), Vector2i(5, 2)], Vector2i(3, 1))
	var bar: Vector2i = ah(5, 2)
	var supply: Vector2i = await build("plc_supply", 4, 5)
	var cpu: Vector2i = await build("plc_cpu", 4, 6)
	var ins: Vector2i = await build("plc_inputs", 4, 7)
	var rel: Vector2i = await build("plc_relays", 4, 8)
	await wire(bar, supply, "insulated_cable")
	var keys: Vector2i = await build("operator_panel", 2, 7)
	await feed_from(supply, keys)
	var lamp: Vector2i = await build("factory_lamp", 6, 8)
	await wire(bar, rel, "control_wire", 0, way_named("plc_relays", 1, "K1"))
	await wire(rel, lamp, "control_wire", way_named("plc_relays", 1, "K1'"), 0)
	await wire(bar, lamp, "control_wire", 1, 1)
	await machines(3.0)
	check("row.lives", plc() != null and plc().fed() and plc().row["slots"] == [ins, rel], "%s; %s" % [plc().state(), why(supply)])
	await template(cpu, "ST-P1")
	await machines(2.0)
	check("row.says_what_is_missing", plc().state().begins_with("SENSOR MISSING"), plc().state())
	for x: Array in [["KEY1", "1"], ["KEY2", "2"], ["KEY3", "3"]]:
		await lead(keys, x[0], ins, x[1])
	await machines(2.0)
	check("row.runs", plc().state().begins_with("RUNS"), plc().state())
	await press_key(keys, 2) # STOP is let go: its line is high
	await press_key(keys, 1)
	await machines(1.0)
	check("start.lamp_on", watts(lamp) > 40.0, "%.0f W" % watts(lamp))
	await press_key(keys, 1)
	await machines(1.0)
	check("start.keeps_itself_on", watts(lamp) > 40.0, "START is let go: %.0f W" % watts(lamp))
	await press_key(keys, 2)
	await machines(1.0)
	check("stop.wins", watts(lamp) < 1.0, "%.0f W" % watts(lamp))
	await machines(15.0)
	await stage_done(45)


# ------------------------------------------------------------------ 3: plans of programs, a screen

func _phase_3() -> void:
	site = _mark(AUTOMATION)
	for id: String in ["BP-075", "BP-077", "BP-076", "BP-090"]:
		await proved(id)
	await stage_done(46)
	var panel_: Vector2i = await build("hmi_panel", 4, 9)
	await write(ah(4, 6), """
		in STOP_OK 1.2
		out RUN 2.1
		num TIMES
		page "Hall"
		key START "Start"
		key STOP "Stop"
		RUN = (START | RUN) & STOP_OK & !STOP
		TIMES = TIMES + 1 if rise(RUN)
		lamp RUN "Light"
		show TIMES "Times"
		""")
	await press_key(ah(2, 7), 2)
	await machines(1.0)
	var v: LabView = await sit(panel_)
	check("screen.opens", v.page == "Screen", v.page)
	for i in 6:
		await _touch(v, "Start" if i % 2 == 0 else "Stop")
	await rise()
	check("screen.counts", int(plc().core.get_("TIMES")) == 3, "%d times on; keys used %d" % [plc().core.get_("TIMES"), int(s.stats.get("panel_used", 0))])
	for id: String in ["BP-095", "BP-094"]:
		await proved(id)
	await stage_done(47)


## A key on the glass, pressed as a player does.
func _touch(v: LabView, words: String) -> void:
	for b: Button in v.screen._glass.find_children("*", "Button", true, false):
		if b.text == words:
			b.pressed.emit()
			await machines(0.5)
			return
	check("screen.key_%s" % words, false, "not on the glass")


# ------------------------------------------------------------------ 4: an axis

func _phase_4() -> void:
	site = _mark(AUTOMATION)
	await make("servo_motor", 4)
	var axis: Vector2i = await build("linear_axis", 6, 11)
	var end: Vector2i = await build("crate", 10, 11)
	# the analog module has to stand in the row, before the screen
	await go(w.build.model_position(ah(4, 9)))
	remove(ah(4, 9))
	var out_: Vector2i = await build("plc_analog_out", 4, 9)
	await build("hmi_panel", 4, 10)
	await wire(ah(5, 2), axis, "insulated_cable")
	await lead(ah(4, 5), "+", axis, "ENABLE")
	await lead(ah(4, 5), "-", axis, "-")
	await lead(out_, "1", axis, "TARGET")
	await machines(2.0)
	await write(ah(4, 6), """
		out WHERE 3.1 signal
		bit THERE
		num TRIPS
		switch GO "Go to and fro"
		LONG on 25s if GO & !THERE
		ENOUGH on 25s if THERE
		THERE set if LONG
		THERE reset if ENOUGH | !GO
		WHERE = 1000 if THERE
		WHERE = 0 if !THERE
		TRIPS = TRIPS + 1 if rise(THERE)
		show TRIPS "Trips"
		""")
	await go(w.build.model_position(axis))
	await make(PIECE, 2)
	hand(PIECE)
	use(axis)
	hand("")
	var v: LabView = await sit(ah(4, 10))
	await _touch(v, "Go to and fro")
	await rise()
	var had: int = int(s.stats.get("axis_moves", 0))
	await until(500.0, func() -> bool: return int(s.stats.get("axis_moves", 0)) >= had + 10)
	check("axis.goes_and_comes", int(s.stats.get("axis_moves", 0)) >= had + 10, "%d targets reached; %s" % [int(s.stats.get("axis_moves", 0)) - had, w.sim.plant.boards.runs[axis].state()])
	note("at the end of the axis lie %s" % Logistics.crate_items(s.buildings[end]))
	await proved("BP-085")
	await stage_done(48)


# ------------------------------------------------------------------ 5: the first arm

func _phase_5() -> void:
	site = _mark(AUTOMATION)
	var r: Vector2i = await build("cartesian_robot", 9, 7)
	for name_: String in ["FRONT", "RIGHT", "LEFT"]:
		var c: Vector2i = box(name_) - site
		await build("crate", c.x, c.y)
	await wire(ah(5, 2), r, "insulated_cable")
	await make("electric_gripper", 1)
	await make(PIECE, 24)
	await machines(2.0)
	var v: LabView = await sit(r)
	v.show_page("Control")
	var why_: String = arm().fit_tool("electric_gripper")
	v.unit.done(why_)
	await rise()
	check("arm.tool", arm().core.s["tool"] == "electric_gripper", why_)
	await share(8, 8, 0)
	await template(r, "ST-R1")
	await until(400.0, func() -> bool: return lies("FRONT") >= 8)
	check("arm.right_to_front", lies("RIGHT") == 0 and lies("FRONT") == 8 and lies("LEFT") == 8, "right %d, front %d, left untouched %d; %s" % [lies("RIGHT"), lies("FRONT"), lies("LEFT"), arm().state()])
	await template(r, "ST-R2")
	await until(400.0, func() -> bool: return lies("FRONT") >= 16)
	check("arm.left_to_front", lies("LEFT") == 0 and lies("FRONT") == 16, "left %d, front %d; %s" % [lies("LEFT"), lies("FRONT"), arm().state()])
	await template(r, "ST-R3")
	await until(700.0, func() -> bool: return lies("LEFT") + lies("RIGHT") >= 16)
	check("arm.in_turn", lies("LEFT") == 8 and lies("RIGHT") == 8 and lies("FRONT") == 0, "left %d, right %d, front %d" % [lies("LEFT"), lies("RIGHT"), lies("FRONT")])
	# the player changes it: two go left, then one right
	var text: String = Starters.text("ST-R3", "cartesian_robot", Starters.values("ST-R3", "cartesian_robot", null))
	var mine: String = text.replace("if SIDE == 1", "if SIDE == 2").replace("set SIDE = 1", "set SIDE = SIDE + 1")
	check("arm.text_changed", mine != text, "two lines")
	await share(0, 0, 12)
	await write(r, mine)
	await until(600.0, func() -> bool: return lies("LEFT") + lies("RIGHT") >= 12)
	check("arm.my_own_program", lies("LEFT") == 8 and lies("RIGHT") == 4, "left %d, right %d; %d carried in all" % [lies("LEFT"), lies("RIGHT"), int(s.stats.get("robot_moves", 0))])
	for id: String in ["BP-104", "BP-103"]:
		await proved(id)
	await stage_done(49)
	# left at work on the way, for the next phase
	await share(0, 0, 12)
	await until(60.0, func() -> bool: return arm().core.s["held"] == PIECE)
	check("arm.saved_with_a_piece", arm().core.s["held"] == PIECE and pieces() == 12, "%d in all" % pieces())
	_keep_state()


func _keep_state() -> void:
	app.save_game()
	var file: FileAccess = FileAccess.open("user://era6_phases/state.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"all": everything(), "digest": digest(), "robot": arm().core.s["held"], "left": lies("LEFT"), "right": lies("RIGHT")}))
	file.close()


# ------------------------------------------------------------------ 6: the same world in a new process

func _phase_6() -> void:
	site = _mark(AUTOMATION)
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://era6_phases/state.json"))
	var live: GameSession = s
	s = SaveManager.load_game(_file(5))["session"]
	var now: Dictionary = JSON.parse_string(JSON.stringify({"all": everything(), "digest": digest()}))
	s = live
	var other: Array = want["all"].keys().filter(func(c: String) -> bool: return now["all"].get(c) != want["all"][c])
	check("reload.every_machine_as_it_was", other.is_empty() and now["all"].size() == want["all"].size(), "%d machines, different: %d %s" % [now["all"].size(), other.size(), str(other.slice(0, 6).map(func(c: String) -> Array: return [now["all"].get(c), want["all"][c]])).left(1500)])
	check("reload.same_items_and_goals", now["digest"]["inventory"] == want["digest"]["inventory"] and now["digest"]["stage"] == want["digest"]["stage"], "stage %s" % now["digest"]["stage"])
	await machines(2.0)
	check("reload.pieces", pieces() == 12, "%d, one of them in the hand when it was saved" % pieces())
	await until(600.0, func() -> bool: return lies("LEFT") + lies("RIGHT") >= 12)
	check("reload.goes_on_with_my_program", lies("LEFT") == 8 and lies("RIGHT") == 4, "left %d, right %d; %s" % [lies("LEFT"), lies("RIGHT"), arm().state()])
	check("reload.controller", plc().state().begins_with("RUNS"), plc().state())
