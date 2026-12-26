extends "res://tests/era4_control.gd"
## Helpers of era5_check.gd: three more works (materials, a control hall, a boiler hall), the pages of the design desk,
## orders of boards, and devices tied to the screws of a board by the names of its signals.
##   DRY=1 in the environment gives every thing instead of making it. That is for trying the script out only: it says
##   so in its log, and a run like that proves nothing.

const MATERIALS: String = "Materials works"
const HALL: String = "Control hall"
const BOILERS: String = "Boiler hall"
## Where the machines of the materials works stand. Its busbars are where those of the electronics works are.
const PLACES_5: Dictionary = {
	"polymer_processor": Vector2i(4, 3), "resin_reactor": Vector2i(6, 3), "curing_chamber": Vector2i(8, 3), "solder_station": Vector2i(2, 6), "fibre_loom": Vector2i(13, 3),
	"foil_mill": Vector2i(16, 7), "composite_press": Vector2i(6, 10), "industrial_electronics_assembler": Vector2i(12, 10), "design_desk": Vector2i(2, 10)}
const FEEDER: Vector2i = Vector2i(14, 10)
const SHELF: Vector2i = Vector2i(10, 10) # the crate finished boards go into

## With which settings the control boards are made here.
const SETTINGS: Dictionary = {"BP-024": {}, "BP-025": {"flow": 1}, "BP-026": {}, "BP-027": {"off": 4, "on": 5, "fan": 7}, "BP-028": {"wait": 1}, "BP-022": {}, "BP-029": {"rest": 1}, "BP-030": {"target": 15}}

var dry: bool = OS.get_environment("DRY") == "1"


func _from() -> String:
	return "user://era4_phases/9.json"


func _era() -> String:
	return "era5"


func note(what: String) -> void:
	print("DRY " if dry else "", "ERA5 ", what)


func _settled(kind: String) -> bool:
	return EraFour.owns(kind) or EraFive.owns(kind)


func _home_of(kind: String) -> Array:
	return [_mark(MATERIALS), PLACES_5[kind]] if PLACES_5.has(kind) else super(kind)


## A cell of the materials works, of the control hall, of the boiler hall.
func e5(p: Vector2i) -> Vector2i:
	return _mark(MATERIALS) + p


func ch(x: int, z: int) -> Vector2i:
	return _mark(HALL) + Vector2i(x, z)


func bh(x: int, z: int) -> Vector2i:
	return _mark(BOILERS) + Vector2i(x, z)


func make(id: String, n: int) -> bool:
	if not dry:
		return await super(id, n)
	await tidy(8)
	var short: int = n - have(id) + int(kept.get(id, 0))
	if short > 0:
		s.inventory.add(id, short)
	return have(id) >= n or check("make.%s" % id, false, "the bag is full")


func stage_done(n: int) -> void:
	await machines(1.0)
	if dry:
		for g: Dictionary in Quests.goals_of(s, n, w.sim):
			if not g["done"] and int(g["have"]) < int(g["need"]):
				note("stage %d still lacks: %s, %d of %d" % [n, g["text"], g["have"], g["need"]])
			s.goals[g["key"]] = true
		return
	await super(n)


func process(way: String, runs: int) -> void:
	if RecipeDB.RECIPES[way]["at"] == "industrial_electronics_assembler":
		await order(RecipeDB.product(way), runs)
		return
	var id: String = RecipeDB.product(way)
	var had: int = have(id)
	await super(way, runs)
	if have(id) == had and yard.has(RecipeDB.RECIPES[way]["at"]): # an arm beside the machine was faster
		await machines(10.0)
		for c: Vector2i in s.buildings.keys():
			if BuildingDB.is_crate(s.buildings[c]["kind"]) and (c - (yard[RecipeDB.RECIPES[way]["at"]] as Vector2i)).length() < 4.0 and int(Logistics.crate_items(s.buildings[c]).get(id, 0)) > 0:
				await go(w.build.model_position(c))
				stock(c, id, -int(Logistics.crate_items(s.buildings[c])[id]))


# ------------------------------------------------------------------ the design desk

func desk5() -> Vector2i:
	return e5(PLACES_5["design_desk"])


