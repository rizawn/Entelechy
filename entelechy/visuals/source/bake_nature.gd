extends SceneTree
## Editor-time bake of trees, rocks, plants and grass into visuals/models/nature/*.res.
## usage: godot --path entelechy -s res://visuals/source/bake_nature.gd -- <download dir>
## Needs a window: tree impostors are rendered into foliage.png (re-import afterwards).

const TreeBuilder: GDScript = preload("res://visuals/source/tree_builder.gd")
const OUT: String = "res://visuals/models/nature/"
const MATS: String = "res://visuals/materials/nature/"
const TEX: String = "res://visuals/textures/"

## Tree variants; the array index is the impostor slot unless "slot" borrows another's.
const TREES: Array[Dictionary] = [
	{"name": "linden_a", "form": "broad", "seed": 3, "height": 9.2, "trunk": 0.27, "crown_from": 0.27, "width": 3.1, "branches": 17, "subs": 5, "per_sub": 6, "leaf": 1.05, "row": 0},
	{"name": "linden_b", "form": "broad", "seed": 8, "height": 7.6, "trunk": 0.23, "crown_from": 0.24, "width": 2.8, "branches": 15, "subs": 5, "per_sub": 6, "leaf": 1.0, "row": 0, "wobble": 0.09},
	{"name": "alder", "form": "broad", "seed": 21, "height": 8.4, "trunk": 0.22, "crown_from": 0.25, "width": 2.2, "branches": 17, "subs": 5, "per_sub": 5, "leaf": 0.95, "row": 1},
	{"name": "alder_young", "form": "broad", "seed": 34, "height": 4.6, "trunk": 0.10, "crown_from": 0.26, "width": 1.25, "branches": 11, "subs": 4, "per_sub": 4, "leaf": 0.72, "row": 1},
	{"name": "fir_tall", "form": "conifer", "seed": 5, "height": 12.5, "trunk": 0.25, "crown_from": 0.11, "width": 2.35, "whorl": 0.30, "row": 2, "fold": 0.1, "top_at": 0.3},
	{"name": "fir", "form": "conifer", "seed": 13, "height": 8.6, "trunk": 0.19, "crown_from": 0.07, "width": 2.0, "whorl": 0.28, "row": 2, "fold": 0.1, "top_at": 0.3},
	{"name": "fir_young", "form": "conifer", "seed": 17, "height": 4.0, "trunk": 0.09, "crown_from": 0.05, "width": 1.15, "whorl": 0.28, "row": 2, "fold": 0.1, "top_at": 0.3},
	{"name": "thicket", "form": "broad", "seed": 55, "height": 1.35, "trunk": 0.035, "crown_from": 0.06, "width": 0.75, "branches": 9, "subs": 3, "per_sub": 3, "leaf": 0.5, "row": 0, "wobble": 0.25},
	{"name": "thicket_b", "slot": 3, "form": "broad", "seed": 58, "height": 1.7, "trunk": 0.035, "crown_from": 0.05, "width": 0.7, "branches": 11, "subs": 3, "per_sub": 3, "leaf": 0.5, "row": 1, "wobble": 0.25},
	{"name": "dead", "form": "broad", "seed": 71, "height": 7.0, "trunk": 0.21, "crown_from": 0.30, "width": 2.0, "branches": 9, "subs": 3, "per_sub": 0, "leaf": 1.0, "row": 0, "leaves": false, "wobble": 0.13},
]

var dl: String = ""


func _initialize() -> void:
	dl = OS.get_cmdline_user_args()[0].rstrip("/") + "/"
	_run.call_deferred()


