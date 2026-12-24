extends "res://tests/era2_check.gd"
## Helpers of era3_check.gd: cables tied post by post, boards wired at the bench, the engine that keeps
## the works in current.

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


## A set of things made and held back until they are used.
func have_ready(items: Dictionary) -> void:
	for id: String in items:
		await tidy(10)
		await make(id, int(items[id]))
		kept[id] = int(kept.get(id, 0)) + int(items[id])


func let_go(items: Dictionary) -> void:
	for id: String in items:
		kept[id] = int(kept[id]) - int(items[id])


## Ties a cable between two machines: chosen posts with [T], a click at each end.
func wire(a: Vector2i, b: Vector2i, item: String, way_a: int = 0, way_b: int = 0) -> void:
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
		for _i in 14:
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
	var b: Vector2i = _works(1, 0)
	if float(s.buildings[b].get("water", 0.0)) < 45.0:
		await pour(b, 5)
	if Logistics.fuel_count(s.buildings[b]) < 8:
		await gather("coal", 15 + int(kept.get("coal", 0)))
		await go(w.build.model_position(b))
		give(b, "coal", 3)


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


func _free_near(kind: String, want: Vector2i) -> Vector2i:
	for ring in 6:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				if maxi(absi(x), absi(z)) == ring and w.build.where.machine(kind, want + Vector2i(x, z), 0, true)["ok"]:
					return want + Vector2i(x, z)
	check("free_near.%s" % kind, false, want)
	return want
