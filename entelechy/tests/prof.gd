extends "res://tests/perf.gd"
## Where the processor time of a large works goes, one part after the other.
##   godot --path <game> --headless -s res://tests/prof.gd -- cost <preset> [scale] [1920x1080] [machines]
##   godot --path <game> --headless -s res://tests/prof.gd -- cost <preset> [scale] [1920x1080] <world.json>


func _cost():
	var what = OS.get_cmdline_user_args()[4] if OS.get_cmdline_user_args().size() > 4 else "1000"
	var s = w.session
	if what.ends_with(".json"):
		w.free()
		w = WorldView.new()
		root.add_child(w)
		s = SaveManager.load_game(what)["session"]
		w.start(s)
		await _settle()
	else:
		await _look(false, Vector3(0, 0, -5), 35, 50, 45.0)
		_line_up(int(what))
		s.index_covers()
		w.build.buildings_changed.emit()
		w.sim.refresh()
		for c in s.buildings:
			if s.buildings[c]["kind"] == "crank":
				w.sim.set_crank_driven(c, true)
	var sim = w.sim
	sim.set_physics_process(false)
	for i in 300:
		sim.advance(1.0 / 60.0)
	var parts = {
		"gather inputs": sim._gather_inputs,
		"native step": func(): sim._out = SimBridge.net_step(sim._inputs, 1, sim.slot),
		"machines": sim._process_machines,
		"plant, every %d" % PlantSim.TICKS: sim.plant.step,
		"boards": sim.plant.boards.tick,
		"arms, every %d" % Logistics.TICKS: sim.logistics.arms.step,
		"logistics, every %d" % Logistics.TICKS: func(): sim.logistics.step(func(cell): return absf(sim.rpm_of(cell))),
		"history": sim._sample_history,
		"animate": sim._animate,
	}
	var pl = sim.plant
	parts.merge({"plant: shaft work": pl._settle_drawn, "plant: fires": pl._burn, "plant: water": pl._flow.bind("water"), "plant: steam": pl._flow.bind("steam"), "plant: trains": pl.trains.step,
		"plant: pouring": pl.pouring.step.bind(pl.STEP), "plant: boards": pl.boards.step, "plant: fluids": pl.fluids.step, "plant: current": pl.current.step, "plant: boards begin": pl.boards.begin, "plant: taps": pl._tap})
	var cu = pl.current
	if not cu.parts.is_empty():
		parts.merge({"current: drive": cu._drive, "current: native": func(): cu._r = SimBridge.plant_step(4, cu._w, cu._t), "current: read": cu._read, "current: read wires": cu._read_wires,
			"current: contacts": func(): for p in cu.parts: if p.type == CircuitNet.CONTACT: cu._picks(p),
			"current: settle contacts": cu._settle_contacts})
		var kinds = {}
		for p in cu.parts:
			kinds[p.kind] = kinds.get(p.kind, 0) + 1
		print("COST parts of the network %d, wires %d, nodes %d, branches %d: %s" % [cu.parts.size(), cu._wires.size(), cu._nodes, cu._a.size(), kinds])
	for n in w.find_children("*", "", true, false):
		if n.is_processing() and n.get_script() != null and n.has_method("_process") and n != sim:
			parts["frame of " + n.get_script().resource_path.get_file()] = n._process.bind(1.0 / 60.0)
	for p in parts:
		var worst = 0.0
		var t = Time.get_ticks_usec()
		for i in 120:
			var a = Time.get_ticks_usec()
			parts[p].call()
			worst = maxf(worst, Time.get_ticks_usec() - a)
		print("COST %-34s %7.3f ms, at most %.2f" % [p, (Time.get_ticks_usec() - t) / 120000.0, worst / 1000.0])
	var phases = [[], [], [], [], [], []]
	var t = Time.get_ticks_usec()
	for i in 1200:
		var a = Time.get_ticks_usec()
		sim._tick()
		phases[sim.ticks_run % 6].append((Time.get_ticks_usec() - a) / 1000.0)
	print("COST %-34s %7.3f ms, %d buildings; the six kinds of tick %s ms" % ["whole tick", (Time.get_ticks_usec() - t) / 1200000.0, s.buildings.size(), phases.map(func(l): return "%.1f" % _mid(l))])
	var units = {} # what a board or controller costs, by kind
	for i in 60:
		for c in sim.plant.boards.runs:
			var r = sim.plant.boards.runs[c]
			var a = Time.get_ticks_usec()
			r.step(ElPorts.STEP)
			var k = "%s %s" % [r.get_script().resource_path.get_file(), s.buildings[c]["kind"]]
			units[k] = units.get(k, [0, 0])
			units[k][0] += 1
			units[k][1] += Time.get_ticks_usec() - a
	for k in units:
		print("COST unit %-44s %d of them, %.3f ms each" % [k, units[k][0] / 60, units[k][1] / 1000.0 / units[k][0]])


## The state of the works after so many ticks. Two versions of the game must print the same line.
func _state():
	var args = OS.get_cmdline_user_args()
	var s = w.session
	if args[4].ends_with(".json"):
		s = SaveManager.load_game(args[4])["session"]
		w.free()
		w = WorldView.new()
		root.add_child(w)
		w.start(s)
		w.sim.set_physics_process(false)
		w.chunks.load_all_around(w.rig.stream_point())
	else:
		w.sim.set_physics_process(false)
		w.chunks.load_all_around(Vector3.ZERO)
		_line_up(int(args[4]))
		s.index_covers()
		w.build.buildings_changed.emit()
		w.sim.refresh()
		for c in s.buildings:
			if s.buildings[c]["kind"] == "crank":
				w.sim.set_crank_driven(c, true)
	for k in 4:
		var t = Time.get_ticks_usec()
		for i in 1200:
			w.sim._tick()
		var p = s.to_payload()
		for key in ["saved_at", "saved_unix", "play_seconds"]:
			p.erase(key)
		w.sim.store_spin()
		print("STATE after %d ticks: %s, crushed %d, %s ms a tick" % [(k + 1) * 1200, JSON.stringify(p, "", true, true).md5_text(), int(s.stats.get("made:crushed_ore", 0)), snappedf((Time.get_ticks_usec() - t) / 1200000.0, 0.01)])