func _run() -> void:
	var leaf: ShaderMaterial = _shader_mat("foliage", {"albedo_tex": _tex("foliage.png")}, "foliage")
	var far: ShaderMaterial = _shader_mat("foliage", {"albedo_tex": _tex("foliage.png"), "far_trees": true, "wind": 0.0}, "foliage_far")
	var bark_fir: Material = _std("bark_fir", 0.92)
	var bark_leafy: Material = _std("bark_leafy", 0.92)
	var shots: Array[Image] = []
	for i in TREES.size():
		var b: RefCounted = TreeBuilder.new()
		b.call("build", TREES[i], TREES[i].get("slot", i))
		var bark: Material = bark_fir if TREES[i]["form"] == "conifer" else bark_leafy
		_save(b.call("mesh", bark, leaf, true), "tree_" + String(TREES[i]["name"]))
		print(TREES[i]["name"], ": ", b.call("stats"))
		if TREES[i].get("leaves", true) and not TREES[i].has("slot"):
			_save(b.call("far_mesh", far), "far_" + String(TREES[i]["name"]))
			await _shoot(b, bark, leaf, shots)
	_store_impostors(shots)
	_rocks()
	_plants()
	_grass()
	quit()


func _tex(file: String) -> Texture2D:
	return load(TEX + file) as Texture2D


func _keep(res: Resource, path: String) -> void:
	var err: Error = ResourceSaver.save(res, path)
	assert(err == OK, path)
	res.take_over_path(path)


func _save(m: Mesh, file: String) -> void:
	_keep(m, OUT + file + ".res")


func _shader_mat(shader: String, params: Dictionary, file: String) -> ShaderMaterial:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = load("res://visuals/shaders/%s.gdshader" % shader)
	for k: String in params:
		m.set_shader_parameter(k, params[k])
	_keep(m, MATS + file + ".tres")
	return m


func _std(file: String, rough: float, alpha: bool = false) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.roughness = rough
	m.metallic_specular = 0.3
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if alpha:
		m.albedo_texture = _tex(file + ".png")
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.35
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.backlight_enabled = true
		m.backlight = Color(0.16, 0.2, 0.08)
	else:
		m.albedo_texture = _tex(file + "_albedo.jpg")
		m.normal_enabled = true
		m.normal_texture = _tex(file + "_normal.jpg")
	if file == "rock_01":
		m.albedo_color = Color(0.74, 0.86, 1.0) # pull the warm scan towards the grey one
	_keep(m, MATS + file + ".tres")
	return m


# ------------------------------------------------------------------ impostors

func _shoot(b: RefCounted, bark: Material, leaf: Material, shots: Array[Image]) -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1024, 1024)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.debug_draw = Viewport.DEBUG_DRAW_UNSHADED
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = b.call("mesh", bark, leaf, false)
	vp.add_child(mi)
	var cam: Camera3D = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var s: float = b.call("impostor_size")
	cam.size = s
	cam.far = 200.0
	vp.add_child(cam)
	for view in 2:
		if view == 0:
			cam.position = Vector3(0, s * 0.5, 50)
			cam.rotation = Vector3.ZERO
		else:
			cam.position = Vector3(0, 60, 0)
			cam.rotation = Vector3(-PI / 2, 0, 0)
		for _i in 4:
			await process_frame
		var img: Image = vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.fix_alpha_edges()
		img.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		shots.append(img)
	vp.queue_free()


func _store_impostors(shots: Array[Image]) -> void:
	var path: String = ProjectSettings.globalize_path(TEX + "foliage.png")
	var atlas: Image = Image.load_from_file(path)
	atlas.convert(Image.FORMAT_RGBA8)
	for i in shots.size():
		atlas.blit_rect(shots[i], Rect2i(0, 0, 256, 256), Vector2i((i % 8) * 256, 1536 + (i / 8) * 256))
	atlas.fix_alpha_edges()
	atlas.save_png(path)


# ------------------------------------------------------------------ scanned models

## name -> [arrays, own node name] of every mesh in a glTF file.
func _gltf(id: String) -> Dictionary:
	var doc: GLTFDocument = GLTFDocument.new()
	var st: GLTFState = GLTFState.new()
	var err: Error = doc.append_from_file(dl + id + "/" + id + ".gltf", st, 8)
	assert(err == OK, id)
	var scene: Node = doc.generate_scene(st)
	var out: Dictionary = {}
	for n: Node in scene.find_children("*", "MeshInstance3D", true, false):
		out[String(n.name)] = (n as MeshInstance3D).mesh.surface_get_arrays(0)
	scene.free()
	return out


