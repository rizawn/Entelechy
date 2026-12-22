extends SceneTree
## MechanicalBridge probe (GEN-F, milestone 0.1.5). Run headless:
##   godot --headless --path <staged project> -s res://scripts/probe.gd
## Exit code 0 only when every check passes. Expected values are written by hand
## from the model in genesis/mechanics.h, independent of the C17 implementation.

const FULL: int = 72000000
const TAU_60: float = TAU / 60.0

var _failures: int = 0
var _checks: int = 0


func _check(label: String, ok: bool, detail: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PROBE %s %s | %s" % ["PASS" if ok else "FAIL", label, detail])


func _near(a: float, b: float, eps: float = 1.0e-9) -> bool:
	return absf(a - b) <= eps


func _sample_is(label: String, s: PackedFloat64Array, rpm: float, torque: float) -> void:
	var ok: bool = s.size() == 3 and _near(s[0], rpm) and _near(s[1], torque) \
		and _near(s[2], absf(rpm) * TAU_60 * torque)
	_check(label, ok, "got=%s expected rpm=%f torque=%f" % [str(s), rpm, torque])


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

	# ---- sample(): contract values (typed / ptrcall path) ----
	_sample_is("direct_drive", MechanicalBridge.sample(2, 0, 1.0, true), 60.0, 1.0)
	_sample_is("one_pair_halves_and_reverses", MechanicalBridge.sample(3, 2, 2.0, true), -30.0, 2.0)
	_sample_is("two_pairs_quarter_forward", MechanicalBridge.sample(5, 4, 3.0, true), 15.0, 3.0)
	_sample_is("zero_load", MechanicalBridge.sample(1, 0, 0.0, true), 60.0, 0.0)
	var idle: PackedFloat64Array = MechanicalBridge.sample(3, 2, 2.0, false)
	_check("undriven_all_zero", idle.size() == 3 and idle[0] == 0.0 and idle[1] == 0.0 and idle[2] == 0.0, str(idle))
	_check("undriven_not_stalled", not MechanicalBridge.is_stalled(3, 2, 2.0, false), "undriven")

	# ---- stalls ----
	var stall: PackedFloat64Array = MechanicalBridge.sample(2, 0, 100.0, true)
	_check("stall_zero_rpm_zero_power", stall.size() == 3 and stall[0] == 0.0 and stall[2] == 0.0, str(stall))
	_check("stall_holding_torque", stall.size() == 3 and _near(stall[1], 39.9), str(stall))
	_check("stall_flag", MechanicalBridge.is_stalled(2, 0, 100.0, true), "is_stalled")
	_check("no_stall_flag_when_ok", not MechanicalBridge.is_stalled(2, 0, 1.0, true), "ok chain")
	# One pair doubles the reflected load limit: 30 N*m fits one pair (reflected < 40)? 30/(2*0.95)+0.15 = 15.9.
	_check("gear_reduction_avoids_stall", not MechanicalBridge.is_stalled(3, 2, 30.0, true), "30 Nm via 1 pair")
	_check("high_load_through_gears_stalls", MechanicalBridge.is_stalled(3, 2, 200.0, true), "200 Nm via 1 pair")

	# ---- invalid input returns an EMPTY array ----
	var bad_cases: Array[Array] = [
		[0, 0, 1.0, true], [65, 0, 1.0, true], [-1, 0, 1.0, true],
		[2, 1, 1.0, true], [2, -2, 1.0, true], [2, 66, 1.0, true],
		[1, 2, 1.0, true], [2, 0, -1.0, true], [2, 0, 2.0e6, true],
		[2, 0, NAN, true], [2, 0, INF, true], [0, 0, 1.0, false],
	]
	for i: int in range(bad_cases.size()):
		var c: Array = bad_cases[i]
		var r: PackedFloat64Array = MechanicalBridge.sample(c[0], c[1], c[2], c[3])
		_check("invalid_sample_%d" % i, r.is_empty() and not MechanicalBridge.is_stalled(c[0], c[1], c[2], c[3]), str(c))

	# ---- dynamic (Variant call_func) path ----
	var dyn: Variant = MechanicalBridge
	var d1: Variant = dyn.sample(3, 2, 2.0, true)
	_check("dynamic_sample_type", typeof(d1) == TYPE_PACKED_FLOAT64_ARRAY, "type=%d" % typeof(d1))
	_check("dynamic_sample_value", d1.size() == 3 and _near(d1[0], -30.0) and _near(d1[1], 2.0), str(d1))
	var d2: Variant = dyn.sample(3, 2, 2, true) # int literal accepted for the float parameter
	_check("dynamic_int_for_float", d2.size() == 3 and _near(d2[1], 2.0), str(d2))
	var d3: Variant = dyn.sample(0, 0, 1.0, true)
	_check("dynamic_invalid_empty", typeof(d3) == TYPE_PACKED_FLOAT64_ARRAY and d3.is_empty(), str(d3))
	_check("dynamic_is_stalled", dyn.is_stalled(2, 0, 100.0, true) == true, "dyn stalled")
	_check("dynamic_tick_hz", dyn.tick_hz() == 60, "dyn hz")

	# ---- validate_network ----
	var ok_net: PackedInt32Array = MechanicalBridge.validate_network(PackedInt32Array([0, 1, 2, 2, 1, 3]))
	_check("network_valid", ok_net == PackedInt32Array([0, 2, 2, -1]), str(ok_net))
	var counts: PackedInt32Array = ok_net
	var from_net: PackedFloat64Array = MechanicalBridge.sample(counts[1], counts[2], 2.0, true)
	_check("network_feeds_sample", from_net.size() == 3 and _near(from_net[0], -30.0), str(from_net))
	var net_cases: Array[Array] = [
		[[], -11, -1], [[0, 3], -11, -1], [[0, 1, 9, 3], -10, 2], [[0, 1, 3, 3], -14, 2],
		[[0, 0, 1, 3], -14, 1], [[1, 1, 3], -12, 0], [[0, 1, 1], -13, 2],
		[[0, 1, 2, 1, 3], -15, 2], [[0, 2, 2, 1, 3], -16, 1], [[0, 3, 3], -14, 1],
	]
	for i: int in range(net_cases.size()):
		var nc: Array = net_cases[i]
		var kinds: PackedInt32Array = PackedInt32Array(nc[0])
		var r: PackedInt32Array = MechanicalBridge.validate_network(kinds)
		_check("network_invalid_%d" % i, r.size() == 4 and r[0] == nc[1] and r[1] == 0 and r[2] == 0 and r[3] == nc[2], "%s -> %s" % [str(nc[0]), str(r)])
	var huge: PackedInt32Array = PackedInt32Array()
	huge.resize(300)
	var rh: PackedInt32Array = MechanicalBridge.validate_network(huge)
	_check("network_too_large", rh.size() == 4 and rh[0] == -11, str(rh))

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

	# ---- pipeline: network -> sample -> crusher ----
	var chain: PackedInt32Array = MechanicalBridge.validate_network(PackedInt32Array([0, 1, 2, 2, 1, 3]))
	var out: PackedFloat64Array = MechanicalBridge.sample(chain[1], chain[2], 1.0, true)
	var piped: PackedInt64Array = MechanicalBridge.crusher_step(st0, out[0], 480)
	_check("pipeline_one_pair_480_ticks_one_ore", _state(piped, 480, 0, 1, 0), str(piped))

	print("PROBE RESULT checks=%d failures=%d" % [_checks, _failures])
	quit(0 if _failures == 0 else 1)
