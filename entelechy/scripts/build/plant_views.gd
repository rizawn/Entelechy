class_name PlantViews
extends Node3D
## Shows water, steam, fire, current and arms: hoses and cables between machines, the fittings
## where two machines join, gauges, glow, vapour and swinging arms. It only reads the simulation.

## What changes slowly is brought up to date five times a second, needles and arms every frame.
const CALM: PackedStringArray = ["electric_lamp", "water_tank", "charcoal_kiln", "brick_kiln", "stone_furnace", "tree_tap", "fuse_module"]
const RANGE: float = 60.0
const CLOSE: float = 25.0 # up to here needles and arms move in every frame, farther off in every third
const LIGHT_RANGE: float = 30.0
const LIGHTS: int = 8
const PUFFS: int = 10
## Where a cable or hose is tied on, in the machine's own frame; a list has a place for each way. Everything else: HOOK.
static var HOOKS: Dictionary = BuildingDB.shared({"power_pole": Vector3(0.05, 2.28, 0.0), "electric_lamp": Vector3(0.0, 1.92, 0.0), "wall_terminal": Vector3(0.08, 0.95, 0.0),
	"dc_switch": Vector3(0.06, 1.06, 0.0), "fuse_module": Vector3(0.06, 1.05, 0.0), "electric_meter": Vector3(0.0, 1.14, 0.0),
	"small_dynamo": Vector3(0.06, 0.88, 0.0), "small_motor": Vector3(-0.10, 0.82, 0.0), "steam_converter": Vector3(-0.10, 0.93, 0.0),
	"siphon_valve": Vector3(0.0, 0.58, -0.16), "water_tank": Vector3(0.0, 0.95, 0.0), "water_intake": Vector3(0.0, 0.55, 0.0),
	"utility_pole": Vector3(0.05, 2.33, 0.40), "junction_box": Vector3(0.0, 1.17, 0.0), "disconnect_switch": Vector3(0.0, 1.23, 0.0), "circuit_breaker": Vector3(0.0, 1.27, 0.0),
	"distribution_panel": Vector3(-0.02, 1.65, 0.0), "industrial_dynamo": Vector3(0.30, 1.10, 0.0), "industrial_motor": Vector3(-0.10, 0.87, 0.0), "industrial_tank": Vector3(-0.5, 2.5, 0.5),
	"dc_generator": Vector3(0.30, 1.0, 0.0), "alternator": Vector3(0.30, 1.0, 0.0), "three_phase_alternator": Vector3(0.30, 1.08, 0.0), "turbo_alternator": Vector3(1.66, 1.15, 0.0),
	"dc_motor": Vector3(-0.04, 0.81, 0.0), "heavy_dc_motor": Vector3(-0.34, 0.95, 0.0), "induction_motor": Vector3(-0.06, 0.77, -0.17), "three_phase_motor": Vector3(-0.30, 0.99, 0.0), "great_motor": Vector3(-0.22, 1.05, 0.0),
	"battery_bank": Vector3(0.0, 1.03, 0.0), "battery_rack": Vector3(0.0, 1.20, 0.0), "battery_charger": [Vector3(0.0, 0.77, -0.12), Vector3(0.0, 0.77, 0.12)], "rotary_converter": [Vector3(0.30, 0.91, -0.10), Vector3(0.30, 0.91, 0.10)],
	"power_factor_bank": Vector3(0.0, 1.03, 0.0), "distribution_pole": Vector3(0.10, 4.70, 0.0), "transmission_tower": Vector3(0.5, 5.90, 0.5), "cable_marker": Vector3(0.06, 0.45, 0.0), "busbar": Vector3(0.09, 0.92, 0.0),
	"grounding_rod": Vector3(0.05, 0.27, 0.0), "control_transformer": [Vector3(0.0, 1.19, -0.10), Vector3(0.0, 1.19, 0.10)], "lighting_transformer": [Vector3(0.0, 0.93, -0.13), Vector3(0.0, 0.93, 0.13)],
	"step_up_transformer": [Vector3(-0.02, 1.32, 0.0), Vector3(0.62, 1.54, 0.0)], "step_down_transformer": [Vector3(-0.02, 1.54, 0.0), Vector3(0.62, 1.32, 0.0)], "pole_transformer": [Vector3(-0.14, 4.15, 0.0), Vector3(0.50, 2.52, 0.0)],
	"main_breaker": [Vector3(0.0, 1.70, 0.0), Vector3(1.0, 1.70, 0.0)], "emergency_stop": Vector3(0.0, 1.08, 0.0), "push_button_station": Vector3(0.0, 1.10, 0.0), "selector_station": Vector3(0.0, 1.06, 0.0),
	"float_switch": Vector3(0.0, 0.90, 0.0), "pressure_switch": Vector3(0.0, 0.90, 0.0), "temperature_switch": Vector3(0.0, 0.90, 0.0), "speed_switch": Vector3(0.0, 0.90, 0.0), "limit_switch": Vector3(0.0, 0.90, 0.0),
	"solenoid_valve": Vector3(0.08, 0.50, 0.0), "steam_solenoid_valve": Vector3(0.10, 0.58, 0.0), "signal_lamp": Vector3(0.0, 1.60, 0.0), "alarm_bell": Vector3(0.0, 1.16, 0.0),
	"factory_lamp": Vector3(0.0, 2.65, 0.0), "arc_floodlight": Vector3(0.09, 1.05, 0.0), "street_lamp": Vector3(0.0, 2.90, 0.0), "ventilation_fan": Vector3(0.0, 1.08, 0.0), "cooling_tower": Vector3(-0.42, 1.23, 0.0),
	"rail_signal": Vector3(0.05, 1.33, 0.0), "rail_feeder": Vector3(0.0, 1.30, -0.10), "traction_substation": [Vector3(-0.18, 1.60, -0.36), Vector3(0.66, 1.60, -0.36)],
	"electrical_workstation": Vector3(0.5, 0.90, 0.32), "control_cabinet": Vector3(0.0, 1.66, -0.10), "electric_inserter": Vector3(-0.22, 0.44, -0.18), "electric_pump": Vector3(0.0, 0.98, 0.0),
	"electric_industrial_pump": Vector3(0.0, 0.81, -0.24), "high_capacity_pump": Vector3(0.0, 1.01, 0.98), "resistance_furnace": Vector3(0.0, 1.15, 0.0), "electric_arc_furnace": Vector3(-1.32, 2.17, 0.5)}
	.merged({"electric_excavator": Vector3(0.32, 1.28, -0.30), "dc_drill": Vector3(-1.05, 0.94, 0.0), "geared_drill": Vector3(-1.08, 0.96, 0.0), "precision_drill": Vector3(-1.16, 1.07, 0.0)}).merged(_motor_hooks()))
