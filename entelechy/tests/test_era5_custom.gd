extends "res://tests/era5_case.gd"
## Circuits that no book of this game holds, from the drawing to the board at work: what a player invents has to go the
## same way as an official blueprint, through the same rules, solver, machines and saves.


const WINDOW: String = """
in LEVEL@1
out LOW@2 OK@3 HIGH@4 BROKEN@5
r:22k LEVEL -
rp:30k + h
rp:39k h l
rp:27k l z
rp:3k z -
opamp HIGH h LEVEL
opamp low LEVEL l
opamp alive z LEVEL
BP-003(make=3) low alive LOW
BP-002(make=3) alive BROKEN
nor low HIGH OK"""
const WINDOW_TEST: Array = [{"n": "Four places", "t": "steps", "x": "LEVEL=50% wait=0.2 OK?1 LOW?0 HIGH?0 BROKEN?0 LEVEL=15% wait=0.2 OK?0 LOW?1 BROKEN?0 LEVEL=90% wait=0.2 HIGH?1 OK?0 LEVEL=0 wait=0.2 BROKEN?1 LOW?0 OK?0", "v": 10.0}]
const VOTER: String = """
in A@1 B@2 C@3
out M@4 ODD@5
and A B x
and B C y
and A C z
BP-004(n=3,make=3) x y z M
xor A B d
xor B C e
or d e ODD"""
const VOTER_TEST: Array = [{"n": "Two of three", "t": "table", "x": "M = A + B + C > 1; ODD = (A ^ B) | (B ^ C)", "v": 10.0}]


## A drawing of one's own, tested and closed. Its id.
func _own(name: String, text: String, tests: Array) -> String:
	var r: Dictionary = SheetText.read(text.strip_edges())
	eq(r["why"], "", "%s can be read" % name)
	var d: Dictionary = SheetDesigns.fresh(name, "circuit")
	d["sheet"] = r["sheet"]
	d["tests"] = tests.duplicate(true)
	var id: String = Designs.add(s, d)
	_close(id)
	return id


func _close(id: String) -> int:
	var found: Dictionary = SheetDesigns.examine(s.designs[id]["sheet"], s.designs[id]["tests"], id)
	check(found["ok"], "%s passes: %s %s" % [s.designs[id]["name"], str(found["tests"]), str(found["rules"]).left(500)])
	return SheetDesigns.freeze(s, id, found)


## A finished board of a revision, tested on its copper as well. The item.
func _board_of(id: String, rev: int = 1) -> String:
	var b: Dictionary = SheetDesigns.board(s, id, rev)
	if not check(b.has("id"), "it becomes a board: %s" % b.get("why", "")):
		return ""
	var d: Dictionary = s.designs[b["id"]]
	check(Pcb.make_all(d["pcb"]), "finds room: %s" % str(Pcb.check(d["pcb"])).left(300))
	eq(SheetDesigns.compare_board(s, b["id"]), PackedStringArray(), "copper joins what the drawing joins")
	for t: Dictionary in SheetDesigns.test_board(s, b["id"]):
		check(t["ok"], "the copper passes '%s': %s" % [t["n"], t["why"]])
	check(Designs.release(s, b["id"]), "released")
	return "board_" + String(b["id"])


func _lit(k: Vector2i) -> int:
	return int(s.buildings[k].get("lit", 0))


func _press(k: Vector2i, key: int) -> void:
	sim.plant.boards.gadgets.press(k, key - 1)


func _change(text: String, from: String, to: String) -> String:
	eq(text.count(from), 1, "'%s' stands in it once" % from)
	return text.replace(from, to)


