extends TestCase
## Machines on the grid, driven through the real native core: every number here comes out of
## the C17 solver. The core's own physics is tested in tests/unit/test_network.c.

var cm: ChunkManager = null
var bm: BuildManager = null
var sim: MechSim = null
var session: GameSession = null


func before_each() -> void:
	session = GameSession.create_new(42, GameSession.MODE_CREATIVE)
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(WorldGen.new(42), session.depleted, 2)
	cm.load_all_around(Vector3.ZERO)
	_clear_forest()
	bm = BuildManager.new()
	tree.root.add_child(bm)
	bm.setup(session, cm)
	sim = MechSim.new()
	tree.root.add_child(sim)
	sim.setup(session, bm)


func after_each() -> void:
	for n: Node in [sim, bm, cm]:
		if n != null:
			n.free()

## Forest out of the way, so that tests can build anywhere on the start plateau.
func _clear_forest() -> void:
	for c: Vector2i in cm.chunks:
		cm.get_chunk(c).resources.clear()


func _run(seconds: float) -> void:
	for _i in int(round(seconds * 60.0)):
		sim.advance(MechSim.TICK)


func _line(kinds: Array, origin: Vector2i = Vector2i(-6, 0), rot: int = 0) -> void:
	for i in kinds.size():
		var r: Dictionary = bm.place(kinds[i], origin + BuildingDB.dir_of(rot) * i, rot)
		check(r["ok"], "place %s: %s" % [kinds[i], r["reason"]])


func _crank(cell: Vector2i = Vector2i(-6, 0)) -> void:
	sim.set_crank_driven(cell, true)


func test_undriven_line_stays_still() -> void:
	_line(["crank", "shaft", "crusher"])
	_run(0.5)
	eq(sim.fault_of(Vector2i(-6, 0)), "", "the line is sound")
	eq(sim.rpm_of(Vector2i(-5, 0)), 0.0, "no motion without a driver")
	check(sim.diagnose(Vector2i(-6, 0)).begins_with("WAITING FOR POWER"), "and the inspector says so")


func test_line_spins_up_with_inertia_and_runs_down() -> void:
	_line(["crank", "shaft", "crusher"])
	_crank()
	_run(0.05)
	var early: float = sim.rpm_of(Vector2i(-4, 0))
	_run(4.0)
	var full: float = sim.rpm_of(Vector2i(-4, 0))
	check(early > 0.0 and early < full * 0.7, "speed builds up (%.1f then %.1f rpm)" % [early, full])
	near(sim.rpm_of(Vector2i(-6, 0)), full, 0.01, "rigid shafts share one speed")
	check(sim.angle_of(Vector2i(-5, 0)) != 0.0, "angle advances")
	sim.release_all()
	_run(0.05)
	check(sim.rpm_of(Vector2i(-4, 0)) > 0.0, "it coasts after release")
	_run(30.0)
	eq(sim.rpm_of(Vector2i(-4, 0)), 0.0, "friction stops it completely")


func test_works_in_all_four_directions() -> void:
	for rot in 4:
		_line(["crank", "gears", "crusher"], Vector2i(3, -2) + BuildingDB.dir_of(rot) * 2, rot)
		_crank(Vector2i(3, -2) + BuildingDB.dir_of(rot) * 2)
	_run(4.0)
	for rot in 4:
		var c: Vector2i = Vector2i(3, -2) + BuildingDB.dir_of(rot) * 4
		check(sim.rpm_of(c) < -10.0, "rotation %d turns, reversed by the gears (%.1f rpm)" % [rot, sim.rpm_of(c)])
	eq(sim.net_count, 4, "four independent lines")


