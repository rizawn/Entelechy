extends TestCase
## Hand work on the bench: effort, the sheet, saving, and nothing made from nothing.

const CELL: Vector2i = Vector2i(3, 4)
var s: GameSession = null


func before_each() -> void:
	s = GameSession.create_new(42, GameSession.MODE_SURVIVAL)
	s.buildings[CELL] = {"kind": "workbench", "rot": 0}
	Quests.grant_legacy(s)
	for t in Quests.TIERS.size() - 1:
		for g: Array in Quests.TIERS[t]["goals"]:
			s.goals[Quests.goal_key(t + 1, g[0])] = true


func _work(cut: Array = []) -> Dictionary:
	for i in 60 * 60:
		var r: Dictionary = Bench.turn(s, CELL, 1.0 / 60.0, cut)
		if not r.is_empty():
			r["seconds"] = i / 60.0
			return r
	return {"why": "never done"}


func test_wire_is_drawn_with_the_hands_first() -> void:
	s.inventory.add("copper_rod", 2)
	check(Bench.choose(s, CELL, "copper_wire").contains("wire drawer"), "a tool is needed")
	s.inventory.add("wire_drawer", 1)
	check(String(Crafting.check(s, "copper_wire")["reason"]).contains("own hands"), "not from the list yet")
	eq(Bench.choose(s, CELL, "copper_wire"), "", "chosen")
	check(_work().has("why"), "nothing to work on")
	eq(Bench.place(s, CELL, "copper_rod"), "", "rod laid")
	check(Bench.place(s, CELL, "copper_rod") != "", "only once")
	eq(s.inventory.count("copper_rod"), 1, "one rod reserved")
	var r: Dictionary = _work()
	eq(r.get("done"), {"copper_wire": 4}, "four wires")
	check(float(r["seconds"]) > 3.0 and float(r["seconds"]) < 12.0, "hand effort takes %.1f s at %.0f W" % [r["seconds"], Bench.pace()[0]])
	check(float(Bench.pace()[0]) <= 80.0, "no more than a hand can give")
	eq(s.inventory.count("copper_wire"), 4, "in the inventory")
	check(Crafting.craft(s, "copper_wire")["ok"], "from the list after that")


func test_cutting_keeps_every_square() -> void:
	s.inventory.add("manual_shears", 1)
	s.inventory.add("copper_plate", 1)
	eq(Bench.choose(s, CELL, Bench.CUT), "", "chosen")
	eq(Bench.place(s, CELL, "copper_plate"), "", "sheet laid")
	var b: Dictionary = s.buildings[CELL]
	eq(Bench.contents(b), {"copper_plate": 1}, "an uncut sheet is a plate")
	for bad: Array in [[], [0, true, 0], [0, true, 10], [1, true, 4], [-1, false, 4]]:
		check(_work(bad).has("why"), "no cut %s" % [bad])
	for cut: Array in [[0, true, 3], [1, true, 5], [2, true, 8]]:
		check(_work(cut).has("done"), "cut %s" % [cut])
		eq(Bench.units(b["sheet"]), 100, "squares kept")
	eq(Bench.take_strips(s, CELL).get("done"), {"copper_strip": 4}, "four strips")
	check(not b.has("sheet") and int(b["scrap"]) == 0, "nothing left")
	eq(s.inventory.count("copper_strip"), 4, "strips in the inventory")


func test_odd_pieces_and_leaving_never_make_copper() -> void:
	s.inventory.add("manual_shears", 1)
	s.inventory.add("copper_plate", 1)
	Bench.choose(s, CELL, Bench.CUT)
	Bench.place(s, CELL, "copper_plate")
	_work([0, true, 3])
	_work([0, false, 4])
	eq(Bench.take_strips(s, CELL).get("done"), {"copper_strip": 1}, "30 squares are one strip")
	eq(int(s.buildings[CELL]["scrap"]), 5, "five squares stay")
	eq(Bench.contents(s.buildings[CELL]), {"wire_offcut": 6}, "a wide rest is scrap")
	eq(Bench.clear(s, CELL), "", "cleared")
	eq(s.inventory.count("wire_offcut"), 6, "offcuts given back")
	check(Bench.contents(s.buildings[CELL]).is_empty(), "bench empty")


func test_changing_the_job_returns_the_parts() -> void:
	for id: String in ["frame", "gear_wood"]:
		s.inventory.add(id, 2)
	eq(Bench.choose(s, CELL, "junction"), "", "chosen")
	Bench.place(s, CELL, "frame")
	eq(Bench.choose(s, CELL, "gearbox"), "", "another job")
	eq(s.inventory.count("frame"), 2, "frame came back")


func test_bench_is_saved_and_checked() -> void:
	s.inventory.add("manual_shears", 1)
	s.inventory.add("copper_plate", 1)
	Bench.choose(s, CELL, Bench.CUT)
	Bench.place(s, CELL, "copper_plate")
	_work([0, true, 4])
	Bench.turn(s, CELL, 0.5, [1, true, 7])
	var row: Dictionary = {}
	BuildingIo.write(s.buildings[CELL], row)
	row = JSON.parse_string(JSON.stringify(row))
	var b: Dictionary = {"kind": "workbench"}
	eq(BuildingIo.read(row, b), "", "read")
	eq(b["sheet"], s.buildings[CELL]["sheet"], "same pieces")
	near(float(b["job"]["work"]), float(s.buildings[CELL]["job"]["work"]), 0.001, "same work")
	for bad: Variant in [[[0, 0, 10, 10], [2, 2, 1, 1]], [[0, 0, 0, 5]], [[5, 0, 6, 5]], [], "x"]:
		row["sheet"] = bad
		check(BuildingIo.read(row, {"kind": "workbench"}) != "", "refused %s" % [bad])
	check(BuildingIo.read({"job": {"recipe": "copper_wire", "in": {"copper_rod": 50}, "work": 0}}, {"kind": "workbench"}) != "", "no extra parts")
	check(BuildingIo.read({"job": {"recipe": "copper_wire", "in": {}, "work": 0}}, {"kind": "crate"}) != "", "only on a bench")
