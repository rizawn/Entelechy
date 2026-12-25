class_name Soundscape
extends Node
## Everything heard in the world, driven by events the game already raises: steps, landings,
## tool contacts, felled trees and machines that are really turning.

const MACHINE_RANGE: float = 28.0
const MACHINE_VOICES: int = 10
## Machines with a voice of their own; every other turning part sounds like a shaft.
static var LOOPS: Dictionary = BuildingDB.shared({"gears": "gears_loop", "gearbox": "gears_loop", "junction": "gears_loop",
	"crusher": "crusher_loop", "sawmill": "saw_loop", "waterwheel": "water_loop", "conveyor": "belt_loop",
	"gears_large": "gears_loop", "drill": "crusher_loop", "grinder": "crusher_loop", "sifter": "belt_loop",
	"lathe": "saw_loop", "trip_hammer": "gears_loop", "assembler": "gears_loop",
	"custom_drive": "gears_loop", "inclined_conveyor": "belt_loop", "steam_crank": "chuff_loop", "steam_engine": "chuff_loop",
	"small_dynamo": "hum_loop", "small_motor": "hum_loop", "steam_converter": "chuff_loop", "steam_assembler": "chuff_loop",
	"steam_exhaust": "hiss_loop", "steam_relief": "hiss_loop",
	"ball_mill": "crusher_loop", "ore_crusher": "crusher_loop", "industrial_drill": "crusher_loop", "quarry_machine": "crusher_loop", "concrete_mixer": "crusher_loop", "concrete_mixer_2": "crusher_loop",
	"industrial_saw": "saw_loop", "precision_lathe": "saw_loop", "milling_machine": "saw_loop", "drill_press": "saw_loop", "ore_washer": "water_loop", "rolling_mill": "gears_loop", "steel_gears": "gears_loop",
	"industrial_press": "gears_loop", "industrial_assembler": "gears_loop", "wire_mill": "belt_loop", "pipe_former": "gears_loop", "fastener_machine": "gears_loop", "winding_machine": "belt_loop",
	"block_machine": "gears_loop", "steam_drill": "chuff_loop", "steam_piston_drill": "chuff_loop", "reinforced_drill": "chuff_loop", "dc_drill": "crusher_loop", "geared_drill": "crusher_loop", "precision_drill": "crusher_loop", "hydraulic_drill": "crusher_loop",
	"steam_excavator": "chuff_loop", "electric_excavator": "crusher_loop", "grading_rig": "crusher_loop", "earthmover": "crusher_loop",
	"smart_drill": "crusher_loop", "plc_drill": "crusher_loop", "multi_drill": "crusher_loop", "cnc_rig": "crusher_loop", "extraction_station": "crusher_loop", "steam_pump": "chuff_loop", "alarm_bell": "bell_loop",
	"wafer_saw": "saw_loop", "die_saw": "saw_loop", "pcb_drill": "saw_loop", "wafer_polisher": "fine_loop", "pcb_printer": "fine_loop", "component_placer": "fine_loop", "board_tester": "fine_loop",
	"pattern_projector": "fine_loop", "die_bonder": "fine_loop", "chip_tester": "fine_loop", "packaging_press": "gears_loop", "laminator": "gears_loop", "electronics_assembler": "gears_loop",
	"silicon_furnace": "oven_loop", "crystal_grower": "oven_loop", "process_chamber": "oven_loop", "pcb_finisher": "oven_loop", "reflow_oven": "oven_loop", "wafer_furnace": "oven_loop",
	"computer": "fan_loop", "monitoring_station": "fan_loop",
	"polymer_processor": "kettle_loop", "resin_reactor": "kettle_loop", "curing_chamber": "oven_loop", "composite_press": "oven_loop", "solder_station": "oven_loop",
	"fibre_loom": "loom_loop", "foil_mill": "gears_loop", "industrial_electronics_assembler": "fine_loop", "signal_tower": "horn_loop"})
