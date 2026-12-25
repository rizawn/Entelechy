extends "res://tests/era5_case.gd"
## Measures industrial controllers in the world, on made boards in housings with current. Asserts nothing.
##   godot --headless --path <game> -s res://tests/run_tests.gd -- --filter=res://tests/bench_controllers.gd


func test_what_controllers_cost() -> void:
	var kinds: Array = range(21, 31).map(func(n: int) -> String: return "BP-%03d" % n)
	var items: Array = kinds.map(func(id: String) -> String: return _made(id))
	var houses: Array = []
	for n: int in [10, 50, 100]:
		while houses.size() < n:
			var i: int = houses.size()
			var at: Vector2i = Vector2i(3 + i % 10 * 2, i / 10 * 3)
			if i % 10 == 0:
				houses.append(_house(at.x, at.y, _battery(0, at.y)))
			else:
				houses.append(_house(at.x, at.y, houses[-1]))
			s.inventory.add(items[i % 10], 1)
			ElWork.lay_board(s, s.buildings[houses[-1]], items[i % 10])
		bm.buildings_changed.emit()
		sim.refresh()
		_go(1.0)
		_measure("%3d controllers in the first seconds" % n, houses)
		_go(20.0)
		_measure("%3d controllers that wait" % n, houses)


func _measure(name_: String, houses: Array) -> void:
	var boards: Electronics = sim.plant.boards
	var worst: float = 0.0
	var all: float = 0.0
	for i in 30:
		var t0: int = Time.get_ticks_usec()
		boards.begin()
		boards.step()
		var ms: float = (Time.get_ticks_usec() - t0) / 1000.0
		worst = maxf(worst, ms)
		all += ms / 30.0
	var parts: int = 0
	var rest: int = 0
	var fed: int = 0
	for h: Vector2i in houses:
		var r: ElHouse = _run_of(h)
		parts += r.c.parts.size()
		rest += int(r._still >= 5)
		fed += int(r.fed())
	print("BENCH %-38s %5d components: a step of all %.2f ms, at most %.2f ms, load %.1f %%, %d at rest, %d with current" % [name_, parts, all, worst, all, rest, fed])
