extends "res://tests/plant_case.gd"
## Mains, cables and boards for the tests of Era III.

var engines: Array[Vector2i] = []


func before_each() -> void:
	super()
	engines = []


func _pad(x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			bm.add_part("heavy_foundation", Vector2i(x, z), 0, 0, 8.0)


## Runs with the engines' steam kept up, so that only the electrical side is tested.
func _go(seconds: float) -> void:
	for _i in ceili(seconds * 5.0):
		for c: Vector2i in engines:
			s.buildings[c]["steam"] = PlantSim.capacity(s.buildings[c], "steam")
		_run(0.2)


## An engine at 150 rpm with a generator on its shaft. Returns the generator.
func _mains(kind: String, x: int = -4, z: int = 0) -> Vector2i:
	var e: Vector2i = _put("industrial_engine", x, z)
	s.buildings[e]["set"] = 3
	engines.append(e)
	return _put(kind, x + 1, z)


func _cable(a: Vector2i, b: Vector2i, item: String = "insulated_cable", way_a: int = 0, way_b: int = 0) -> Dictionary:
	eq(Ports.link_problem(s.buildings, a, b, item), "", "%s fits from %s to %s" % [item, s.buildings[a]["kind"], s.buildings[b]["kind"]])
	var l: Dictionary = {"to": b, "item": item, "n": Ports.link_length(a, b), "fill": 0.0, "a": way_a, "b": way_b}
	bm.configure(a, "links", (s.buildings[a].get("links", []) as Array) + [l])
	return l


func _part(c: Vector2i) -> CircuitNet.Part:
	return sim.plant.current.by_cell.get(c)


func _watts(c: Vector2i) -> float:
	return absf(_part(c).watts) if _part(c) != null else 0.0


func _full(c: Vector2i, share: float = 1.0) -> Vector2i:
	s.buildings[c]["charge"] = float(EraThree.el_of(s.buildings[c]["kind"])["kj"]) * 1000.0 * share
	return c


## Mounts components one beside the other. Returns their numbers.
func _board(c: Vector2i, kinds: Array, wires: Array = []) -> void:
	var b: Dictionary = Board.of(s.buildings[c])
	var wide: int = BuildingDB.INFO[s.buildings[c]["kind"]]["board"]
	for k: String in kinds:
		var at: Vector2i = Vector2i(-1, -1)
		for n in wide * Board.ROWS:
			if Board.problem(s.buildings[c]["kind"], b, k, n % wide, n / wide, 0) == "":
				at = Vector2i(n % wide, n / wide)
				break
		check(at.x >= 0, "%s finds room" % k)
		b = Board.mounted(b, k, at.x, at.y, 0)
	for w: Array in wires:
		b = Board.wired(b, w.slice(0, 2), w.slice(2))["board"]
	bm.configure(c, "board", b)


## A component of a board.
func _on(c: Vector2i, i: int) -> CircuitNet.Part:
	return sim.plant.current.on_board[c][i]


## Joules that sources gave against what was used, lost and stored: 0 when nothing came from nowhere.
func _current_gap() -> float:
	var l: Dictionary = s.ledger
	return float(l.get("current_made", 0.0)) + float(l.get("battery_out", 0.0)) - float(l.get("battery_in", 0.0)) - float(l.get("current_used", 0.0)) - float(l.get("wire_loss", 0.0))


func _balanced(what: String) -> void:
	var made: float = float(s.ledger.get("current_made", 0.0)) + float(s.ledger.get("battery_out", 0.0))
	near(_current_gap(), 0.0, made * 0.005 + 1.0, "%s: every joule of %.0f is written down" % [what, made])
