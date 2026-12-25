extends "res://tests/plant_case.gd"
## Ore in the ground (Fields): the same for everybody from the seed, large but finite, shared by all drills on it, and
## never where an older world already knows its ground.


func _all(g: WorldGen, r: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for z in range(-r, r + 1):
		for x in range(-r, r + 1):
			out.append_array(g.fields_in(Vector2i(x, z)))
	return out


func test_fields_follow_from_the_seed_and_every_kind_is_near() -> void:
	for seed_: int in [1, 42, 999, 123456]:
		var g: WorldGen = WorldGen.new(seed_)
		var near_: Array[Dictionary] = _all(g, 3)
		eq(near_, _all(WorldGen.new(seed_), 3), "seed %d: the same twice" % seed_)
		for kind: String in Deposits.PATCHES:
			check(near_.any(func(f: Dictionary) -> bool: return f["kind"] == kind), "seed %d: %s within 120 m" % [seed_, kind])
		var seen: Dictionary = {}
		for f: Dictionary in _all(g, 24):
			check(not seen.has(f["id"]), "%s is one field" % f["id"])
			seen[f["id"]] = true
			var top: int = int(f["store"][0]) + int(f["store"][1])
			var x: Array = Fields.CLASSES[f["class"]]
			check(top >= x[2] - 100 and top <= x[3] and int(f["store"][2]) <= Fields.MOST, "%s holds %d" % [f["class"], top])
			check(f["quality"] in [0.5, 1.0, 1.5], "quality %s" % f["quality"])
			check(g.raw(f["pos"].x, f["pos"].y) > g.water_level(), "dry")
			eq(Fields.find(g, f["id"]), f, "found by its number")
		for cls: String in Fields.CLASSES:
			check(_all(g, 24).any(func(f: Dictionary) -> bool: return f["class"] == cls), "seed %d has a %s" % [seed_, cls])


func test_layers_are_taken_from_the_top_and_never_more_than_there_is() -> void:
	var f: Dictionary = {"id": "3:4:3010", "store": [100, 50, 30]}
	var gone: Dictionary = {}
	eq(Fields.take(f, gone, 90, 1), 90, "from the surface")
	eq(Fields.take(f, gone, 30, 1), 10, "a shallow drill gets the last ten")
	eq(Fields.take(f, gone, 30, 1), 0, "and then nothing")
	eq(Fields.take(f, gone, 60, 2), 50, "a deeper one goes on below")
	eq([Fields.working(f, gone, 2), Fields.working(f, gone, 3)], [-1, 2], "only the deepest reaches the rest")
	eq(Fields.take(f, gone, 999, 3), 30, "to the last piece")
	eq(gone, {"3:4:3010": 0, "3:4:3011": 0, "3:4:3012": 0}, "written down by layer")
	eq(Fields.used(f, gone), 1.0, "all gone")


## Up to 1.0.0 half of the patches looked like bushes.
func test_every_patch_shows_its_mineral() -> void:
	for kind: String in Deposits.PATCHES:
		eq(WorldAssets.variant(kind, Vector3(3, 0, 7)), "patch_" + kind, kind)
		check(WorldAssets.resource_mesh(kind) != null, "%s has a model" % kind)
		check(Fields.COLORS.has(kind), "%s has a colour in the ground" % kind)


## Two drills on one small field: together they bring up what lies in it, and stop.
func test_two_drills_share_one_store() -> void:
	var g: WorldGen = cm.gen
	var f: Dictionary = _all(g, 3).filter(func(x: Dictionary) -> bool: return x["kind"] == "coal")[0]
	var mid: Vector2i = Vector2i(floori(f["pos"].x), floori(f["pos"].y))
	_clear_at(Vector3(mid.x, 0, mid.y))
	var drills: Array[Vector2i] = []
	for x in range(-3, 4):
		for z in range(-3, 4):
			if drills.size() < 2 and (drills.is_empty() or absi(x - (drills[0].x - mid.x)) > 2) and bm.check_place("steam_drill", mid + Vector2i(x, z), 0)["ok"]:
				_put("steam_drill", mid.x + x, mid.y + z)
				drills.append(mid + Vector2i(x, z))
	eq(drills.size(), 2, "both stand")
	for c: Vector2i in drills:
		eq(s.buildings[c]["vein"], f["id"], "on the same field")
	s.depleted[f["id"]] = 7
	var up: int = 0
	for _i in 200:
		for c: Vector2i in drills:
			s.buildings[c]["steam"] = 8000.0
			var e: Dictionary = s.crusher_entry(c)
			up += int(e["out"].get("coal", 0))
			e["out"].clear()
		_run(1.0)
	eq(up, 7, "seven were left, seven came up")
	eq(int(s.depleted[f["id"]]), 0, "nothing is left")
	check(drills.all(func(c: Vector2i) -> bool: return s.crusher_entry(c).get("spent", false)), "both know it")
	var back: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	check(back["ok"], str(back.get("error", back.get("reason", ""))))
	eq(int(back["session"].depleted[f["id"]]), 0, "loading brings nothing back")


func _clear_at(at: Vector3) -> void:
	cm.load_all_around(at)


## A world that 1.0.0 wrote keeps its ground where somebody was; new ground beyond it has fields.
func test_an_older_world_keeps_its_patches() -> void:
	var p: Dictionary = JSON.parse_string(JSON.stringify(s.to_payload()))
	p["deposits"] = {"version": 2, "skip": [], "skip_2": []}
	p["found"] = [[2, 1]]
	var r: Dictionary = GameSession.from_payload(p)
	if not check(r["ok"], str(r.get("error", r.get("reason", "")))):
		return
	var g: WorldGen = r["session"].make_gen()
	for c: Vector2i in [Vector2i(2, 1), Vector2i(1, 1), Vector2i(3, 2), Vector2i(0, 0)]:
		eq(g.fields_in(c), [], "%s stays as it was" % c)
	check(not _all(g, 30).is_empty(), "far away there are fields")
	var twice: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(r["session"].to_payload())))
	eq(twice["session"].deposits["skip_3"], r["session"].deposits["skip_3"], "written down once and for all")