func test_a_multiplier_nobody_drew_before() -> void:
	var id: String = _own("Two times two bits", """
in A0@1 A1@2 B0@3 B1@4
out P0@5 P1@6 P2@7 P3@8
and A0 B0 P0
and A1 B0 a
and A0 B1 b
and A1 B1 c
xor a b P1
and a b k
xor c k P2
and c k P3
r:100k A0 -
r:100k A1 -
r:100k B0 -
r:100k B1 -""", [{"n": "All products", "t": "table", "x": "P = A * B", "v": 10.0}])
	var h: Vector2i = _house(3, 0, _battery(0, 0))
	_on_board(h, _board_of(id))
	var k: Vector2i = _put("operator_panel", 6, 0)
	_feed_from(h, k)
	for i in 4:
		_wire(k, "KEY%d" % (i + 1), h, str(i + 1))
		_wire(h, str(i + 5), k, "LAMP%d" % (i + 1))
	_go(1.0)
	eq(_lit(k) & 15, 0, "0 x 0")
	_press(k, 1)
	_press(k, 2)
	_press(k, 4)
	_go(0.8)
	eq(_lit(k) & 15, 6, "3 x 2 on the lamps: %s" % sim.diagnose(h))
	_press(k, 3)
	_go(0.8)
	eq(_lit(k) & 15, 9, "3 x 3")


func test_a_light_that_goes_round() -> void:
	var id: String = _own("Crossing", """
in CLOCK@1 RESET@2
out RED@3 AMBER@4 GREEN@5
r:100k CLOCK -
r:100k RESET -
nor GREEN AMBER RED
BP-012(make=3) RED CLOCK RESET GREEN
BP-012(make=3) GREEN CLOCK RESET AMBER""", [{"n": "Once round", "t": "steps", "x": "RESET=1 RESET=0 RED?1 GREEN?0 AMBER?0 CLOCK^ GREEN?1 RED?0 CLOCK^ AMBER?1 GREEN?0 CLOCK^ RED?1 AMBER?0", "v": 10.0}])
	var h: Vector2i = _house(3, 0, _battery(0, 0))
	_on_board(h, _board_of(id))
	var k: Vector2i = _put("operator_panel", 6, 0)
	_feed_from(h, k)
	_wire(k, "KEY1", h, "1")
	_wire(k, "KEY2", h, "2")
	for i in 3:
		_wire(h, str(i + 3), k, "LAMP%d" % (i + 1))
	_go(0.6)
	_press(k, 2)
	_go(0.6)
	_press(k, 2)
	_go(0.6)
	for want: int in [1, 4, 2, 1]:
		eq(_lit(k) & 7, want, "one lamp, in the right order")
		_press(k, 1)
		_go(0.6)
		eq(_lit(k) & 7, {1: 4, 4: 2, 2: 1}[want], "the next one as the key goes down")
		_press(k, 1)
		_go(0.6)


## An own window for a sensor, an own voter used twice inside of a third drawing, two modules of the book: all on one
## board, with a tank, keys, lamps and a relay on it.
func test_modules_of_ones_own_on_one_board() -> void:
	var window: String = _own("Window", WINDOW, WINDOW_TEST)
	var voter: String = _own("Voter", VOTER, VOTER_TEST)
	var twice: String = _own("Double voter", "in A@1 B@2 C@3 D@4 E@5 F@6\nout X@7 Y@8 ALARM@9\n%s!1 A B C X o\n%s!1 D E F Y p\nor o p ALARM" % [voter, voter],
		[{"n": "Both", "t": "table", "x": "X = A + B + C > 1; Y = D + E + F > 1; ALARM = (A ^ B) | (B ^ C) | (D ^ E) | (E ^ F)", "v": 10.0}])
	check(not Designs.in_use(s, twice) and Designs.in_use(s, voter), "the voter is held by the drawing it is in")
	var id: String = _own("Gate keeper", """
in A@1 B@2 C@3 LEVEL@4
out GO@5 ODD@6 COUNT0@7 COUNT1@8 LOW@9
r:100k A -
r:100k B -
r:100k C -
%s!1 A B C m ODD
%s!1 LEVEL LOW OK HIGH BROKEN
BP-016(slow=2,valid=0) m clean
and clean OK GO
r:100k + p
ce:1u p -
schmitt p fresh
BP-004(make=3) BROKEN fresh again
BP-014(n=4,make=4) clean OK again COUNT0 COUNT1 . . .
BP-020(kind=1) GO""" % [voter, window], [{"n": "Opens for two of three", "t": "steps", "x": "LEVEL=50% A=0 B=0 C=0 wait=0.3 GO?0 A=1 wait=0.2 GO?0 ODD?1 B=1 wait=0.2 GO?1 K1?1 COUNT0?1 LEVEL=10% wait=0.2 GO?0 LOW?1 K1?0 LEVEL=0 wait=0.2 COUNT0?0", "v": 10.0}])
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _house(3, 0, bat)
	_on_board(h, _board_of(id))
	var k: Vector2i = _put("operator_panel", 6, 3)
	_feed_from(h, k)
	var t: Array = _tank(3, 3, 0.5)
	_cable(t[1], h, "sensor_cable", 0, _way("electronics_housing", 3, "sensor at 4"))
	for i in 3:
		_wire(k, "KEY%d" % (i + 1), h, str(i + 1))
	for x: Array in [["5", 1], ["6", 2], ["7", 3], ["9", 4]]:
		_wire(h, x[0], k, "LAMP%d" % x[1])
	_go(1.0)
	eq([_lit(k) & 1, int(s.buildings[h].get("rel", 0)) & 1], [0, 0], "nobody asks: %s" % sim.diagnose(h))
	_press(k, 1)
	_go(0.8)
	eq(_lit(k) & 3, 2, "one alone is odd and opens nothing")
	_press(k, 3)
	_go(0.8)
	eq([_lit(k) & 7, int(s.buildings[h].get("rel", 0)) & 1], [7, 1], "two of three open it, it is counted, the contact closes")
	s.buildings[t[0]]["water"] = PlantSim.capacity(s.buildings[t[0]], "water") * 0.12
	_go(1.0)
	eq([_lit(k) & 9, int(s.buildings[h].get("rel", 0)) & 1], [8, 0], "the tank runs low: shut, and the lamp says why")
	_balanced("a board of one's own")


