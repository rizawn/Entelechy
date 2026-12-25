extends "res://tests/era4_case.gd"
## Housings, boards of official blueprints and wires by name for the tests of Era V.


## A housing with 24 V from a battery; its 10 V feed the devices. Returns it.
func _house(x: int, z: int, bat: Vector2i) -> Vector2i:
	var h: Vector2i = _put("electronics_housing", x, z)
	_cable(bat, h)
	return h


## Way of a cable by the name it has in the menu.
func _way(kind: String, cores: int, name: String) -> int:
	var n: int = EraThree.ways_of(kind, cores).find_custom(func(w: Array) -> bool: return w[0] == name)
	check(n >= 0, "%s has a way '%s': %s" % [kind, name, str(EraThree.ways_of(kind, cores)).left(300)])
	return n


## Feeds a device from the 10 V of a housing.
func _feed_from(h: Vector2i, c: Vector2i) -> void:
	_cable(h, c, "insulated_cable", _way(s.buildings[h]["kind"], 2, "+ and -"), _way(s.buildings[c]["kind"], 2, "+ and -"))


func _wire(a: Vector2i, post_a: String, b: Vector2i, post_b: String) -> void:
	_cable(a, b, "control_wire", _way(s.buildings[a]["kind"], 1, post_a), _way(s.buildings[b]["kind"], 1, post_b))


func _turn_to(c: Vector2i, back: Vector2i) -> void:
	for r in 4:
		if BuildingDB.dir_of(r + 2) == back - c:
			bm.configure(c, "rot", r)


## A finished board of an official blueprint. Returns the item.
func _made(id: String, v: Dictionary = {}) -> String:
	var d: String = SheetDesigns.from_official(s, id, v)
	check(SheetDesigns.freeze(s, d, SheetDesigns.examine(s.designs[d]["sheet"], s.designs[d]["tests"], d)) == 1, "%s passes its tests" % id)
	var b: Dictionary = SheetDesigns.board(s, d, 1)
	check(b.has("id"), "%s becomes a board: %s" % [id, b.get("why", "")])
	check(Pcb.make_all(s.designs[b["id"]]["pcb"]), "%s finds room" % id)
	check(Designs.release(s, b["id"]), "%s is released: %s" % [id, str(Pcb.check(s.designs[b["id"]]["pcb"])).left(200)])
	return "board_" + b["id"]


func _on_board(h: Vector2i, item: String) -> void:
	s.inventory.add(item, 1)
	eq(ElWork.lay_board(s, s.buildings[h], item), "", "%s goes into it" % item)
	bm.buildings_changed.emit()
	sim.refresh()


## The screw of a signal of an official blueprint.
func _screw(id: String, signal_: String) -> int:
	for q: Dictionary in Modules.sheet_of(id, 0, BlueprintBook.values(id, {}))["ports"]:
		if q["n"] == signal_:
			return q["s"]
	check(false, "%s has no signal %s" % [id, signal_])
	return 1


## Current of a supply over contact K n of a housing to a machine for 230 V.
func _over(g: Vector2i, h: Vector2i, n: int, m: Vector2i) -> void:
	var k: int = _way(s.buildings[h]["kind"], 1, "K%d" % n)
	_cable(g, h, "control_wire", 0, k)
	_cable(h, m, "control_wire", k + 1, 0)
	_cable(g, m, "control_wire", 1, 1)


## A sensor beside a machine, felt at a signal of a board.
func _sense(kind: String, at: Vector2i, m: Vector2i, h: Vector2i, id: String, signal_: String) -> Vector2i:
	var f: Vector2i = _put(kind, at.x, at.y)
	_turn_to(f, m)
	_cable(f, h, "sensor_cable", 0, _way(s.buildings[h]["kind"], 3, "sensor at %d" % _screw(id, signal_)))
	return f


func _keys(k: Vector2i, h: Vector2i, id: String, signals: Array) -> void:
	_feed_from(h, k)
	for i in signals.size():
		_wire(k, "KEY%d" % (i + 1), h, str(_screw(id, signals[i])))


## A busbar out in the yard, fed from the alternator.
func _bar(g: Vector2i, at: Array) -> Vector2i:
	var last: Vector2i = g
	for x: Array in at:
		var bar: Vector2i = _put("busbar", x[0], x[1])
		_cable(last, bar, "reinforced_cable")
		last = bar
	return last


## Volts at the screws of a board, for the report.
func _volts(h: Vector2i) -> String:
	return " ".join(range(1, 13).map(func(n: int) -> String: return "%d:%.1f" % [n, (_run_of(h) as ElHouse).screw(1 + n)]))


func _press(k: Vector2i, key: int) -> void:
	sim.plant.boards.gadgets.press(k, key - 1)


func _closed(h: Vector2i, n: int) -> bool:
	return int(s.buildings[h].get("rel", 0)) >> (n - 1) & 1 == 1


func _until(most: float, done: Callable) -> float:
	var t: float = 0.0
	while t < most and not done.call():
		_go(0.4)
		t += 0.4
	return t
