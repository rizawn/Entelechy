extends "res://tests/play_check.gd"
## The electronics workbench and its screens in a real window: circuits are built with the mouse, run, measured and
## photographed.
##   godot --path <game> -s res://tests/lab_check.gd -- <shots dir>     exit 0 = every check passed

var lab: LabView = null
var s: GameSession = null
var w: WorldView = null
var fed: Array = [] # machines whose store is kept full: the 230 V are not what is looked at here
var desk: Vector2i


func _run() -> void:
	out = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "user://lab_check"
	DirAccess.make_dir_recursive_absolute(out)
	app = Main.new()
	root.add_child(app)
	app.save_path = "user://lab_check/world.json"
	app.new_game(42, GameSession.MODE_CREATIVE)
	while app.state == Main.State.LOADING:
		await process_frame
	await seconds(0.5)
	s = app.session
	w = app.world
	lab = app.lab
	await _place()
	await _breadboard()
	await _drawing()
	await _library()
	await _board()
	await _program()
	await _station()
	print("LAB RESULT %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))


func put(kind: String, c: Vector2i, rot: int = 0) -> Vector2i:
	var r: Dictionary = w.build.place(kind, c, rot)
	check("place.%s" % kind, r["ok"], r["reason"])
	return c


func tie(a: Vector2i, b: Vector2i, item: String = "insulated_cable", way_a: int = 0, way_b: int = 0) -> void:
	check("cable.%s" % item, Ports.link_problem(s.buildings, a, b, item) == "", Ports.link_problem(s.buildings, a, b, item))
	w.build.configure(a, "links", (s.buildings[a].get("links", []) as Array) + [{"to": b, "item": item, "n": Ports.link_length(a, b), "fill": 0.0, "a": way_a, "b": way_b}])


func frames(n: int) -> void:
	for _i in n:
		for c: Vector2i in fed:
			s.buildings[c]["heat"] = float(EraThree.el_of(s.buildings[c]["kind"]).get("store", 60.0))
		await super(1)


## A place on open ground for the whole laboratory.
func _free(wide: int, deep: int) -> Vector2i:
	var from: Vector2i = Vector2i(floori(w.rig.position.x), floori(w.rig.position.z))
	for r in 40:
		for x in range(-r, r + 1):
			for z: int in ([-r, r] if absi(x) < r else range(-r, r + 1)):
				var at: Vector2i = from + Vector2i(x, z)
				if range(wide * deep).all(func(i: int) -> bool: return w.build.check_place("power_pole", at + Vector2i(i % wide, i / wide), 0)["ok"]):
					return at
	return from


func _place() -> void:
	var at: Vector2i = _free(14, 8)
	desk = put("electronics_workbench", at + Vector2i(6, 1))
	put("computer", at + Vector2i(9, 1))
	put("monitoring_station", at + Vector2i(12, 1))
	var bat: Vector2i = put("battery_bank", at + Vector2i(6, 5))
	s.buildings[bat]["charge"] = float(EraThree.el_of("battery_bank")["kj"]) * 1000.0
	var box: Vector2i = put("electronics_housing", at + Vector2i(8, 5))
	var own: Vector2i = put("sensor_controller", at + Vector2i(10, 5))
	var tank: Vector2i = put("water_tank", at + Vector2i(12, 5))
	s.buildings[tank]["water"] = PlantSim.capacity(s.buildings[tank], "water") * 0.6
	var level: Vector2i = put("level_sensor", at + Vector2i(13, 5), 2)
	yard = {"computer": at + Vector2i(9, 1), "station": at + Vector2i(12, 1), "housing": box, "controller": own, "level": level}
	tie(desk, yard["computer"])
	tie(yard["computer"], yard["station"])
	tie(bat, box)
	tie(box, own)
	tie(level, own, "sensor_cable")
	tie(own, yard["station"], "data_cable")
	tie(yard["station"], yard["computer"], "data_cable")
	fed = [desk, yard["computer"], yard["station"]]
	await seconds(1.5)
	for k: String in ["computer", "station", "housing", "controller", "level"]:
		note(k, w.sim.diagnose(yard[k]))
	note("desk", w.sim.diagnose(desk))
	for x: Array in [["world_desk", desk, 0], ["world_computer", yard["computer"], 0], ["world_station", yard["station"], 0], ["world_housing", yard["housing"], 0], ["world_controller", yard["controller"], 0], ["world_level", yard["level"], 0]]:
		await stand_at(x[1], Vector3(0.4, 0.8, 0.0), 3.2, 35.0, 28.0)
		await shot(x[0])


var yard: Dictionary = {}


func note(what: String, text: String) -> void:
	print("LAB %s: %s" % [what, text])


## Presses a button that shows this text, anywhere in the laboratory.
func press(text: String) -> bool:
	for b: Node in lab.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree() and (b as Button).text == text and not (b as Button).disabled:
			var up: Node = b.get_parent()
			while up != null and not up is ScrollContainer:
				up = up.get_parent()
			if up != null:
				(up as ScrollContainer).ensure_control_visible(b)
				await frames(2)
			await click((b as Button).get_global_rect().get_center())
			return true
	return false


func take(id: String) -> void:
	for n: Node in lab.bench.stock.find_children("*", "", true, false):
		if n is ItemSlot and (n as ItemSlot).id == id and (n as ItemSlot).is_visible_in_tree():
			var box: ScrollContainer = (n.get_parent().get_parent() as ScrollContainer)
			box.ensure_control_visible(n)
			await frames(2)
			await click((n as Control).get_global_rect().get_center())
			return
	check("bag.%s" % id, false, "not in the bag")


func hole(row: int, col: int) -> void:
	var at: Vector2 = lab.bench.canvas.get_global_transform() * lab.bench.canvas.screen(Bread.hole(row, col))
	var ev: InputEventMouseMotion = InputEventMouseMotion.new()
	ev.position = root.get_final_transform() * at
	ev.global_position = ev.position
	Input.parse_input_event(ev)
	await frames(2)
	await click(at)


func _breadboard() -> void:
	w.interaction.board_opened.emit(desk)
	await seconds(0.8)
	check("lab.opens", lab.visible and lab.page == "Circuit" and not app.hud.visible)
	await shot("empty")
	await take("breadboard")
	check("board.lies", s.buildings[desk].has("bread"))
	for t: String in ["Supply", "Scope", "Meter", "Generator", "Counter", "Tester", "Analyzer"]:
		check("tool.%s" % t, await press(t))
	await take("carbon_resistor")
	await hole(2, 5)
	await hole(2, 9)
	await tap(KEY_ESCAPE)
	await take("led")
	await hole(3, 9)
	await hole(3, 12)
	await tap(KEY_ESCAPE)
	check("parts.lie", lab.bench.parts().size() == 2, lab.bench.noted())
	for x: Array in [[14, 0, 4, 5], [4, 12, 14, 1]]:
		await hole(x[0], x[1])
		await hole(x[2], x[3])
	check("wires.lie", (s.buildings[desk]["bread"]["wires"] as Array).size() == 2, lab.bench.noted())
	await point(4, 9)
	await tap(KEY_1)
	await point(4, 5)
	await tap(KEY_2)
	check("current.on", await press("Switched off"))
	await seconds(1.0)
	var lamp: Dictionary = lab.bench.house().c.seen[1]
	check("led.lights", lamp["a"] > 0.002, lamp)
	await shot("led")
	await press("As a schematic")
	await seconds(0.3)
	await shot("led_drawing")
	await press("Breadboard")
	await _tasks()


func _tasks() -> void:
	check("task.tried", await press("Try it"))
	await seconds(0.3)
	check("task.done", int(s.stats.get("bench:lamp", 0)) == 1, lab.bench.side._proof.text)
	await shot("task")


func point(row: int, col: int) -> void:
	var ev: InputEventMouseMotion = InputEventMouseMotion.new()
	ev.position = root.get_final_transform() * (lab.bench.canvas.get_global_transform() * lab.bench.canvas.screen(Bread.hole(row, col)))
	ev.global_position = ev.position
	Input.parse_input_event(ev)
	await frames(2)


func _drawing() -> void:
	await press("Library")
	check("library.lists", await press("Two transistors blink"))
	await shot("library")
	await press("Build it on the bench")
	check("library.refuses", (s.buildings[desk]["bread"]["parts"] as Array).size() == 2)
	await press("Circuit")
	check("board.cleared", await press("Clear the board") and lab.bench.parts().is_empty())
	await press("Library")
	check("library.builds", await press("Build it on the bench") and lab.bench.parts().size() > 6)
	await press("Circuit")
	lab.bench.probes[0] = [2, 0]
	lab.bench.probes[1] = [3, 0]
	await seconds(3.0)
	await shot("blinker")
	await press("As a schematic")
	await seconds(0.4)
	await shot("blinker_drawing")
	for t: String in ["digital_multimeter", "logic_analyzer", "component_tester", "frequency_counter"]:
		lab.bench.instruments.which = t
		lab.bench.instruments.refresh()
		await seconds(0.3)
		await shot("tool_" + t)
	# a picture that is held while a probe goes, and a probe that has seen nothing yet
	var tools: Instruments = lab.bench.instruments
	tools._hold()
	lab.bench.probes[0] = null
	lab.bench.refresh()
	var dumb: Array = Instruments.NAMES.keys().filter(func(t: String) -> bool:
		tools.which = t
		return tools._said() == "")
	tools._hold()
	lab.bench.house().listen(PackedInt32Array())
	dumb.append_array(Instruments.NAMES.keys().filter(func(t: String) -> bool:
		tools.which = t
		return tools._said() == ""))
	check("tools.speak", dumb.is_empty(), str(dumb))
	lab.bench.instruments.which = "oscilloscope"
	await press("Breadboard")


func _library() -> void:
	await press("Library")
	check("library.keeps", await press("Keep this circuit") and s.designs.size() == 1)
	await shot("library_own")
	await press("Circuit")


func _board() -> void:
	check("board.made_of_it", await press("Make a circuit board of it") and lab.page == "Circuit boards", lab.bench.noted())
	await seconds(0.3)
	await shot("pcb_first")
	await press("Do it all")
	await seconds(0.3)
	await shot("pcb_routed")
	check("pcb.released", await press("Release for making") and s.designs.values().any(func(d: Dictionary) -> bool: return d.get("ok", false)))
	await shot("pcb_released")
	lab.close()
	await frames(3)
	check("lab.closes", app.hud.visible and w.rig.bench_view == null)
	var item: String = "board_" + s.designs.keys().filter(func(id: String) -> bool: return s.designs[id]["kind"] == "board")[0]
	check("housing.takes_board", ElWork.lay_board(s, s.buildings[yard["housing"]], item) == "")
	w.build.configure(yard["housing"], "lab", null)
	await stand_at(desk, Vector3(0.4, 0.9, 0.0), 2.0, 10.0, 40.0)
	await shot("world_desk_with_board")
	await stand_at(yard["housing"], Vector3(0.0, 1.0, 0.0), 2.0, 80.0, 12.0)
	await shot("world_housing_with_board")
	await stand_at(yard["computer"], Vector3(0.3, 1.0, 0.0), 1.6, 5.0, 8.0)
	await shot("world_computer_screen")
	await stand_at(yard["station"], Vector3(0.5, 1.2, 0.0), 1.9, 0.0, 6.0)
	await shot("world_station_screen")


func stand_at(c: Vector2i, up: Vector3, dist: float, yaw: float, pitch: float) -> void:
	w.rig.focus = w.build.model_position(c) + up
	w.rig.distance = dist
	w.rig._target_distance = dist
	w.rig.yaw = deg_to_rad(yaw)
	w.rig.pitch = deg_to_rad(pitch)
	await seconds(0.3)


func _program() -> void:
	w.interaction.board_opened.emit(yard["computer"])
	await seconds(0.5)
	for chip: String in ElComputer.SLOTS:
		await press("%s 0/%d" % [ItemDB.item_name(chip), ElComputer.SLOTS[chip]])
		check("socket.%s" % chip, s.buildings[yard["computer"]].get("slots", {}).get(chip, 0) == 1, lab.program._said.text)
	lab.program._take_program(lab.program._ids.find("count"))
	check("program.loads", await press("Load it") and lab.program._said.text.begins_with("Loaded"), lab.program._said.text)
	await seconds(3.0)
	await shot("computer")
	check("program.writes", lab.program.it.screen().contains("003"), lab.program.it.screen().c_escape())
	await press("Stop")
	await press("One instruction")
	await press("One instruction")
	await shot("computer_steps")
	lab.program._code.text = "loop: LDA #1\n JMP nowhere\n"
	await press("Load it")
	await shot("computer_errors")
	lab.close()
	await frames(3)


func _station() -> void:
	w.interaction.board_opened.emit(yard["station"])
	await seconds(1.0)
	await shot("station")
	check("station.shows", lab.station._shown.size() == 4, lab.station.lines())
	await press(lab.station.title(lab.station.lines()[0]))
	lab.station.watch().merge({"name": "Tank", "what": "level", "end": 100.0}, true)
	lab.station.refresh()
	await seconds(4.0)
	await shot("station_line")
	check("station.reads", lab.station.st().read(lab.station.chosen).begins_with("60"), lab.station.st().read(lab.station.chosen))
	lab.close()
	w.interaction.board_opened.emit(yard["controller"])
	await seconds(0.6)
	await shot("controller")
	lab.close()
	w.interaction.board_opened.emit(yard["housing"])
	await seconds(0.6)
	await shot("housing")
	lab.close()
