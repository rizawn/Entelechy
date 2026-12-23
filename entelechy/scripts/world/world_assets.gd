class_name WorldAssets
extends RefCounted
## Shared meshes and materials of the natural world. The meshes are baked by
## visuals/source/bake_nature.gd; which variant a resource shows is a pure function of its
## place, so nothing about looks is stored in saves.

const MODELS: String = "res://visuals/models/nature/%s.res"
const BROADLEAF: PackedStringArray = ["linden_a", "alder", "linden_b", "linden_a", "alder", "alder_young"]
const CONIFER: PackedStringArray = ["fir_tall", "fir", "fir_tall", "fir", "fir_young"]
const BUSHES: PackedStringArray = ["tree_thicket", "tree_thicket_b", "tree_thicket", "tree_thicket_b", "bush_0", "bush_1"]

static var _ground: ShaderMaterial = null
static var _highlight: ShaderMaterial = null
static var _meshes: Dictionary = {}


static func ground_material() -> ShaderMaterial:
	if _ground == null:
		_ground = ShaderMaterial.new()
		_ground.shader = load("res://visuals/shaders/terrain.gdshader")
		_ground.set_shader_parameter("albedo_tex", load("res://visuals/textures/terrain_albedo.png"))
		_ground.set_shader_parameter("normal_tex", load("res://visuals/textures/terrain_normal.png"))
		_ground.set_shader_parameter("macro_tex", noise_texture(false, 0.02))
	return _ground


static func noise_texture(normal: bool, freq: float) -> NoiseTexture2D:
	var n: FastNoiseLite = FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed = 7177
	n.frequency = freq
	n.fractal_octaves = 4
	var t: NoiseTexture2D = NoiseTexture2D.new()
	t.width = 256
	t.height = 256
	t.seamless = true
	t.generate_mipmaps = true
	t.as_normal_map = normal
	t.bump_strength = 5.0
	t.noise = n
	return t


static func highlight_material() -> ShaderMaterial:
	if _highlight == null:
		_highlight = ShaderMaterial.new()
		_highlight.shader = load("res://visuals/shaders/highlight.gdshader")
	return _highlight


## Hover cue on a resource. Leaf cards cannot take an overlay (it would show the whole
## quads), so trees and bushes only light up their bark.
static func set_highlight(mi: MeshInstance3D, on: bool) -> void:
	if mi.mesh.get_surface_count() < 2:
		var alpha: BaseMaterial3D = mi.mesh.surface_get_material(0) as BaseMaterial3D
		if alpha == null or alpha.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			mi.material_overlay = highlight_material() if on else null
		return
	var bark: Material = null
	if on:
		bark = mi.mesh.surface_get_material(0).duplicate()
		bark.next_pass = highlight_material()
	mi.set_surface_override_material(0, bark)


static func mesh(file: String) -> Mesh:
	if not _meshes.has(file):
		_meshes[file] = load(MODELS % file)
	return _meshes[file]


## Stable 0..1 value for a place in the world.
static func place_hash(pos: Vector3, salt: float = 0.0) -> float:
	return fposmod(sin(floorf(pos.x * 8.0) * 12.9898 + floorf(pos.z * 8.0) * 78.233 + salt) * 43758.5453, 1.0)


## Tree species by altitude and a slow drift across the land, so stands form.
static func tree_name(pos: Vector3) -> String:
	var r: float = place_hash(pos)
	var stand: float = sin(pos.x * 0.017 + 1.3) * cos(pos.z * 0.014) * 0.5 + 0.5
	var fir: bool = place_hash(pos, 3.1) < clampf((pos.y - 4.0) / 24.0 + smoothstep(0.35, 0.85, stand), 0.06, 0.96)
	var list: PackedStringArray = CONIFER if fir else BROADLEAF
	if place_hash(pos, 9.7) < 0.025:
		return "dead"
	return list[int(r * list.size()) % list.size()]


static func variant(kind: String, pos: Vector3) -> String:
	var r: float = place_hash(pos)
	match kind:
		"tree":
			return "tree_" + tree_name(pos)
		"rock":
			return "rock_%d" % (int(r * 6.0) % 6)
		"ore":
			return "ore_%d" % (int(r * 3.0) % 3)
		"coal", "iron_ore", "copper_ore", "clay", "sand":
			return "patch_" + kind
		"latex_tree":
			return kind
	return BUSHES[int(r * BUSHES.size()) % BUSHES.size()]


static func resource_mesh(kind: String, pos: Vector3 = Vector3.ZERO) -> Mesh:
	return mesh(variant(kind, pos))
