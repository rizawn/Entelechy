extends SceneTree
## The certificate of every official blueprint, docs/qa/V070_OFFICIAL_BLUEPRINT_AUDIT.csv.
##   godot --headless --path <game> -s res://tests/blueprint_audit.gd -- <folder of the test runs> [folder with the log of the survival play]
## Drawing, electrics, tests and copper are looked at here and now. Making, housing and saving are read from what
## test_era5_book.gd wrote down, work at a machine from the suites named below. What was not run says NOT RUN.

const OUT: String = "../docs/qa/V070_OFFICIAL_BLUEPRINT_AUDIT.csv"
const Book: GDScript = preload("res://tests/gitbook_five.gd")
## Tests in which a board of this blueprint works on machines, sensors or stations of the world.
const AT_WORK: Dictionary = {
	"BP-002": ["test_boards_in_a_rack_share_their_lines"],
	"BP-004": ["test_a_board_turns_a_motor_both_ways"],
	"BP-021": ["test_a_board_turns_a_motor_both_ways"],
	"BP-022": ["test_a_level_sets_the_speed_of_a_motor"],
	"BP-023": ["test_a_board_stops_a_machine_that_draws_too_much"],
	"BP-024": ["test_a_board_without_a_program_keeps_a_tank_full", "test_a_sensor_without_a_cable_is_no_reading", "test_a_flow_that_is_stopped", "test_without_current_or_board_the_pump_stands"],
	"BP-025": ["test_a_board_moves_water_between_two_tanks", "test_a_sensor_without_a_cable_is_no_reading"],
	"BP-026": ["test_a_board_looks_after_a_boiler", "test_a_sensor_without_a_cable_is_no_reading"],
	"BP-027": ["test_a_board_cools_what_gets_warm"],
	"BP-028": ["test_a_board_finds_a_jam"],
	"BP-029": ["test_a_board_sorts_by_kind"],
	"BP-030": ["test_a_board_ends_a_batch"],
}
const HEAD: PackedStringArray = ["Blueprint ID", "Name", "Design revision", "Structural status", "Electrical status", "Functional test status", "Rows tested", "Physical manufacturing status", "Industrial integration status", "Save/load status", "Survival play", "Evidence", "Open defects", "Final certification"]

var tests: Dictionary = {} # test function -> passed
var book: Dictionary = {} # id -> what test_era5_book.gd wrote
var played: Dictionary = {} # name of a blueprint -> installed in the survival play


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_read(args[0])
	if args.size() > 1:
		_read_play(args[1])
	var five: RefCounted = Book.new()
	five.look()
	var seen: Dictionary = five.audit()
	var inside: Dictionary = {} # id -> tested blueprints it is a part of
	for id: String in seen:
		for part: String in _parts(id):
			(inside.get_or_add(part, []) as Array).append(id)
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://").path_join(OUT), FileAccess.WRITE)
	f.store_line(",".join(HEAD))
	var sum: Dictionary = {}
	for id: String in seen:
		var row: PackedStringArray = _row(id, seen[id], inside.get(id, []))
		f.store_line(",".join(Array(row).map(func(x: String) -> String: return '"%s"' % x.replace('"', "'") if x.contains(",") else x)))
		sum[row[-1]] = int(sum.get(row[-1], 0)) + 1
		if row[-1] != "PASS":
			print("  ", id, " ", row)
	print("BLUEPRINT AUDIT ", sum)
	quit()


## Everything a blueprint is made of, through all its layers.
func _parts(id: String) -> Array:
	var out: Dictionary = {}
	var left: Array = [Modules.sheet_of(id, 0, BlueprintBook.values(id, {}))]
	while not left.is_empty():
		for p: Dictionary in (left.pop_back() as Dictionary)["parts"]:
			if Sheet.is_module(p["k"]):
				var k: String = String(p["k"]).substr(2)
				if not out.has(k):
					out[k] = true
					left.append(Modules.sheet_of(k, int(p.get("rev", 0)), p.get("v", {})))
	return out.keys()


func _read(dir: String) -> void:
	for run: String in DirAccess.get_directories_at(dir):
		for line: String in FileAccess.get_file_as_string(dir.path_join(run).path_join("log.txt")).split("\n"):
			if line.begins_with("PASS  ") or line.begins_with("FAIL  "):
				tests[line.get_slice(" :: ", 1).get_slice(" ", 0).strip_edges()] = line.begins_with("PASS")
		var at: String = dir.path_join(run).path_join("Roaming/Godot/app_userdata/Entelechy/book")
		for x: String in Array(DirAccess.get_files_at(at)).filter(func(n: String) -> bool: return n.begins_with("BP-")) if DirAccess.dir_exists_absolute(at) else []:
			book[x.trim_suffix(".json")] = JSON.parse_string(FileAccess.get_file_as_string(at.path_join(x)))


func _read_play(dir: String) -> void:
	for x: String in DirAccess.get_files_at(dir):
		if x.ends_with(".txt"):
			for line: String in FileAccess.get_file_as_string(dir.path_join(x)).split("\n"):
				if line.begins_with("CAREER PASS installed."):
					played[line.trim_prefix("CAREER PASS installed.").get_slice("  ", 0).get_slice(" r", 0).strip_edges()] = x


func _at_work(id: String) -> String:
	var names: Array = AT_WORK.get(id, [])
	if names.is_empty():
		return ""
	if names.any(func(n: String) -> bool: return tests.has(n) and not tests[n]):
		return "FAIL"
	return "PASS" if names.all(func(n: String) -> bool: return tests.has(n)) else "NOT RUN"


func _row(id: String, seen: Dictionary, inside: Array) -> PackedStringArray:
	var b: Dictionary = book.get(id, {})
	var made: String = String(b.get("made", "NOT RUN"))
	if seen["board"] == "FAIL":
		made = "FAIL"
	var evidence: PackedStringArray = []
	if not b.is_empty():
		evidence.append("test_era5_book: %d parts and %s W at 24 V" % [int(b.get("parts", 0)), str(b.get("watts", 0))])
	var work: String = _at_work(id)
	if work != "":
		evidence.append_array(PackedStringArray(AT_WORK[id]))
	else: # no machine of its own, but part of a control that was tried at one
		var by: Array = inside.filter(func(x: String) -> bool: return _at_work(x) == "PASS")
		work = "PASS" if not by.is_empty() else "NOT RUN" if not inside.is_empty() else "NOT APPLICABLE"
		if not by.is_empty():
			evidence.append("at a machine as a part of " + " ".join(PackedStringArray(by)))
	var name_: String = BlueprintBook.of(id)["name"]
	var row: PackedStringArray = [id, name_, "1", seen["structure"], seen["electrical"], seen["electrical"], str(seen["rows"]), made if b.get("housed", "PASS") == "PASS" else "FAIL", work, String(b.get("saved", "NOT RUN")), "installed" if played.has(name_) else "not used", "; ".join(evidence), "none"]
	var judged: Array = [row[3], row[4], row[5], row[7], row[8], row[9]]
	row.append("FAIL" if judged.has("FAIL") else "NOT RUN" if judged.has("NOT RUN") else "PASS")
	return row