func test_gear_pair_halves_speed_and_loses_five_percent() -> void:
	_line(["crank", "shaft", "gears", "shaft", "load", "crusher"])
	session.crusher_entry(Vector2i(-1, 0))["in"] = {"ore": 40}
	_crank()
	_run(6.0)
	near(sim.rpm_of(Vector2i(-3, 0)), -0.5 * sim.rpm_of(Vector2i(-5, 0)), 0.05, "half speed, reversed")
	var r: Dictionary = sim.readings(Vector2i(-4, 0))
	near(r["power"] / r["power_in"], 0.95, 0.03, "mesh efficiency")


func test_opposed_sources_hold_each_other_and_loops_are_refused() -> void:
	_line(["crank", "shaft"])
	check(bm.place("crank", Vector2i(-4, 0), 2)["ok"], "second crank facing the first")
	_crank()
	_crank(Vector2i(-4, 0))
	_run(0.5)
	near(sim.rpm_of(Vector2i(-5, 0)), 0.0, 0.01, "does not move")
	check(sim.diagnose(Vector2i(-5, 0)).contains("opposite"), sim.diagnose(Vector2i(-5, 0)))
	eq(sim.lamp_state(Vector2i(-5, 0)), "stalled", "lamp shows the fault")
	for c: Vector2i in [Vector2i(3, 3), Vector2i(4, 3), Vector2i(3, 4), Vector2i(4, 4)]:
		check(bm.place("junction", c, 0)["ok"], "junction %s" % c)
	_run(0.1)
	check(sim.diagnose(Vector2i(3, 3)).contains("closed loop"), sim.diagnose(Vector2i(3, 3)))


func test_junction_shares_torque_by_load() -> void:
	_line(["crank", "junction", "load"])
	for z: int in [1, 2]:
		check(bm.place("load", Vector2i(-5, z), 1)["ok"], "branch load")
	_crank()
	_run(5.0)
	near(sim.readings(Vector2i(-4, 0))["torque"], 4.05, 0.1, "one block takes 4 N*m plus friction")
	near(sim.readings(Vector2i(-5, 1))["torque"], 8.1, 0.2, "the branch with two takes twice that")
	near(sim.rpm_of(Vector2i(-5, 2)), sim.rpm_of(Vector2i(-4, 0)), 0.01, "same speed on both branches")


func test_belt_links_parallel_pulleys_and_reports_problems() -> void:
	_line(["crank", "pulley"])
	check(bm.place("pulley", Vector2i(-5, 4), 0)["ok"], "second pulley")
	check(bm.place("load", Vector2i(-4, 4), 0)["ok"], "load on it")
	bm.configure(Vector2i(-5, 0), "link", Vector2i(-5, 4))
	_crank()
	_run(4.0)
	near(sim.rpm_of(Vector2i(-4, 4)), sim.rpm_of(Vector2i(-5, 0)), 1.0, "the belt carries the speed over")
	var b: Dictionary = session.buildings
	check(bm.place("crate", Vector2i(-5, 2), 0)["ok"], "a crate between them")
	check(MechNetwork.belt_problem(b, Vector2i(-5, 0), Vector2i(-5, 4)).contains("in the way"), "blocked by it")
	_run(30.0)
	eq(sim.rpm_of(Vector2i(-4, 4)), 0.0, "the belt is off")
	check(sim.diagnose(Vector2i(-5, 0)).contains("RUNNING"), "the driving pulley still turns")
	check(MechNetwork.belt_problem(b, Vector2i(-5, 0), Vector2i(-5, 0)) != "", "not to itself")


func test_clutch_brake_and_gearbox_controls() -> void:
	_line(["crank", "clutch", "gearbox", "brake", "load"])
	_crank()
	_run(4.0)
	check(sim.rpm_of(Vector2i(-2, 0)) > 20.0, "runs with the clutch closed")
	bm.configure(Vector2i(-5, 0), "on", false)
	bm.configure(Vector2i(-3, 0), "on", true)
	_run(3.0)
	eq(sim.rpm_of(Vector2i(-2, 0)), 0.0, "open clutch and brake: the far side stands")
	check(sim.rpm_of(Vector2i(-6, 0)) > 50.0, "the crank side keeps turning")
	check(sim.diagnose(Vector2i(-5, 0)).contains("CLUTCH OPEN"), "reason shown")
	bm.configure(Vector2i(-4, 0), "gear", 1)
	bm.configure(Vector2i(-3, 0), "on", false)
	bm.configure(Vector2i(-5, 0), "on", true)
	_run(6.0)
	near(sim.rpm_of(Vector2i(-2, 0)) / sim.rpm_of(Vector2i(-6, 0)), 2.0, 0.02, "second ratio doubles the speed")


