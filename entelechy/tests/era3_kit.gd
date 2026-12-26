extends "res://tests/era2_check.gd"
## Helpers of era3_check.gd: cables tied post by post, boards wired at the bench, the engine that keeps
## the works in current.

var _growing: bool = false
var _asked: int = 0
const MOTOR_AT: Vector2i = Vector2i(3, 4) # of the works: turns the shaft place where the steam engine stood


func _from() -> String:
	return "user://era2_phases/8.json"


func _era() -> String:
	return "era3"


func note(what: String) -> void:
	print("ERA3 ", what)


func mark(name_: String, cell: Vector2i) -> void:
	(app.map as WorldMap).add_marker(Vector2(cell.x + 0.5, cell.y + 0.5))
	s.markers[-1]["name"] = name_


## A level place as near as possible to another one than the workbench.
func site_near(middle: Vector2i, wide: int, deep: int, name_: String) -> void:
	var was: Variant = bench
	bench = middle
	await go(Vector3(middle.x, 0, middle.y))
	await find_site(wide, deep)
	bench = was
	mark(name_, site)
	note("%s at %s" % [name_, site])


## Slag, gravel and bark fill the yard in time: put a larger crate over a smaller one before there is no room.
func tidy(free: int = 16) -> void:
	var room: int = 0
	for c: Vector2i in stores():
		room += int(BuildingDB.CRATES[s.buildings[c]["kind"]]) - Logistics.crate_total(s.buildings[c])
	if room < 400 and not _growing:
		_growing = true
		var size: Callable = func(c: Vector2i) -> int: return int(BuildingDB.CRATES[s.buildings[c]["kind"]])
		var old: Array = stores().filter(func(c: Vector2i) -> bool: return size.call(c) < 1200)
		old.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return size.call(a) < size.call(b) or size.call(a) == size.call(b) and a.x < b.x)
		if not old.is_empty():
			await make("steel_crate", 1)
			await go(w.build.model_position(old[0]))
			var had: int = Logistics.crate_total(s.buildings[old[0]]) # making the new one may have taken from it
			place("steel_crate", old[0], int(s.buildings[old[0]]["rot"]))
			check("yard.grows", s.buildings[old[0]]["kind"] == "steel_crate" and Logistics.crate_total(s.buildings[old[0]]) == had, "a steel crate over a smaller one, %d of %d pieces kept in it" % [Logistics.crate_total(s.buildings[old[0]]), had])
		else:
			await make("steel_crate", 1)
			var row: Array = range(1, 20).map(func(i: int) -> Vector2i: return stores()[-1] + Vector2i(i, 0)).filter(func(c: Vector2i) -> bool: return w.build.where.machine("steel_crate", c, 0, true)["ok"])
			if check("yard.has_a_place", not row.is_empty(), stores()):
				await go(w.build.model_position(row[0]))
				place("steel_crate", row[0], 0)
				check("yard.gets_another", s.buildings.has(row[0]), "%d crates" % stores().size())
		_growing = false
	await super(free)


## While one machine makes room for another the yard does not grow: a crate made in between would take the place.
func mount(kind: String) -> Vector2i:
	var was: bool = _growing
	_growing = true
	var cell: Vector2i = await super(kind)
	_growing = was
	return cell


## Nor while a machine is made ready and works: it would be taken down for another in the middle of it.
func process(way: String, runs: int) -> void:
	var was: bool = _growing
	_growing = true
	await super(way, runs)
	_growing = was


## A set of things made and held back until they are used.
func have_ready(items: Dictionary) -> void:
	for id: String in items:
		await tidy(10)
		await make(id, int(items[id]))
		kept[id] = int(kept.get(id, 0)) + int(items[id])
		if _asked == 0: # the first list of a phase is the long one
			save_ready()
	_asked += 1


## "3a" plays phase 3 from here.
func save_ready() -> void:
	app.save_game()
	DirAccess.copy_absolute(ProjectSettings.globalize_path(app.save_path), ProjectSettings.globalize_path("user://%s_phases/ready.json" % _era()))


func let_go(items: Dictionary) -> void:
	for id: String in items:
		kept[id] = int(kept[id]) - int(items[id])


