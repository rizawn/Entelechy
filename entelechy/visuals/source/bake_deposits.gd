extends SceneTree
## Bakes the open patches (models/nature/patch_*.res) and the latex tree from meshes that are
## already baked.   godot --headless --path . -s res://visuals/source/bake_deposits.gd

const OUT: String = "res://visuals/models/nature/%s.res"
## kind -> [material of the lumps, material of the ground between them, lumps, their size]
const LOOKS: Dictionary = {"coal": ["ent_coal", "ent_coal", 9, 0.30], "iron_ore": ["ent_iron_ore", "ent_gravel", 8, 0.32],
	"copper_ore": ["ent_copper_ore", "ent_gravel", 8, 0.32], "clay": ["ent_clay", "ent_clay", 5, 0.26], "sand": ["ent_sand", "ent_sand", 0, 0.0],
	"limestone": ["ent_limestone", "ent_limestone", 8, 0.36], "gravel_patch": ["ent_gravel", "ent_gravel", 14, 0.13], "tin_ore": ["ent_tin_ore", "ent_gravel", 9, 0.26],
	"silica": ["ent_silica", "ent_silica", 0, 0.0], "fireclay": ["ent_firebrick", "ent_firebrick", 5, 0.26]}


func _initialize() -> void:
	for kind: String in LOOKS:
		_patch(kind)
	var tree: ArrayMesh = (load(OUT % "tree_linden_b") as ArrayMesh).duplicate()
	var bark: StandardMaterial3D = tree.surface_get_material(0).duplicate()
	bark.albedo_color = Color(1.9, 1.75, 1.5) # pale, so a latex tree can be told from a linden
	tree.surface_set_material(0, bark)
	print("latex_tree ", ResourceSaver.save(tree, OUT % "latex_tree"))
	quit()


func _patch(kind: String) -> void:
	var look: Array = LOOKS[kind]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = rng.randi() % 9999
	noise.frequency = 0.9
	var top: float = 0.26 if kind in ["sand", "clay", "silica", "fireclay"] else 0.07
	var ground: SurfaceTool = SurfaceTool.new()
	ground.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: int = 10
	var segs: int = 28
	for ring in rings + 1:
		for s in segs:
			var a: float = TAU * s / segs
			var r: float = 1.15 * ring / rings * (1.0 + 0.22 * noise.get_noise_2d(cos(a) * 2.0, sin(a) * 2.0))
			var k: float = float(ring) / rings
			var y: float = top * (1.0 - k * k) + noise.get_noise_2d(cos(a) * r * 3.0, sin(a) * r * 3.0) * 0.09 * (1.0 - k) - 0.14 * pow(k, 6.0)
			ground.add_vertex(Vector3(cos(a) * r, y, sin(a) * r))
	for ring in rings:
		for s in segs:
			var i: int = ring * segs + s
			var j: int = ring * segs + (s + 1) % segs
			for v: int in [i, j, i + segs, j, j + segs, i + segs]:
				ground.add_index(v)
	ground.generate_normals()
	var out: ImporterMesh = ImporterMesh.new()
	out.add_surface(Mesh.PRIMITIVE_TRIANGLES, ground.commit_to_arrays(), [], {}, _mat(look[1]))
	if look[2] > 0:
		var lumps: SurfaceTool = SurfaceTool.new()
		lumps.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i: int in look[2]:
			var stone: Mesh = load(OUT % ("stone_%d" % (i % 2)))
			var wide: float = maxf(stone.get_aabb().size.x, stone.get_aabb().size.z)
			var at: Vector2 = Vector2.from_angle(i * 2.4 + rng.randf()) * sqrt((i + 0.3) / float(look[2])) * 0.8
			var size: float = float(look[3]) * rng.randf_range(0.8, 1.7)
			var b: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.5, 0.5), rng.randf() * TAU, rng.randf_range(-0.5, 0.5))).scaled(Vector3.ONE * size / wide)
			lumps.append_from(stone, 0, Transform3D(b, Vector3(at.x, top * (1.0 - at.length_squared()) + 0.02, at.y)))
		out.add_surface(Mesh.PRIMITIVE_TRIANGLES, lumps.commit_to_arrays(), [], {}, _mat(look[0]))
	out.generate_lods(60.0, 25.0, [])
	var m: ArrayMesh = out.get_mesh()
	print("patch_", kind, " ", m.get_aabb(), " ", ResourceSaver.save(m, OUT % ("patch_" + kind)))


func _mat(n: String) -> Material:
	return load("res://visuals/materials/%s.tres" % n)