## The controller of the book, taken over and changed: at night it fills only a tank that is nearly empty.
func test_a_controller_of_the_book_with_a_night_switch() -> void:
	var id: String = SheetDesigns.from_official(s, "BP-024")
	var text: String = SheetText.write(s.designs[id]["sheet"])
	var made: String = _change(text, "BP-018(low=3,high=8,mode=0) TANK_LEVEL en PUMP_REQUEST v below .", "BP-018(low=3,high=8,mode=0) TANK_LEVEL en ask v below .\nr:100k NIGHT -\nBP-002(make=3) NIGHT day\nBP-004(make=3) day LOW_WARNING may\nBP-003(make=3) ask may PUMP_REQUEST")
	made = made.replace("STOP@4", "STOP@4 NIGHT@8")
	var r: Dictionary = SheetText.read(made)
	eq(r["why"], "", "the changed text can be read:\n%s" % made)
	s.designs[id]["sheet"] = r["sheet"]
	s.designs[id]["tests"].append({"n": "Night", "t": "steps", "x": "AUTO=1 SOURCE_OK=1 NIGHT=1 TANK_LEVEL=25% wait=0.5 PUMP_REQUEST?1 TANK_LEVEL=50% wait=0.2 PUMP_REQUEST?0 NIGHT=0 wait=0.2 PUMP_REQUEST?1", "v": 10.0})
	eq(_close(id), 1, "it still passes the tests of the book and its own")
	check(SheetDesigns.compare({"sheet": Modules.sheet_of("BP-024", 0, BlueprintBook.values("BP-024", {}))}["sheet"], s.designs[id]["sheet"]).size() > 1, "it is another circuit than the one of the book")
	var h: Vector2i = _house(3, 0, _battery(0, 0))
	_on_board(h, _board_of(id))
	var k: Vector2i = _put("operator_panel", 6, 3)
	_feed_from(h, k)
	var t: Array = _tank(3, 3, 0.5)
	_cable(t[1], h, "sensor_cable", 0, _way("electronics_housing", 3, "sensor at %d" % _screw("BP-024", "TANK_LEVEL")))
	_wire(k, "KEY1", h, str(_screw("BP-024", "SOURCE_OK")))
	_wire(k, "KEY2", h, str(_screw("BP-024", "AUTO")))
	_wire(k, "KEY3", h, "8")
	_go(0.6)
	for key in [1, 2]:
		_press(k, key)
	s.buildings[t[0]]["water"] = PlantSim.capacity(s.buildings[t[0]], "water") * 0.2
	_go(1.5)
	eq(int(s.buildings[h].get("rel", 0)) & 1, 1, "low by day: it fills")
	s.buildings[t[0]]["water"] = PlantSim.capacity(s.buildings[t[0]], "water") * 0.5
	_press(k, 3)
	_go(1.0)
	eq(int(s.buildings[h].get("rel", 0)) & 1, 0, "half full at night: it waits")
	_press(k, 3)
	_go(1.0)
	eq(int(s.buildings[h].get("rel", 0)) & 1, 1, "day again: it goes on filling")


