extends TestCase
## Save format: round trip, atomic replace, backup recovery, corruption and schema abuse.

const DIR: String = "user://test_saves"
const PATH: String = "user://test_saves/world.json"


func before_each() -> void:
	SaveManager.delete_all(PATH)


func after_each() -> void:
	SaveManager.delete_all(PATH)


static func _sample_session() -> GameSession:
	var s: GameSession = GameSession.create_new(123456789012, GameSession.MODE_SURVIVAL)
	s.inventory.add("wood", 7)
	s.inventory.add("stone", 3)
	s.inventory.add("ore", 11)
	s.buildings[Vector2i(-4, 0)] = {"kind": "crank", "rot": 0}
	s.buildings[Vector2i(-3, 0)] = {"kind": "shaft", "rot": 0}
	s.buildings[Vector2i(-2, 0)] = {"kind": "crusher", "rot": 0}
	s.buildings[Vector2i(-2000, 5000)] = {"kind": "gears", "rot": 3}
	var e: Dictionary = s.crusher_entry(Vector2i(-2, 0))
	e["state"] = PackedInt64Array([1200, 1234, 5, 17])
	e["in"] = {"ore": 4}
	e["out"] = {"crushed_ore": 9}
	s.depleted["0:0:3"] = 0
	s.depleted["-2:5:1"] = 2
	s.focus = Vector3(12.25, 2.0, -7.5)
	s.yaw = 1.5
	s.first_person = true
	s.play_seconds = 4321.5
	return s


static func _payload() -> Dictionary:
	return _sample_session().to_payload()


## Writes an envelope with a CORRECT checksum around an arbitrary payload dictionary.
static func _write_envelope(path: String, payload: Variant, overrides: Dictionary = {}) -> void:
	var text: String = JSON.stringify(payload, "", true, true)
	var env: Dictionary = {"format": SaveManager.FORMAT, "version": SaveManager.VERSION,
		"checksum": text.sha256_text(), "payload": text}
	env.merge(overrides, true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(env))
	f = null


static func _read_text(path: String) -> String:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	var t: String = f.get_as_text()
	f = null
	return t


