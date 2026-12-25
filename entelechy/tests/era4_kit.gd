extends "res://tests/era3_grid.gd"
## Helpers of era4_check.gd: machines with motors and heaters of their own stand for good in an electronics
## works and are fed over the line from the power station; circuits are laid through the pages of the laboratory.

const LAB_KIND: String = "electronics_workbench"
## Where each machine of the electronics works stands, from its corner. The busbars are in the middle row:
## 400 V, and 230 V behind a transformer of its own for the heaters and for the motors.
const PLACES: Dictionary = {
	"silicon_furnace": Vector2i(9, 2), "crystal_grower": Vector2i(8, 10), "electronics_assembler": Vector2i(10, 12),
	"process_chamber": Vector2i(3, 3), "wafer_furnace": Vector2i(6, 3), "pcb_finisher": Vector2i(3, 9), "reflow_oven": Vector2i(5, 9),
	"wafer_saw": Vector2i(12, 3), "wafer_polisher": Vector2i(14, 3), "die_saw": Vector2i(16, 3), "packaging_press": Vector2i(18, 4), "die_bonder": Vector2i(18, 6), "laminator": Vector2i(18, 8),
	"pcb_printer": Vector2i(12, 9), "pcb_drill": Vector2i(14, 9), "component_placer": Vector2i(16, 10), "board_tester": Vector2i(12, 11), "pattern_projector": Vector2i(14, 11), "chip_tester": Vector2i(19, 10),
	"electronics_workbench": Vector2i(1, 12), "computer": Vector2i(1, 6), "monitoring_station": Vector2i(5, 12)}
const BAR: Vector2i = Vector2i(9, 6) # 400 V
const HOT: Vector2i = Vector2i(5, 6) # 230 V for heaters
const TURN: Vector2i = Vector2i(13, 6) # 230 V for motors


func _from() -> String:
	return "user://era3_phases/9.json"


func _era() -> String:
	return "era4"


func note(what: String) -> void:
	print("ERA4 ", what)


func lab_site() -> Vector2i:
	return _mark("Electronics works")


## Whether a machine stands for good in a works of its own, and is fed by cable.
func _settled(kind: String) -> bool:
	return EraFour.owns(kind)


## Its works and its place there. The next era has works of its own.
func _home_of(kind: String) -> Array:
	return [lab_site(), PLACES[kind]]


## A cell of the electronics works.
func e4(p: Vector2i) -> Vector2i:
	return lab_site() + p


func _find_own() -> void:
	super()
	for c: Vector2i in s.buildings:
		if _settled(s.buildings[c]["kind"]) and BuildingDB.is_station(s.buildings[c]["kind"]):
			yard[s.buildings[c]["kind"]] = c


func desk() -> Vector2i:
	for c: Vector2i in s.buildings:
		if s.buildings[c]["kind"] == LAB_KIND:
			return c
	return Vector2i.MAX


## A machine of this era is made, set on its place in the works and tied to its busbar.
func own(kind: String) -> void:
	if not _settled(kind):
		site = _mark("Foundry works")
		await super(kind)
		return
	site = _home_of(kind)[0]
	var p: Vector2i = _home_of(kind)[1]
	if s.buildings.has(at(p.x, p.y)): # a phase goes on where it was left
		return
	var info: Dictionary = BuildingDB.INFO[kind]
	if int(info.get("base", 0)) > 0:
		var from: Vector2i = p
		var to: Vector2i = p
		for c: Vector2i in info.get("covers", []):
			from = from.min(p + c)
			to = to.max(p + c)
		if not s.structures.has(Vector3i(at(p.x, p.y).x, at(p.x, p.y).y, 0)):
			await cast("concrete_foundation", from.x, from.y, to.x, to.y)
	await make(kind, 1)
	save_ready()
	var cell: Vector2i = await build(kind, p.x, p.y)
	if BuildingDB.is_station(kind):
		yard[kind] = cell
	var el: Dictionary = EraThree.el_of(kind)
	if (el["posts"] as Array).size() == 3:
		await wire(at(BAR.x, BAR.y), cell, "three_core_cable")
	elif float(el.get("from", el["v"])) == 400.0:
		await wire(at(BAR.x, BAR.y), cell, "reinforced_cable")
	else:
		await wire(at(HOT.x, HOT.y) if el["type"] == "draw" or p.x < 9 else at(TURN.x, TURN.y), cell, "reinforced_cable")
	await machines(5.0)
	check("own.%s" % kind, volts(cell) > 0.8 * float(el["v"]) or kind == LAB_KIND, "%.0f V, %s, stage %d" % [volts(cell), why(cell), Quests.tier(s)])
	save_ready()