## Ties a cable between two machines: chosen posts with [T], a click at each end. Farther apart than the cable may hang: over a pole half way.
func wire(a: Vector2i, b: Vector2i, item: String, way_a: int = 0, way_b: int = 0) -> void:
	if item != "overhead_line" and Ports.link_problem(s.buildings, a, b, item).contains(" m apart"):
		await make("distribution_pole", 1)
		await go(w.build.model_position((a + b) / 2))
		var c: Vector2i = _free_near("distribution_pole", (a + b) / 2)
		place("distribution_pole", c, 0)
		await wire(a, c, item, way_a, 0)
		await wire(c, b, item, 0, way_b)
		return
	await make(item, Ports.link_length(a, b))
	await _tie(a, b, item, way_a, way_b)
	var ok: bool = not Ports.link_between(s.buildings, a, b, item, way_a, way_b).is_empty()
	if not ok:
		check("wire.%s" % item, false, "%s to %s: %s" % [s.buildings[a]["kind"], s.buildings[b]["kind"], said()])


## The same two clicks again take a cable off.
func unwire(a: Vector2i, b: Vector2i, item: String, way_a: int = 0, way_b: int = 0) -> void:
	await make(item, 1)
	await _tie(a, b, item, way_a, way_b)
	if not Ports.link_between(s.buildings, a, b, item, way_a, way_b).is_empty():
		check("unwire.%s" % item, false, said())


func _tie(a: Vector2i, b: Vector2i, item: String, way_a: int, way_b: int) -> void:
	await go(w.build.model_position(a))
	hand(item)
	var u: PlantUse = w.interaction.plant
	u.link_from = null
	for end: Array in [[a, way_a], [b, way_b]]:
		aim(end[0])
		u.circuit.forget()
		for _i in 24:
			if u.circuit.way_on(end[0], item) == end[1]:
				break
			u.configure(end[0])
		w.interaction.primary_press()
	hand("")


func part(c: Vector2i) -> CircuitNet.Part:
	return w.sim.plant.current.by_cell.get(c)


func watts(c: Vector2i) -> float:
	return absf(part(c).watts) if part(c) != null else 0.0


func volts(c: Vector2i) -> float:
	return absf(part(c).volts) if part(c) != null else 0.0


func amps(c: Vector2i) -> float:
	return absf(part(c).amps) if part(c) != null else 0.0


func why(c: Vector2i) -> String:
	return CircuitText.diagnose(w.sim.plant.current, c, s.buildings[c])


## What the test meter in the hand shows at a machine.
func measure(c: Vector2i) -> String:
	await make("multimeter", 1)
	await go(w.build.model_position(c))
	hand("multimeter")
	aim(c)
	var text: String = w.interaction.prompt
	hand("")
	return text


## Turns a machine's setting with [T] until it stands where it should.
func settle(c: Vector2i, want: int) -> void:
	await go(w.build.model_position(c))
	hand("")
	for _i in 8:
		if int(s.buildings[c].get("set", 0)) != want:
			w.interaction.plant.configure(c)
	check("set.%s" % s.buildings[c]["kind"], int(s.buildings[c].get("set", 0)) == want, CircuitText.setting(s.buildings[c]["kind"], s.buildings[c]))


## Mounts and wires components in the close-up of a workstation or cabinet. A part is [kind, x, y].
func wire_board(c: Vector2i, parts: Array, wires: Array) -> BoardView:
	var need: Dictionary = {"control_wire": wires.size()}
	for p: Array in parts:
		need[p[0]] = int(need.get(p[0], 0)) + 1
	await have_ready(need)
	let_go(need)
	await go(w.build.model_position(c))
	hand("")
	use(c)
	var v: BoardView = app.board
	check("board.opens", v.visible and v.cell == c, said())
	for p: Array in parts:
		if not v.mount(p[0], p[1], p[2]):
			check("board.%s" % p[0], false, said())
	for x: Array in wires:
		if not v.wire([x[0], x[1]], [x[2], x[3]]):
			check("board.wire", false, "%s: %s" % [x, said()])
	return v


func shut(v: BoardView) -> void:
	v.close()
	w.interaction.set_process(false)


func on_board(c: Vector2i, i: int) -> CircuitNet.Part:
	return w.sim.plant.current.on_board[c][i]