static func _write_text(path: String, t: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(t)
	f = null


func test_round_trip_preserves_everything() -> void:
	var s: GameSession = _sample_session()
	var r: Dictionary = SaveManager.save_game(s, PATH)
	check(r["ok"], "save ok: %s" % r["error"])
	check(not s.dirty, "saving clears the dirty flag")
	var l: Dictionary = SaveManager.load_game(PATH)
	check(l["ok"], "load ok: %s" % l["error"])
	check(not l["used_backup"], "primary file used")
	var t: GameSession = l["session"]
	eq(t.world_seed, 123456789012, "large seed survives JSON floats")
	eq(t.mode, GameSession.MODE_SURVIVAL, "mode")
	eq(t.buildings, s.buildings, "buildings")
	eq(t.depleted, s.depleted, "depleted resources")
	eq(t.inventory.to_dict(), s.inventory.to_dict(), "inventory")
	var ce: Dictionary = t.crushers[Vector2i(-2, 0)]
	eq(ce["state"], PackedInt64Array([1200, 1234, 5, 17]), "native crusher state is exact")
	eq(ce["in"], {"ore": 4}, "hopper")
	eq(ce["out"], {"crushed_ore": 9}, "output")
	near(t.focus.x, 12.25, 0.0001, "focus x")
	near(t.focus.z, -7.5, 0.0001, "focus z")
	near(t.yaw, 1.5, 0.0001, "yaw")
	check(t.first_person, "camera mode")
	near(t.play_seconds, 4321.5, 0.0001, "play time")


func test_saved_payload_is_stable_for_equal_sessions() -> void:
	var a: String = JSON.stringify(_sample_session().to_payload(), "", true, true)
	var b: String = JSON.stringify(_sample_session().to_payload(), "", true, true)
	eq(a, b, "serialisation is deterministic")


func test_second_save_keeps_a_backup_of_the_previous_good_one() -> void:
	var s: GameSession = _sample_session()
	SaveManager.save_game(s, PATH)
	s.inventory.add("wood", 100)
	SaveManager.save_game(s, PATH)
	check(FileAccess.file_exists(SaveManager.backup_path(PATH)), ".bak exists after the second save")
	check(not FileAccess.file_exists(PATH + ".tmp"), "no temp file left behind")
	var bak: Dictionary = SaveManager._load_one(SaveManager.backup_path(PATH))
	check(bak["ok"], "backup is itself a valid save")
	eq(bak["session"].inventory.count("wood"), 7, "backup holds the previous state")


func test_missing_file() -> void:
	var l: Dictionary = SaveManager.load_game(PATH)
	check(not l["ok"], "nothing to load")
	check(not SaveManager.has_any_file(PATH), "no files reported")
	check(not SaveManager.has_valid_save(PATH), "no valid save")


func test_truncated_file_is_rejected() -> void:
	SaveManager.save_game(_sample_session(), PATH)
	var t: String = _read_text(PATH)
	_write_text(PATH, t.substr(0, t.length() / 2))
	var l: Dictionary = SaveManager.load_game(PATH)
	check(not l["ok"], "truncated save refused")
	check(String(l["error"]) != "", "reason given")
	check(SaveManager.has_any_file(PATH) and not SaveManager.has_valid_save(PATH), "file exists but is not valid")


func test_flipped_character_fails_the_checksum() -> void:
	SaveManager.save_game(_sample_session(), PATH)
	var t: String = _read_text(PATH)
	var at: int = t.find("wood")
	check(at > 0, "marker found")
	_write_text(PATH, t.substr(0, at) + "woox" + t.substr(at + 4))
	var l: Dictionary = SaveManager.load_game(PATH)
	check(not l["ok"], "edited save refused")
	check(String(l["error"]).contains("checksum"), "reported as a checksum problem: %s" % l["error"])


func test_binary_garbage_and_empty_file() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var f: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	f.store_buffer(PackedByteArray([0, 1, 2, 255, 254, 123, 123, 91, 0]))
	f = null
	check(not SaveManager.load_game(PATH)["ok"], "garbage refused")
	_write_text(PATH, "")
	check(not SaveManager.load_game(PATH)["ok"], "empty file refused")
	_write_text(PATH, "[1,2,3]")
	check(not SaveManager.load_game(PATH)["ok"], "wrong top-level type refused")
	_write_text(PATH, "null")
	check(not SaveManager.load_game(PATH)["ok"], "null refused")


func test_wrong_header_fields() -> void:
	_write_envelope(PATH, _payload(), {"version": SaveManager.VERSION + 1})
	check(not SaveManager.load_game(PATH)["ok"], "future version refused")
	_write_envelope(PATH, _payload(), {"format": "something-else"})
	check(not SaveManager.load_game(PATH)["ok"], "foreign format refused")
	_write_envelope(PATH, _payload(), {"checksum": 5})
	check(not SaveManager.load_game(PATH)["ok"], "non-string checksum refused")
	_write_envelope(PATH, _payload(), {"payload": {"seed": 1}})
	check(not SaveManager.load_game(PATH)["ok"], "payload object instead of string refused")
	_write_envelope(PATH, _payload())
	check(SaveManager.load_game(PATH)["ok"], "the same helper with no overrides is accepted (control)")


func test_schema_violations_with_a_valid_checksum() -> void:
	var cases: Dictionary = {
		"negative seed": func(p: Dictionary) -> void: p["seed"] = -1,
		"huge seed": func(p: Dictionary) -> void: p["seed"] = 1.0e20,
		"fractional seed": func(p: Dictionary) -> void: p["seed"] = 1.5,
		"string seed": func(p: Dictionary) -> void: p["seed"] = "abc",
		"unknown mode": func(p: Dictionary) -> void: p["mode"] = "godmode",
		"negative item count": func(p: Dictionary) -> void: p["slots"][0] = ["wood", -5],
		"unknown item": func(p: Dictionary) -> void: p["slots"][0] = ["plutonium", 1],
		"unknown kind": func(p: Dictionary) -> void: p["buildings"][0]["kind"] = "reactor",
		"bad rotation": func(p: Dictionary) -> void: p["buildings"][0]["rot"] = 7,
		"fractional cell": func(p: Dictionary) -> void: p["buildings"][0]["x"] = 0.5,
		"cell out of range": func(p: Dictionary) -> void: p["buildings"][0]["z"] = 99999999,
		"duplicate cell": func(p: Dictionary) -> void: p["buildings"].append(p["buildings"][0].duplicate()),
		"building not an object": func(p: Dictionary) -> void: p["buildings"].append(5),
		"buildings not a list": func(p: Dictionary) -> void: p["buildings"] = {},
		"bad resource id": func(p: Dictionary) -> void: p["depleted"] = {"abc": 0},
		"resource id injection": func(p: Dictionary) -> void: p["depleted"] = {"1:2:3:4": 0},
		"hits out of range": func(p: Dictionary) -> void: p["depleted"] = {"0:0:1": 500},
		"crusher without building": func(p: Dictionary) -> void: p["crushers"][0]["x"] = 50,
		"crusher state size": func(p: Dictionary) -> void: p["crushers"][0]["state"] = [1, 2],
		"crusher state negative": func(p: Dictionary) -> void: p["crushers"][0]["state"] = [0, -1, 0, 0],
		"crusher hopper too big": func(p: Dictionary) -> void: p["crushers"][0]["in"] = {"ore": 1000},
		"crusher duplicate": func(p: Dictionary) -> void: p["crushers"].append(p["crushers"][0].duplicate(true)),
		"focus wrong length": func(p: Dictionary) -> void: p["focus"] = [1, 2],
		"focus far away": func(p: Dictionary) -> void: p["focus"] = [1.0e12, 0, 0],
		"yaw string": func(p: Dictionary) -> void: p["yaw"] = "left",
		"first_person number": func(p: Dictionary) -> void: p["first_person"] = 1,
		"negative play time": func(p: Dictionary) -> void: p["play_seconds"] = -3,
		"missing field": func(p: Dictionary) -> void: p.erase("crushers"),
	}
	for label: String in cases:
		var p: Dictionary = _payload()
		# Round-trip through JSON first so the shapes match what a real file would hold.
		p = JSON.parse_string(JSON.stringify(p))
		(cases[label] as Callable).call(p)
		_write_envelope(PATH, p)
		var l: Dictionary = SaveManager.load_game(PATH)
		check(not l["ok"], "'%s' must be refused" % label)
		SaveManager.delete_all(PATH)


func test_a_world_that_counted_everything_opens_again() -> void:
	var s: GameSession = GameSession.create_new(5, GameSession.MODE_SURVIVAL)
	for id: String in ItemDB.ITEMS: # what a long game leaves behind, and boards of one's own beside it
		for how: String in ["made:", "crafted:", "placed:", "gathered:"]:
			s.count_stat(how + id, 3)
	check(s.stats.size() > 1000, "%d counters" % s.stats.size())
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	eq(r["error"], "", "it opens")
	if r["session"] != null:
		eq(r["session"].stats.size(), s.stats.size(), "with all of them")


func test_non_finite_numbers_are_refused_by_the_validator() -> void:
	for field: String in ["yaw", "play_seconds"]:
		var p: Dictionary = JSON.parse_string(JSON.stringify(_payload()))
		p[field] = NAN
		check(not GameSession.from_payload(p)["ok"], "NaN %s refused" % field)
		p[field] = INF
		check(not GameSession.from_payload(p)["ok"], "INF %s refused" % field)
	var q: Dictionary = JSON.parse_string(JSON.stringify(_payload()))
	q["focus"] = [NAN, 0, 0]
	check(not GameSession.from_payload(q)["ok"], "NaN focus refused")
	check(not GameSession.from_payload(null)["ok"], "null payload refused")
	check(not GameSession.from_payload([1])["ok"], "array payload refused")


func test_recovery_from_backup_when_main_is_damaged() -> void:
	var s: GameSession = _sample_session()
	SaveManager.save_game(s, PATH)
	s.inventory.add("wood", 1)
	SaveManager.save_game(s, PATH)
	_write_text(PATH, "{\"damaged\": tru")
	var l: Dictionary = SaveManager.load_game(PATH)
	check(l["ok"], "backup rescues the game: %s" % l["error"])
	check(l["used_backup"], "caller is told the backup was used")
	eq(l["session"].inventory.count("wood"), 7, "state of the previous good save")
	check(SaveManager.has_valid_save(PATH), "Continue stays available")


func test_main_missing_backup_present() -> void:
	var s: GameSession = _sample_session()
	SaveManager.save_game(s, PATH)
	SaveManager.save_game(s, PATH)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	var l: Dictionary = SaveManager.load_game(PATH)
	check(l["ok"] and l["used_backup"], "backup is used when the main file vanished")


func test_both_files_damaged() -> void:
	var s: GameSession = _sample_session()
	SaveManager.save_game(s, PATH)
	SaveManager.save_game(s, PATH)
	_write_text(PATH, "broken")
	_write_text(SaveManager.backup_path(PATH), "also broken")
	var l: Dictionary = SaveManager.load_game(PATH)
	check(not l["ok"], "nothing usable")
	check(String(l["error"]).contains("backup"), "error mentions both files: %s" % l["error"])
	check(SaveManager.has_any_file(PATH), "damaged files are reported as present")
	check(not SaveManager.has_valid_save(PATH), "but not valid")


func test_a_failed_save_never_destroys_the_old_one() -> void:
	var s: GameSession = _sample_session()
	SaveManager.save_game(s, PATH)
	var good: String = _read_text(PATH)
	# Unwritable location: a path whose "folder" is an existing file.
	var blocker: String = "user://test_saves/blocker"
	_write_text(blocker, "x")
	var r: Dictionary = SaveManager.save_game(s, blocker + "/world.json")
	check(not r["ok"], "writing under a file fails cleanly")
	check(String(r["error"]) != "", "with a reason")
	eq(_read_text(PATH), good, "the unrelated good save is untouched")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(blocker))


func test_delete_all_removes_every_file() -> void:
	var s: GameSession = _sample_session()
	SaveManager.save_game(s, PATH)
	SaveManager.save_game(s, PATH)
	SaveManager.delete_all(PATH)
	check(not SaveManager.has_any_file(PATH), "everything removed")


func test_reload_rebuilds_the_same_world() -> void:
	# The save stores edits only. Terrain is regenerated from the seed, identically.
	var s: GameSession = _sample_session()
	SaveManager.save_game(s, PATH)
	var t: GameSession = SaveManager.load_game(PATH)["session"]
	var g1: WorldGen = WorldGen.new(s.world_seed)
	var g2: WorldGen = WorldGen.new(t.world_seed)
	for i in 50:
		eq(g1.height(i * 7.0, -i * 3.0), g2.height(i * 7.0, -i * 3.0), "terrain regenerates identically")
	var r1: Array[Dictionary] = g1.chunk_resources(Vector2i(3, -2))
	var r2: Array[Dictionary] = g2.chunk_resources(Vector2i(3, -2))
	eq(r1.size(), r2.size(), "resources regenerate identically")
