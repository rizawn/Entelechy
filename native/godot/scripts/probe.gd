extends SceneTree
## MechanicalBridge probe (GEN-F, milestone 0.1.5). Run headless:
##   godot --headless --path <staged project> -s res://scripts/probe.gd
## Exit code 0 only when every check passes. Expected values are written by hand
## from the model in genesis/mechanics.h, independent of the C17 implementation.

const FULL: int = 72000000

var _failures: int = 0
var _checks: int = 0


func _check(label: String, ok: bool, detail: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PROBE %s %s | %s" % ["PASS" if ok else "FAIL", label, detail])


func _near(a: float, b: float, eps: float = 1.0e-9) -> bool:
	return absf(a - b) <= eps


func _state(a: PackedInt64Array, tick: int, progress: int, completed: int, stalled: int) -> bool:
	return a.size() == 4 and a[0] == tick and a[1] == progress and a[2] == completed and a[3] == stalled


func _init() -> void:
	print("PROBE INFO engine=%s" % Engine.get_version_info().get("string", "?"))
	if not ClassDB.class_exists(&"MechanicalBridge"):
		print("PROBE FAIL class_registered | MechanicalBridge missing from ClassDB")
		quit(2)
		return
	_check("class_registered", true, "MechanicalBridge in ClassDB")
	_check("tick_hz", MechanicalBridge.tick_hz() == 60, "tick_hz=%d" % MechanicalBridge.tick_hz())
	_check("crush_full", MechanicalBridge.crush_full() == FULL, "crush_full=%d" % MechanicalBridge.crush_full())

	# ---- rotating network: crank - 2:1 gear pair - loaded shaft ----
	var nodes: PackedFloat64Array = PackedFloat64Array([
		0.5, 0.0, 0.0, 1, 0.0, 0.0,
		0.5, 0.0, 0.0, 0, 0.0, 0.0])
	var edges: PackedFloat64Array = PackedFloat64Array([0, 1, 0, -0.5, 0.95, 0.0])
	var built: PackedInt32Array = MechanicalBridge.net_build(0, nodes, edges)
	_check("net_build", built == PackedInt32Array([0, 1, 0, 0, 0, 0]), str(built))
	var o: PackedFloat64Array = MechanicalBridge.net_step(0, PackedFloat64Array([1, 0, 0, 38]), 1200)
	# 38 N*m behind 2:1 at 95 % is 20 N*m at the crank: half its torque, half of 75 rpm.
	_check("net_speed", o.size() == 14 and _near(o[0], TAU * 75.0 / 60.0 / 2.0, 1e-6) and _near(o[7], -o[0] / 2.0), str(o))
	_check("net_torque", o.size() == 14 and _near(o[4], 20.0, 1e-6) and _near(o[3], 20.0) and _near(o[9], -38.0, 1e-6), str(o))
	o = MechanicalBridge.net_step(0, PackedFloat64Array([1, 0, 0, 100]), 1200)
	_check("net_stall", o.size() == 14 and o[0] == 0.0 and o[5] == 1.0 and o[12] == 1.0, str(o))
	_check("net_slots_are_separate", MechanicalBridge.net_step(1, PackedFloat64Array([1, 0, 0, 0]), 1).is_empty(), "slot 1 not built")
	edges.append_array(PackedFloat64Array([1, 0, 0, 1.0, 1.0, 0.0]))
	built = MechanicalBridge.net_build(1, nodes, edges)
	_check("net_loop_status", built[0] == 0 and built[3] == -20 and built[5] == -20, str(built))
	for bad: Array in [
		[0, PackedFloat64Array([1, 2]), PackedFloat64Array()], [9, nodes, PackedFloat64Array()], [-1, nodes, PackedFloat64Array()],
		[0, nodes, PackedFloat64Array([0, 5, 0, 1, 1, 0])], [0, nodes, PackedFloat64Array([0, NAN, 0, 1, 1, 0])],
		[0, nodes, PackedFloat64Array([0, 1.5, 0, 1, 1, 0])], [0, nodes, PackedFloat64Array([0, 1, 0, NAN, 1, 0])]]:
		_check("net_build_rejects", MechanicalBridge.net_build(bad[0], bad[1], bad[2])[0] < 0, str(bad))
	# ---- plant: two equal tanks settle level; a broken array is refused ----
	var tanks: PackedFloat64Array = PackedFloat64Array([10, 8, 0, 1, 0, 10, 0, 0, 1, 0])
	var pipe: PackedFloat64Array = PackedFloat64Array([0, 1, 0, 100, 1000, 0, 0, 0])
	var flow: PackedFloat64Array = MechanicalBridge.plant_step(0, tanks, pipe)
	_check("plant_flow", flow.size() == 7 and _near(flow[0], 4.0) and _near(flow[2], 4.0) and _near(flow[4], 4.0), str(flow))
	_check("plant_rejects", MechanicalBridge.plant_step(0, PackedFloat64Array([1, NAN, 0, 0, 0]), PackedFloat64Array()).is_empty()
		and MechanicalBridge.plant_step(1, tanks, pipe).is_empty() and MechanicalBridge.plant_step(9, tanks, pipe).is_empty(), "")
	# ---- circuit: 24 V behind 1 ohm on 5 and 6 ohm in line; a motor on a stiff 48 V ----
	var lamp: PackedFloat64Array = PackedFloat64Array([3, 1, 0, 1, 0, 24, 0, -1, -1, 1, 2, 5, 0, 0, 0, -1, -1, 2, 0, 6, 0, 0, 0, -1, -1])
	var amps: PackedFloat64Array = MechanicalBridge.plant_step(4, lamp, PackedFloat64Array())
	_check("circuit", amps.size() == 19 and amps[0] == 0.0 and _near(amps[10], -2.0) and _near(amps[13], 2.0) and _near(amps[7] - amps[1], 12.0), str(amps))
	var motor: PackedFloat64Array = MechanicalBridge.plant_step(5, PackedFloat64Array([0, 48, 400, 15, 0.8, 48, 0, 15]), PackedFloat64Array())
	_check("motor", motor.size() == 7 and _near(motor[4] - motor[5] * 15.0, 400.0 / 15.0, 1e-9), str(motor))
	_check("circuit_rejects", MechanicalBridge.plant_step(4, PackedFloat64Array([2, 0, 5, 1, 0, 0, 0, -1, -1]), PackedFloat64Array()).is_empty()
		and MechanicalBridge.plant_step(5, PackedFloat64Array([7, 48, 400, 15, 0.8, 48, 0, 15]), PackedFloat64Array()).is_empty(), "")
	# ---- board: 9 V on 1 and 2 kohm; the state goes back in and gives the same; a broken one is refused ----
	var board: PackedFloat64Array = PackedFloat64Array([3, 3, 0, 0, 0, 0, 0, 0, 3, 1, 0, 0, 0, 0, 9, 0.01, 0, 0, 0,
		0, 1, 2, 0, 0, 0, 1000, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 2000, 0, 0, 0, 0])
	var first: PackedFloat64Array = MechanicalBridge.plant_step(7, board, PackedFloat64Array([0.1, 1000, 0, 0]))
	_check("board", first.size() == 6 + 7 + 15 and first[0] == 0.0 and first[5] == 7.0 and _near(first[12] - first[10], 6.0, 1e-3), str(first))
	var again: PackedFloat64Array = PackedFloat64Array([0.1, 1000, 4, 1, 2])
	again.append_array(first.slice(6, 13))
	first = MechanicalBridge.plant_step(7, board, again)
	_check("board_goes_on", first.size() == 6 + 7 + 15 + 4 and _near(first[31] - first[10], 6.0, 1e-3), str(first))
	again[6] = NAN
	_check("board_rejects", MechanicalBridge.plant_step(7, board, again).is_empty() and MechanicalBridge.plant_step(7, board.slice(1), PackedFloat64Array([0.1, 1000, 0, 0])).is_empty(), "")
	var nand: PackedFloat64Array = MechanicalBridge.plant_step(8, PackedFloat64Array([3, 1, 2, 4, 0, 2, 2, 10, 0, 1]), PackedFloat64Array([1000, 100, 1, 1, 3]))
	_check("logic", nand.size() == 4 + 3 + 1 and nand[0] == 0.0 and nand[6] == 0.0, str(nand))
	# ---- computer: LDA #7, OUT 4, HLT ----
	var pc: PackedFloat64Array = PackedFloat64Array()
	pc.resize(18 + 32 + 4 * 65 + 64 + 256 + 256)
	pc[0] = 256
	pc[1] = 256
	var code: PackedFloat64Array = PackedFloat64Array([0x10, 7, 0x71, 4, 1])
	for i: int in code.size():
		pc[374 + i] = code[i]
	pc = MechanicalBridge.plant_step(9, pc, PackedFloat64Array([1, 0, 0, 0, 0]))
	_check("computer_resets", pc.size() == 887 and pc[9] == 0x900, "sp=%s size=%d" % [pc[9] if pc.size() > 9 else -1.0, pc.size()])
	pc = MechanicalBridge.plant_step(9, pc.slice(1), PackedFloat64Array([0, 1000, 0.1, 1e6, 0]))
	_check("computer_runs", pc.size() == 887 and pc[1 + 12] == 1.0 and pc[1 + 18 + 16 + 4] == 7.0, "")
	_check("computer_rejects", MechanicalBridge.plant_step(9, pc, PackedFloat64Array([0, 1000, 0.1, 1e6, 0])).is_empty(), "")
	_check("net_survives_bad_build", MechanicalBridge.net_step(0, PackedFloat64Array([0, 0, 0, 0]), 1).size() == 14, "slot 0 still runs")
	_check("net_step_bad_size", MechanicalBridge.net_step(0, PackedFloat64Array([0]), 1).is_empty(), "size 1")
	_check("net_step_nan", MechanicalBridge.net_step(0, PackedFloat64Array([NAN, 0, 0, 0]), 1).is_empty(), "nan")
	_check("net_step_ticks", MechanicalBridge.net_step(0, PackedFloat64Array([0, 0, 0, 0]), -1).is_empty(), "-1 ticks")
	_check("net_empty", MechanicalBridge.net_build(2, PackedFloat64Array(), PackedFloat64Array())[0] == 0, "no machines")
	var curve: PackedFloat64Array = MechanicalBridge.source_curve(2, 2.0)
	_check("wheel_curve", curve.size() == 3 and _near(curve[0], 2016.0, 1e-6) and _near(curve[1], 1.25) and _near(curve[2], 630.0, 1e-6), str(curve))
	_check("wheel_still_water", MechanicalBridge.source_curve(2, 0.0) == PackedFloat64Array([0, 0, 0]), "v=0")

	# ---- dynamic (Variant call_func) path ----
	var dyn: Variant = MechanicalBridge
	var d1: Variant = dyn.net_build(3, nodes, PackedFloat64Array([0, 1, 0, -0.5, 0.95, 0.0]))
	_check("dynamic_net_build", d1 == PackedInt32Array([0, 1, 0, 0, 0, 0]), str(d1))
	var d2: Variant = dyn.net_step(3, PackedFloat64Array([1, 0, 0, 38]), 1200)
	_check("dynamic_net_step", typeof(d2) == TYPE_PACKED_FLOAT64_ARRAY and d2.size() == 14 and _near(d2[4], 20.0, 1e-6), str(d2))
	_check("dynamic_int_for_float", _near(dyn.source_curve(2, 2)[1], 1.25), "int accepted for float")
	_check("dynamic_tick_hz", dyn.tick_hz() == 60, "dyn hz")

	# ---- crusher: fixed tick progress ----
	var st0: PackedInt64Array = MechanicalBridge.crusher_initial_state()
	_check("crusher_initial", _state(st0, 0, 0, 0, 0), str(st0))
	var one: PackedInt64Array = MechanicalBridge.crusher_step(st0, 60.0, 1)
	_check("crusher_one_tick", _state(one, 1, 300000, 0, 0), str(one))
	_check("crusher_input_unmodified", _state(st0, 0, 0, 0, 0), str(st0))
	var full: PackedInt64Array = MechanicalBridge.crusher_step(st0, 60.0, 240)
	_check("crusher_240_ticks_one_ore", _state(full, 240, 0, 1, 0), str(full))
	var by_one: PackedInt64Array = st0
	for _i: int in range(240):
		by_one = MechanicalBridge.crusher_step(by_one, 60.0, 1)
	_check("crusher_determinism_1x240_vs_240x1", by_one == full, "%s vs %s" % [str(by_one), str(full)])
	var rev: PackedInt64Array = MechanicalBridge.crusher_step(st0, -60.0, 240)
	_check("crusher_direction_ignored", rev == full, str(rev))
	var half_speed: PackedInt64Array = MechanicalBridge.crusher_step(st0, 30.0, 240)
	_check("crusher_half_speed_half_progress", _state(half_speed, 240, FULL / 2, 0, 0), str(half_speed))
	var many: PackedInt64Array = MechanicalBridge.crusher_step(st0, 60.0, 1000)
	_check("crusher_multiple_ore", _state(many, 1000, 1000 * 300000 - 4 * FULL, 4, 0), str(many))

	# ---- crusher: stalls ----
	var slow: PackedInt64Array = MechanicalBridge.crusher_step(one, 4.0, 10)
	_check("crusher_below_min_stalls", _state(slow, 11, 300000, 0, 10), str(slow))
	var zero: PackedInt64Array = MechanicalBridge.crusher_step(one, 0.0, 5)
	_check("crusher_zero_rpm_stalls", _state(zero, 6, 300000, 0, 5), str(zero))
	var resume: PackedInt64Array = MechanicalBridge.crusher_step(slow, 60.0, 1)
	_check("crusher_resume_clears_stall", _state(resume, 12, 600000, 0, 0), str(resume))
	var at_min: PackedInt64Array = MechanicalBridge.crusher_step(st0, 5.0, 1)
	_check("crusher_min_speed_progresses", _state(at_min, 1, 25000, 0, 0), str(at_min))

	# ---- crusher: invalid input returns empty ----
	_check("crusher_bad_state_size", MechanicalBridge.crusher_step(PackedInt64Array([0, 0, 0]), 60.0, 1).is_empty(), "size 3")
	_check("crusher_negative_progress", MechanicalBridge.crusher_step(PackedInt64Array([0, -1, 0, 0]), 60.0, 1).is_empty(), "neg progress")
	_check("crusher_progress_at_full", MechanicalBridge.crusher_step(PackedInt64Array([0, FULL, 0, 0]), 60.0, 1).is_empty(), "progress==FULL")
	_check("crusher_stalled_gt_tick", MechanicalBridge.crusher_step(PackedInt64Array([1, 0, 0, 2]), 60.0, 1).is_empty(), "stalled>tick")
	_check("crusher_negative_completed", MechanicalBridge.crusher_step(PackedInt64Array([0, 0, -1, 0]), 60.0, 1).is_empty(), "neg completed")
	_check("crusher_nan_rpm", MechanicalBridge.crusher_step(st0, NAN, 1).is_empty(), "nan")
	_check("crusher_inf_rpm", MechanicalBridge.crusher_step(st0, INF, 1).is_empty(), "inf")
	_check("crusher_rpm_too_large", MechanicalBridge.crusher_step(st0, 2.0e6, 1).is_empty(), "2e6 rpm")
	_check("crusher_negative_ticks", MechanicalBridge.crusher_step(st0, 60.0, -1).is_empty(), "ticks=-1")
	_check("crusher_too_many_ticks", MechanicalBridge.crusher_step(st0, 60.0, 216001).is_empty(), "ticks=216001")
	_check("crusher_zero_ticks_ok", _state(MechanicalBridge.crusher_step(st0, 60.0, 0), 0, 0, 0, 0), "ticks=0")
	_check("crusher_max_ticks_ok", MechanicalBridge.crusher_step(st0, 60.0, 216000).size() == 4, "ticks=216000")
	var dyn_step: Variant = dyn.crusher_step(st0, 60.0, 240)
	_check("dynamic_crusher_step", typeof(dyn_step) == TYPE_PACKED_INT64_ARRAY and dyn_step == full, str(dyn_step))
	var dyn_init: Variant = dyn.crusher_initial_state()
	_check("dynamic_crusher_initial", typeof(dyn_init) == TYPE_PACKED_INT64_ARRAY and dyn_init == st0, str(dyn_init))

	print("PROBE RESULT checks=%d failures=%d" % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