## Two boards of one design, made before and after a change, side by side in a rack: each does what it was made to do.
func test_old_boards_do_not_change_with_their_drawing() -> void:
	const TEXT: String = "in A@1 B@2\nout Y@3\nand A B Y\nr:100k A -\nr:100k B -"
	var id: String = _own("Door", TEXT, [{"n": "Both", "t": "table", "x": "Y = A & B", "v": 10.0}])
	var first: String = _board_of(id, 1)
	s.designs[id]["sheet"] = SheetText.read(TEXT.replace("and A B Y", "xor A B Y"))["sheet"]
	s.designs[id]["tests"] = [{"n": "One", "t": "table", "x": "Y = A ^ B", "v": 10.0}]
	eq(_close(id), 2, "a second revision")
	var second: String = _board_of(id, 2)
	check(first != second and ItemDB.item_name(first) != ItemDB.item_name(second), "two things with two names: %s, %s" % [ItemDB.item_name(first), ItemDB.item_name(second)])
	var h: Vector2i = _put("control_rack", 3, 0)
	_cable(_battery(0, 0), h)
	var k: Vector2i = _put("operator_panel", 6, 0)
	_feed_from(h, k)
	for item: String in [first, second]:
		s.inventory.add(item, 1)
	eq(ElRack.put(s, s.buildings[h], 0, first), "", "the old one")
	eq(ElRack.put(s, s.buildings[h], 1, second), "", "the new one")
	ElRack.lead(s, s.buildings[h], 1, 3, 4)
	_wire(k, "KEY1", h, "1")
	_wire(k, "KEY2", h, "2")
	_wire(h, "3", k, "LAMP1")
	_wire(h, "4", k, "LAMP2")
	_both(k, "new")
	SheetDesigns.freeze(s, id, SheetDesigns.examine(s.designs[id]["sheet"], s.designs[id]["tests"], id))
	s.designs[id]["sheet"] = SheetText.read(TEXT.replace("and A B Y", "nor A B Y"))["sheet"]
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	if not check(r["session"] != null, "saved in the middle of a third draft: %s" % r.get("error", "")):
		return
	_world(r["session"], false)
	_both(k, "loaded")
	eq([Designs.of(first)["rev"], Designs.of(second)["rev"]], [1, 2], "each still names its revision")


func _both(k: Vector2i, when: String) -> void:
	_go(1.0)
	for x: Array in [[0, 0], [1, 2], [2, 1], [1, 2]]: # key to press, lamps after it
		if x[0] > 0:
			_press(k, x[0])
			_go(0.8)
		eq(_lit(k) & 3, x[1], "%s: lamps %d" % [when, x[1]])
	_press(k, 2)
	_go(0.6)


