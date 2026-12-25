extends "res://tests/era4_control.gd"
## Pictures of the world the survival play of Era IV ended with, for docs/releases/v0.6.0. Changes nothing in it,
## builds nothing, gives nothing. Needs a window and the phase saves in its user folder:
##   godot --path <game> -s res://tests/era4_pictures.gd -- <folder> 10


func _phase_10() -> void:
	w.sim.set_physics_process(true)
	var works: Vector2i = _mark("Foundry works")
	await frames(60)
	for x: Array in [
		["1_silicon", e4(PLACES["crystal_grower"]), 7.0, 35.0, 30.0], ["1_wafers", e4(PLACES["wafer_polisher"]), 6.0, 20.0, 32.0],
		["2_workbench", e4(PLACES["electronics_workbench"]), 4.0, 35.0, 30.0], ["3_boards_line", e4(PLACES["pcb_drill"]), 7.0, 200.0, 32.0],
		["4_computer", e4(PLACES["computer"]), 3.5, 35.0, 25.0], ["5_monitoring", e4(PLACES["monitoring_station"]), 3.5, 35.0, 25.0],
		["5_pump_by_program", works + Vector2i(14, 0), 6.0, 30.0, 30.0], ["6_resistor_line", e4(PLACES["electronics_assembler"]), 6.0, 25.0, 32.0],
		["6_electronics_works", e4(Vector2i(10, 7)), 22.0, 30.0, 42.0]]:
		if not s.buildings.has(x[1]) and x[0] != "6_electronics_works":
			note("nothing stands at %s for %s" % [x[1], x[0]])
			continue
		await _look(x[1], x[2], x[3], x[4])
		await shot(x[0])
	# the pages of the laboratory
	var lab: LabView = await sit(e4(PLACES["electronics_workbench"]))
	await frames(30)
	await shot("2_breadboard")
	await rise()
	lab = await sit(e4(PLACES["computer"]))
	await frames(90)
	await shot("4_program")
	await rise()
	for c: Vector2i in s.buildings:
		if s.buildings[c]["kind"] == "electronics_housing":
			await _look(c, 3.0, 35.0, 25.0)
			await shot("3_board_at_work")
			break
	check("pictures.taken", DirAccess.get_files_at(out).size() >= 11, "%d" % DirAccess.get_files_at(out).size())


func _look(c: Vector2i, dist: float, yaw: float, pitch: float) -> void:
	hand("")
	await go(w.build.model_position(c) if s.buildings.has(c) else Vector3(c.x + 0.5, w.gen.height(c.x, c.y), c.y + 0.5))
	w.rig.focus += Vector3(0.0, 0.6, 0.0)
	w.rig.distance = dist
	w.rig._target_distance = dist
	w.rig.yaw = deg_to_rad(yaw)
	w.rig.pitch = deg_to_rad(pitch)
	if s.buildings.has(c):
		aim(c)
	await frames(40)