const STAND: Vector3 = Vector3(0.0, 1.22, 0.0) # switchgear and meters on their stand
## Overhead line: a place for each of its three wires.
const OVERHEAD: Dictionary = {"distribution_pole": [Vector3(0.02, 5.04, -0.64), Vector3(0.02, 5.04, 0.0), Vector3(0.02, 5.04, 0.64)],
	"transmission_tower": [Vector3(0.5, 5.98, -1.18), Vector3(0.5, 7.58, -1.18), Vector3(0.5, 5.98, 2.18)],
	"step_up_transformer": [Vector3(0.62, 1.56, -0.20), Vector3(0.62, 1.56, 0.0), Vector3(0.62, 1.56, 0.20)],
	"step_down_transformer": [Vector3(-0.02, 1.56, -0.20), Vector3(-0.02, 1.56, 0.0), Vector3(-0.02, 1.56, 0.20)],
	"pole_transformer": [Vector3(-0.14, 4.16, -0.46), Vector3(-0.14, 4.16, 0.0), Vector3(-0.14, 4.16, 0.46)]}
## lamp -> [colour, energy, range]
const LAMPS: Dictionary = {"electric_lamp": [Color(1.0, 0.86, 0.62), 2.2, 9.0], "factory_lamp": [Color(1.0, 0.88, 0.68), 3.5, 14.0], "arc_floodlight": [Color(0.95, 0.96, 1.0), 6.0, 30.0],
	"street_lamp": [Color(1.0, 0.86, 0.62), 3.5, 16.0], "signal_lamp": [Color(1.0, 0.25, 0.12), 0.8, 3.0], "rail_signal": [Color(0.75, 1.0, 0.8), 0.6, 3.0]}
const HOOK: Vector3 = Vector3(0.0, 0.45, 0.0)
## item -> [material, radius, sag per metre]
const LINES: Dictionary = {"concrete_hose": ["ent_rubber", 0.055, 0.05], "water_hose": ["ent_rubber", 0.03, 0.05], "steam_hose": ["ent_cloth", 0.045, 0.04], "insulated_cable": ["ent_rubber", 0.012, 0.05], "reinforced_cable": ["ent_rubber", 0.026, 0.035],
	"sensor_cable": ["ent_rubber", 0.009, 0.05], "data_cable": ["ent_paint_red", 0.008, 0.05], "hydraulic_hose": ["ent_rubber", 0.022, 0.04], "air_hose": ["ent_glass_dark", 0.012, 0.05], "control_wire": ["ent_paint_red", 0.007, 0.05], "three_core_cable": ["ent_rubber", 0.020, 0.04], "feeder_cable": ["ent_rubber", 0.038, 0.03], "overhead_line": ["ent_copper", 0.014, 0.02], "contact_wire": ["ent_copper", 0.010, 0.002], "railway_cable": ["ent_rubber", 0.030, 0.03]}
