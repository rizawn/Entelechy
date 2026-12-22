class_name TestCase
extends RefCounted
## Minimal assertion base class for the headless harness (GUT is not installed).
## Every method named test_* in a subclass is one test case. Test methods may await.

var tree: SceneTree = null
var failures: Array[String] = []
var _current: String = ""


func check(cond: bool, msg: String) -> bool:
	if not cond:
		failures.append("%s: %s" % [_current, msg])
	return cond


func eq(actual: Variant, expected: Variant, msg: String) -> bool:
	var ok: bool = typeof(actual) == typeof(expected) and actual == expected
	if not ok:
		failures.append("%s: %s (expected %s, got %s)" % [_current, msg, str(expected), str(actual)])
	return ok


func near(actual: float, expected: float, tol: float, msg: String) -> bool:
	var ok: bool = absf(actual - expected) <= tol
	if not ok:
		failures.append("%s: %s (expected %s +-%s, got %s)" % [_current, msg, str(expected), str(tol), str(actual)])
	return ok


## Per-test-file hooks.
func before_each() -> void:
	pass


func after_each() -> void:
	pass


func frames(n: int) -> void:
	for _i in n:
		await tree.process_frame
