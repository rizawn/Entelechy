class_name Pouring
extends RefCounted
## Wet concrete on its last metres: hoppers, booms and mixer wagons let it run into formwork that is ready and in
## reach. The site is chosen by marking it and putting up its formwork; one that was begun comes before the next one.
## Every piece leaves its store the moment it is in the formwork.

const CONCRETE: String = "wet_concrete"

var plant: PlantSim = null
var into: Dictionary = {} # hopper or boom -> key of the site it pours into now

var _cells: Array = []
var _drip: Dictionary = {} # seconds until its next piece


func _init(p: PlantSim) -> void:
	plant = p


func refresh() -> void:
	_cells = plant.session.buildings.keys().filter(func(c: Vector2i) -> bool: return BuildingDB.INFO[plant.session.buildings[c]["kind"]].has("pours"))


func step(dt: float) -> void:
	for c: Vector2i in _cells:
		var b: Dictionary = plant.session.buildings[c]
		var how: Array = BuildingDB.INFO[b["kind"]]["pours"]
		var key: Variant = let_run(c, Logistics.crate_items(b), plant.sim.build.model_position(c), how[0], how[1], dt)
		if key == null:
			into.erase(c)
		else:
			into[c] = key


## Lets one store run out into the best site in reach. Returns that site, null when there is nothing to do.
func let_run(who: Variant, store: Dictionary, at: Vector3, reach: float, pause: float, dt: float) -> Variant:
	if int(store.get(CONCRETE, 0)) < 1:
		return null
	var key: Variant = site_near(at, reach)
	if key == null:
		return null
	_drip[who] = float(_drip.get(who, 0.0)) - dt
	while float(_drip[who]) <= 0.0:
		_drip[who] += pause
		if int(store.get(CONCRETE, 0)) > 0 and Concrete.pour(plant.session.sites[key], 1) == 1:
			Processing._change(store, CONCRETE, -1)
			plant.session.count_stat("poured_by_machine", 1)
			plant.session.dirty = true
	return key


## Formwork with room within reach: one already begun before an empty one, then the nearest.
func site_near(at: Vector3, reach: float) -> Variant:
	var best: Variant = null
	var least: float = INF
	for key: Vector3i in plant.session.sites:
		var t: Dictionary = plant.session.sites[key]
		if Concrete.room(t) < 1:
			continue
		var far: float = INF
		for n in (t["cells"] as Array).size():
			if absf(at.y - float(t["y"][n])) <= reach:
				far = minf(far, Vector2(at.x, at.z).distance_to(Vector2(t["cells"][n]) + Vector2(0.5, 0.5)))
		var rank: float = far + (0.0 if int(t["poured"]) > 0 else 1000.0)
		if far <= reach + 0.01 and rank < least:
			least = rank
			best = key
	return best


func state(cell: Vector2i) -> String:
	var b: Dictionary = plant.session.buildings[cell]
	if into.has(cell) and plant.session.sites.has(into[cell]):
		var t: Dictionary = plant.session.sites[into[cell]]
		return "PROCESSING: pours into the %s, %d of %d" % [BuildingDB.display_name(t["kind"]).to_lower(), t["poured"], Concrete.wet_needed(t)]
	if site_near(plant.sim.build.model_position(cell), BuildingDB.INFO[b["kind"]]["pours"][0]) != null:
		return "WAITING FOR INPUT: it holds no wet concrete"
	return "READY: no formwork with room within %.0f m" % BuildingDB.INFO[b["kind"]]["pours"][0]