## Belts and trays a machine can dock to with a lip.
const DOCKS: PackedStringArray = ["conveyor", "conveyor_corner", "inclined_conveyor", "splitter", "merger", "sorter", "fast_conveyor", "fast_corner", "rapid_conveyor", "rapid_corner", "precision_conveyor", "heavy_conveyor"]
## Where vapour leaves a machine, in its own frame.
static var VENTS: Dictionary = BuildingDB.shared({"steam_crank": Vector3(-0.22, 1.45, 0.0), "steam_engine": Vector3(-0.87, 1.5, 0.0), "steam_converter": Vector3(-1.87, 1.5, 0.0),
	"steam_assembler": Vector3(-0.5, 2.05, 0.5), "steam_exhaust": Vector3(0.0, 1.4, 0.0), "steam_relief": Vector3(0.0, 0.75, 0.18),
	"boiler": Vector3(-0.16, 2.2, 0.0), "stone_furnace": Vector3(0.0, 1.65, 0.0), "brick_kiln": Vector3(0.0, 1.45, 0.0), "charcoal_kiln": Vector3(0.0, 1.0, 0.0),
	"industrial_boiler": Vector3(-1.16, 2.9, 0.5), "industrial_engine": Vector3(-1.24, 1.85, 0.0), "steam_turbine": Vector3(-0.80, 1.35, 0.0), "industrial_kiln": Vector3(-1.15, 2.4, 0.0),
	"industrial_furnace": Vector3(-0.5, 2.95, 0.5), "blast_furnace": Vector3(-0.5, 3.45, 0.5), "steel_furnace": Vector3(-0.2, 2.2, 0.5), "foundry": Vector3(-0.98, 2.6, 0.0), "steam_drill": Vector3(0.0, 1.65, 0.0), "steam_excavator": Vector3(0.10, 1.72, 0.0), "steam_piston_drill": Vector3(0.0, 1.66, 0.0), "reinforced_drill": Vector3(0.0, 1.62, 0.0),
	"curing_chamber": Vector3(-0.20, 1.46, -0.20), "polymer_processor": Vector3(-1.02, 1.08, -0.14)})

var world: WorldView = null
var _things: Array[Node] = [] # hoses and fittings of the last refresh
var _live: Array[Vector2i] = [] # machines with something to show
var _phase: Dictionary = {} # machines that move without a shaft -> angle
var _puffs: Dictionary = {} # cell -> GPUParticles3D
var _lights: Dictionary = {} # cell -> OmniLight3D
var _boards: Dictionary = {} # cell -> BoardDisplay or LabDisplay
var _held: Dictionary = {} # inserter -> what its gripper shows
var _clock: float = 0.0
var _quarter: int = 0
var _slot: int = -1


func setup(w: WorldView) -> void:
	world = w
	world.build.buildings_changed.connect(refresh)
	refresh()


func refresh() -> void:
	for n: Node in _things:
		n.queue_free()
	_things.clear()
	_live.clear()
	for box: Dictionary in [_puffs, _lights, _held]:
		for c: Vector2i in box.keys():
			if not world.session.buildings.has(c):
				(box[c] as Node).queue_free()
				box.erase(c)
	for c: Vector2i in _boards.keys():
		if not is_instance_valid(_boards[c]): # it goes with its machine
			_boards.erase(c)
	var all: Dictionary = world.session.buildings
	for c: Vector2i in all:
		var b: Dictionary = all[c]
		var kind: String = b["kind"]
		if MachineMotion.PARTS.has(kind) or VENTS.has(kind) or BuildingDB.INFO[kind].has("watts") or BuildingDB.like(kind) in ["hand_water_pump", "fuse_module", "custom_drive", "steam_pump"] \
				or kind in ["ventilation_fan", "cooling_tower", "rotary_converter", "traction_substation"] or EraThree.el_of(kind).get("type", "") == "contact" or b.has("board"):
			_live.append(c)
		for l: Dictionary in b.get("links", []):
			if all.has(l["to"]):
				_tie(c, l)
		if b.has("board"):
			_show_board(c, b)
		if LabDisplay.PLACE.has(kind):
			if not _boards.has(c):
				_boards[c] = LabDisplay.new()
				(world.build.nodes[c] as Node3D).add_child(_boards[c])
			_boards[c].show_all(b)
		if ScreenDisplay.PANES.has(kind) and not _boards.has(c):
			_boards[c] = ScreenDisplay.new(kind)
			(world.build.nodes[c] as Node3D).add_child(_boards[c])
		for medium: String in PlantSim.LINES:
			if BuildingDB.INFO[kind].has(medium) and not (PlantSim.LINES[medium] as Array).has(kind) and not BuildingDB.INFO[kind].has("lift"):
				for side: Array in BuildingDB.pipe_sides(c, b, medium):
					var n: Vector2i = side[0] + BuildingDB.DIRS[side[1]]
					n = world.session.covers.get(n, n)
					if all.has(n) and BuildingDB.pipe_sides(n, all[n], medium).has([side[0] + BuildingDB.DIRS[side[1]], (int(side[1]) + 2) % 4]):
						_fit("fit_" + medium, side[0], side[1], c)
		if DOCKS.has(kind):
			_dock(c, b)
		if kind == "custom_drive":
			_show_gears(c, b)


## Lips between a belt and the machines at its ends, and the drive case where a shaft turns it.
func _dock(c: Vector2i, b: Dictionary) -> void:
	for p: Dictionary in Ports.of(c, b):
		if p["kind"] != "item" and p["kind"] != "shaft":
			continue
		var next: Vector2i = p["next"]
		var n: Vector2i = world.session.covers.get(next, next)
		if not world.session.buildings.has(n):
			continue
		var other: Dictionary = world.session.buildings[n]
		if DOCKS.has(other["kind"]) or other["kind"] in ["hopper", "chute"]:
			continue
		if Ports.meets(p, n, other):
			if p["kind"] == "item":
				_fit("fit_lip", next, (int(p["side"]) + 2) % 4, n)
			else:
				_fit("fit_drive", p["cell"], p["side"], c)


