class_name Electronics
extends RefCounted
## Everything electronic in the world while it works: boards on benches and in housings, controllers, computers and
## monitoring stations. Each lives in steps of a tenth of a second. They take turns in the ticks between two steps of
## the power network, so that a hall full of boards does not hold up a single picture.

const ALL_SOLVES: int = 4000 # solutions of all boards together in a tenth of a second
const LEAST_SOLVES: int = 40

## Machines that only live on the data cable.
static var UNITS: Dictionary = {"bus_node": BusUnit, "stacker_crane": WarehouseUnit, "agv_control": FleetUnit, "freight_port": PortUnit, "plc_port": NetPort, "control_station": StationUnit,
	"cnc_lathe": ToolUnit, "cnc_mill": ToolUnit, "polymer_printer": ToolUnit, "measuring_station": GaugeUnit, "machine_stand": StandUnit,
	"smart_drill": DrillUnit, "plc_drill": DrillUnit, "multi_drill": DrillUnit, "cnc_rig": DrillUnit, "extraction_station": DrillUnit, "grading_rig": EarthUnit, "earthmover": EarthUnit, "concrete_pump": PumpUnit}

var plant: PlantSim = null
var data: DataNet = null
var gadgets: ElGadgets = null
var runs: Dictionary = {} # cell -> ElHouse, ElBrain, ElComputer, ElStation, PlcUnit, PanelUnit, RobotUnit or MotionUnit
var reserved: Dictionary = {} # place or zone -> cell of the robot that has it now

var _due: Array = [] # cells whose board has not lived through this step yet
var _share: int = 1 # so many of them in one tick
var _roofs: Dictionary = {} # ground cell -> highest storey with a roof over it
var _lamps: Array = [] # [cell, strength, metres]
var _fires: Array[Vector2i] = []


func _init(p: PlantSim) -> void:
	plant = p
	data = DataNet.new(self)
	gadgets = ElGadgets.new(p)
	p.session.keeper = keep


## Call when buildings, cables or boards changed, after the power network.
func refresh(cells: Array) -> void:
	var s: GameSession = plant.session
	var old: Dictionary = runs
	runs = {}
	_lamps.clear()
	_fires.clear()
	for c: Vector2i in cells:
		var b: Dictionary = s.buildings[c]
		var kind: String = b["kind"]
		if PlantViews.LAMPS.has(kind) and PlantViews.LAMPS[kind][2] > 5.0:
			_lamps.append([c, PlantViews.LAMPS[kind][1], PlantViews.LAMPS[kind][2]])
		if BuildingDB.INFO[kind].has("fire"):
			_fires.append(c)
		var is_new: bool = not old.has(c) or not is_same(old[c].b, b)
		var info: Dictionary = BuildingDB.INFO[kind]
		if info.has("bench"):
			if b.has("bread") or b.has("made") or b.has("rack"):
				runs[c] = ElHouse.new(plant, c) if is_new or not old[c] is ElHouse else old[c]
		elif info.has("own"):
			runs[c] = ElBrain.new(plant, c) if is_new else old[c]
		elif kind == "computer":
			runs[c] = ElComputer.new(plant, c) if is_new else old[c]
		elif kind == "monitoring_station":
			runs[c] = ElStation.new(plant, c) if is_new else old[c]
		elif kind == "plc_cpu":
			runs[c] = PlcUnit.new(plant, c) if is_new else old[c]
		elif UNITS.has(kind):
			runs[c] = UNITS[kind].new(plant, c) if is_new else old[c]
		elif kind in ["hmi_panel", "wall_display"]:
			runs[c] = PanelUnit.new(plant, c) if is_new else old[c]
		elif info.has("robot"):
			runs[c] = RobotUnit.new(plant, c) if is_new else old[c]
		elif info.has("motion"):
			runs[c] = MotionUnit.new(plant, c) if is_new else old[c]
		if runs.has(c) and not is_new:
			runs[c].setup()
	plant.trains.ports.clear()
	for c: Vector2i in runs:
		if runs[c] is PortUnit and runs[c].station != null:
			plant.trains.ports[runs[c].station] = runs[c]
	_roofs.clear()
	for k: Vector3i in s.structures:
		if k.z % BuildParts.SLOT_COUNT == BuildParts.SLOTS["roof"] and s.structures[k]["kind"] != "glass_roof":
			_roofs[Vector2i(k.x, k.y)] = maxi(int(_roofs.get(Vector2i(k.x, k.y), -1)), k.z / BuildParts.SLOT_COUNT)
	data.refresh(cells)
	gadgets.refresh(cells)