## Voices of machines without a shaft that are heard while they work.
const STILL: PackedStringArray = ["oven_loop", "fan_loop", "kettle_loop"]
const HORN: int = 8 # the fourth signal of a tower
const HUMS: Array = [CircuitNet.TRAFO, CircuitNet.TRAFO3, CircuitNet.CHARGER]
const RIVER_RANGE: float = 30.0
## contact -> [sound, variants, volume dB]
const CONTACTS: Dictionary = {
	"tree": ["chop", 3, 0.0], "rock": ["mine", 3, -4.0], "ore": ["mine", 3, -4.0],
	"bush": ["rustle", 3, -6.0], "place": ["tap", 3, -4.0], "remove": ["tap", 3, -7.0],
	"craft": ["tap", 3, -6.0], "operate": ["tap", 3, -5.0], "feed": ["stones", 3, -4.0], "collect": ["stones", 3, -8.0],
	"coal": ["mine", 3, -5.0], "iron_ore": ["mine", 3, -4.0], "copper_ore": ["mine", 3, -4.0], "clay": ["stones", 3, -5.0], "sand": ["stones", 3, -7.0],
	"limestone": ["mine", 3, -4.0], "tin_ore": ["mine", 3, -4.0], "gravel_patch": ["stones", 3, -5.0], "silica": ["stones", 3, -7.0], "fireclay": ["stones", 3, -5.0], "dig": ["stones", 3, -5.0], "blast": ["mine", 3, 6.0],
	"switch": ["click", 3, -9.0], "latex_tree": ["chop", 3, 0.0], "pour": ["pour", 2, -3.0], "fill": ["pour", 2, -5.0],
}

var world: WorldView = null

var _wind: AudioStreamPlayer = null
var _birds: AudioStreamPlayer = null
var _stream: AudioStreamPlayer = null
var _voices: Dictionary = {} # cell, or number of a locomotive or wagon -> AudioStreamPlayer3D
var _clock: float = 0.0


func setup(w: WorldView) -> void:
	world = w
	_wind = _loop("wind_loop")
	_birds = _loop("birds_loop")
	w.rig.stepped.connect(_step)
	w.rig.landed.connect(func() -> void: _flat("land", -8.0))
	w.rig.splashed.connect(func(into: bool) -> void: _flat("splash_%d" % (randi() % 3), -5.0 if into else -12.0))
	w.rig.stroked.connect(func() -> void: _flat("swim_%d" % (randi() % 3), -10.0))
	w.hands.impact.connect(_contact)
	w.sim.switched.connect(func(cell: Vector2i) -> void:
		if w.build.model_position(cell).distance_to(w.rig.camera.global_position) < MACHINE_RANGE:
			var small: bool = BuildingDB.group(w.session.buildings[cell]["kind"]) == "Electronics"
			_at("click_%d" % (randi() % 3) if small else "clunk", w.build.model_position(cell) + Vector3.UP, -10.0 if small else -8.0))
	w.interaction.felled.connect(func(pos: Vector3) -> void: _at("tree_fall", pos, 2.0, Viewmodel.HIT_TIME))


func _loop(file: String) -> AudioStreamPlayer:
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = _looped(file)
	p.volume_db = -60.0
	p.autoplay = true
	add_child(p)
	return p


static func _sound(file: String) -> AudioStream:
	var ogg: String = "res://audio/%s.ogg" % file
	return load(ogg if ResourceLoader.exists(ogg) else "res://audio/%s.wav" % file)


static func _looped(file: String) -> AudioStream:
	var s: AudioStream = _sound(file)
	if s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = roundi(s.get_length() * s.mix_rate)
	else:
		s.loop = true
	return s


func _flat(file: String, db: float) -> void:
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = _sound(file)
	p.volume_db = db
	p.bus = &"Effects"
	p.pitch_scale = randf_range(0.93, 1.07)
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()


func _at(file: String, pos: Vector3, db: float, delay: float = 0.0) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
		if not is_inside_tree():
			return
	var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	p.stream = _sound(file)
	p.volume_db = db
	p.unit_size = 6.0
	p.max_distance = 120.0
	p.bus = &"Effects"
	p.pitch_scale = randf_range(0.94, 1.06)
	p.finished.connect(p.queue_free)
	add_child(p)
	p.global_position = pos
	p.play()


func _contact(what: String, pos: Vector3) -> void:
	if CONTACTS.has(what):
		var c: Array = CONTACTS[what]
		_at("%s_%d" % [c[0], randi() % int(c[1])], pos + Vector3.UP * 0.8, c[2])


func _step() -> void:
	var p: Vector3 = world.rig.fp_pos
	var under: String = world.build.rules.floor_kind(p.x, p.z, p.y)
	if under != "" and not under.contains("stone") and under != "foundation" and BuildingDB.STRUCTURES[under].get("group") != "Concrete" and under != "gravel_road": # boards
		_flat("tap_%d" % (randi() % 3), -18.0 if world.rig.crouching else -12.0)
		return
	var ground: String = "grass"
	var w: Color = world.gen.ground_weights(p.x, p.z, p.y) # litter, dry grass, soil, rock
	if w.a > 0.5 or under != "":
		ground = "stone"
	elif w.r > 0.5 or w.b > 0.4:
		ground = "dirt"
	_flat("step_%s_%d" % [ground, randi() % 4], -13.0 if world.rig.crouching else -7.0)


