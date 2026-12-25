extends "res://tests/era5_kit.gd"
## Era V in survival, from the world era4_control.gd left behind. Same rules: every piece is dug, processed, cast and
## crafted; drawings, tests, boards and orders go through the pages a player uses. Nothing is given.
##   godot --path <game> -s res://tests/era5_check.gd -- <dir> [first phase] [last phase]
## One phase for each stage of the era. Phases 6 to 9 are in era5_control.gd.

const NAND: String = """
in A@1 B@2
out Y@3
pmos A Y +
pmos B Y +
nmos A Y m
nmos B m -
r:1M A -
r:1M B -"""
const NOT: String = """
in A@1
out Y@2
{nand} A A Y"""
const AND: String = """
in A@1 B@2
out Y@3
{nand} A B x
{not} x Y"""
const OR: String = """
in A@1 B@2
out Y@3
{not} A a
{not} B b
{nand} a b Y"""
const XOR: String = """
in A@1 B@2
out Y@3
{nand} A B m
{nand} A m p
{nand} B m q
{nand} p q Y"""
const HALF: String = """
in A@1 B@2
out SUM@3 CARRY@4
{xor} A B SUM
{and} A B CARRY"""
const FULL: String = """
in A@1 B@2 CARRY_IN@3
out SUM@4 CARRY_OUT@5
{half} A B x g
{half} x CARRY_IN SUM p
{or} g p CARRY_OUT"""
## Two switches and one lamp: either of them turns it over. The chip has four XOR, the board asks for one.
const STAIR: String = """
in UP@1 DOWN@2
out LIT@3
r:100k UP -
r:100k DOWN -
xor UP DOWN LIT
relay_board LIT"""
const STAIR_TEST: Array = [{"n": "Either switch", "t": "table", "x": "LIT = UP ^ DOWN", "v": 10.0}, {"n": "The relay follows", "t": "steps", "x": "UP=1 DOWN=0 wait=0.2 K1?1 DOWN=1 wait=0.2 K1?0 UP=0 wait=0.2 K1?1", "v": 10.0}]


## Names of the player's own modules in a text: {nand} becomes the newest revision of that drawing.
func with_own(text: String) -> String:
	var out_: String = text
	for id: String in s.designs:
		var d: Dictionary = s.designs[id]
		if d["kind"] == "sheet" and String(d["name"]).begins_with("My "):
			out_ = out_.replace("{%s}" % String(d["name"]).trim_prefix("My ").to_lower(), "%s!%d" % [id, int(SheetDesigns.last(d).get("n", 0))])
	return out_


func named(name_: String) -> String:
	for id: String in s.designs:
		if s.designs[id]["name"] == name_:
			return id
	return ""


func own_gate(name_: String, text: String, asks: String) -> void:
	if named("My " + name_) != "": # a phase goes on where it was left
		return
	var id: String = await draw("My " + name_, with_own(text), [{"n": "Truth table", "t": "table", "x": asks, "v": 10.0}])
	await close(id)
	await rise()


# ------------------------------------------------------------------ 1: materials

func _phase_1() -> void:
	if dry:
		for t in range(Quests.tier(s), 36):
			for g: Dictionary in Quests.goals_of(s, t, w.sim):
				s.goals[g["key"]] = true
	check("era4.done", Quests.tier(s) == 36, HudText.quest_text(s, w.sim))
	await keep_fire()
	if _mark(MATERIALS) == Vector2i.ZERO:
		await site_near(lab_site() + Vector2i(11, 7), 22, 14, MATERIALS)
	site = _mark(MATERIALS)
	if not s.buildings.has(at(BAR.x, BAR.y)):
		await _supply(e4(BAR) - Vector2i(10, 2))
	for kind: String in ["polymer_processor", "resin_reactor", "curing_chamber", "fibre_loom", "foil_mill", "composite_press", "solder_station"]:
		await own(kind)
	for x: Array in [["polymer_pellets", 12], ["glass_cloth", 6], ["substrate_resin", 4], ["fine_copper_foil", 12], ["solder_alloy", 6], ["protective_coating", 6]]:
		await make(x[0], x[1])
		check("material.%s" % x[0], have(x[0]) >= x[1], "%d, %.0f s of machine time so far" % [have(x[0]), machine_seconds])
	await make("clad_paper_board", 2)
	await make("clad_reinforced_board", 2)
	check("boards.of_a_new_kind", have("clad_paper_board") >= 2 and have("clad_reinforced_board") >= 2, "pressed from my own cloth, resin and foil")
	await make("solder_wire", 16)
	await make("solder_paste", 18)
	await _foil_line()
	await stage_done(36)