## Loads a machine of the electronics works and lets it run on current until the work is done.
func process(way: String, runs: int) -> void:
	var r: Dictionary = RecipeDB.RECIPES[way]
	if not _settled(r["at"]):
		var was: Vector2i = site
		site = _mark("Foundry works")
		await super(way, runs)
		site = was
		return
	note(". %s x%d at %d s" % [way, runs, int(machine_seconds)])
	var cell: Vector2i = yard[r["at"]]
	var b: Dictionary = s.buildings[cell]
	for part_: String in r["in"]:
		kept[part_] = int(kept.get(part_, 0)) + int(r["in"][part_]) * runs
	await keep_fire()
	await _drink(cell, r, runs)
	for part_: String in r["in"]:
		kept[part_] = int(kept[part_]) - int(r["in"][part_]) * runs
	await go(w.build.model_position(cell))
	hand("")
	recipe(cell, way)
	var e: Dictionary = s.crusher_entry(cell)
	use(cell, runs)
	var t: float = 0.0
	while Processing.can_work(e) and t < 2400.0:
		await machines(10.0)
		t += 10.0
		if int(t) % 60 == 0:
			await keep_fire()
			if r.has("litres") and float(b.get("water", 0.0)) < float(r["litres"]):
				await _drink(cell, r, runs)
			await go(w.build.model_position(cell))
			hand("")
	if Processing.can_work(e) or (e["out"] as Dictionary).is_empty():
		print("ERA4 stuck on %s after %.0f s: %s, %.0f V, water %.1f, in %s, out %s\n    %s" % [way, t, say(cell), volts(cell), float(b.get("water", 0.0)), e["in"], e["out"], _line_state()])
	for _i in 3: # a click on an empty tray would feed the next run
		if not (e["out"] as Dictionary).is_empty():
			use(cell)


func _drink(cell: Vector2i, r: Dictionary, runs: int) -> void:
	var b: Dictionary = s.buildings[cell]
	while r.has("litres") and float(b.get("water", 0.0)) < float(r["litres"]) * runs and PlantSim.capacity(b, "water") - float(b.get("water", 0.0)) > 9.0:
		var was: float = float(b.get("water", 0.0))
		await pour(cell, 1)
		if float(b.get("water", 0.0)) <= was:
			return


func by_hand(way: String, runs: int) -> void:
	if RecipeDB.RECIPES[way]["at"] == LAB_KIND:
		await go(w.build.model_position(desk()))
	super(way, runs)


## All contacts and engines on the way to the electronics works, and what its busbars carry.
func _line_state() -> String:
	var t: String = super()
	if lab_site() != Vector2i.ZERO:
		for p: Vector2i in [BAR, HOT, TURN, Vector2i(7, 6), Vector2i(11, 6)]:
			if s.buildings.has(e4(p)):
				t += "\n    %s %.0f V %.1f A [%s]" % [s.buildings[e4(p)]["kind"], volts(e4(p)), amps(e4(p)), why(e4(p))]
	return t


# ------------------------------------------------------------------ at the electronics workbench

## Clicks a machine with an empty hand: the laboratory opens on it.
func sit(c: Vector2i) -> LabView:
	await go(w.build.model_position(c))
	hand("")
	use(c)
	if not app.lab.visible or app.lab.cell != c:
		check("lab.opens.%s" % s.buildings[c]["kind"], false, said())
	return app.lab


func rise() -> void:
	app.lab.close()
	w.interaction.set_process(false)
	await frames(2)


