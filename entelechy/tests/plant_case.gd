extends TestCase
## A small world with machines, for the tests of Era 1.5.

const SAVE: String = "user://test_steam/world.json"
var cm: ChunkManager = null
var bm: BuildManager = null
var sim: MechSim = null
var s: GameSession = null


func before_each() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))


func after_each() -> void:
	_drop()
	SaveManager.delete_all(SAVE)


func _drop() -> void:
	for n: Variant in [sim, bm, cm]:
		if n != null:
			n.free()
	sim = null
	bm = null
	cm = null


func _world(session: GameSession, clear: bool = true) -> void:
	_drop()
	s = session
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(s.make_gen(), s.depleted, 1)
	cm.load_all_around(Vector3.ZERO)
	if clear:
		for c: Vector2i in cm.chunks:
			cm.get_chunk(c).resources.clear()
	bm = BuildManager.new()
	tree.root.add_child(bm)
	bm.setup(s, cm)
	sim = MechSim.new()
	tree.root.add_child(sim)
	sim.setup(s, bm)


func _put(kind: String, x: int, z: int, rot: int = 0, storey: int = 0) -> Vector2i:
	bm.level = storey if BuildingDB.is_structure(kind) else 0
	var c: Vector2i = Vector2i(x, z) if BuildingDB.is_structure(kind) else BuildingDB.on_storey(Vector2i(x, z), storey)
	var r: Dictionary = bm.place(kind, c, rot)
	check(r["ok"], "place %s at %d,%d: %s" % [kind, x, z, r["reason"]])
	return c


func _link(a: Vector2i, b: Vector2i, item: String) -> void:
	eq(Ports.link_problem(s.buildings, a, b, item), "", "%s fits" % item)
	bm.configure(a, "links", (s.buildings[a].get("links", []) as Array) + [{"to": b, "item": item, "n": Ports.link_length(a, b), "fill": 0.0}])


func _run(seconds: float) -> void:
	for _i in int(seconds * 60.0):
		sim.advance(MechSim.TICK)


func _reload() -> void:
	check(SaveManager.save_game(s, SAVE)["ok"], "saved")
	var r: Dictionary = SaveManager.load_game(SAVE)
	check(r["ok"], "loaded: %s" % r.get("error", ""))
	_world(r["session"])


## Boiler with fire and water, steam running to +X.
func _boiler(x: int, z: int) -> Vector2i:
	var c: Vector2i = _put("boiler", x, z)
	s.buildings[c]["water"] = 20.0
	s.buildings[c]["heat"] = 240000.0 # at the boil already
	s.ledger["fuel"] = float(s.ledger.get("fuel", 0.0)) + 240000.0
	Logistics.stoke(s.buildings[c], "coal", 10)
	return c


## Energy book: what came in as fuel is in the vessels, was lost, was used, or lies in the fire.
func _energy_gap() -> float:
	var l: Dictionary = s.ledger
	return float(l.get("fuel", 0.0)) - sim.plant.stocks()["energy"] - float(l.get("lost", 0.0)) - float(l.get("steam_used", 0.0)) - float(l.get("steam_lost", 0.0)) - float(l.get("fire_work", 0.0))


## Cell and direction where a kind that needs water, a tree or a patch may stand.
func _spot(kind: String) -> Array:
	for z in range(-12, 13):
		for x in range(-12, 13):
			var near_: Array[Vector2i] = []
			if kind == "tree_tap" or BuildingDB.digs(kind):
				for r: Dictionary in cm.gen.chunk_resources(Vector2i(x, z)):
					if r["kind"] == "latex_tree" if kind == "tree_tap" else Deposits.is_patch(r["kind"]):
						for d in 25:
							near_.append(BuildManager.cell_of(r["pos"]) + Vector2i(d % 5 - 2, d / 5 - 2))
			else:
				for n in 256: # every second cell of the chunk, only at the water line
					var c: Vector2i = Vector2i(x, z) * 32 + Vector2i(n % 16, n / 16) * 2
					if absf(cm.gen.cell_height(c) - WorldGen.WATER_Y) < 1.0:
						near_.append(c)
			if not near_.is_empty():
				cm.load_all_around(Vector3(x * 32 + 16, 0, z * 32 + 16))
			for c: Vector2i in near_:
				for rot in 4:
					if bm.check_place(kind, c, rot)["ok"]:
						return [c, rot]
	return []