## Copper strip out of a crate through the foil mill into another one, without a hand on it.
func _foil_line() -> void:
	var mill: Vector2i = e5(PLACES_5["foil_mill"])
	var need: Dictionary = {"crate": 2, "electric_inserter": 2}
	await have_ready(need)
	let_go(need)
	var from: Vector2i = await build("crate", 14, 7)
	var arms: Array[Vector2i] = [await build("electric_inserter", 15, 7, 2), await build("electric_inserter", 18, 7, 2)]
	var to: Vector2i = await build("crate", 19, 7)
	for c: Vector2i in arms:
		await short_arm(c)
		await wire(e5(TURN), c, "reinforced_cable")
	await make("copper_strip", 6)
	await go(w.build.model_position(mill))
	hand("")
	recipe(mill, "fine_copper_foil")
	await go(w.build.model_position(from))
	stock(from, "copper_strip", 6)
	var took: float = await until(900.0, func() -> bool: return int(Logistics.crate_items(s.buildings[to]).get("fine_copper_foil", 0)) >= 30)
	var n: int = int(Logistics.crate_items(s.buildings[to]).get("fine_copper_foil", 0))
	check("line.of_foil", n >= 30, "%d pieces of foil in %.0f s, from crate to crate; %s" % [n, took, why(mill)])
	stock(to, "fine_copper_foil", -n)


## An arm that reaches one cell, as a player sets it.
func short_arm(c: Vector2i) -> void:
	hand("")
	await go(w.build.model_position(c))
	if int(s.buildings[c].get("reach", 2)) != 1:
		w.interaction.plant.configure(c)


# ------------------------------------------------------------------ 2: everything from one gate

func _phase_2() -> void:
	for x: String in ["pmos_transistor", "nmos_transistor"]:
		await make(x, 2)
		check("transistors.%s" % x, have(x) >= 2, "%d" % have(x))
	# on the bench first: two and two of them, and the four rows measured
	var v: LabView = await lay(ElExamples.build([["pmos_transistor", 0, "1 3 +"], ["pmos_transistor", 0, "2 3 +"], ["nmos_transistor", 0, "1 3 m"], ["nmos_transistor", 0, "2 m -"], ["carbon_resistor", 14, "1 -"], ["carbon_resistor", 14, "2 -"]], "breadboard"))
	if not v.bench.side.lab()["on"]:
		v.bench.side.power()
	var rows: Array = []
	for n in 4:
		var all: Array = (v.bench.side.lab()["in"] as Array).duplicate()
		all[0] = [ElHouse.LOWER, ElHouse.UPPER][n & 1]
		all[1] = [ElHouse.LOWER, ElHouse.UPPER][n >> 1]
		v.bench.side.set_lab("in", all)
		await machines(1.0)
		rows.append(screw(v.bench.house(), 4))
	check("nand.on_the_bench", rows[0] > 7.0 and rows[1] > 7.0 and rows[2] > 7.0 and rows[3] < 1.0, "Y for 00, 10, 01, 11: %s V" % [rows.map(func(x: float) -> String: return "%.2f" % x)])
	await rise()
	await own("design_desk")
	await own_gate("NAND", NAND, "Y = !(A & B)")
	await own_gate("NOT", NOT, "Y = !A")
	await own_gate("AND", AND, "Y = A & B")
	await own_gate("OR", OR, "Y = A | B")
	await own_gate("XOR", XOR, "Y = A ^ B")
	await stage_done(37)


# ------------------------------------------------------------------ 3: drawing, finding the fault, building on it

