class_name SimBridge
extends RefCounted
## Thin adapter to the native mechanics model (ADR 002). Gameplay NEVER computes speed,
## torque, power, ratios, topology validity or crusher progress itself: when the native
## class is missing the game refuses to start a world (see Main) and logs why.
##
## Native surface (static methods on the GDExtension class MechanicalBridge):
##   sample(shafts: int, gears: int, load: float, driven: bool) -> PackedFloat64Array
##       [signed rpm, torque N*m, power W]; empty on invalid input. `gears` counts SINGLE
##       gears (a meshed pair = 2); `load` is N*m resisting at the last shaft.
##   is_stalled(shafts, gears, load, driven) -> bool   true only for a driven, valid, stuck chain
##   validate_network(kinds: PackedInt32Array) -> PackedInt32Array [status, shafts, gears, error_index]
##       kinds: 0 crank, 1 shaft, 2 gear (single), 3 crusher; status 0 = OK, negative = mech_status.
##   crusher_initial_state() -> PackedInt64Array [tick, progress, completed, stalled_ticks]
##   crusher_step(state, rpm: float, ticks: int) -> PackedInt64Array; empty on invalid state/rpm/ticks
##   tick_hz() -> int        fixed simulation rate (60)
##   crush_full() -> int     progress units per ore piece
##
## `provider` is an injection point for TESTS ONLY: any Object with the same methods.

const BRIDGE_CLASS: StringName = &"MechanicalBridge"
## Every method gameplay relies on. A bridge missing any of them counts as unavailable.
const REQUIRED: PackedStringArray = ["sample", "is_stalled", "validate_network",
	"crusher_initial_state", "crusher_step", "tick_hz", "crush_full"]
const EXPECTED_TICK_HZ: int = 60

static var provider: Object = null


static func _has(method: String) -> bool:
	if provider != null:
		return provider.has_method(method)
	return ClassDB.class_exists(BRIDGE_CLASS) and ClassDB.class_has_method(BRIDGE_CLASS, method)


static func _call(method: String, args: Array) -> Variant:
	if not _has(method):
		return null
	if provider != null:
		return provider.callv(method, args)
	match args.size():
		0: return ClassDB.class_call_static(BRIDGE_CLASS, method)
		1: return ClassDB.class_call_static(BRIDGE_CLASS, method, args[0])
		3: return ClassDB.class_call_static(BRIDGE_CLASS, method, args[0], args[1], args[2])
		4: return ClassDB.class_call_static(BRIDGE_CLASS, method, args[0], args[1], args[2], args[3])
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


static func sample(shafts: int, gears: int, load_nm: float, driven: bool) -> PackedFloat64Array:
	var result: Variant = _call("sample", [shafts, gears, load_nm, driven])
	if typeof(result) == TYPE_PACKED_FLOAT64_ARRAY and (result as PackedFloat64Array).size() == 3:
		return result
	return PackedFloat64Array()


## True only when the native model says a driven, valid chain cannot turn.
static func is_stalled(shafts: int, gears: int, load_nm: float, driven: bool) -> bool:
	var result: Variant = _call("is_stalled", [shafts, gears, load_nm, driven])
	return typeof(result) == TYPE_BOOL and bool(result)


## Native topology authority. `kinds` uses the native codes (0 crank, 1 shaft, 2 single gear,
## 3 crusher). Returns {} when the call itself failed, else {status, shafts, gears, error_index}.
static func validate_network(kinds: PackedInt32Array) -> Dictionary:
	var result: Variant = _call("validate_network", [kinds])
	if typeof(result) != TYPE_PACKED_INT32_ARRAY or (result as PackedInt32Array).size() != 4:
		return {}
	var r: PackedInt32Array = result
	return {"status": r[0], "shafts": r[1], "gears": r[2], "error_index": r[3]}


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


## Friendly text for a native validate_network failure (never shows raw codes).
static func status_text(status: int) -> String:
	match status:
		-10: return "A machine in the line is not a known mechanical part"
		-11: return "The line has too few or too many machines"
		-12: return "The line needs a hand crank at the start"
		-13: return "The line needs a crusher at the end"
		-14: return "Only one crank and one crusher may be in a line"
		-15: return "Gears must come as a meshed pair"
		-16: return "A gear pair needs a shaft on both sides"
		-17: return "The line needs at least one shaft"
	return "The mechanics model rejected this line"
