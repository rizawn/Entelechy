extends SceneTree
## Headless test runner. Usage (from anywhere):
##   Godot --headless --path <game dir> -s res://tests/run_tests.gd [-- --filter=name]
## Exit code 0 = every test passed, 1 = at least one failure.

const SUITES: PackedStringArray = [
	"res://tests/test_foundation.gd",
	"res://tests/test_world.gd",
	"res://tests/test_streaming.gd",
	"res://tests/test_build.gd",
	"res://tests/test_sim.gd",
	"res://tests/test_industry.gd",
	"res://tests/test_save.gd",
	"res://tests/test_native.gd",
	"res://tests/test_flow.gd",
	"res://tests/test_view.gd",
	"res://tests/test_items.gd",
	"res://tests/test_factory.gd",
	"res://tests/test_steam.gd",
	"res://tests/test_limits.gd",
	"res://tests/test_bench.gd",
	"res://tests/test_plans.gd",
	"res://tests/test_era2_civil.gd", "res://tests/test_era2_recipes.gd", "res://tests/test_era2_heat.gd", "res://tests/test_era2_power.gd", "res://tests/test_era2_works.gd",
	"res://tests/test_era3_dc.gd", "res://tests/test_era3_ac.gd", "res://tests/test_era3_control.gd", "res://tests/test_era3_use.gd", "res://tests/test_rail.gd", "res://tests/test_era3_works.gd",
	"res://tests/test_era4_circuits.gd", "res://tests/test_era4_logic.gd", "res://tests/test_era4_world.gd", "res://tests/test_era4_work.gd", "res://tests/test_era4_audit.gd", "res://tests/test_era4_together.gd", "res://tests/test_era4_lab.gd", "res://tests/test_era5_sheets.gd", "res://tests/test_era5_world.gd", "res://tests/test_era5_control.gd", "res://tests/test_era5_water.gd",
	"res://tests/test_era5_custom.gd", "res://tests/test_era5_rules.gd", "res://tests/test_era5_book.gd", "res://tests/test_era5_stress.gd", "res://tests/test_logic_table.gd", "res://tests/test_v075_world.gd", "res://tests/test_v080_world.gd", "res://tests/test_v085_world.gd", "res://tests/test_v090_world.gd", "res://tests/test_v095_whole.gd", "res://tests/test_v100_works.gd", "res://tests/test_refinement.gd", "res://tests/test_fields.gd", "res://tests/test_drills.gd", "res://tests/test_drill_rates.gd", "res://tests/test_belts.gd", "res://tests/test_lines.gd", "res://tests/test_steam_line.gd", "res://tests/test_starters.gd", "res://tests/test_rungs.gd", "res://tests/test_teach.gd", "res://tests/test_solids.gd", "res://tests/test_planner.gd", "res://tests/test_modes.gd", "res://tests/test_challenges.gd", "res://tests/test_ground.gd", "res://tests/test_pouring.gd",
	"res://tests/test_audit.gd", "res://tests/test_audit_parts.gd", "res://tests/test_audit_water.gd", "res://tests/test_audit_stress.gd",
]


## Script errors stop a test early; without this it would still count as passed.
class Errors extends Logger:
	var seen: PackedStringArray = []
	func _log_error(_f: String, _file: String, _line: int, code: String, why: String, _n: bool, type: int, _t: Array[ScriptBacktrace]) -> void:
		if type == ERROR_TYPE_SCRIPT:
			seen.append(why if why != "" else code)

var errors: Errors = Errors.new()


func _initialize() -> void:
	OS.add_logger(errors)
	_run.call_deferred()


func _run() -> void:
	AppLog.echo_to_console = false
	AppLog.set_path("user://logs/test_run.log")
	InputSetup.register()
	var filter: String = ""
	var part: PackedInt64Array = [0, 1] # --part=2/3: every third test, from the second; the parts together are all of them
	var at: int = 0
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--filter="):
			filter = a.trim_prefix("--filter=")
		if a.begins_with("--part="):
			part = [int(a.trim_prefix("--part=").get_slice("/", 0)) - 1, int(a.get_slice("/", 1))]
	var passed: int = 0
	var failed: int = 0
	var failed_names: Array[String] = []
	var started: int = Time.get_ticks_msec()
	for path: String in (PackedStringArray([filter]) if filter.begins_with("res://") else SUITES):
		var script: Variant = load(path)
		if not (script is GDScript) or not (script as GDScript).can_instantiate():
			print("FAIL  %s could not be loaded (parse error?)" % path)
			failed += 1
			failed_names.append(path)
			continue
		var probe: Object = (script as GDScript).new()
		var methods: Array[String] = []
		for m: Dictionary in probe.get_method_list():
			var n: String = m["name"]
			if n.begins_with("test_") and (filter == "" or n.contains(filter) or path.contains(filter)):
				methods.append(n)
		methods.sort()
		for n: String in methods:
			at += 1
			if (at - 1) % part[1] != part[0]:
				continue
			var t: TestCase = (script as GDScript).new()
			t.tree = self
			t._current = n
			var since: int = Time.get_ticks_msec()
			SimBridge.provider = null
			t.before_each()
			errors.seen.clear()
			await t.call(n)
			t.failures.append_array(Array(errors.seen).map(func(x: String) -> String: return "script error: " + x))
			t.after_each()
			SimBridge.provider = null
			if t.failures.is_empty():
				passed += 1
				print("PASS  %s :: %s  %d ms" % [path.get_file(), n, Time.get_ticks_msec() - since])
			else:
				failed += 1
				failed_names.append("%s :: %s" % [path.get_file(), n])
				print("FAIL  %s :: %s" % [path.get_file(), n])
				for f: String in t.failures:
					print("        - " + f)
	if not TestCase.ledger.is_empty(): # read by audit_report.gd
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://audit"))
		var f: FileAccess = FileAccess.open("user://audit/%s%s.json" % [filter if filter != "" else "all", "" if part[1] == 1 else "_%d" % part[0]], FileAccess.WRITE)
		f.store_string(JSON.stringify(TestCase.ledger))
		f.close()
	print("")
	print("RESULT: %d passed, %d failed, %d total, %d ms" % [passed, failed, passed + failed, Time.get_ticks_msec() - started])
	for n: String in failed_names:
		print("  failed: " + n)
	quit(1 if failed > 0 else 0)