func _phase_3() -> void:
	await own_gate("HALF", HALF, "SUM = A ^ B; CARRY = A & B")
	await own_gate("FULL", FULL, "SUM = A ^ B ^ CARRY_IN; CARRY_OUT = A & B | CARRY_IN & (A | B)")
	var full: Dictionary = s.designs[named("My FULL")]
	check("composite.saved", not SheetDesigns.last(full).is_empty() and SheetFlat.of(full["sheet"])["parts"].size() > 40, "a full adder of my own half adders: %d transistors and resistors in it" % SheetFlat.of(full["sheet"])["parts"].size())
	# a design of my own, with a mistake in it: both legs of the gate hang on the same switch
	var id: String = await draw("Stair light", STAIR.replace("xor UP DOWN", "xor UP UP"), STAIR_TEST)
	check("draft.saved", s.designs.has(id) and (s.designs[id]["revs"] as Array).is_empty(), "a draft without a revision")
	var found: Dictionary = await examine(id)
	app.lab.tests.close_revision()
	check("fault.found", not found["ok"] and SheetDesigns.last(s.designs[id]).is_empty(), "the tests say: %s; and it is not closed: %s" % ["; ".join((found["tests"] as Array).filter(func(t: Dictionary) -> bool: return not t["ok"]).map(func(t: Dictionary) -> String: return String(t["why"]))).left(200), app.lab.tests.note])
	app.lab.show_page("Circuit drawings")
	var p: SheetPage = app.lab.sheet
	var gate: int = (p.edit.s()["parts"] as Array).find_custom(func(x: Dictionary) -> bool: return x["k"] == "g:xor")
	p.edit.hang([gate, "B"], "DOWN")
	check("fault.repaired", await close(id) == 1, "one wire hung elsewhere")
	await rise()
	# an official one, copied and made to do more
	var copy: String = await copy_of("BP-006")
	p = app.lab.sheet
	Designs.rename(s, copy, "Half adder that compares")
	var port: int = p.edit.add_port("out", 40, 20)
	p.edit.rename(p.edit.s()["ports"][port]["n"], "EQUAL")
	var inv: int = p.edit.add(SheetEdit.fresh("g:not"))
	p.edit.hang([inv, "A"], "SUM")
	p.edit.hang([inv, "Y"], "EQUAL")
	p.edit.arrange()
	app.lab.show_page("Tests")
	app.lab.tests.add_test("table")
	app.lab.tests._set_test("n", "Equal")
	app.lab.tests._set_test("x", "EQUAL = !(A ^ B)")
	check("copy.changed", await close(copy) == 1 and Modules.sheet_of("BP-006", 0, {})["ports"].size() == 4, "one output more; the blueprint in the book is as it was")
	await rise()
	await stage_done(38)


# ------------------------------------------------------------------ 4: from the drawing to a shelf full of boards

