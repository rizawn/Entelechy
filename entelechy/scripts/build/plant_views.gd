class_name PlantViews
extends Node3D
## Shows water, steam, fire, current and arms: hoses and cables between machines, the fittings
## where two machines join, gauges, glow, vapour and swinging arms. It only reads the simulation.

## What changes slowly is brought up to date five times a second, needles and arms every frame.
const CALM: PackedStringArray = ["electric_lamp", "water_tank", "charcoal_kiln", "brick_kiln", "stone_furnace", "tree_tap", "fuse_module"]
const RANGE: float = 60.0
const LIGHT_RANGE: float = 30.0
const LIGHTS: int = 8
const PUFFS: int = 10
## Where a cable or hose is tied on, in the machine's own frame. Everything else: HOOK.
static var HOOKS: Dictionary = BuildingDB.shared({"power_pole": Vector3(0.05, 2.28, 0.0), "electric_lamp": Vector3(0.0, 1.92, 0.0), "wall_terminal": Vector3(0.08, 0.95, 0.0),
	"dc_switch": Vector3(0.06, 1.06, 0.0), "fuse_module": Vector3(0.06, 1.05, 0.0), "electric_meter": Vector3(0.0, 1.14, 0.0),
	"small_dynamo": Vector3(0.06, 0.88, 0.0), "small_motor": Vector3(-0.10, 0.82, 0.0), "steam_converter": Vector3(-0.10, 0.93, 0.0),
	"siphon_valve": Vector3(0.0, 0.58, -0.16), "water_tank": Vector3(0.0, 0.95, 0.0), "water_intake": Vector3(0.0, 0.55, 0.0),
	"utility_pole": Vector3(0.05, 2.33, 0.40), "junction_box": Vector3(0.0, 1.17, 0.0), "disconnect_switch": Vector3(0.0, 1.23, 0.0), "circuit_breaker": Vector3(0.0, 1.27, 0.0),
	"distribution_panel": Vector3(-0.02, 1.65, 0.0), "industrial_dynamo": Vector3(0.30, 1.10, 0.0), "industrial_motor": Vector3(-0.10, 0.87, 0.0), "industrial_tank": Vector3(-0.5, 2.5, 0.5)})
const HOOK: Vector3 = Vector3(0.0, 0.45, 0.0)
## item -> [material, radius, sag per metre]
const LINES: Dictionary = {"water_hose": ["ent_rubber", 0.03, 0.05], "steam_hose": ["ent_cloth", 0.045, 0.04], "insulated_cable": ["ent_rubber", 0.012, 0.05], "reinforced_cable": ["ent_rubber", 0.026, 0.035]}
## Belts and trays a machine can dock to with a lip.
const DOCKS: PackedStringArray = ["conveyor", "conveyor_corner", "inclined_conveyor", "splitter", "merger", "sorter", "fast_conveyor", "fast_corner"]
## Where vapour leaves a machine, in its own frame.
static var VENTS: Dictionary = BuildingDB.shared({"steam_crank": Vector3(-0.22, 1.45, 0.0), "steam_engine": Vector3(-0.87, 1.5, 0.0), "steam_converter": Vector3(-1.87, 1.5, 0.0),
	"steam_assembler": Vector3(-0.5, 2.05, 0.5), "steam_exhaust": Vector3(0.0, 1.4, 0.0), "steam_relief": Vector3(0.0, 0.75, 0.18),
	"boiler": Vector3(-0.16, 2.2, 0.0), "stone_furnace": Vector3(0.0, 1.65, 0.0), "brick_kiln": Vector3(0.0, 1.45, 0.0), "charcoal_kiln": Vector3(0.0, 1.0, 0.0),
	"industrial_boiler": Vector3(-1.16, 2.9, 0.5), "industrial_engine": Vector3(-1.24, 1.85, 0.0), "steam_turbine": Vector3(-0.80, 1.35, 0.0), "industrial_kiln": Vector3(-1.15, 2.4, 0.0),
	"industrial_furnace": Vector3(-0.5, 2.95, 0.5), "blast_furnace": Vector3(-0.5, 3.45, 0.5), "steel_furnace": Vector3(-0.2, 2.2, 0.5), "foundry": Vector3(-0.98, 2.6, 0.0), "steam_drill": Vector3(0.0, 1.65, 0.0)})

var world: WorldView = null
var _things: Array[Node] = [] # hoses and fittings of the last refresh
var _live: Array[Vector2i] = [] # machines with something to show
var _phase: Dictionary = {} # machines that move without a shaft -> angle
var _puffs: Dictionary = {} # cell -> GPUParticles3D
var _lights: Dictionary = {} # cell -> OmniLight3D
var _held: Dictionary = {} # inserter -> what its gripper shows
var _clock: float = 0.0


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
	var all: Dictionary = world.session.buildings
	for c: Vector2i in all:
		var b: Dictionary = all[c]
		var kind: String = b["kind"]
		if MachineMotion.PARTS.has(kind) or VENTS.has(kind) or BuildingDB.INFO[kind].has("watts") or BuildingDB.like(kind) in ["hand_water_pump", "fuse_module", "custom_drive", "steam_pump"]:
			_live.append(c)
		for l: Dictionary in b.get("links", []):
			if all.has(l["to"]):
				_hang(hook(c), hook(l["to"]), l["item"])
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


