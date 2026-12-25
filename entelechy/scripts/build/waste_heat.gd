class_name WasteHeat
extends RefCounted
## What fires and engines would throw away: condensers turn exhaust steam back into water, heat
## exchangers boil water with what a furnace beside them loses. Both only move amounts that the
## native core has worked out.

const COOL_W: float = 6000.0 # of a condenser, and of every radiator on it
const TOWER_W: float = 24000.0 # of a forced cooler while its fan runs
const CATCH: float = 0.7 # share of a fire's loss that a heat exchanger gets hold of
const LITRE_J: float = 272000.0 # carried by the steam of one litre, PLANT_STEAM_J_L

var plant: PlantSim = null
var _condensers: Dictionary = {} # engine cell -> [condenser cells]
var _cooling: Dictionary = {} # condenser cell -> W
var _towers: Dictionary = {} # condenser cell -> [forced coolers]
var _exchangers: Dictionary = {} # fire cell -> its heat exchanger
var _left: Dictionary = {} # condenser cell -> J it can still take away in this step


func _init(p: PlantSim) -> void:
	plant = p


func refresh(cells: Array) -> void:
	_condensers.clear()
	_cooling.clear()
	_towers.clear()
	_exchangers.clear()
	for c: Vector2i in cells:
		var kind: String = plant.session.buildings[c]["kind"]
		if kind == "condenser":
			_cooling[c] = COOL_W
			for n: Vector2i in _beside(c):
				var other: String = BuildingDB.like(plant.session.buildings[n]["kind"])
				if other == "radiator":
					_cooling[c] += COOL_W
				elif other == "cooling_tower":
					(_towers.get_or_add(c, []) as Array).append(n)
				elif other in ["steam_crank", "steam_engine"]:
					(_condensers.get_or_add(n, []) as Array).append(c)
		elif kind == "heat_exchanger":
			var back: Vector2i = c - BuildingDB.dir_of(plant.session.buildings[c]["rot"])
			back = plant.session.covers.get(back, back)
			if plant.session.buildings.has(back) and BuildingDB.INFO[plant.session.buildings[back]["kind"]].has("fire") and not _exchangers.has(back):
				_exchangers[back] = c


func _beside(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d: Vector2i in BuildingDB.DIRS:
		var n: Vector2i = plant.session.covers.get(c + d, c + d)
		if plant.session.buildings.has(n) and not out.has(n):
			out.append(n)
	return out


## The fire a heat exchanger stands against, or null.
func source_of(c: Vector2i) -> Variant:
	return _exchangers.find_key(c)


func cooling_of(c: Vector2i) -> float:
	return float(_cooling.get(c, 0.0)) + TOWER_W * (_towers.get(c, []) as Array).filter(func(t: Vector2i) -> bool: return Circuits.runs(plant.session.buildings[t])).size()


## Has an engine, or this one, beside it to take exhaust from.
func serves(c: Vector2i, engine: Variant = null) -> bool:
	return _condensers.keys().any(func(e: Vector2i) -> bool: return (engine == null or e == engine) and (_condensers[e] as Array).has(c))


## An engine used `joules` of steam for `work`: its condensers win the water back, never more of it than
## the steam carried, as far as their cooling and their room go.
func condense(engine: Vector2i, joules: float, work: float) -> void:
	var litres: float = joules / LITRE_J
	var exhaust: float = joules - work
	for c: Vector2i in _condensers.get(engine, []):
		if exhaust <= 0.0:
			return
		var b: Dictionary = plant.session.buildings[c]
		var share: float = minf(float(_left.get(c, cooling_of(c) * PlantSim.STEP)) / exhaust, 1.0)
		var got: float = minf(litres * share, PlantSim.capacity(b, "water") - float(b.get("water", 0.0)))
		if got <= 0.0:
			continue
		_left[c] = float(_left.get(c, cooling_of(c) * PlantSim.STEP)) - exhaust * got / litres
		b["water"] = float(b.get("water", 0.0)) + got
		var before: int = int(plant.session.ledger.get("condensed", 0.0))
		plant.count("condensed", got)
		plant.session.count_stat("condensed", int(plant.session.ledger["condensed"]) - before)
		plant.seen[c] = {"flow": got / PlantSim.STEP}
		exhaust *= 1.0 - got / litres
		litres -= got


## Joules of a fire's loss that go into the heat exchanger behind it.
func catch_from(fire: Vector2i, lost: float) -> float:
	if not _exchangers.has(fire):
		return 0.0
	var b: Dictionary = plant.session.buildings[_exchangers[fire]]
	if float(b.get("water", 0.0)) < 1.0 or PlantSim.pressure(b) > 0.99:
		return 0.0
	b["heat"] = float(b.get("heat", 0.0)) + lost * CATCH
	plant.seen[_exchangers[fire]] = {"burn": lost * CATCH / PlantSim.STEP}
	return lost * CATCH


## Boils what the exchangers have caught, with the boiler of the native core and no fuel.
func boil() -> void:
	_left.clear()
	for fire: Vector2i in _exchangers:
		var b: Dictionary = plant.session.buildings[_exchangers[fire]]
		if float(b.get("heat", 0.0)) <= 0.0:
			continue
		var r: PackedFloat64Array = SimBridge.plant_step(1, PackedFloat64Array([b.get("water", 0.0), b["heat"], b.get("steam", 0.0), 0.0]), PackedFloat64Array([0.0, PlantSim.size_of(b)]))
		if r.size() != 7:
			continue
		b["water"] = r[0]
		b["heat"] = r[1]
		b["steam"] = r[2]
		plant.count("lost", r[5])
		plant.count("boiled", r[6])