## A drawing of one's own: every input, output and part is set down, every pin led to its net. Returns its id.
func draw(name_: String, text: String, tests: Array) -> String:
	var r: Dictionary = SheetText.read(text.strip_edges())
	if not check("draw.%s_readable" % name_, r["why"] == "", r["why"]):
		return ""
	var v: LabView = await sit(desk5())
	v.show_page("Blueprints")
	v.designs.begin()
	var p: SheetPage = v.sheet
	Designs.rename(s, p.id, name_)
	for q: Dictionary in r["sheet"]["ports"]:
		var i: int = p.edit.add_port(q["d"], q["x"], q["y"])
		var why_: String = p.edit.rename(p.edit.s()["ports"][i]["n"], q["n"])
		if why_ != "":
			check("draw.port_%s" % q["n"], false, why_)
		p.edit.set_port(i, "s", q["s"])
	for x: Dictionary in r["sheet"]["parts"]:
		var bare: Dictionary = x.duplicate(true)
		bare["n"] = {}
		var i: int = p.edit.add(bare)
		for pin: String in x["n"]:
			p.edit.hang([i, pin], x["n"][pin])
	p.edit.arrange()
	v.show_page("Tests")
	for t: Dictionary in tests:
		v.tests.add_test(t["t"])
		v.tests._set_test("n", t["n"])
		v.tests._set_test("x", t["x"])
	return p.id


## Rules and tests of a drawing, as its page finds them.
func examine(id: String) -> Dictionary:
	var v: LabView = app.lab
	v.sheet.id = id
	v.show_page("Tests")
	v.tests.examine()
	for _i in 4000:
		if v.tests._todo.is_empty():
			break
		await process_frame
	return v.tests.found


## Tests a drawing and closes it. The number of its revision, 0 when it failed.
func close(id: String) -> int:
	var found: Dictionary = await examine(id)
	var n: int = 0
	if found["ok"]:
		app.lab.tests.close_revision()
		n = SheetDesigns.last(s.designs[id]).get("n", 0)
	check("proved.%s" % s.designs[id]["name"], n > 0, "revision %d, %s%s" % [n, ", ".join((found["tests"] as Array).map(func(t: Dictionary) -> String: return "%s: %s" % [t["n"], "%d rows good" % int(t["rows"]) if t["ok"] else String(t["why"])])),
		"" if found["ok"] else " rules %s" % str(found["rules"]).left(300)])
	return n


## A copy of an official blueprint with its settings, tested and closed. Returns its id.
func copy_of(official: String, v_: Dictionary = {}) -> String:
	var v: LabView = await sit(desk5())
	v.show_page("Blueprints")
	v.designs.open(official)
	for k: String in v_:
		for _i in 40:
			if int(v.designs.values[k]) == int(v_[k]):
				break
			v.designs.set_value(k, 1 if int(v.designs.values[k]) < int(v_[k]) else -1)
	v.designs.copy()
	var id: String = v.sheet.id
	if not check("copy.%s" % official, v.page == "Circuit drawings" and s.designs.has(id), v.designs.note):
		return ""
	return id


## The newest revision of a drawing on a board: laid out, compared with the drawing, tested on its copper, released.
func board_of(id: String) -> String:
	var v: LabView = await sit(desk5())
	v.show_page("Blueprints")
	v.designs.open(id)
	v.designs.board()
	if not check("board.%s_begun" % s.designs[id]["name"], v.page == "Circuit boards", v.designs.note):
		return ""
	v.boards.all_of_it()
	return _finish(id)


func _finish(id: String) -> String:
	var v: LabView = app.lab
	var b: String = v.boards.id
	v.boards.release()
	var other: PackedStringArray = SheetDesigns.compare_board(s, b)
	var bad: Array = SheetDesigns.test_board(s, b).filter(func(t: Dictionary) -> bool: return not t["ok"])
	check("board.%s" % s.designs[id]["name"], s.designs[b].get("ok", false) and other.is_empty() and bad.is_empty(), "%s; %d parts on %d by %d steps, %d differences from the drawing, %d tests failed on the copper" % [
		v.boards.note, s.designs[b]["pcb"]["parts"].size(), s.designs[b]["pcb"]["w"], s.designs[b]["pcb"]["h"], other.size(), bad.size()])
	return "board_" + b


## A control board of the book: copied, tested, laid out. Returns its item.
func control(official: String, v_: Dictionary = {}) -> String:
	var id: String = await copy_of(official, v_)
	if await close(id) == 0:
		return ""
	var item: String = await board_of(id)
	await rise()
	return item