## Water and coal for the boiler of the generator set.
func keep_fire() -> void:
	for b: Vector2i in [_works(1, 0), _mark("Power station") + Vector2i(1, 0)]:
		if s.buildings.get(b, {}).get("kind", "") != "industrial_boiler":
			continue
		if float(s.buildings[b].get("water", 0.0)) < 45.0:
			await pour(b, 5)
		if Logistics.fuel_count(s.buildings[b]) < 14: # a full one lasts five minutes at full load
			await gather("coal", 15 + int(kept.get("coal", 0)))
			await go(w.build.model_position(b))
			give(b, "coal", 3)


## Every machine that carries current between the engines and the shaft place.
func _line_state() -> String:
	var out_: PackedStringArray = []
	for name_: String in ["Foundry works", "Power station"]:
		for c: Vector2i in s.buildings:
			if (c - _mark(name_)).length() < 14 and _mark(name_) != Vector2i.ZERO and part(c) != null and (part(c).type in [CircuitNet.CONTACT, CircuitNet.ALTERNATOR3, CircuitNet.MOTOR3]):
				out_.append("%s %s %.0f V %.1f A %.0f rpm [%s]" % [s.buildings[c]["kind"], c, volts(c), amps(c), w.sim.rpm_of(c), why(c)])
	return "\n    ".join(out_)


func _works(x: int, z: int) -> Vector2i:
	return _mark("Foundry works") + Vector2i(x, z)


## The shaft place turns on steam until a motor stands there.
func steam_up() -> void:
	if BuildingDB.like(String(s.buildings.get(_works(MOTOR_AT.x, MOTOR_AT.y), {}).get("kind", ""))) == "small_motor":
		await keep_fire()
	else:
		await super()


## Takes machines of the works away again; what they are made of stays in the bag.
func clear(cells: Array) -> void:
	for c: Array in cells:
		await tidy(8)
		if s.buildings.has(at(c[0], c[1])):
			await go(w.build.model_position(at(c[0], c[1])))
			hand("")
			remove(at(c[0], c[1]))
			if s.buildings.has(at(c[0], c[1])):
				check("clear.%s" % s.buildings[at(c[0], c[1])]["kind"], false, said())


## Breaks up a slab that is too weak and casts a stronger one.
func recast(kind: String, ax: int, az: int, bx: int, bz: int) -> void:
	var cells: Array = []
	for z in range(az, bz + 1):
		for x in range(ax, bx + 1):
			cells.append(at(x, z))
	var need: Dictionary = Concrete.needs(kind, cells, 0)
	await have_ready(need) # what stands here may be what turns the mixer
	let_go(need)
	await clear([[ax, az]])
	await make("crowbar", 1) # concrete does not come off by hand
	for z in range(az, bz + 1):
		for x in range(ax, bx + 1):
			if s.structures.has(Vector3i(at(x, z).x, at(x, z).y, 0)):
				await go(w.build.model_position(at(x, z)))
				hand("")
				remove(at(x, z))
	await cast(kind, ax, az, bx, bz)


## Poles from one place to another with the line between them. Returns them in order.
func pole_line(from: Vector2i, to: Vector2i, kind: String = "distribution_pole") -> Array[Vector2i]:
	var out_: Array[Vector2i] = []
	var step: float = 20.0
	var n: int = maxi(ceili(Vector2(from - to).length() / step), 1)
	for i in n + 1:
		var want: Vector2i = Vector2i(Vector2(from).lerp(Vector2(to), float(i) / n).round())
		await make(kind, 1)
		await go(w.build.model_position(want))
		var c: Vector2i = _free_near(kind, want)
		place(kind, c, 0)
		out_.append(c)
		if i > 0:
			await wire(out_[i - 1], c, "overhead_line")
	return out_


## The places where machines take turns stay free.
func _free_near(kind: String, want: Vector2i) -> Vector2i:
	var works: Vector2i = _mark("Foundry works")
	var busy: Array = [works + SHAFT_AT, works + FIRE_AT, works + MOTOR_AT]
	for ring in 6:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				if maxi(absi(x), absi(z)) == ring and busy.all(func(c: Vector2i) -> bool: return c.distance_squared_to(want + Vector2i(x, z)) > 6) and w.build.where.machine(kind, want + Vector2i(x, z), 0, true)["ok"]:
					return want + Vector2i(x, z)
	check("free_near.%s" % kind, false, want)
	return want