func _fit(what: String, cell: Vector2i, side: int, owner_: Vector2i) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = BuildManager.models.fitting(what)
	mi.rotation.y = -side * PI * 0.5
	add_child(mi)
	var at: Vector3 = world.build.model_position(owner_)
	mi.position = Vector3(cell.x + 0.5, at.y, BuildingDB.ground(cell).y + 0.5)
	mi.visibility_range_end = 80.0
	_things.append(mi)


var _seen: float = 0.0 # s that tools have moved


func hook(c: Vector2i, way: int = 0) -> Vector3:
	var kind: String = world.session.buildings[c]["kind"]
	if BuildingDB.group(kind) == "Electronics" or ElText.POSTS.has(kind):
		return _out(c, ElText.hook(kind, way))
	var own: Variant = HOOKS.get(kind, STAND if BuildingDB.group(kind) in ["Switchgear", "Meters", "Automation"] else HOOK)
	if own is Array:
		return _out(c, own[mini(way, (own as Array).size() - 1)])
	var ways: int = maxi((EraThree.el_of(kind).get("posts", []) as Array).size() / 2, 1)
	return _out(c, (own as Vector3) + (Vector3(0.0, 0.0, 0.10 * (mini(way, ways) - (ways - 1) * 0.5)) if ways > 1 else Vector3.ZERO))


func _out(c: Vector2i, at: Vector3) -> Vector3:
	return world.build.model_position(c) + Basis(Vector3.UP, -int(world.session.buildings[c]["rot"]) * PI * 0.5) * at


## Machines that were given a motor: the cable ends on it.
static func _motor_hooks() -> Dictionary:
	var out: Dictionary = {}
	for kind: String in EraThree.ELECTRIFIED:
		var side: Vector2i = BuildingDB.DIRS[BuildingDB.INFO[EraThree.ELECTRIFIED[kind][0]]["ports"][0]]
		out[kind] = Vector3(side.x * MachineMotion.MOTOR_OUT, 0.70, side.y * MachineMotion.MOTOR_OUT)
	return out


func _tie(c: Vector2i, l: Dictionary) -> void:
	if l["item"] == "armoured_cable": # it lies in the ground
		return
	if l["item"] == "contact_wire":
		var ends: Array = [c, l["to"]].map(func(x: Vector2i) -> Vector3: return world.sim.plant.trains.rails.over(x) if world.session.buildings[x]["kind"] == "catenary_mast" else hook(x))
		_hang(ends[0], ends[1], l["item"], l.get("burnt", false))
		return
	if l["item"] != "overhead_line":
		if FluidNet.HOSES.has(l["item"]):
			_hang(_out(c, EraEight.port(world.session.buildings[c]["kind"], int(l.get("a", 0)))), _out(l["to"], EraEight.port(world.session.buildings[l["to"]]["kind"], int(l.get("b", 0)))), l["item"])
			return
		if l["item"] == "concrete_hose":
			var mouths: Array = [c, l["to"]].map(func(x: Vector2i) -> Vector3: return _out(x, Vector3(0.52, 0.46, 0.0) if world.session.buildings[x]["kind"] == "concrete_pump" else Vector3(-0.50, 0.34, 0.0)))
			_hang(mouths[0], mouths[1], l["item"])
			return
		_hang(hook(c, int(l.get("a", 0))), hook(l["to"], int(l.get("b", 0))), l["item"], l.get("burnt", false))
		return
	var a: Array = _wires_of(c)
	var b: Array = _wires_of(l["to"])
	if (a[0] as Vector3).distance_to(b[0]) + (a[2] as Vector3).distance_to(b[2]) > (a[0] as Vector3).distance_to(b[2]) + (a[2] as Vector3).distance_to(b[0]):
		b.reverse() # the poles look opposite ways: the wires must not cross
	for i in 3:
		_hang(a[i], b[i], l["item"], l.get("burnt", false))


func _wires_of(c: Vector2i) -> Array:
	var kind: String = world.session.buildings[c]["kind"]
	if OVERHEAD.has(kind):
		return (OVERHEAD[kind] as Array).map(func(at: Vector3) -> Vector3: return _out(c, at))
	return [-0.12, 0.0, 0.12].map(func(z: float) -> Vector3: return hook(c) + Basis(Vector3.UP, -int(world.session.buildings[c]["rot"]) * PI * 0.5) * Vector3(0.0, 0.0, z))


func _show_board(c: Vector2i, b: Dictionary) -> void:
	var state: int = hash([b["board"]["wires"], (b["board"]["parts"] as Array).map(func(p: Dictionary) -> Array: return [p["kind"], p["x"], p["y"], p["r"]])])
	if not _boards.has(c):
		_boards[c] = BoardDisplay.new()
		(world.build.nodes[c] as Node3D).add_child(_boards[c])
	var d: BoardDisplay = _boards[c]
	if d.get_meta("state", 0) != state:
		d.set_meta("state", state)
		d.show_board(b)


## A tube that sags between two points.
func _hang(a: Vector3, b: Vector3, item: String, burnt: bool = false) -> void:
	var look: Array = LINES[item]
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = tube(a, b, look[1], look[2])
	mi.material_override = BuildManager.models.material(look[0] if not burnt else "ent_ember")
	add_child(mi)
	mi.position = a
	_things.append(mi)