## What one board of this kind needs in the industrial electronics assembler, so many times.
func parts_for(item: String, n: int) -> Dictionary:
	var out_: Dictionary = {}
	var r: Dictionary = RecipeDB.RECIPES["make_" + Designs.id_of(item)]["in"]
	for id: String in r:
		out_[id] = int(r[id]) * n
	return out_


## Lays parts into the feeder of the assembler, orders boards at its page and waits until they lie on the shelf.
func order(item: String, n: int) -> void:
	var tool: Vector2i = e5(PLACES_5["industrial_electronics_assembler"])
	var need: Dictionary = parts_for(item, n)
	await have_ready(need)
	let_go(need)
	await go(w.build.model_position(e5(FEEDER)))
	for id: String in need:
		stock(e5(FEEDER), id, need[id])
	var had: int = int(Logistics.crate_items(s.buildings[e5(SHELF)]).get(item, 0))
	put_order(tool, item, n)
	var e: Dictionary = s.crusher_entry(tool)
	await keep_fire()
	var t: float = 0.0
	while t < 240.0 * n and int(Logistics.crate_items(s.buildings[e5(SHELF)]).get(item, 0)) < had + n:
		t += await until(60.0, func() -> bool: return int(Logistics.crate_items(s.buildings[e5(SHELF)]).get(item, 0)) >= had + n)
		await keep_fire()
	var made: int = int(Logistics.crate_items(s.buildings[e5(SHELF)]).get(item, 0)) - had
	check("order.%s" % Designs.title(item), made == n and int(e["left"]) == 0, "%d of %d lie in the crate behind the assembler after %.0f s, nobody touched them; %s" % [made, n, t, why(tool)])
	await go(w.build.model_position(e5(SHELF)))
	stock(e5(SHELF), item, -made)


func put_order(tool: Vector2i, item: String, n: int) -> void:
	app.hud.close_panels()
	app.hud.open_machine(tool)
	var box: OrderBox = app.hud.inventory_panel().pages["Machine"].find_children("*", "OrderBox", true, false)[0]
	box.recipe = "make_" + Designs.id_of(item)
	box.many = n
	box.add()
	app.hud.close_panels()
	w.interaction.set_process(false)


## Like until(), for what lasts only a moment.
func catch_it(most: float, done: Callable) -> bool:
	var t: float = 0.0
	while t < most and not done.call():
		await machines(0.25)
		t += 0.25
	return done.call()


## The machines that draw most, for the report.
func eaters(n: int = 12) -> String:
	var all: Array = s.buildings.keys().filter(func(c: Vector2i) -> bool: return part(c) != null and watts(c) > 20.0)
	all.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return watts(a) > watts(b))
	return ", ".join(all.slice(0, n).map(func(c: Vector2i) -> String: return "%s %.0f W" % [kind_at(c), watts(c)]))


# ------------------------------------------------------------------ halls

## Current for a new hall: 400 V from a busbar of an older one, 230 V behind a transformer. Bars: [400 V, 230 V, 230 V ...]
func hall(from: Vector2i, bars: Array, trafo: Vector2i) -> void:
	if s.buildings.has(at(bars[0].x, bars[0].y)):
		return
	var need: Dictionary = {"busbar": bars.size(), "lighting_transformer": 1}
	await have_ready(need)
	let_go(need)
	for p: Vector2i in bars:
		await build("busbar", p.x, p.y)
	var t: Vector2i = await build("lighting_transformer", trafo.x, trafo.y)
	await wire(at(bars[0].x, bars[0].y), t, "reinforced_cable")
	await wire(t, at(bars[1].x, bars[1].y), "reinforced_cable", 1, 0)
	for i in range(2, bars.size()):
		await wire(at(bars[i - 1].x, bars[i - 1].y), at(bars[i].x, bars[i].y), "reinforced_cable")
	var poles: Array[Vector2i] = await pole_line(from + Vector2i(0, 3), at(bars[0].x, bars[0].y - 2))
	await wire(from, poles[0], "overhead_line")
	await wire(poles[-1], at(bars[0].x, bars[0].y), "overhead_line")
	await machines(5.0)
	check("hall.current", volts(t) > 320.0, "%.0f V at the transformer of the hall; %s" % [volts(t), why(t)])
	save_ready()


