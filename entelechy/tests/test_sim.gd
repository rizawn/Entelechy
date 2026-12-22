extends TestCase
## MechSim orchestration. The numbers come from MockBridge, a TEST DOUBLE. These tests
## prove that gameplay forwards counts and honours results, not that the physics is right.

var cm: ChunkManager = null
var bm: BuildManager = null
var sim: MechSim = null
var session: GameSession = null
var mock: MockBridge = null


func before_each() -> void:
	session = GameSession.create_new(42, GameSession.MODE_CREATIVE)
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(WorldGen.new(42), session.depleted, 2)
	cm.load_all_around(Vector3.ZERO)
	bm = BuildManager.new()
	tree.root.add_child(bm)
	bm.setup(session, cm)
	sim = MechSim.new()
	tree.root.add_child(sim)
	sim.setup(session, bm)
	mock = MockBridge.new()
	SimBridge.provider = mock


func after_each() -> void:
	SimBridge.provider = null
	for n: Node in [sim, bm, cm]:
		if n != null:
			n.free()
	sim = null
	bm = null
	cm = null


## Run `seconds` of simulation in per-frame sized steps (advance() clamps a single hitch).
func _run(seconds: float) -> void:
	var n: int = int(round(seconds * 60.0))
	for _i in n:
		sim.advance(MechSim.TICK)


func _build_line(kinds: Array, origin: Vector2i = Vector2i(-4, 0), rot: int = 0) -> void:
	var step: Vector2i = BuildingDB.dir_of(rot)
	for i in kinds.size():
		var r: Dictionary = bm.place(kinds[i], origin + step * i, rot)
		check(r["ok"], "place %s: %s" % [kinds[i], r["reason"]])


func test_undriven_chain_stays_still() -> void:
	_build_line(["crank", "shaft", "crusher"])
	sim.advance(0.5)
	var s: Dictionary = sim.snapshot_for(Vector2i(-4, 0))
	eq(s["status"], "ok", "chain valid")
	near(s["rpm"], 0.0, 0.0001, "no rpm without a driver")
	near(sim.angle_of(Vector2i(-3, 0)), 0.0, 0.0001, "shaft does not rotate")


func test_driven_chain_turns_and_reports_native_numbers() -> void:
	_build_line(["crank", "shaft", "crusher"])
	sim.set_crank_driven(Vector2i(-4, 0), true)
	sim.advance(1.0 / 60.0 * 4.0)
	var s: Dictionary = sim.snapshot_for(Vector2i(-3, 0))
	near(s["rpm"], 60.0, 0.0001, "rpm is whatever the bridge returned")
	check(s["torque"] > 0.0 and s["power"] > 0.0, "torque and power forwarded")
	check(sim.angle_of(Vector2i(-3, 0)) > 0.0, "shaft angle advances")
	check(mock.calls_sample > 0, "the bridge was consulted")
	var calls: int = mock.calls_sample
	sim.advance(0.2)
	eq(mock.calls_sample, calls, "bridge is not re-queried while nothing changes")
	sim.set_crank_driven(Vector2i(-4, 0), false)
	sim.advance(0.05)
	near(sim.snapshot_for(Vector2i(-3, 0))["rpm"], 0.0, 0.0001, "releasing the crank stops the chain")


func test_gear_pair_halves_speed_and_reverses() -> void:
	_build_line(["crank", "shaft", "gears", "shaft", "crusher"])
	sim.set_crank_driven(Vector2i(-4, 0), true)
	sim.advance(0.1)
	var before_gears: Dictionary = sim.snapshot_for(Vector2i(-3, 0))
	var after_gears: Dictionary = sim.snapshot_for(Vector2i(-1, 0))
	near(before_gears["element_rpm"], 60.0, 0.0001, "input side at full speed")
	near(after_gears["element_rpm"], -30.0, 0.0001, "output side halves and reverses")
	near(sim.snapshot_for(Vector2i(0, 0))["rpm"], -30.0, 0.0001, "chain output reports the final speed")


func test_heavy_load_stalls() -> void:
	# 12 load blocks = 48 N*m plus the crusher's 6 exceeds the mock's 40 N*m of torque.
	session.buildings[Vector2i(0, 0)] = {"kind": "crank", "rot": 0}
	session.buildings[Vector2i(1, 0)] = {"kind": "shaft", "rot": 0}
	for i in 12:
		session.buildings[Vector2i(2 + i, 0)] = {"kind": "load", "rot": 0}
	session.buildings[Vector2i(14, 0)] = {"kind": "crusher", "rot": 0}
	sim.mark_dirty()
	sim.set_crank_driven(Vector2i(0, 0), true)
	sim.advance(0.1)
	var s: Dictionary = sim.snapshot_for(Vector2i(0, 0))
	eq(s["status"], "ok", "the chain itself is valid")
	check(s["stalled"], "native model said zero rpm while driven, so the UI shows a stall")
	near(s["rpm"], 0.0, 0.0001, "no speed")