## Mesh of a tube from a to b, seen from a; sag in metres per metre, below zero it arches up.
static func tube(a: Vector3, b: Vector3, radius: float, sag: float) -> Mesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points: Array[Vector3] = []
	for i in 13:
		var t: float = i / 12.0
		points.append((b - a) * t - Vector3.UP * 4.0 * t * (1.0 - t) * a.distance_to(b) * sag)
	var flat: Vector3 = (b - a).cross(Vector3.UP).normalized() if (b - a).cross(Vector3.UP).length() > 0.01 else Vector3.RIGHT
	for i in points.size():
		var along: Vector3 = (points[mini(i + 1, 12)] - points[maxi(i - 1, 0)]).normalized()
		var up: Vector3 = flat.cross(along).normalized()
		for k in 7:
			var n: Vector3 = flat * cos(TAU * k / 6.0) + up * sin(TAU * k / 6.0)
			st.set_normal(n)
			st.add_vertex(points[i] + n * radius)
	for i in 12:
		for k in 6:
			var v: int = i * 7 + k
			for q: int in [v, v + 7, v + 1, v + 1, v + 7, v + 8]:
				st.add_index(q)
	return st.commit()


func _show_gears(c: Vector2i, b: Dictionary) -> void:
	var gears: Array = b.get("gears", [])
	var pivots: Array = (world.build.nodes[c] as Node3D).get_meta("spin_pivots")
	for i in 2:
		for old: Node in (pivots[i] as Node).get_children():
			if old.name == "Gear":
				old.free()
		if i < gears.size():
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.name = "Gear"
			mi.mesh = BuildManager.models.item_mesh(gears[i])
			mi.basis = Basis(Vector3.BACK, PI * 0.5).scaled(Vector3.ONE * 1.6)
			mi.position.x = -0.12 if i == 0 else 0.12
			(pivots[i] as Node).add_child(mi)


# ---------------------------------------------------------------- every frame

func _process(delta: float) -> void:
	if world == null or world.sim.net == null:
		return
	var eye: Vector3 = world.rig.camera.global_position
	# Every machine is looked at once in 0.2 s, a quarter of them at a time.
	_clock -= delta
	_slot = -1
	if _clock <= 0.0:
		_clock = maxf(_clock + 0.05, 0.0)
		_quarter = (_quarter + 1) % 4
		_slot = _quarter
	var ahead: Vector3 = -world.rig.camera.global_basis.z
	var n: int = 0
	for c: Vector2i in _live:
		n += 1
		var look: bool = n % 4 == _slot
		var node: Node3D = world.build.nodes.get(c)
		if node == null:
			continue
		var to: Vector3 = node.position - eye
		var behind: bool = to.dot(ahead) < -4.0
		var far: bool = to.length_squared() > CLOSE * CLOSE
		if not look and (behind or (far and n % 3 != Engine.get_process_frames() % 3)):
			continue
		var away: float = to.length()
		var near: bool = away < RANGE and node.visible
		if near and look and away < 6.0 and _boards.get(c) is LabDisplay:
			_boards[c].draw_now(world.session.buildings[c], world.sim.plant.boards.runs.get(c) as ElHouse)
		if near and look and _boards.get(c) is ScreenDisplay:
			_boards[c].update(world.sim.plant.boards.runs.get(c))
		if near and (look or not CALM.has(BuildingDB.like(world.session.buildings[c]["kind"]))):
			_show(c, world.session.buildings[c], node, 0.2 if behind else delta * 3.0 if far else delta)
		if look:
			_breathe(c, node, near and away < LIGHT_RANGE * 1.5)
			_glow(c, node, near and away < LIGHT_RANGE)