## 24 V for housings, from a busbar for 230 V.
func low(bar: Vector2i, x: int, z: int) -> Vector2i:
	var t: Vector2i = await build("control_transformer", x, z)
	await wire(bar, t, "insulated_cable")
	return t


# ------------------------------------------------------------------ devices on the screws of a board

func way_named(kind: String, cores: int, name_: String) -> int:
	var n: int = EraThree.ways_of(kind, cores).find_custom(func(x: Array) -> bool: return x[0] == name_)
	if n < 0:
		check("way.%s.%s" % [kind, name_], false, str(EraThree.ways_of(kind, cores)).left(300))
	return maxi(n, 0)


func kind_at(c: Vector2i) -> String:
	return s.buildings[c]["kind"]


func lead(a: Vector2i, post_a: String, b: Vector2i, post_b: String) -> void:
	await wire(a, b, "control_wire", way_named(kind_at(a), 1, post_a), way_named(kind_at(b), 1, post_b))


## Plus and minus of a housing for a device that lives on them.
func feed_from(h: Vector2i, c: Vector2i) -> void:
	await wire(h, c, "insulated_cable", way_named(kind_at(h), 2, "+ and -"), way_named(kind_at(c), 2, "+ and -"))


## The number of the screw a signal of a blueprint has, made with the settings of this works.
func screw_of(official: String, signal_: String) -> String:
	for q: Dictionary in Modules.sheet_of(official, 0, BlueprintBook.values(official, SETTINGS.get(official, {})))["ports"]:
		if q["n"] == signal_:
			return str(q["s"])
	check("screw.%s.%s" % [official, signal_], false)
	return "1"


## A housing on 24 V with a board in it.
func housing(t: Vector2i, x: int, z: int, item: String) -> Vector2i:
	var h: Vector2i = await build("electronics_housing", x, z)
	await wire(t, h, "insulated_cable", 1, 0)
	await install(h, item)
	return h


func install(h: Vector2i, item: String) -> void:
	await make(item, 1)
	var v: LabView = await sit(h)
	v.bench.take_up(item)
	check("installed.%s" % Designs.title(item), s.buildings[h].get("made", "") == item, v.bench.note)
	await rise()


## A panel whose keys lead to signals of a board and whose lamps show others.
func panel(h: Vector2i, x: int, z: int, official: String, keys: Array, lamps: Array = []) -> Vector2i:
	var k: Vector2i = await build("operator_panel", x, z)
	await feed_from(h, k)
	for i in keys.size():
		await lead(k, "KEY%d" % (i + 1), h, screw_of(official, keys[i]))
	for i in lamps.size():
		await lead(h, screw_of(official, lamps[i]), k, "LAMP%d" % (i + 1))
	return k


func press_key(k: Vector2i, key: int) -> void:
	var v: LabView = await sit(k)
	v.device.press(key - 1)
	await rise()


func lit(k: Vector2i, lamp: int) -> bool:
	return int(s.buildings[k].get("lit", 0)) >> (lamp - 1) & 1 == 1


## A sensor against a machine, felt at a signal of a board.
func sense(kind: String, cell: Vector2i, m: Vector2i, h: Vector2i, official: String, signal_: String) -> Vector2i:
	var c: Vector2i = await against(kind, cell, m)
	await wire(c, h, "sensor_cable", 0, way_named(kind_at(h), 3, "sensor at %s" % screw_of(official, signal_)))
	return c


## 230 V over contact K n of a housing to a machine.
func over(bar: Vector2i, h: Vector2i, n: int, m: Vector2i) -> void:
	var k: int = way_named(kind_at(h), 1, "K%d" % n)
	await wire(bar, h, "control_wire", 0, k)
	await wire(h, m, "control_wire", k + 1, 0)
	await wire(bar, m, "control_wire", 1, 1)


func closed(h: Vector2i, n: int) -> bool:
	return int(s.buildings[h].get("rel", 0)) >> (n - 1) & 1 == 1


func litres(c: Vector2i) -> float:
	return float(s.buildings[c].get("water", 0.0))


## Volts at the screws of a housing, for the report.
func screws(h: Vector2i) -> String:
	var r: ElHouse = brain_of(h)
	return "nothing runs" if r == null else " ".join(range(1, 13).map(func(n: int) -> String: return "%d:%.1f" % [n, r.screw(1 + n)]))


func brain_of(h: Vector2i) -> ElHouse:
	return w.sim.plant.boards.runs.get(h) as ElHouse
