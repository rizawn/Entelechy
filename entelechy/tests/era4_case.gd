extends "res://tests/era3_case.gd"
## Supplies, tanks and running circuits for the tests of Era IV and later.


## An alternator on foundations, 230 V.
func _supply() -> Vector2i:
	_pad(-6, -2, 0, 1)
	return _mains("alternator")


func _battery(x: int, z: int) -> Vector2i:
	return _full(_put("battery_bank", x, z), 0.9)


func _run_of(c: Vector2i) -> Object:
	return sim.plant.boards.runs.get(c)


## A tank with so much water in it and a level sensor at its +X side.
func _tank(x: int, z: int, share: float) -> Array:
	var t: Vector2i = _put("water_tank", x, z)
	s.buildings[t]["water"] = PlantSim.capacity(s.buildings[t], "water") * share
	var f: Vector2i = _put("level_sensor", x + 1, z)
	for r in 4:
		if BuildingDB.dir_of(r + 2) == Vector2i(-1, 0):
			bm.configure(f, "rot", r)
	return [t, f]