func _show(c: Vector2i, b: Dictionary, node: Node3D, delta: float) -> void:
	var parts: Dictionary = node.get_meta("parts")
	match BuildingDB.like(b["kind"]):
		"boiler", "steam_gauge":
			(parts["Needle"] as Node3D).rotation.z = lerpf(2.1, -2.1, PlantSim.pressure(b)) * (-1.0 if b["kind"] == "industrial_boiler" else 1.0) # its dial is on the other side
		"electric_meter":
			var net: Dictionary = world.sim.plant.current.island(c)
			(parts["Needle"] as Node3D).rotation.x = lerpf(1.4, -1.4, clampf(float(net["given"]) / (320.0 if b["kind"] == "electric_meter" else 2400.0), 0.0, 1.0))
		"water_tank":
			(parts["Level"] as Node3D).position.y = 0.13 + (0.78 if b["kind"] == "water_tank" else 2.2) * float(b.get("water", 0.0)) / PlantSim.capacity(b, "water")
			(parts["Level"] as Node3D).visible = float(b.get("water", 0.0)) > 0.5
		"thermometer":
			var hot: int = 20
			for d: Vector2i in BuildingDB.DIRS:
				var n: Vector2i = world.session.covers.get(c + d, c + d)
				if world.session.buildings.has(n) and BuildingDB.INFO[world.session.buildings[n]["kind"]].has("fire"):
					hot = maxi(hot, PlantText.degrees(world.session.buildings[n]))
			(parts["Needle"] as Node3D).rotation.z = lerpf(2.1, -2.1, hot / 1600.0)
		"voltmeter", "ammeter", "wattmeter", "frequency_meter", "power_factor_meter", "motor_drive":
			var p: CircuitNet.Part = world.sim.plant.current.by_cell.get(c)
			(parts["Needle"] as Node3D).rotation.x = lerp_angle((parts["Needle"] as Node3D).rotation.x, lerpf(1.4, -1.4, clampf(CircuitText.needle(p), 0.0, 1.0) if p != null else 0.0), minf(delta * 8.0, 1.0))
		"energy_meter":
			var p: CircuitNet.Part = world.sim.plant.current.by_cell.get(c)
			(parts["Needle"] as Node3D).rotation.y += delta * (minf(p.watts / 200.0, 12.0) if p != null else 0.0)
		"ventilation_fan", "cooling_tower", "rotary_converter", "traction_substation":
			_turn(c, node, delta * 14.0 if Circuits.runs(b) else 0.0)
		"rail_signal": # the arm drops while it has current
			(node.get_meta("hinge") as Node3D).rotation.x = move_toward((node.get_meta("hinge") as Node3D).rotation.x, 0.8 if Circuits.runs(b) else 0.0, delta * 2.0)
		"tachometer":
			(parts["Needle"] as Node3D).rotation.x = lerpf(1.4, -1.4, minf(absf(world.sim.rpm_of(c)) / 400.0, 1.0))
		"water_meter":
			(parts["Needle"] as Node3D).rotation.z = lerpf(2.1, -2.1, minf(float(world.sim.plant.seen.get(c, {}).get("flow", 0.0)) / 4.0, 1.0))
		"steam_drill", "steam_piston_drill", "reinforced_drill", "steam_excavator":
			var digs: bool = world.sim.speed_of_steam(c) > 0.0
			_turn(c, node, delta * 6.0 if digs else 0.0)
			BuildManager.models.set_state(node, "running" if digs else "idle")
		"smart_drill", "plc_drill", "multi_drill", "cnc_rig", "extraction_station", "grading_rig", "earthmover":
			var rpm: float = world.sim.speed_of(c)
			_turn(c, node, delta * rpm * TAU / 60.0)
			BuildManager.models.set_state(node, "running" if rpm > 0.0 else "idle")
		"steam_pump":
			var lifts: bool = float(world.sim.plant.seen.get(c, {}).get("flow", 0.0)) > 0.0
			_turn(c, node, delta * 5.0 if lifts else 0.0)
			BuildManager.models.set_state(node, "running" if lifts else "idle")
		"stone_furnace", "tree_tap", "foundry":
			(parts["Fit"] as Node3D).visible = b.get("fit", false)
		"steam_inserter":
			_swing(c, b, node, parts)
		"steam_assembler":
			var works: bool = world.sim.speed_of_steam(c) > 0.0
			_turn(c, node, delta * 4.0 if works else 0.0)
			BuildManager.models.set_state(node, "running" if works else "idle")
		"steam_converter":
			var load_: float = float(world.sim.plant.seen.get(c, {}).get("given", 0.0))
			_turn(c, node, delta * 8.0 if load_ > 0.5 else 0.0)
			BuildManager.models.set_state(node, "running" if load_ > 0.5 else "idle")
		"hand_water_pump":
			_turn(c, node, delta * 5.0 if world.sim.is_crank_driven(c) else 0.0)
		"fuse_module":
			BuildManager.models.configure(node, b)
	if BuildingDB.INFO[b["kind"]].has("gadget"):
		for i in 4:
			if parts.has("Lamp%d" % i):
				(parts["Lamp%d" % i] as Node3D).visible = int(b.get("lit", 0)) >> i & 1 == 1
			if parts.has("Key%d" % i): # a pressed key goes in
				(parts["Key%d" % i] as Node3D).position = Vector3(-0.012, -0.005, 0.0) * float(int(b.get("keys", 0)) >> i & 1)
		if parts.has("Vane"): # shows where the next piece goes
			(parts["Vane"] as Node3D).rotation.y = lerp_angle((parts["Vane"] as Node3D).rotation.y, [0.0, 1.1, 0.0, -1.1][int(b.get("route", 0))], minf(delta * 10.0, 1.0))
	if parts.has("Mast"):
		_crane(world.sim.plant.boards.runs.get(c) as WarehouseUnit, b, parts, delta)
	elif parts.has("Bin0"):
		for k in WarehouseUnit.SHELVES:
			(parts["Bin%d" % k] as Node3D).visible = int(WarehouseUnit.bins(b)[k][1]) > 0
	if parts.has("Tool"):
		if world.sim.plant.boards.runs.get(c) is RobotUnit: # not yet in the frame it was built in
			ArmView.arm(node, parts, world.sim.plant.boards.runs[c], delta)
	elif parts.has("Car"):
		ArmView.axis(b, parts, delta)
	elif parts.has("Disc"):
		ArmView.table(b, parts, delta)
	if EraEight.MACHINES.has(b["kind"]):
		_precise(c, b, parts, delta)
	if parts.has("Screen"):
		(parts["Screen"] as Node3D).visible = false # the letters of ScreenDisplay stand in its place
	if parts.has("Glow"):
		(parts["Glow"] as Node3D).visible = _lit(c, b)
	if MachineMotion.LEVERS.has(b["kind"]) and EraThree.el_of(b["kind"]).get("type", "") == "contact":
		BuildManager.models.configure(node, b)
	if _boards.get(c) is BoardDisplay:
		(_boards[c] as BoardDisplay).update(b)