func test_overload_stalls_and_says_why() -> void:
	_line(["crank", "load", "load", "load", "load", "load", "load", "load", "load", "load", "load", "load", "load"])
	_crank()
	_run(3.0)
	eq(sim.rpm_of(Vector2i(-6, 0)), 0.0, "48 N*m holds the crank still")
	check(sim.diagnose(Vector2i(-6, 0)).begins_with("INSUFFICIENT TORQUE"), sim.diagnose(Vector2i(-6, 0)))
	eq(sim.lamp_state(Vector2i(-6, 0)), "stalled", "lamp")


func test_flywheel_stores_energy() -> void:
	_line(["crank", "flywheel"])
	_crank()
	_run(25.0)
	check(sim.readings(Vector2i(-5, 0))["energy"] > 200.0, "%.0f J stored" % sim.readings(Vector2i(-5, 0))["energy"])


func test_rebuild_only_on_change_and_keeps_the_spin() -> void:
	_line(["crank", "shaft", "shaft"])
	_crank()
	_run(4.0)
	var n: int = sim.rebuilds
	var rpm: float = sim.rpm_of(Vector2i(-5, 0))
	_run(1.0)
	eq(sim.rebuilds, n, "no rebuild while nothing changes")
	bm.place("shaft", Vector2i(-3, 0), 0)
	sim.advance(MechSim.TICK)
	eq(sim.rebuilds, n + 1, "one rebuild for one edit")
	check(sim.rpm_of(Vector2i(-5, 0)) > rpm * 0.7, "an edit does not stop the line")
	bm.remove(Vector2i(-6, 0))
	sim.advance(MechSim.TICK)
	check(not sim.is_crank_driven(Vector2i(-6, 0)), "driver state is dropped with the crank")


func test_line_across_a_negative_chunk_edge() -> void:
	for origin: Vector2i in [Vector2i(-35, -3), Vector2i(4, 4)]:
		for i in 5:
			session.buildings[origin + Vector2i(i, 0)] = {"kind": ["crank", "shaft", "gears", "shaft", "crusher"][i], "rot": 0}
	sim.mark_dirty()
	_crank(Vector2i(-35, -3))
	_crank(Vector2i(4, 4))
	_run(3.0)
	check(sim.rpm_of(Vector2i(-31, -3)) < -10.0, "crosses x = -32")
	eq(sim.rpm_of(Vector2i(-31, -3)), sim.rpm_of(Vector2i(8, 4)), "same result inside one chunk")


func test_same_inputs_give_the_same_result() -> void:
	var seen: Array = []
	for _round in 2:
		after_each()
		before_each()
		_line(["crank", "gearbox", "junction", "crusher"])
		check(bm.place("load", Vector2i(-4, 1), 1)["ok"], "branch")
		session.crusher_entry(Vector2i(-3, 0))["in"] = {"ore": 9}
		_crank()
		_run(7.3)
		seen.append([sim.rpm_of(Vector2i(-3, 0)), sim.angle_of(Vector2i(-4, 1)), session.crushers[Vector2i(-3, 0)]["state"]])
	eq(seen[0], seen[1], "bit for bit")


func test_big_frame_does_not_spiral() -> void:
	_line(["crank", "shaft", "crusher"])
	_crank()
	sim.advance(1000.0)
	check(sim.ticks_run <= MechSim.MAX_TICKS_PER_FRAME + 1, "a long hitch is clamped (%d ticks)" % sim.ticks_run)