func _process(delta: float) -> void:
	if world == null:
		return
	# Birds belong to the woods near the ground; wind takes over with height.
	var up: float = clampf(world.rig.camera.global_position.y / 220.0, 0.0, 1.0)
	var amb: float = Settings.volume_ambience * (0.12 if world.rig.is_under_water() else 1.0)
	var k: float = 1.0 - exp(-1.5 * delta)
	_wind.volume_db = lerpf(_wind.volume_db, linear_to_db(maxf(amb * lerpf(0.16, 0.5, up), 0.0001)), k)
	_birds.volume_db = lerpf(_birds.volume_db, linear_to_db(maxf(amb * lerpf(0.5, 0.0, up), 0.0001)), k)
	_clock -= delta
	if _clock <= 0.0:
		_clock = 0.1
		_machines()


## One loop per nearby turning machine, pitched by its simulated speed.
func _machines() -> void:
	var ear: Vector3 = world.rig.camera.global_position
	var want: Dictionary = {}
	var near: Array = []
	if world.sim.net != null:
		for cell: Vector2i in world.sim.net.node_of:
			if maxf(absf(cell.x - ear.x), absf(BuildingDB.ground(cell).y - ear.z)) > MACHINE_RANGE:
				continue
			var rpm: float = absf(world.sim.rpm_of(cell))
			if rpm > 0.5 and world.build.nodes.has(cell):
				var away: float = (world.build.nodes[cell] as Node3D).global_position.distance_to(ear)
				if away < MACHINE_RANGE:
					near.append([away, cell, rpm])
	for cell: Vector2i in world.plant_views.busy():
		var away: float = world.build.model_position(cell).distance_to(ear)
		if away < MACHINE_RANGE:
			near.append([away, cell, 60.0])
	for p: CircuitNet.Part in world.sim.plant.current.parts:
		if p.index < 0 and absf(p.volts) > 5.0 and (HUMS.has(p.type) or p.kind == "alarm_bell" or p.kind == "signal_tower" and int(world.session.buildings.get(p.cell, {}).get("lit", 0)) & HORN):
			var away: float = world.build.model_position(p.cell).distance_to(ear)
			if away < MACHINE_RANGE:
				near.append([away, p.cell, 60.0])
	var cars: Dictionary = {} # number -> place of the first car of a rolling train
	for t: Dictionary in world.session.trains:
		if absf(float(t["v"])) > 0.05:
			var id: int = int(t["cars"][0]["id"])
			cars[id] = world.sim.plant.trains.pose(t["cars"][0]).origin
			if ear.distance_to(cars[id]) < MACHINE_RANGE:
				near.append([ear.distance_to(cars[id]), id, absf(float(t["v"])) * 30.0]) # two rail joints a second at 2 m/s
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for n: Array in near.slice(0, MACHINE_VOICES):
		want[n[1]] = n[2]
	_river(ear)
	for cell: Variant in _voices.keys():
		if not want.has(cell):
			_voices[cell].queue_free()
			_voices.erase(cell)
	for cell: Variant in want:
		var kind: String = "" if cell is int else world.session.buildings[cell]["kind"]
		if not _voices.has(cell):
			var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
			p.stream = _looped("rail_loop" if kind == "" else LOOPS.get(kind, "fire_loop" if BuildingDB.INFO[kind].has("fire") else "hum_loop" if not BuildingDB.turns(kind) else "shaft_loop"))
			p.volume_db = -5.0 if kind == "" or BuildingDB.is_station(kind) else -11.0
			p.bus = &"Machines"
			p.unit_size = 3.0
			p.max_distance = MACHINE_RANGE + 4.0
			add_child(p)
			p.global_position = cars[cell] if cell is int else world.build.model_position(cell) + Vector3.UP * 0.5
			p.play()
			_voices[cell] = p
		if cell is int:
			_voices[cell].global_position = cars[cell]
		var full: float = 9.0 if kind != "" and BuildingDB.like(kind) == "waterwheel" else 60.0
		_voices[cell].pitch_scale = clampf(want[cell] / full, 0.3, 2.0)


## Running water, as loud as the nearest channel is close.
func _river(ear: Vector3) -> void:
	if _stream == null:
		_stream = _loop("water_loop")
	var gap: float = world.gen.river_distance(ear.x, ear.z)
	var gain: float = clampf(1.0 - gap / RIVER_RANGE, 0.0, 1.0) * clampf(1.0 - (ear.y - WorldGen.WATER_Y) / RIVER_RANGE, 0.0, 1.0)
	_stream.volume_db = linear_to_db(maxf(Settings.volume_ambience * gain * 0.5, 0.0001))
