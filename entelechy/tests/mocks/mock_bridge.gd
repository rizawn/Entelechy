class_name MockBridge
extends RefCounted
## TEST DOUBLE ONLY. This is NOT the mechanics model. The real model is the native
## MechanicalBridge (C17, Forge). This stand-in lets the gameplay orchestration be tested
## and smoke-rendered while that GDExtension is not loaded. Numbers here prove nothing about
## the real physics. Never ship it: SimBridge.provider is null in the real game.

const FULL: int = 3600

var calls_sample: int = 0
var calls_step: int = 0


func sample(shafts: int, gears: int, load_nm: float, driven: bool) -> PackedFloat64Array:
	calls_sample += 1
	if shafts < 1 or gears < 0 or gears % 2 != 0 or load_nm < 0.0:
		return PackedFloat64Array()
	var pairs: int = gears / 2
	var rpm: float = 60.0 * pow(0.5, pairs) * (-1.0 if pairs % 2 == 1 else 1.0)
	var torque: float = 40.0 * pow(1.9, pairs)
	if not driven:
		return PackedFloat64Array([0.0, 0.0, 0.0])
	if load_nm > torque:
		return PackedFloat64Array([0.0, torque, 0.0])
	return PackedFloat64Array([rpm, torque, absf(rpm) * TAU / 60.0 * torque])


func crusher_step(state: PackedInt64Array, rpm: float, ticks: int) -> PackedInt64Array:
	calls_step += 1
	if state.size() != 4 or ticks < 0:
		return PackedInt64Array()
	var out: PackedInt64Array = state.duplicate()
	out[0] += ticks
	if absf(rpm) < 5.0:
		out[3] += ticks
		return out
	out[1] += int(absf(rpm)) * ticks
	while out[1] >= FULL:
		out[1] -= FULL
		out[2] += 1
	return out


func crush_full() -> int:
	return FULL


## Mirrors the native signatures so the double counts as a complete bridge.
var calls_validate: int = 0
## Set to a negative status to make validate_network reject every line (error path tests).
var force_status: int = 0
## Added to the counts the double reports, to prove gameplay trusts the bridge, not itself.
var shaft_bias: int = 0


func is_stalled(shafts: int, gears: int, load_nm: float, driven: bool) -> bool:
	var s: PackedFloat64Array = sample(shafts, gears, load_nm, driven)
	return driven and s.size() == 3 and s[0] == 0.0


func validate_network(kinds: PackedInt32Array) -> PackedInt32Array:
	calls_validate += 1
	if force_status != 0:
		return PackedInt32Array([force_status, 0, 0, 1])
	var shafts: int = 0
	var gears: int = 0
	for k: int in kinds:
		shafts += 1 if k == 1 else 0
		gears += 1 if k == 2 else 0
	return PackedInt32Array([0, shafts + shaft_bias, gears, -1])


func crusher_initial_state() -> PackedInt64Array:
	return PackedInt64Array([0, 0, 0, 0])


func tick_hz() -> int:
	return 60
