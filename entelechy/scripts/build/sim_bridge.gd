class_name SimBridge
extends RefCounted
## Thin adapter to the native mechanics model (ADR 002). Gameplay NEVER computes speed,
## torque, power, ratios, topology validity or crusher progress itself: when the native
## class is missing the game refuses to start a world (see Main) and logs why.
##
## Native surface (static methods on the GDExtension class MechanicalBridge):
##   net_build(slot, nodes, edges) -> PackedInt32Array [status, networks, (network id, node status) per node]
##       nodes: 6 doubles each: inertia, friction, drag, source kind, speed, angle
##       edges: 6 doubles each: a, b, kind (0 rigid, 1 coupling), ratio, efficiency, capacity
##   net_step(slot, inputs, ticks) -> PackedFloat64Array, 7 per node: speed rad/s, angle, torque,
##       demand, source torque, stalled, slipping. inputs: (source input, load N*m) per node.
##   source_curve(kind, input) -> PackedFloat64Array [stall torque, free speed rad/s, peak power]
##   plant_step(kind, a, b) -> PackedFloat64Array: 0.1 s of water or steam flow (0), of a boiler (1),
##       of a fire (2) or of a pilot current (3); layouts in native/src/mechanical_bridge.cpp
##   crusher_initial_state() -> PackedInt64Array [tick, progress, completed, stalled_ticks]
##   crusher_step(state, rpm: float, ticks: int) -> PackedInt64Array; empty on invalid state/rpm/ticks
##   tick_hz() -> int        fixed simulation rate (60)
##   crush_full() -> int     progress units per ore piece
##
## `provider` is an injection point for TESTS ONLY: any Object with the same methods.

const BRIDGE_CLASS: StringName = &"MechanicalBridge"
## Every method gameplay relies on. A bridge missing any of them counts as unavailable.
const REQUIRED: PackedStringArray = ["net_build", "net_step", "source_curve", "plant_step",
	"crusher_initial_state", "crusher_step", "tick_hz", "crush_full"]
const EXPECTED_TICK_HZ: int = 60

static var provider: Object = null
static var _found: Dictionary = {} # methods the loaded class is known to have


static func _has(method: String) -> bool:
	if provider != null:
		return provider.has_method(method)
	if not _found.has(method) and ClassDB.class_exists(BRIDGE_CLASS) and ClassDB.class_has_method(BRIDGE_CLASS, method):
		_found[method] = true
	return _found.has(method)


static func _call(method: String, args: Array) -> Variant:
	if not _has(method):
		return null
	if provider != null:
		return provider.callv(method, args)
	match args.size():
		0: return ClassDB.class_call_static(BRIDGE_CLASS, method)
		2: return ClassDB.class_call_static(BRIDGE_CLASS, method, args[0], args[1])
		3: return ClassDB.class_call_static(BRIDGE_CLASS, method, args[0], args[1], args[2])
	return null


## Names of required methods that the loaded bridge does not provide.
static func missing_methods() -> PackedStringArray:
	var out: PackedStringArray = []
	for m: String in REQUIRED:
		if not _has(m):
			out.append(m)
	return out


## One human-readable line explaining why the bridge cannot be used, or "" when it can.
static func problem() -> String:
	if provider == null and not ClassDB.class_exists(BRIDGE_CLASS):
		return "The native class MechanicalBridge is not registered (bin/mechanical_bridge.dll missing, wrong architecture or failed to load)."
	var missing: PackedStringArray = missing_methods()
	if not missing.is_empty():
		return "The native MechanicalBridge lacks required methods: %s." % ", ".join(missing)
	var hz: int = tick_hz()
	if hz != EXPECTED_TICK_HZ:
		return "The native fixed step is %d Hz but the game is built for %d Hz." % [hz, EXPECTED_TICK_HZ]
	if crush_full() <= 0:
		return "The native MechanicalBridge reports no crush_full value."
	return ""


static func available() -> bool:
	return problem() == ""


static func source_name() -> String:
	if provider != null:
		return "injected provider (test)"
	if available():
		return "MechanicalBridge (native)"
	return "unavailable"


static func has_crusher_step() -> bool:
	return _has("crusher_step")


## `slot`: 0 for the world, 1 for the works on trial (see SiteBench).
static func net_build(nodes: PackedFloat64Array, edges: PackedFloat64Array, slot: int = 0) -> PackedInt32Array:
	var result: Variant = _call("net_build", [slot, nodes, edges])
	return result if typeof(result) == TYPE_PACKED_INT32_ARRAY else PackedInt32Array()


static func net_step(inputs: PackedFloat64Array, ticks: int, slot: int = 0) -> PackedFloat64Array:
	var result: Variant = _call("net_step", [slot, inputs, ticks])
	return result if typeof(result) == TYPE_PACKED_FLOAT64_ARRAY else PackedFloat64Array()


static func plant_step(kind: int, a: PackedFloat64Array, b: PackedFloat64Array) -> PackedFloat64Array:
	var result: Variant = _call("plant_step", [kind, a, b])
	return result if typeof(result) == TYPE_PACKED_FLOAT64_ARRAY else PackedFloat64Array()


## [stall torque N*m, free speed rad/s, peak power W] of a source at the given input.
static func source_curve(kind: int, input: float) -> PackedFloat64Array:
	var result: Variant = _call("source_curve", [kind, input])
	if typeof(result) == TYPE_PACKED_FLOAT64_ARRAY and (result as PackedFloat64Array).size() == 3:
		return result
	return PackedFloat64Array([0.0, 0.0, 0.0])


static func crusher_initial_state() -> PackedInt64Array:
	var result: Variant = _call("crusher_initial_state", [])
	if typeof(result) == TYPE_PACKED_INT64_ARRAY and (result as PackedInt64Array).size() == GameSession.CRUSHER_STATE_SIZE:
		return result
	return PackedInt64Array()


static func crusher_step(state: PackedInt64Array, rpm: float, ticks: int) -> PackedInt64Array:
	var result: Variant = _call("crusher_step", [state, rpm, ticks])
	if typeof(result) == TYPE_PACKED_INT64_ARRAY and (result as PackedInt64Array).size() == GameSession.CRUSHER_STATE_SIZE:
		return result
	return PackedInt64Array()


## True when the native core accepts this crusher state (zero-tick step is a pure check).
static func crusher_state_valid(state: PackedInt64Array) -> bool:
	return crusher_step(state, 0.0, 0).size() == GameSession.CRUSHER_STATE_SIZE


static func tick_hz() -> int:
	var result: Variant = _call("tick_hz", [])
	return int(result) if typeof(result) == TYPE_INT else 0


## Progress units that make one ore piece, or 0 when the native side does not say.
static func crush_full() -> int:
	var result: Variant = _call("crush_full", [])
	if typeof(result) == TYPE_INT and int(result) > 0:
		return result
	return 0