## Rods go as far as oil or air has pushed them, fans turn while there is work, tools follow their job.
func _precise(c: Vector2i, b: Dictionary, parts: Dictionary, delta: float) -> void:
	var run: Object = world.sim.plant.boards.runs.get(c)
	if parts.has("Rod"):
		(parts["Rod"] as Node3D).position = (parts["Rod"] as Node3D).position.lerp((EraEight.MOVES[b["kind"]] as Vector3) * world.sim.plant.fluids.out_of(c), minf(delta * 8.0, 1.0))
	if parts.has("Fan") and world.sim.plant.fluids.works(c):
		(parts["Fan"] as Node3D).rotate_object_local(Vector3(0.0, 0.0, 1.0) if b["kind"] == "oil_cooler" else Vector3.RIGHT, delta * 14.0)
	if parts.has("Built"):
		(parts["Built"] as Node3D).visible = b.has("built")
	if run is ToolUnit:
		var core: CncCore = run.core
		if parts.has("Spin") and core.read_("SPIN") == 1:
			(parts["Spin"] as Node3D).rotate_object_local(Vector3.UP if b["kind"] == "cnc_mill" else Vector3(0.0, 0.0, 1.0), delta * 22.0)
		if parts.has("Head"):
			_seen += delta
			var to: Vector3 = Vector3.ZERO
			if core.running():
				to = Vector3(sin(_seen * 2.1) * 0.10, 0.0, cos(_seen * 1.7) * 0.10 if b["kind"] == "polymer_printer" else core.progress() * -0.30) if b["kind"] != "cnc_mill" else Vector3(0.0, -0.06 - 0.03 * sin(_seen * 1.3), 0.0)
			(parts["Head"] as Node3D).position = (parts["Head"] as Node3D).position.lerp(to, minf(delta * 3.0, 1.0))
	elif run is GaugeUnit:
		(parts["Head"] as Node3D).position.y = -0.10 * sin(clampf(float(b.get("wait", 0.0)) / GaugeUnit.LONG, 0.0, 1.0) * PI)


## The mast goes along the rail, the carriage up and down, the fork to the side its place is on.
func _crane(run: WarehouseUnit, b: Dictionary, parts: Dictionary, delta: float) -> void:
	var s: Dictionary = run.core.s if run != null else b.get("crane", {"x": 0.0, "up": 0.0, "phase": 0, "n": 0})
	var t: float = minf(delta * 9.0, 1.0)
	var at: Vector3 = Vector3(lerpf((parts["Mast"] as Node3D).position.x, float(s["x"]), t), lerpf((parts["Lift"] as Node3D).position.y, float(s["up"]) * 0.7, t), 0.0)
	(parts["Mast"] as Node3D).position.x = at.x
	(parts["Lift"] as Node3D).position = at
	var out: float = 0.0
	if int(s["phase"]) in [CraneCore.TAKES, CraneCore.PUTS, CraneCore.RETURNS]:
		var place: int = s.get("b" if s["phase"] == CraneCore.PUTS else "a", 1)
		out = -0.8 if (place - 1) % 6 < WarehouseUnit.SHELVES else 0.8
	at.z = move_toward((parts["Fork"] as Node3D).position.z, out, delta * 1.6)
	(parts["Fork"] as Node3D).position = at
	(parts["Load"] as Node3D).position = at
	(parts["Load"] as Node3D).visible = int(s["n"]) > 0


## Turns a machine that has no shaft of its own in the network.
func _turn(c: Vector2i, node: Node3D, by: float) -> void:
	if by > 0.0 or not _phase.has(c):
		_phase[c] = fposmod(float(_phase.get(c, 0.0)) + by, TAU)
		BuildManager.models.animate(node, _phase[c])


func _lit(c: Vector2i, b: Dictionary) -> bool:
	if LAMPS.has(b["kind"]):
		return not b.get("tripped", false) and float(b.get("volts", 0.0)) > float(EraThree.el_of(b["kind"])["v"]) * 0.25
	if BuildingDB.group(b["kind"]) == "Electronics":
		return ElText.lit(world.sim.plant, c, b)
	return float(world.sim.plant.seen.get(c, {}).get("burn", 0.0)) > 0.0


func _swing(c: Vector2i, b: Dictionary, node: Node3D, parts: Dictionary) -> void:
	var t: float = Arms.swing(b)
	var to: Vector2i = Arms.DROPS[int(b.get("drop", 2))]
	var end: float = -Vector2(to).angle() # the model's yaw runs against the grid's
	var reach: float = lerpf(float(b.get("reach", 2)), Vector2(to).length(), t)
	var yaw: float = end * t
	(parts["Boom"] as Node3D).rotation.y = yaw
	(parts["Arm"] as Node3D).basis = Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(reach / 0.97, 1.0, 1.0))
	(parts["Grip"] as Node3D).position = Basis(Vector3.UP, yaw) * Vector3(reach, 0.0, 0.0)
	if not _held.has(c):
		_held[c] = MeshInstance3D.new()
		add_child(_held[c])
	var mi: MeshInstance3D = _held[c]
	mi.mesh = BuildManager.models.item_mesh(b["held"]) if b.has("held") else null
	if mi.mesh != null:
		mi.global_transform = node.global_transform * Transform3D(Basis.IDENTITY if ItemDB.ITEMS.has(b["held"]) else Basis.from_scale(Vector3.ONE * 0.34), (parts["Grip"] as Node3D).position + Vector3.UP * 0.34)