func _phase_4() -> void:
	var id: String = named("Stair light")
	var v: LabView = await sit(desk5())
	v.show_page("Blueprints")
	v.designs.open(id)
	v.designs.board()
	check("pcb.from_the_drawing", v.page == "Circuit boards" and not v.boards.fixed(), v.designs.note)
	v.boards.arrange()
	v.boards.route()
	var good: int = Pcb.check(v.boards.d()).size()
	# one part pushed onto another: the rules say so, and it is laid again
	var place: Array = (v.boards.d()["place"] as Array).duplicate(true)
	v.boards.d()["place"][0] = place[1].duplicate()
	v.boards._done()
	var bad: PackedStringArray = Pcb.check(v.boards.d())
	v.boards.release()
	check("pcb.violation", good == 0 and not bad.is_empty() and not s.designs[v.boards.id].get("ok", false), "%d faults, and it is not released: %s" % [bad.size(), "; ".join(bad).left(200)])
	check("pcb.put_back", v.boards.put(0, place[0]), "the part is moved to where it was")
	v.boards.route()
	var item: String = _finish(id)
	check("pcb.bill", true, "%s" % parts_for(item, 1))
	await rise()
	# the first one through the machines of the electronics works
	await make(item, 1)
	check("pcb.first", have(item) >= 1, "made, inspected and tested by the machines of the last era")
	await own("industrial_electronics_assembler")
	var tool: Vector2i = e5(PLACES_5["industrial_electronics_assembler"])
	var need: Dictionary = {"component_feeder": 1, "crate": 1, "electric_inserter": 1}
	await have_ready(need)
	let_go(need)
	await build("component_feeder", FEEDER.x, FEEDER.y)
	await build("crate", SHELF.x, SHELF.y)
	var arm: Vector2i = await build("electric_inserter", 11, 10, 0)
	await short_arm(arm)
	await wire(e5(HOT), arm, "reinforced_cable")
	await order(item, 5)
	check("orders.done", int(s.stats.get("orders_done", 0)) >= 1, "%d boards from the feeder to the shelf; %s" % [int(s.stats.get("order_boards", 0)), why(tool)])
	# a second revision: a third switch turns the whole light off
	v = await sit(desk5())
	v.sheet.id = id
	v.show_page("Circuit drawings")
	var p: SheetPage = v.sheet
	var port: int = p.edit.add_port("in", 2, 30)
	p.edit.rename(p.edit.s()["ports"][port]["n"], "MAIN")
	var gate: int = (p.edit.s()["parts"] as Array).find_custom(func(x: Dictionary) -> bool: return x["k"] == "g:xor")
	p.edit.hang([gate, "Y"], "ODD")
	var also: int = p.edit.add(SheetEdit.fresh("g:and"))
	for x: Array in [["A", "ODD"], ["B", "MAIN"], ["Y", "LIT"]]:
		p.edit.hang([also, x[0]], x[1])
	var pull: int = p.edit.add(s.designs[id]["sheet"]["parts"][(p.edit.s()["parts"] as Array).find_custom(func(x: Dictionary) -> bool: return x["k"] == "carbon_resistor")].duplicate(true))
	p.edit.hang([pull, "1"], "MAIN")
	p.edit.hang([pull, "2"], "-")
	p.edit.arrange()
	v.show_page("Tests")
	for i in 2:
		v.tests.chosen = i
		v.tests._set_test("x", ["LIT = (UP ^ DOWN) & MAIN", "MAIN=1 UP=1 DOWN=0 wait=0.2 K1?1 DOWN=1 wait=0.2 K1?0 UP=0 wait=0.2 K1?1 MAIN=0 wait=0.2 K1?0"][i])
	check("revision.second", await close(id) == 2 and (s.designs[id]["revs"] as Array).size() == 2, "the first one stays as it was")
	var second: String = await board_of(id)
	await rise()
	await order(second, 4)
	await _stairs(second)
	await stage_done(39)


## The control hall begins with a light and three switches.
func _stairs(item: String) -> void:
	if _mark(HALL) == Vector2i.ZERO:
		await site_near(_mark(MATERIALS) + Vector2i(11, 7), 22, 14, HALL)
	site = _mark(HALL)
	await hall(e5(BAR), [Vector2i(1, 2), Vector2i(5, 2), Vector2i(16, 2), Vector2i(6, 13)], Vector2i(3, 1))
	var t: Vector2i = await low(ch(5, 2), 7, 2)
	var h: Vector2i = await housing(t, 8, 1, item)
	var lamp: Vector2i = await build("factory_lamp", 9, 3)
	await over(ch(5, 2), h, 1, lamp)
	var switches: Array[Vector2i] = []
	for i in 3:
		var c: Vector2i = await build("knife_switch", 10 + i, 1)
		switches.append(c)
		await wire(h, c, "insulated_cable", way_named(kind_at(h), 2, "+ and -"), 0)
		await wire(c, h, "control_wire", way_named(kind_at(c), 1, load_post(c)), way_named(kind_at(h), 1, str([1, 2, 4][i])))
	var seen: Array = []
	for x: Array in [[0, 0, 1], [1, 0, 1], [1, 1, 1], [0, 1, 1], [0, 1, 0]]:
		for i in 3:
			if s.buildings[switches[i]].get("on", false) != (x[i] == 1): # a new one stands open
				await go(w.build.model_position(switches[i]))
				hand("")
				use(switches[i])
		await machines(2.0)
		seen.append(watts(lamp) > 20.0)
	check("board.works_in_the_hall", seen == [false, true, false, true, false], "the lamp for 00, 10, 11, 01 and with the main switch off: %s; %s" % [seen, screws(h)])


## The post of a knife switch behind its blade that carries plus.
func load_post(c: Vector2i) -> String:
	return String(EraThree.el_of(kind_at(c))["posts"][2])


# ------------------------------------------------------------------ 5: circuits that remember

func _phase_5() -> void:
	for x: Array in [["BP-008", {}], ["BP-011", {}], ["BP-013", {}], ["BP-014", {}], ["BP-015", {}], ["BP-016", {}]]:
		var id: String = await copy_of(x[0], x[1])
		await close(id)
		await rise()
	await stage_done(40)