## Centre on the footprint, scale to `width` metres and sink `sink` of the height.
func _fit(a: Array, width: float, sink: float, from_origin: bool = false) -> Array:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var b: AABB = AABB(v[0], Vector3.ZERO)
	for p: Vector3 in v:
		b = b.expand(p)
	var k: float = width / maxf(b.size.x, b.size.z) if width > 0.0 else 1.0
	var c: Vector3 = Vector3(b.get_center().x, b.position.y + b.size.y * sink, b.get_center().z)
	if from_origin:
		c = Vector3.ZERO
	for i in v.size():
		v[i] = (v[i] - c) * k
	a[Mesh.ARRAY_VERTEX] = v
	return a


## Mesh with automatic LODs; `max_tris` > 0 starts from the first LOD under that count.
func _lod(a: Array, mat: Material, file: String, max_tris: int = 0) -> void:
	var im: ImporterMesh = ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, mat)
	im.generate_lods(60.0, 25.0, [])
	if max_tris > 0:
		for i in im.get_surface_lod_count(0):
			var idx: PackedInt32Array = im.get_surface_lod_indices(0, i)
			if idx.size() / 3 <= max_tris:
				var st: SurfaceTool = SurfaceTool.new()
				a[Mesh.ARRAY_INDEX] = idx
				st.create_from_arrays(a)
				st.deindex()
				st.index()
				im = ImporterMesh.new()
				im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, mat)
				im.generate_lods(60.0, 25.0, [])
				break
	var m: ArrayMesh = im.get_mesh()
	var b: AABB = m.get_aabb()
	var lods: PackedInt32Array = []
	for i in im.get_surface_lod_count(0):
		lods.append(im.get_surface_lod_indices(0, i).size() / 3)
	print(file, ": ", im.get_surface_arrays(0)[Mesh.ARRAY_INDEX].size() / 3, " tris, lods ", lods, " size ", b.size, " y0 ", snappedf(b.position.y, 0.01))
	_save(m, file)


func _rocks() -> void:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.frequency = 0.02
	noise.fractal_octaves = 4
	var nt: NoiseTexture2D = NoiseTexture2D.new()
	nt.width = 256
	nt.height = 256
	nt.seamless = true
	nt.generate_mipmaps = true
	nt.noise = noise
	var set1: Dictionary = _gltf("rock_moss_set_01")
	var set2: Dictionary = _gltf("rock_moss_set_02")
	var m1: Material = _std("rock_01", 0.88)
	var m2: Material = _std("rock_02", 0.88)
	var k: int = 0
	for pick: Array in [[set1, "rock_moss_set_01_rock03", m1], [set1, "rock_moss_set_01_rock04", m1], [set1, "rock_moss_set_01_rock02", m1],
			[set2, "rock_moss_set_02_rock07", m2], [set2, "rock_moss_set_02_rock11", m2], [set2, "rock_moss_set_02_rock12", m2]]:
		_lod(_fit(pick[0][pick[1]], 2.0, 0.22), pick[2], "rock_%d" % k)
		k += 1
	k = 0
	for pick: Array in [[set1, "rock_moss_set_01_rock04", "rock_01"], [set2, "rock_moss_set_02_rock11", "rock_02"], [set1, "rock_moss_set_01_rock06", "rock_01"]]:
		var om: ShaderMaterial = _shader_mat("ore", {"albedo_tex": _tex(pick[2] + "_albedo.jpg"), "normal_tex": _tex(pick[2] + "_normal.jpg"), "noise_tex": nt}, "ore_%d" % k)
		_lod(_fit(_gltf(String(pick[1]).left(16))[pick[1]], 2.1, 0.2), om, "ore_%d" % k)
		k += 1
	_lod(_fit(_gltf("rock_07")["rock_07"], 0.32, 0.25), _std("stone_07", 0.85), "stone_0", 900)
	_lod(_fit(_gltf("rock_09")["rock_09_LOD0"], 0.2, 0.25), _std("stone_09", 0.85), "stone_1", 900)
	_lod(_fit(_gltf("dead_tree_trunk_02")["dead_tree_trunk_02"], 0.0, 0.22), _std("log", 0.9), "log", 6000)
	_lod(_fit(_gltf("tree_stump_01")["tree_stump_01"], 1.15, 0.3), _std("stump", 0.9), "stump", 4000)