func hook(c: Vector2i) -> Vector3:
	var b: Dictionary = world.session.buildings[c]
	return world.build.model_position(c) + Basis(Vector3.UP, -int(b["rot"]) * PI * 0.5) * (HOOKS.get(b["kind"], HOOK) as Vector3)


## A tube that sags between two points.
func _hang(a: Vector3, b: Vector3, item: String) -> void:
	var look: Array = LINES[item]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points: Array[Vector3] = []
	for i in 13:
		var t: float = i / 12.0
		points.append((b - a) * t - Vector3.UP * 4.0 * t * (1.0 - t) * a.distance_to(b) * float(look[2]))
	var flat: Vector3 = (b - a).cross(Vector3.UP).normalized() if (b - a).cross(Vector3.UP).length() > 0.01 else Vector3.RIGHT
	for i in points.size():
		var along: Vector3 = (points[mini(i + 1, 12)] - points[maxi(i - 1, 0)]).normalized()
		var up: Vector3 = flat.cross(along).normalized()
		for k in 7:
			var n: Vector3 = flat * cos(TAU * k / 6.0) + up * sin(TAU * k / 6.0)
			st.set_normal(n)
			st.add_vertex(points[i] + n * float(look[1]))
	for i in 12:
		for k in 6:
			var v: int = i * 7 + k
			for q: int in [v, v + 7, v + 1, v + 1, v + 7, v + 8]:
				st.add_index(q)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = BuildManager.models.material(look[0])
	add_child(mi)
	mi.position = a
	_things.append(mi)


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
	_clock -= delta
	var look: bool = _clock <= 0.0
	if look:
		_clock = 0.2
	for c: Vector2i in _live:
		var node: Node3D = world.build.nodes.get(c)
		if node == null:
			continue
		var away: float = node.position.distance_to(eye)
		var near: bool = away < RANGE and node.visible
		if near and (look or not CALM.has(BuildingDB.like(world.session.buildings[c]["kind"]))):
			_show(c, world.session.buildings[c], node, delta)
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
			(parts["Needle"] as Node3D).rotation.x = lerpf(1.4, -1.4, clampf(float(net["given"]) / (PilotCurrent.DYNAMO_W if b["kind"] == "electric_meter" else 2400.0), 0.0, 1.0))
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
		"tachometer":
			(parts["Needle"] as Node3D).rotation.x = lerpf(1.4, -1.4, minf(absf(world.sim.rpm_of(c)) / 400.0, 1.0))
		"water_meter":
			(parts["Needle"] as Node3D).rotation.z = lerpf(2.1, -2.1, minf(float(world.sim.plant.seen.get(c, {}).get("flow", 0.0)) / 4.0, 1.0))
		"steam_drill":
			var digs: bool = world.sim.speed_of_steam(c) > 0.0
			_turn(c, node, delta * 6.0 if digs else 0.0)
			BuildManager.models.set_state(node, "running" if digs else "idle")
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
	if parts.has("Glow"):
		(parts["Glow"] as Node3D).visible = _lit(c, b)


## Turns a machine that has no shaft of its own in the network.
func _turn(c: Vector2i, node: Node3D, by: float) -> void:
	if by > 0.0 or not _phase.has(c):
		_phase[c] = fposmod(float(_phase.get(c, 0.0)) + by, TAU)
		BuildManager.models.animate(node, _phase[c])


func _lit(c: Vector2i, b: Dictionary) -> bool:
	if b["kind"] == "electric_lamp":
		return float(b.get("volts", 0.0)) > 12.0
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
		"steam_assembler", "steam_drill":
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
		return VENTS.has(b.get("kind")) and not BuildingDB.turns(b["kind"]) and _works(c, b))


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
	if not parts.has("Glow"):
		return
	var on: bool = near and _lit(c, world.session.buildings[c])
	if on and not _lights.has(c) and _lights.size() < LIGHTS:
		var lamp: bool = world.session.buildings[c]["kind"] == "electric_lamp"
		var l: OmniLight3D = OmniLight3D.new()
		l.light_color = Color(1.0, 0.86, 0.62) if lamp else Color(1.0, 0.45, 0.15)
		l.light_energy = 2.2 if lamp else 1.2
		l.omni_range = 9.0 if lamp else 4.0
		add_child(l)
		l.global_position = (parts["Glow"] as Node3D).global_position + node.global_basis.x * (0.0 if lamp else 0.6)
		_lights[c] = l
	elif not on and _lights.has(c):
		(_lights[c] as Node).queue_free()
		_lights.erase(c)