## A machine with a vent burns, blows off or uses steam right now.
func _works(c: Vector2i, b: Dictionary) -> bool:
	match BuildingDB.like(b["kind"]):
		"steam_crank", "steam_engine":
			return absf(world.sim.rpm_of(c)) > 5.0 and float(b.get("steam", 0.0)) > 50.0
		"steam_converter":
			return float(world.sim.plant.seen.get(c, {}).get("given", 0.0)) > 1.0
		"steam_assembler", "steam_drill", "steam_piston_drill", "reinforced_drill", "steam_excavator":
			return world.sim.speed_of_steam(c) > 0.0
		"steam_pump":
			return float(world.sim.plant.seen.get(c, {}).get("flow", 0.0)) > 0.0
		"steam_exhaust":
			return b.get("on", false) and PlantSim.pressure(b) > 0.01
		"steam_relief":
			return PlantSim.pressure(b) > PlantSim.LIMIT
	return _lit(c, b)


## Machines without a shaft that can be heard now.
func busy() -> Array[Vector2i]:
	return _live.filter(func(c: Vector2i) -> bool:
		var b: Dictionary = world.session.buildings.get(c, {})
		return b.has("kind") and (VENTS.has(b["kind"]) or Soundscape.STILL.has(Soundscape.LOOPS.get(b["kind"], ""))) and not BuildingDB.turns(b["kind"]) and _works(c, b))


## Vapour or smoke for the machines close by that really let some out.
func _breathe(c: Vector2i, node: Node3D, near: bool) -> void:
	var b: Dictionary = world.session.buildings[c]
	var kind: String = b["kind"]
	if not VENTS.has(kind):
		return
	var on: bool = near and Settings.atmosphere > 0 and _works(c, b) # the low preset has no vapour
	if not _puffs.has(c):
		if not on or _puffs.size() >= PUFFS:
			return
		_puffs[c] = _make_puff(BuildingDB.INFO[kind].has("fire"))
		add_child(_puffs[c])
	(_puffs[c] as GPUParticles3D).global_position = node.global_transform * (VENTS[kind] as Vector3)
	(_puffs[c] as GPUParticles3D).emitting = on
	if not near:
		(_puffs[c] as Node).queue_free()
		_puffs.erase(c)


static func _make_puff(smoke: bool) -> GPUParticles3D:
	var p: GPUParticles3D = GPUParticles3D.new()
	p.amount = 12
	p.lifetime = 2.2
	p.randomness = 0.4
	var m: ParticleProcessMaterial = ParticleProcessMaterial.new()
	m.direction = Vector3.UP
	m.spread = 12.0
	m.initial_velocity_min = 0.5
	m.initial_velocity_max = 0.9
	m.gravity = Vector3(0.12, 0.15, 0.05)
	m.scale_min = 0.5
	m.scale_max = 1.0
	var grow: Curve = Curve.new()
	grow.add_point(Vector2(0.0, 0.25))
	grow.add_point(Vector2(1.0, 1.0))
	var ct: CurveTexture = CurveTexture.new()
	ct.curve = grow
	m.scale_curve = ct
	var fade: Gradient = Gradient.new()
	var tone: Color = Color(0.32, 0.31, 0.30) if smoke else Color(0.95, 0.96, 0.98)
	fade.offsets = PackedFloat32Array([0.0, 0.15, 1.0])
	fade.colors = PackedColorArray([Color(tone, 0.0), Color(tone, 0.28), Color(tone, 0.0)])
	var gt: GradientTexture1D = GradientTexture1D.new()
	gt.gradient = fade
	m.color_ramp = gt
	p.process_material = m
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.7, 0.7)
	var look: StandardMaterial3D = StandardMaterial3D.new()
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	look.vertex_color_use_as_albedo = true
	look.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	var dot: GradientTexture2D = GradientTexture2D.new()
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	var soft: Gradient = Gradient.new()
	soft.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	dot.gradient = soft
	look.albedo_texture = dot
	quad.material = look
	p.draw_pass_1 = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## Fire and lamps light their surroundings, the nearest few only.
func _glow(c: Vector2i, node: Node3D, near: bool) -> void:
	var parts: Dictionary = node.get_meta("parts")
	if not parts.has("Glow") or BuildingDB.group(world.session.buildings[c]["kind"]) == "Electronics": # a pilot lamp lights nothing up
		return
	var on: bool = near and _lit(c, world.session.buildings[c])
	if on and not _lights.has(c) and _lights.size() < LIGHTS:
		var lamp: Array = LAMPS.get(world.session.buildings[c]["kind"], [])
		var l: OmniLight3D = OmniLight3D.new()
		l.light_color = lamp[0] if lamp else Color(1.0, 0.45, 0.15)
		l.light_energy = lamp[1] if lamp else 1.2
		l.omni_range = lamp[2] if lamp else 4.0
		add_child(l)
		l.global_position = (parts["Glow"] as Node3D).global_position + node.global_basis.x * (0.0 if lamp else 0.6)
		_lights[c] = l
	elif not on and _lights.has(c):
		(_lights[c] as Node).queue_free()
		_lights.erase(c)