## Instruments are made and put up on the shelf of the bench.
func equip(ids: Array) -> void:
	for id: String in ids:
		await make(id, 1)
		await go(w.build.model_position(desk()))
		var why_: String = ElWork.add_tool(s, s.buildings[desk()], id)
		check("bench.%s" % id, why_ == "", why_)
	await frames(2)


## Lays a circuit on the bench, part by part and wire by wire, out of the bag.
func lay(d: Dictionary) -> LabView:
	var b: Dictionary = s.buildings[desk()]
	if b.has("bread"):
		await tidy(20)
		var v_: LabView = await sit(desk())
		v_.bench.side._out()
		await rise()
		if b.has("bread"):
			check("bench.cleared", false, app.lab.bench.note)
	var need: Dictionary = ElWork.on_board(ElWork.plan(d))
	need[d["board"]] = 1
	await have_ready(need)
	let_go(need)
	var v: LabView = await sit(desk())
	v.bench.take_up(d["board"])
	for p: Dictionary in d["parts"]:
		if not v.bench.mount(p.duplicate(true)):
			check("bench.mount.%s" % p["k"], false, v.bench.note)
	for x: Array in d["wires"]:
		v.bench.wire(x[0], x[1])
		if v.bench.note != "":
			check("bench.wire", false, v.bench.note)
	return v


## Current on the board, then the bench tries it against a task.
func prove(id: String, d: Dictionary, looks: Callable = Callable()) -> void:
	var v: LabView = await lay(d)
	if not v.bench.side.lab()["on"]:
		v.bench.side.power()
	await machines(3.0)
	var seen: String = looks.call(v.bench.house()) if looks.is_valid() else ""
	v.bench.side.show_now()
	v.bench.side._proved = id
	v.bench.side.try_it()
	check("bench.%s" % id, int(s.stats.get("bench:" + id, 0)) > 0, "%s %d parts, %d wires. %s" % [v.bench.side._proof.text, d["parts"].size(), d["wires"].size(), seen])
	await rise()


## Volts at a screw of the running bench, screw 0 is plus, 1 minus, then the signals.
func screw(h: ElHouse, n: int) -> float:
	return h.screw(n)


# ------------------------------------------------------------------ housings, controllers, data

## A machine beside another one, with its back to it.
func against(kind: String, cell: Vector2i, target: Vector2i) -> Vector2i:
	await tidy()
	await make(kind, 1)
	await go(w.build.model_position(cell))
	var rot: int = range(4).filter(func(r_: int) -> bool: return BuildingDB.dir_of(r_ + 2) == (target - cell).sign())[0]
	place(kind, cell, rot)
	return cell


## A program is written into a machine at its page. Returns what the page said.
func program(c: Vector2i, text: String) -> String:
	var v: LabView = await sit(c)
	v.program._code.text = text
	v.program.load_it()
	var said_: String = v.program._said.text
	check("program.loaded.%s" % s.buildings[c]["kind"], said_.begins_with("Loaded"), said_)
	await rise()
	return said_


func brain(c: Vector2i) -> Object:
	return w.sim.plant.boards.runs.get(c)


func data_line(a: Vector2i, b: Vector2i) -> void:
	await make("data_cable", Ports.link_length(a, b))
	await go(w.build.model_position(a))
	hand("data_cable")
	use(a)
	use(b)
	hand("")
	var ok: bool = not Ports.link_between(s.buildings, a, b, "data_cable").is_empty()
	check("data.%s_%s" % [s.buildings[a]["kind"], s.buildings[b]["kind"]], ok, "" if ok else said())


## Buckets out of one tank into another.
func bail(from: Vector2i, to: Vector2i, until_: float) -> void:
	for _i in 24:
		if float(s.buildings[from].get("water", 0.0)) <= until_:
			return
		await make("empty_bucket", 1)
		await go(w.build.model_position(from))
		give(from, "empty_bucket")
		if have("filled_bucket") == 0:
			return
		await go(w.build.model_position(to))
		give(to, "filled_bucket")
		give(to, "half_bucket")
		await machines(1.0)
