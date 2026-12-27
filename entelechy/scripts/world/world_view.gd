class_name WorldView
extends Node3D
## Root of the playable 3D world: sky, streamed terrain and scenery, machines, simulation,
## camera and interaction. One WorldView exists per loaded game session.

signal toast(text: String, level: int)

const LOAD_RADIUS: int = 2 # chunks that must exist before play starts

var session: GameSession = null
var gen: WorldGen = null
var chunks: ChunkManager = ChunkManager.new()
var build: BuildManager = BuildManager.new()
var sim: MechSim = MechSim.new()
var rig: CameraRig = CameraRig.new()
var interaction: Interaction = Interaction.new()
var hands: Viewmodel = Viewmodel.new()
var sound: Soundscape = Soundscape.new()
var sky: WorldSky = WorldSky.new()
var far: FarTerrain = FarTerrain.new()
var cover: GroundCover = GroundCover.new()
var views: MachineViews = MachineViews.new()
var plant_views: PlantViews = PlantViews.new()
var site_views: SiteViews = SiteViews.new()
var train_views: TrainViews = TrainViews.new()
var fleet_views: FleetViews = FleetViews.new()

## A goal or stage was finished.
signal quests_changed

var _running: bool = false
var _quest_clock: float = 0.0


## Build the whole world for a session. `ui_hover` returns true while the pointer is over UI.
func start(s: GameSession, ui_hover: Callable = Callable()) -> void:
	session = s
	gen = s.make_gen()
	name = "WorldView"
	sky.name = "Sky"
	add_child(sky)
	sky.setup(gen.water_level(), gen.river_uniform())
	chunks.name = "Chunks"
	chunks.threaded = true
	add_child(chunks)
	chunks.setup(gen, session.depleted, Settings.render_distance)
	build.name = "Machines"
	add_child(build)
	build.setup(session, chunks)
	far.name = "FarTerrain"
	add_child(far)
	far.setup(chunks)
	cover.name = "GroundCover"
	add_child(cover)
	cover.structures = session.structures
	cover.setup(chunks, build, session.buildings)
	sim.name = "MechSim"
	add_child(sim)
	sim.setup(session, build)
	rig.name = "CameraRig"
	add_child(rig)
	rig.setup(gen, build.stands_at)
	rig.solid_at = chunks.solid_at
	rig.wall_at = build.rules.wall_at
	rig.floor_y = build.rules.walk_y
	views.name = "MachineViews"
	add_child(views)
	views.setup(self)
	plant_views.name = "PlantViews"
	add_child(plant_views)
	plant_views.setup(self)
	site_views.name = "SiteViews"
	add_child(site_views)
	site_views.setup(self)
	train_views.name = "TrainViews"
	add_child(train_views)
	train_views.setup(self)
	fleet_views.name = "FleetViews"
	add_child(fleet_views)
	fleet_views.setup(self)
	rig.pace = func(p: Vector3) -> float: return BuildingDB.STRUCTURES.get(build.rules.floor_kind(p.x, p.z, p.y), {}).get("pace", 1.0)
	rig.apply_session(session)
	interaction.name = "Interaction"
	add_child(interaction)
	interaction.setup(session, rig, chunks, build, sim, ui_hover)
	hands.name = "Hands"
	rig.camera.add_child(hands)
	hands.setup(rig, interaction, build)
	sound.name = "Sound"
	add_child(sound)
	sound.setup(self)
	interaction.toast.connect(func(t: String, l: int) -> void: toast.emit(t, l))
	rig.camera.current = true
	apply_settings()
	rig.mode_changed.connect(_shape_trees)
	chunks.update_focus(rig.stream_point(), 0)


func apply_settings() -> void:
	chunks.set_render_distance(Settings.render_distance)
	far.tree_radius = Settings.terrain_detail + 2
	Chunk.tree_end = far.tree_end()
	_shape_trees(rig.first_person)
	RenderingServer.global_shader_parameter_set("tree_end", Chunk.tree_end)
	cover.configure(Settings.vegetation_density, Settings.vegetation_distance)
	sky.apply_settings()


## On the ground trees may take a simpler shape early; from above the gaps between their branches would show.
func _shape_trees(on_foot: bool) -> void:
	Chunk.tree_lod = ([0.5, 0.5, 1.0, 1.0] if on_foot else [1.0, 1.5, 1.0, 1.0])[Settings.terrain_detail]
	for c: Chunk in chunks.chunks.values():
		c.apply_settings()


func is_running() -> bool:
	return _running


func set_playing(on: bool) -> void:
	_running = on
	rig.input_enabled = on
	interaction.set_enabled(on)
	sim.set_physics_process(on)
	if on:
		rig.restore_mouse()
	else:
		rig.release_mouse()
		sim.release_all()


## A HUD panel is open: the mouse is a pointer, the player stands still, machines keep running.
func set_panel_open(on: bool) -> void:
	if not _running:
		return
	rig.input_enabled = not on
	interaction.set_enabled(not on)
	if on:
		rig.release_mouse()
	else:
		rig.restore_mouse()


## Streaming focus for the loading screen. Returns 0..1.
func load_step() -> float:
	chunks.update_focus(rig.stream_point(), 3)
	var near: int = 0
	var have: int = 0
	var fc: Vector2i = WorldGen.chunk_of(rig.stream_point())
	for dz in range(-LOAD_RADIUS, LOAD_RADIUS + 1):
		for dx in range(-LOAD_RADIUS, LOAD_RADIUS + 1):
			if dx * dx + dz * dz <= LOAD_RADIUS * LOAD_RADIUS + 1:
				near += 1
				if chunks.has_chunk(fc + Vector2i(dx, dz)):
					have += 1
	return float(have) / float(maxi(near, 1))


func is_loaded() -> bool:
	return chunks.is_ready_around(rig.stream_point(), LOAD_RADIUS)


func _process(delta: float) -> void:
	if session == null:
		return
	if _running:
		_quest_clock -= delta
		if _quest_clock <= 0.0:
			_quest_clock = 0.5
			_look_around()
			var news: PackedStringArray = Quests.update(session, sim)
			var won: String = Challenges.watch(sim, 0.5)
			if won != "":
				news.append(won)
			for line: String in news:
				toast.emit(line, 1)
			if not news.is_empty():
				quests_changed.emit()
	chunks.update_focus(rig.stream_point())
	_update_scenery()
	if _running:
		for line: String in Concrete.tick(session, delta):
			toast.emit(line, 1)
		session.play_seconds += delta
		rig.write_session(session)


## Deposits in the chunks around the player go onto the map.
func _look_around() -> void:
	var here: Vector2i = WorldGen.chunk_of(rig.stream_point())
	for z in range(-1, 2):
		for x in range(-1, 2):
			var c: Vector2i = here + Vector2i(x, z)
			if not session.found.has(c) and session.found.size() < GameSession.MAX_FOUND and Deposits.kind_of(gen, c) + Deposits.kind_2_of(gen, c) != "":
				session.found[c] = true
				session.dirty = true


func _update_scenery() -> void:
	var eye: Vector3 = rig.camera.global_position
	far.update(rig.stream_point(), rig.altitude())
	cover.update(eye)
	sky.follow(rig.camera, rig.altitude(), rig.is_under_water())


func shutdown() -> void:
	set_playing(false)
	rig.release_mouse()
	if sim != null:
		sim.release_all()