## A world whose file lost a design: the board stays, says so, does nothing, and works again when the design is read in.
func test_a_board_whose_design_is_gone() -> void:
	var item: String = _made("BP-002")
	var id: String = Designs.id_of(item)
	var h: Vector2i = _house(3, 0, _battery(0, 0))
	_on_board(h, item)
	var k: Vector2i = _put("operator_panel", 6, 0)
	_feed_from(h, k)
	var a: int = _screw("BP-002", "A")
	_wire(k, "KEY1", h, str(a))
	_wire(h, str(_screw("BP-002", "Y")), k, "LAMP1")
	var rack: Vector2i = _put("control_rack", 3, 6)
	s.inventory.add(item, 3)
	eq(ElRack.put(s, s.buildings[rack], 1, item), "", "one in a rack")
	var m: Vector2i = _put("component_placer", 9, 6)
	Processing.set_recipe(s, m, "placed_" + id)
	var e: Dictionary = s.crusher_entry(m)
	e["in"] = {"bare_" + id: 2, "solder_paste": 1}
	_go(1.0)
	eq(_lit(k) & 1, 1, "it works")
	var bag: int = s.inventory.count(item)
	var file: Dictionary = SheetDesigns.export(s, id)
	var text: String = FileAccess.get_file_as_string(file["path"])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file["path"]))
	var gone: Dictionary = JSON.parse_string(JSON.stringify(s.to_payload()))
	(gone["designs"] as Dictionary).erase(id)
	for round in 2:
		var r: Dictionary = GameSession.from_payload(gone)
		if not check(r["session"] != null, "the world opens: %s" % r.get("error", "")):
			return
		_world(r["session"], false)
		eq(Designs.lost(s), [id], "it knows what is missing")
		_go(1.0)
		eq(s.buildings[h]["made"], item, "the board is where it was")
		eq(s.buildings[rack]["rack"][1]["made"], item, "in the rack too")
		eq(s.inventory.count(item), bag, "and in the bag")
		eq(s.crusher_entry(m)["in"], {"bare_" + id: 2, "solder_paste": 1}, "and what lay in the machine")
		check(not Processing.can_work(s.crusher_entry(m)), "nothing is made without a design")
		eq(_lit(k) & 1, 0, "it does nothing")
		check(sim.diagnose(h).contains("DESIGN MISSING") and sim.diagnose(rack).contains("DESIGN MISSING") and sim.diagnose(m).contains("DESIGN MISSING"), "and says why: %s | %s | %s" % [sim.diagnose(h), sim.diagnose(rack), sim.diagnose(m)])
		s.inventory.add("desoldering_pump", 1)
		check(ElWork.desolder(s, item).contains("missing"), "nobody takes apart what nobody knows")
		eq(ElWork.take_board(s, s.buildings[h]), "", "it can be taken out")
		check(s.inventory.count(item) >= bag and bag > 0, "as the thing it is")
		eq(ElWork.lay_board(s, s.buildings[h], item), "", "and put in again")
		gone = JSON.parse_string(JSON.stringify(s.to_payload())) # saved and opened again like this
	var got: Dictionary = SheetDesigns.take(s, text)
	eq([got.get("why", ""), got.get("back", 0)], ["", 1], "its file is read in")
	eq(Designs.lost(s), [], "nothing is missing any more")
	bm.buildings_changed.emit()
	_go(1.0)
	eq(_lit(k) & 1, 1, "and the board works again: %s" % sim.diagnose(h))
	check((s.designs[id]["pcb"]["parts"] as Array).size() > 0 and RecipeDB.RECIPES["placed_" + id]["in"].size() > 2, "it can be made again")


## Nothing but this in the bag.
func _only(items: Dictionary) -> void:
	for k: String in _all():
		s.inventory.remove(k, s.inventory.count(k))
	for k: String in items:
		s.inventory.add(k, int(items[k]))


func _all() -> Dictionary:
	var out: Dictionary = {}
	for k: String in ItemDB.ids():
		if s.inventory.count(k) > 0:
			out[k] = s.inventory.count(k)
	return out