func _plants() -> void:
	var shrub: Material = _std("shrub", 0.75, true)
	var s: Dictionary = _gltf("shrub_02")
	for i in 2:
		_lod(_fit(s[["shrub_02_a", "shrub_02_d"][i]], 0.0, 0.03, true), shrub, "bush_%d" % i)
	var fern: Material = _std("fern", 0.75, true)
	var f: Dictionary = _gltf("fern_02")
	for i in 2:
		_lod(_fit(f[["fern_02_a", "fern_02_d"][i]], 0.0, 0.03, true), fern, "fern_%d" % i)
	_lod(_fit(_gltf("periwinkle_plant")["periwinkle_plant_06_LOD0"], 0.0, 0.02, true), _std("flower", 0.7, true), "flower")


# ------------------------------------------------------------------ grass

## Tufts of real blades. Second LOD keeps a third of the blades, three times as wide.
func _grass() -> void:
	var mat: ShaderMaterial = _shader_mat("grass", {}, "grass")
	for t: Array in [["grass_short", 34, 0.19, 0.32, 0.0, 5], ["grass_tall", 28, 0.40, 0.27, 0.0, 6], ["grass_dry", 20, 0.50, 0.26, 0.5, 7]]:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = int(t[5])
		var v: PackedVector3Array = []
		var n: PackedVector3Array = []
		var c: PackedColorArray = []
		var full: PackedInt32Array = []
		var low: PackedInt32Array = []
		for i in int(t[1]) + int(t[1]) / 3:
			var far: bool = i >= int(t[1])
			var az: float = rng.randf() * TAU
			var root_p: Vector3 = Vector3(cos(az), 0, sin(az)) * float(t[3]) * sqrt(rng.randf())
			var h: float = float(t[2]) * rng.randf_range(0.6, 1.15)
			var lean: Vector3 = (Vector3(cos(az), 0, sin(az)) + Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1))).normalized() * h * rng.randf_range(0.15, 0.65)
			var fa: float = rng.randf() * TAU
			var side: Vector3 = Vector3(cos(fa), 0, sin(fa)) * (0.0075 if not far else 0.022)
			var phase: float = rng.randf()
			var headed: bool = rng.randf() < float(t[4])
			var o: int = v.size()
			var steps: int = 1 if far else 3
			for k in steps + 1:
				var u: float = float(k) / steps
				var p: Vector3 = root_p + Vector3.UP * h * (u - 0.18 * u * u) + lean * u * u - Vector3.UP * 0.02
				var w: float = 1.0 - pow(u, 1.6) * 0.95
				var hd: float = 1.0 if headed and u > 0.7 else 0.0
				if hd > 0.0:
					w = 0.75 if k < steps else 0.1
				for sg: float in [-1.0, 1.0]:
					v.append(p + side * w * sg)
					n.append((lean.normalized() * 0.4 + Vector3.UP).normalized())
					c.append(Color(u, phase, hd))
			for k in steps:
				var q: int = o + k * 2
				var tri: PackedInt32Array = [q, q + 2, q + 1, q + 1, q + 2, q + 3]
				if far:
					low.append_array(tri)
				else:
					full.append_array(tri)
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_INDEX] = full
		var m: ArrayMesh = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {0.03: low})
		m.surface_set_material(0, mat)
		_save(m, t[0])
		print(t[0], ": ", full.size() / 3, "/", low.size() / 3, " tris")