func test_crusher_processes_ore_through_the_native_step() -> void:
	_build_line(["crank", "shaft", "crusher"])
	var cc: Vector2i = Vector2i(-2, 0)
	var e: Dictionary = session.crusher_entry(cc)
	e["hopper"] = 2
	sim.set_crank_driven(Vector2i(-4, 0), true)
	var done: Array = [0]
	sim.crushed.connect(func(_c: Vector2i) -> void: done[0] += 1)
	# FULL = 3600 units at 60 rpm per tick -> 60 ticks per piece, so 3 seconds covers two.
	_run(3.5)
	check(mock.calls_step > 0, "crusher progress comes from the bridge")
	eq(int(e["hopper"]), 0, "hopper emptied")
	eq(int(e["output"]), 2, "two crushed pieces came out")
	eq(done[0], 2, "signal fired once per piece")
	check(sim.crusher_progress(cc) >= 0.0, "inspector progress is available")


func test_crusher_without_ore_or_drive_does_nothing() -> void:
	_build_line(["crank", "shaft", "crusher"])
	var e: Dictionary = session.crusher_entry(Vector2i(-2, 0))
	_run(2.0)
	eq(mock.calls_step, 0, "no step without a driver")
	sim.set_crank_driven(Vector2i(-4, 0), true)
	_run(1.0)
	eq(mock.calls_step, 0, "no step with an empty hopper")
	eq(int(e["output"]), 0, "nothing produced")


func test_without_native_bridge_nothing_simulates() -> void:
	SimBridge.provider = null
	if SimBridge.available():
		return # the real native bridge is loaded; this negative case does not apply
	_build_line(["crank", "shaft", "crusher"])
	var e: Dictionary = session.crusher_entry(Vector2i(-2, 0))
	e["hopper"] = 3
	sim.set_crank_driven(Vector2i(-4, 0), true)
	_run(2.0)
	var s: Dictionary = sim.snapshot_for(Vector2i(-4, 0))
	check(not s["available"], "reported as unavailable")
	near(s["rpm"], 0.0, 0.0001, "no speed is invented")
	eq(int(e["output"]), 0, "no ore is crushed without the native model")
	eq(int(e["hopper"]), 3, "ore stays in the hopper")
	check(String(s["reason"]).contains("unavailable"), "the UI is told why")


func test_invalid_chain_never_runs() -> void:
	bm.place("crank", Vector2i(-4, 0), 0)
	bm.place("crusher", Vector2i(-3, 0), 0)
	var e: Dictionary = session.crusher_entry(Vector2i(-3, 0))
	e["hopper"] = 1
	sim.set_crank_driven(Vector2i(-4, 0), true)
	_run(1.0)
	eq(sim.snapshot_for(Vector2i(-4, 0))["status"], "invalid", "crank straight into crusher")
	eq(int(e["output"]), 0, "invalid chains do not process")
	eq(mock.calls_sample, 0, "the bridge is not asked about an invalid chain")


func test_editing_rebuilds_chains_and_cleans_state() -> void:
	_build_line(["crank", "shaft", "crusher"])
	sim.set_crank_driven(Vector2i(-4, 0), true)
	sim.advance(0.1)
	check(sim.angle_of(Vector2i(-3, 0)) > 0.0, "turning")
	bm.remove(Vector2i(-3, 0))
	sim.advance(0.1)
	eq(sim.snapshot_for(Vector2i(-4, 0))["status"], "incomplete", "removing a shaft breaks the chain")
	near(sim.angle_of(Vector2i(-3, 0)), 0.0, 0.0001, "the removed machine's angle is forgotten")
	bm.remove(Vector2i(-4, 0))
	sim.advance(0.1)
	check(not sim.is_crank_driven(Vector2i(-4, 0)), "driver state is dropped with the crank")


func test_big_frame_does_not_spiral() -> void:
	_build_line(["crank", "shaft", "crusher"])
	sim.set_crank_driven(Vector2i(-4, 0), true)
	sim.advance(1000.0)
	check(sim.ticks_run <= MechSim.MAX_TICKS_PER_FRAME + 1, "a long hitch is clamped (%d ticks)" % sim.ticks_run)