## What comes back out of a board is what went into it, and never more. Burnt parts and the solder are lost.
func test_repair_and_recovery_make_nothing() -> void:
	s = GameSession.create_new(5, "survival")
	_world(s)
	var id: String = SheetDesigns.from_official(s, "BP-024")
	SheetDesigns.freeze(s, id, SheetDesigns.examine(s.designs[id]["sheet"], s.designs[id]["tests"], id))
	var item: String = _board_of(id)
	var r: Dictionary = RecipeDB.RECIPES["make_" + Designs.id_of(item)]
	_only({"electronics_housing": 1})
	var h: Vector2i = _put("electronics_housing", 0, 0)
	var b: Dictionary = s.buildings[h]
	_only({item: 1})
	eq(ElWork.lay_board(s, b, item), "", "in its housing")
	var bill: Dictionary = Pcb.bill(Designs.of(item)["pcb"])
	for k: String in bill:
		eq(int(r["in"].get(k, 0)), int(bill[k]), "%s is paid for when it is made" % k)
	for n: int in [0, 3]:
		b["live"][n]["burnt"] = true
	var lost: Dictionary = {}
	for n: int in [0, 3]:
		lost[b["live"][n]["k"]] = int(lost.get(b["live"][n]["k"], 0)) + 1
	check(ElWork.mend(s, b["live"]).contains("iron"), "not without the iron")
	_only({"fine_soldering_iron": 1})
	check(ElWork.mend(s, b["live"]) != "" and b["live"][0].get("burnt", false), "nor without new parts")
	_only({"fine_soldering_iron": 1}.merged(lost))
	eq(ElWork.mend(s, b["live"]), "", "mended")
	eq(_all(), {"fine_soldering_iron": 1}, "with as many new parts as had burnt")
	check(not b["live"].any(func(x: Dictionary) -> bool: return x.get("burnt", false)), "every part is good")
	for n: int in [0, 3]:
		b["live"][n]["burnt"] = true
	_only({})
	eq(ElText.desolder(s, b), "", "taken apart")
	var want: Dictionary = bill.duplicate()
	for k: String in lost:
		want[k] = int(want[k]) - int(lost[k])
		if want[k] == 0:
			want.erase(k)
	want["bare_" + Designs.id_of(item)] = 1
	eq(_all(), want, "every good part, the bare board, no solder")
	# the bare board is worth nothing but the same board again
	var again: Dictionary = RecipeDB.RECIPES["by_hand_" + Designs.id_of(item)]["in"]
	check(int(again["bare_" + Designs.id_of(item)]) == 1 and int(again.get("solder_wire", 0)) > 0 and int(again.get("flux", 0)) > 0, "making it again takes solder")
	for k: String in bill:
		eq(int(again.get(k, 0)), int(bill[k]), "and the same %s" % k)
	for other: String in RecipeDB.RECIPES:
		if RecipeDB.RECIPES[other]["in"].has("bare_" + Designs.id_of(item)):
			check(RecipeDB.RECIPES[other]["out"].keys().all(func(x: String) -> bool: return Designs.id_of(x) == Designs.id_of(item)), "%s makes nothing else of it" % other)


func test_the_planner_counts_boards() -> void:
	s = GameSession.create_new(5, "survival")
	_world(s)
	var id: String = SheetDesigns.from_official(s, "BP-018")
	SheetDesigns.freeze(s, id, SheetDesigns.examine(s.designs[id]["sheet"], s.designs[id]["tests"], id))
	var item: String = _board_of(id)
	var pcb: Dictionary = Designs.of(item)["pcb"]
	var p: Dictionary = FactoryStats.plan(item, 2.0, 60.0)
	var step: Dictionary = (p["steps"] as Array).filter(func(x: Dictionary) -> bool: return x["recipe"] == "make_" + Designs.id_of(item))[0]
	check(absf(step["runs"] - 2.0) < 0.001 and step["by"] == "current" and step["watts"] > 0.0 and step["machines"] >= 1, "two boards a minute: %s" % step)
	var way: Dictionary = p["on_the_way"]
	var blank: String = Pcb.stuff_of(pcb)["blank"]
	near(float(way.get(blank, 0.0)), 2.0 * int(RecipeDB.RECIPES["make_" + Designs.id_of(item)]["in"][blank]), 0.001, "blanks")
	check(float(way.get("solder_paste", 0.0)) >= 2.0 and (way.has("copper_foil") or way.has("fine_copper_foil")), "solder and foil: %s" % way)
	var said: String = PlannerTab.for_boards(way)
	check(said.contains("components") and said.contains("solder paste") and said.contains("foil"), said)
	var tab: PlannerTab = PlannerTab.new(null)
	tab.item = item
	tab._list()
	check(tab._ids.has(item) and tab.item == item, "it can be chosen")
	check(not tab._ids.any(func(x: String) -> bool: return x.begins_with("bare_") or x.begins_with("etched_")), "the steps on its way cannot")
	tab.free()
