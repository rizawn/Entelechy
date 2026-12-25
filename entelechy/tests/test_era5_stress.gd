extends "res://tests/era5_case.gd"
## Era V under load: full libraries, thousands of changes, many revisions, orders by the dozen, boards that lose their
## current again and again. Every random choice comes from a fixed seed.


const DOOR: String = "in A@1 B@2\nout Y@3\nand A B Y\nr:%d00k A -\nr:100k B -"


func _drawing(name: String, text: String, tests: Array) -> String:
	var d: Dictionary = SheetDesigns.fresh(name, "logic")
	var r: Dictionary = SheetText.read(text)
	eq(r["why"], "", "%s can be read" % name)
	d["sheet"] = r["sheet"]
	d["tests"] = tests.duplicate(true)
	return Designs.add(s, d)


func _again() -> bool:
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	if not check(r["session"] != null, "it can be saved and opened: %s" % r.get("error", "")):
		return false
	_world(r["session"], false)
	return true


## The library is full: opening it, saving it and searching it stay quick, and one more is refused, not lost.
func test_a_full_library() -> void:
	var first: String = SheetDesigns.from_official(s, "BP-009")
	SheetDesigns.freeze(s, first, SheetDesigns.examine(s.designs[first]["sheet"], s.designs[first]["tests"], first))
	var n: int = 1
	while true:
		var id: String = SheetDesigns.copy(s, first)
		if id == "":
			break
		n += 1
	eq(n, Designs.MOST, "so many fit")
	eq(Designs.add(s, SheetDesigns.fresh("One too many")), "", "no more")
	var t0: int = Time.get_ticks_msec()
	var text: String = JSON.stringify(s.to_payload())
	var t1: int = Time.get_ticks_msec()
	if not _again():
		return
	var t2: int = Time.get_ticks_msec()
	eq(s.designs.size(), n, "all of them are back")
	print("  AUDIT library of %d arithmetic units: %.1f MB, written in %d ms, read in %d ms" % [n, text.length() / 1048576.0, t1 - t0, t2 - t1])
	check(text.length() < SaveManager.MAX_BYTES / 2, "a save has room for it")
	check(t2 - t1 < 20000, "it opens in %d ms" % (t2 - t1))


## Two thousand random changes of one drawing, valid and not: it is never damaged, and undo leads all the way back.
func test_two_thousand_changes_of_a_drawing() -> void:
	var id: String = SheetDesigns.from_official(s, "BP-024")
	var sheet: Dictionary = s.designs[id]["sheet"]
	var mark: String = SheetFlat.mark(sheet)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	var done: Array = []
	for i in 2000:
		var parts: Array = sheet["parts"]
		var k: int = rng.randi() % parts.size()
		var before: Dictionary = parts[k].duplicate(true)
		match rng.randi() % 4:
			0:
				parts[k]["x"] = rng.randi_range(0, 60)
				parts[k]["y"] = rng.randi_range(0, 40)
			1:
				var pins: Array = (parts[k]["n"] as Dictionary).keys()
				if not pins.is_empty():
					parts[k]["n"][pins[rng.randi() % pins.size()]] = "net%d" % (rng.randi() % 12)
			2:
				parts[k]["set"] = rng.randi() % 6
			3:
				parts[k]["r"] = rng.randi() % 4
		done.append([k, before])
		if i % 100 == 0:
			var rules: Array = SheetRules.of(sheet, id)
			var again: Dictionary = Sheet.read(JSON.parse_string(JSON.stringify(sheet)))
			check(not again.is_empty(), "change %d: it can still be read (%d remarks)" % [i, rules.size()])
	done.reverse()
	for x: Array in done:
		sheet["parts"][x[0]] = x[1]
	eq(SheetFlat.mark(sheet), mark, "all of it taken back, it is the circuit it was")


## Many revisions of one drawing with boards of some: the list stays short, and what a board was made after stays.
func test_a_hundred_revisions() -> void:
	var id: String = _drawing("Door", DOOR % 1, [{"n": "Both", "t": "table", "x": "Y = A & B", "v": 10.0}])
	var kept: Dictionary = {}
	for i in 100:
		s.designs[id]["sheet"] = SheetText.read(DOOR % 1 if i % 2 == 0 else (DOOR % 1).replace("and A B Y", "nand A B q\nnand q q Y") if i % 4 == 1 else (DOOR % 1).replace("r:100k A", "r:47k A"))["sheet"]
		var n: int = SheetDesigns.freeze(s, id, SheetDesigns.examine(s.designs[id]["sheet"], s.designs[id]["tests"], id))
		if n == 0:
			break
		if i % 20 == 0:
			var b: Dictionary = SheetDesigns.board(s, id, n)
			check(b.has("id"), "a board of revision %d: %s" % [n, b.get("why", "")])
			kept[b.get("id", "")] = n
	check((s.designs[id]["revs"] as Array).size() <= SheetDesigns.REVS, "%d revisions are kept" % (s.designs[id]["revs"] as Array).size())
	eq(s.designs[id]["next"], 101, "a number is never given twice")
	for b: String in kept:
		check(not Designs.revision(id, kept[b]).is_empty(), "revision %d is there for its board" % kept[b])
		eq(SheetDesigns.compare_board(s, b), PackedStringArray(), "and the board still is what it says")