## After the power network was worked out: every board has a step to live through again.
func begin() -> void:
	_due = runs.keys()
	var busy: int = 0
	for r: Object in runs.values():
		busy += int(r is ElHouse and (r as ElHouse)._still < 5)
	for r: Object in runs.values():
		if r is ElHouse: # many boards that never rest share what one tick can bear: they run behind, and say so
			(r as ElHouse).budget = clampi(ALL_SOLVES / maxi(busy, 1), LEAST_SOLVES, 3000)
	_share = ceili(_due.size() / float(PlantSim.TICKS - 1))


func tick(most: int = _share) -> void:
	for _i in mini(most, _due.size()):
		var c: Vector2i = _due.pop_back()
		if runs.has(c):
			runs[c].step(ElPorts.STEP)


## Before the power network is worked out: what is left over, and then the data cables.
func step() -> void:
	tick(_due.size())
	data.step()
	gadgets.step()


## Writes what is on its way into the buildings, before a save.
func keep() -> void:
	plant.fluids.keep()
	tick(_due.size())
	for c: Vector2i in runs:
		if is_same(plant.session.buildings.get(c), runs[c].b):
			runs[c].keep()


## Closes and opens the contacts of a housing.
func contacts(cell: Vector2i, b: Dictionary, now: int, thinks: bool) -> void:
	var was: int = b.get("rel", 0)
	if now == was:
		return
	b["rel"] = now
	plant.current._stale = true
	var s: GameSession = plant.session
	s.dirty = true
	s.count_stat("relay_switched", 1)
	plant.sim.switched.emit(cell)
	if thinks:
		s.count_stat("controller_switched", 1)
	var own: CircuitNet.Part = plant.current.by_cell.get(cell)
	if own == null:
		return
	var feels: bool = plant.current.parts.any(func(p: CircuitNet.Part) -> bool: return p.type == CircuitNet.SENSOR and p.zone == own.zone and BuildingDB.INFO[p.kind]["reads"] == "level")
	if feels and plant.current.parts.any(func(p: CircuitNet.Part) -> bool: return p.index < 0 and (BuildingDB.like(p.kind) == "beam_water_pump" or BuildingDB.INFO[p.kind].has("lift"))):
		s.count_stat("smart_water" if thinks else "board_water", 1)


## Whether a sensor that feels something hangs on the same wires.
func has_sensor(cell: Vector2i) -> bool:
	var own: CircuitNet.Part = plant.current.by_cell.get(cell)
	return own != null and plant.current.parts.any(func(p: CircuitNet.Part) -> bool: return p.type == CircuitNet.SENSOR and p.zone == own.zone and p.va >= ElSensors.LOW * 0.9)


# ---------------------------------------------------------------- what there is to feel

## Light at a place, 0 to 1: day outside, dusk under a roof, and what lamps add.
func light(c: Vector2i) -> float:
	var ground: Vector2i = BuildingDB.ground(c)
	var sum: float = ElSensors.SHADE if int(_roofs.get(ground, -1)) >= BuildingDB.storey_of(c) else 1.0
	for l: Array in _lamps:
		if sum >= 1.0:
			break
		var far: float = Vector2(ground - BuildingDB.ground(l[0])).length()
		if far < float(l[2]) and plant.session.buildings.has(l[0]) and Circuits.runs(plant.session.buildings[l[0]]):
			sum += float(l[1]) / 3.5 * (1.0 - far / float(l[2])) ** 2
	return minf(sum, 1.0)


## Degrees of the air: 20, more beside a fire.
func warmth(c: Vector2i) -> float:
	var t: float = 20.0
	for f: Vector2i in _fires:
		var far: float = Vector2(f - c).length()
		if far < 4.0 and plant.session.buildings.has(f):
			t = maxf(t, 20.0 + PlantText.degrees(plant.session.buildings[f]) * 0.12 / maxf(far, 1.0))
	return t


## Litres a second through a pipe or pump.
func flow(c: Vector2i) -> float:
	return float(plant.seen.get(c, {}).get("flow", 0.0))
