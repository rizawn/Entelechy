extends SceneTree
## Native bridge probe (VAL-F). Run headless:
##   godot --headless --path <project> -s res://scripts/probe.gd
## Exit code 0 only when every check passes. Expected values below are literal
## truth tables written independently of the C17 implementation.

# Gate ids follow logic.h order: AND, OR, NOT, XOR, NAND, NOR, XNOR.
const GATE_NAMES: PackedStringArray = ["AND", "OR", "NOT", "XOR", "NAND", "NOR", "XNOR"]
# Bit i = output for a = (i >> 1) & 1, b = i & 1.
const EXPECTED_MASKS: PackedInt32Array = [8, 14, 3, 6, 7, 1, 9]

var _failures: int = 0
var _checks: int = 0


func _check(label: String, ok: bool, detail: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PROBE %s %s | %s" % ["PASS" if ok else "FAIL", label, detail])


func _init() -> void:
	print("PROBE INFO engine=%s" % Engine.get_version_info().get("string", "?"))
	if not ClassDB.class_exists(&"LogicBridge"):
		print("PROBE FAIL class_registered | LogicBridge missing from ClassDB")
		quit(2)
		return
	_check("class_registered", true, "LogicBridge in ClassDB")

	# Typed (validated / ptrcall) path.
	var count: int = LogicBridge.gate_count()
	_check("gate_count", count == 7, "got=%d expected=7" % count)

	var total_true: int = 0
	for gate: int in range(7):
		var mask: int = LogicBridge.truth_mask(gate)
		var want: int = EXPECTED_MASKS[gate]
		_check("mask_" + GATE_NAMES[gate], mask == want, "got=%d expected=%d" % [mask, want])
		for i: int in range(4):
			var a: bool = ((i >> 1) & 1) == 1
			var b: bool = (i & 1) == 1
			var got: int = LogicBridge.eval(gate, a, b)
			var exp: int = (want >> i) & 1
			if got != exp:
				_check("eval_%s_%d" % [GATE_NAMES[gate], i], false, "got=%d expected=%d" % [got, exp])
			total_true += got
	# Popcounts of the expected masks: 1+3+2+2+3+1+2 = 14 true outputs of 28.
	_check("total_true_outputs", total_true == 14, "got=%d expected=14" % total_true)

	_check("invalid_gate_mask", LogicBridge.truth_mask(99) == -1, "truth_mask(99)=%d" % LogicBridge.truth_mask(99))
	_check("invalid_gate_eval", LogicBridge.eval(-1, true, true) == -1, "eval(-1)=%d" % LogicBridge.eval(-1, true, true))

	# Dynamic (Variant call_func) path via an untyped class reference.
	var dyn: Variant = LogicBridge
	var dyn_mask: Variant = dyn.truth_mask(3)
	_check("dynamic_call_xor_mask", typeof(dyn_mask) == TYPE_INT and dyn_mask == 6, "got=%s expected=6" % str(dyn_mask))
	var dyn_eval: Variant = dyn.eval(0, true, true)
	_check("dynamic_call_and_eval", typeof(dyn_eval) == TYPE_INT and dyn_eval == 1, "got=%s expected=1" % str(dyn_eval))

	print("PROBE RESULT checks=%d failures=%d total_true=%d" % [_checks, _failures, total_true])
	quit(0 if _failures == 0 else 1)
