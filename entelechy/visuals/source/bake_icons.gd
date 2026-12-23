extends SceneTree
## Renders one picture per item from the game's own models into visuals/icons/<id>.png.
##   godot --path . -s res://visuals/source/bake_icons.gd [-- id ...]      (needs a window)

const SIDE: int = 128


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(SIDE, SIDE) * 2
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	var sky: Sky = Sky.new()
	var pano: PanoramaSkyMaterial = PanoramaSkyMaterial.new()
	pano.panorama = load("res://visuals/textures/sky.hdr")
	sky.sky_material = pano
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	for l: Array in [[Vector3(-42, -38, 0), 2.1, Color(1.0, 0.95, 0.86)], [Vector3(-18, 130, 0), 0.8, Color(0.75, 0.85, 1.0)]]:
		var sun: DirectionalLight3D = DirectionalLight3D.new()
		sun.rotation_degrees = l[0]
		sun.light_energy = l[1]
		sun.light_color = l[2]
		sun.light_specular = 0.25
		sun.shadow_enabled = l[1] > 1.0
		vp.add_child(sun)
	var cam: Camera3D = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.01
	cam.far = 60.0
	vp.add_child(cam)
	var mi: MeshInstance3D = MeshInstance3D.new()
	vp.add_child(mi)
	var ids: PackedStringArray = OS.get_cmdline_user_args() if not OS.get_cmdline_user_args().is_empty() else ItemDB.ids()
	for id: String in ids:
		mi.mesh = BuildManager.models.item_mesh(id)
		var tool: bool = Viewmodel.TOOLS.has(id) or id in ["charcoal_mark", "manual_shears", "bench_cutter", "bench_stripper"]
		mi.rotation_degrees = Vector3(0, 0, -45) if tool else Vector3.ZERO
		# Tools are seen flat from the side, everything else from above the corner.
		var turn: Basis = Basis(Vector3.UP, deg_to_rad(90.0)) if tool else Basis(Vector3.UP, deg_to_rad(_yaw(id))) * Basis(Vector3.RIGHT, deg_to_rad(-28.0))
		if tool:
			mi.basis = Basis(Vector3.RIGHT, deg_to_rad(-45.0)) * Basis(Vector3.UP, deg_to_rad(12.0))
		var box: AABB = mi.mesh.get_aabb()
		var lo: Vector3 = Vector3.INF
		var hi: Vector3 = -Vector3.INF
		for i in 8:
			var p: Vector3 = turn.inverse() * (mi.basis * box.get_endpoint(i))
			lo = lo.min(p)
			hi = hi.max(p)
		var mid: Vector3 = (lo + hi) * 0.5
		cam.basis = turn
		cam.position = turn * Vector3(mid.x, mid.y, hi.z + 5.0)
		cam.size = maxf(hi.x - lo.x, hi.y - lo.y) * 1.04
		for _i in 3:
			await process_frame
		var img: Image = vp.get_texture().get_image()
		var used: Rect2i = img.get_used_rect()
		if used.size.x > 8 and used.size.y > 8: # corners of the box are empty: crop to what is drawn
			var side: int = maxi(used.size.x, used.size.y) + 6
			var square: Image = Image.create(side, side, false, img.get_format())
			square.blit_rect(img, used, (Vector2i(side, side) - used.size) / 2)
			img = square
		img.resize(SIDE, SIDE, Image.INTERPOLATE_LANCZOS)
		img.fix_alpha_edges()
		img.save_png("res://visuals/icons/%s.png" % id)
	print("icons: %d" % ids.size())
	quit()


## Parts on the far side of a cell are seen from their front.
func _yaw(id: String) -> float:
	return -52.0 if BuildingDB.is_structure(id) and BuildingDB.STRUCTURES[id]["slot"] in ["edge", "step", "roof"] else 35.0