## A dozen assemblers with full order lists, called off and given again: nothing is made of nothing.
func test_orders_by_the_dozen() -> void:
	var item: String = _made("BP-002")
	var make: String = "make_" + Designs.id_of(item)
	var need: Dictionary = RecipeDB.RECIPES[make]["in"]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 23
	var all: Array = []
	for i in 12:
		_pad(i % 4 * 4 - 1, i / 4 * 4 - 1, i % 4 * 4 + 2, i / 4 * 4 + 2)
		all.append(_put("industrial_electronics_assembler", i % 4 * 4, i / 4 * 4))
	var given: Dictionary = {}
	for round in 400:
		var m: Vector2i = all[rng.randi() % all.size()]
		var e: Dictionary = s.crusher_entry(m)
		match rng.randi() % 5:
			0:
				Orders.add(s, m, make, rng.randi_range(1, 9))
			1:
				Orders.cancel(s, m, rng.randi_range(-1, 2))
			2, 3:
				for x: String in need:
					given[x] = int(given.get(x, 0)) + (Processing.put(e, x, int(need[x])) if Processing.recipe_of(e)["in"].has(x) else 0)
			4:
				Processing.step(s, e, 200.0, rng.randi_range(1, 60))
	if not _again():
		return
	var found: Dictionary = {}
	for m: Vector2i in all:
		var held: Dictionary = Processing.contents(s.crusher_entry(m))
		for x: String in held:
			if x == item:
				for y: String in need:
					found[y] = int(found.get(y, 0)) + int(need[y]) * int(held[x])
			else:
				found[x] = int(found.get(x, 0)) + int(held[x])
	eq(found, given, "all that went in is there, as itself or in a board")
	var boards: int = 0
	for m: Vector2i in all:
		boards += int(s.crusher_entry(m)["out"].get(item, 0))
	check(boards > 0, "%d boards were made" % boards)


## Ten controllers that lose their current and get it back forty times, saved in between. A housing holds out for some
## seconds, so most cuts are shorter than that and some longer.
func test_the_light_goes_out_forty_times() -> void:
	var item: String = _made("BP-024")
	var bat: Vector2i = _battery(0, 0)
	var knife: Vector2i = _put("knife_switch", 1, 2)
	_cable(bat, knife)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 31
	var houses: Array = []
	for i in 10:
		var h: Vector2i = _put("electronics_housing", 3 + i % 5 * 2, i / 5 * 2)
		_on_board(h, item)
		if i % 5 == 0:
			_cable(knife, h, "insulated_cable", 1)
		else:
			_cable(houses[-1], h)
		houses.append(h)
	bm.configure(knife, "on", true)
	_go(2.0)
	var alive: Callable = func() -> int: return houses.filter(func(h: Vector2i) -> bool: return (_run_of(h) as ElHouse).fed()).size()
	eq(alive.call(), 10, "all of them have current")
	var mem: float = Performance.get_monitor(Performance.MEMORY_STATIC)
	for i in 40:
		bm.configure(knife, "on", false)
		_go(12.0 if i % 8 == 0 else rng.randf_range(0.2, 1.5))
		if i % 8 == 0:
			eq(alive.call(), 0, "dark")
		bm.configure(knife, "on", true)
		_go(0.4)
		if i % 13 == 12 and not _again():
			return
	_go(2.0)
	eq(alive.call(), 10, "all of them are back")
	for h: Vector2i in houses:
		check(not (_run_of(h) as ElHouse).c.parts.any(func(p: Dictionary) -> bool: return p.get("burnt", false)), "nothing burnt")
		eq((_run_of(h) as ElHouse).c.status, 0, "and every board is worked out")
	print("  AUDIT forty cuts of current for 10 boards: memory %+.2f MB" % ((Performance.get_monitor(Performance.MEMORY_STATIC) - mem) / 1048576.0))
	_balanced("cuts of current")
