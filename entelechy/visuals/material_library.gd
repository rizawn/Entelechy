extends RefCounted
## Entelechy machine, tool and clothing materials.
##
## Source of truth for the surface materials named in the Forma GLBs. Photo PBR sets
## (textures/m_*, see visuals/source/bake_textures.py) are mapped object-space triplanar, so
## the meshes need no UV unwrap. visuals/source/bake_materials.gd saves each one to
## visuals/materials/<name>.tres; machines.gd loads those files.

const NAMES: PackedStringArray = [
	"ent_timber", "ent_iron_cast", "ent_steel", "ent_paint_ochre",
	"ent_paint_green", "ent_bronze", "ent_rubber", "ent_stone", "ent_lamp",
	"ent_handle", "ent_cloth", "ent_copper", "ent_bark", "ent_rope", "ent_gravel", "ent_shingle",
	"ent_leaf", "ent_leather",
]

## name: [texture set, albedo tint, metallic, roughness factor, uv scale, normal strength]
const SPECS: Dictionary = {
	"ent_timber": ["timber", Color(1, 1, 1), 0.0, 1.0, 1.6, 1.0],
	"ent_handle": ["handle", Color(1, 1, 1), 0.0, 0.75, 1.8, 0.5],
	"ent_cloth": ["cloth", Color(1, 1, 1), 0.0, 1.0, 5.0, 0.8],
	"ent_iron_cast": ["iron", Color(1, 1, 1), 0.65, 0.95, 2.2, 0.8],
	"ent_steel": ["steel", Color(1, 1, 1), 1.0, 0.62, 2.4, 0.5],
	"ent_paint_ochre": ["steel", Color(1.1, 0.72, 0.18), 0.05, 0.9, 2.4, 0.6],
	"ent_paint_green": ["paint", Color(0.92, 0.95, 0.9), 0.1, 1.0, 1.7, 0.8],
	"ent_bronze": ["steel", Color(0.98, 0.76, 0.46), 1.0, 0.62, 2.4, 0.5],
	"ent_rubber": ["iron", Color(0.3, 0.3, 0.3), 0.0, 1.0, 5.0, 0.4],
	"ent_copper": ["steel", Color(1.0, 0.64, 0.47), 0.9, 0.7, 2.4, 0.5],
	"ent_bark": ["timber", Color(0.52, 0.46, 0.42), 0.0, 1.0, 2.6, 1.6],
	"ent_rope": ["cloth", Color(1.75, 1.12, 0.66), 0.0, 1.0, 9.0, 1.0],
	"ent_gravel": ["stone", Color(0.82, 0.8, 0.76), 0.0, 1.0, 3.0, 1.6],
	"ent_shingle": ["timber", Color(0.78, 0.74, 0.70), 0.0, 1.0, 2.2, 1.2],
	"ent_leaf": ["cloth", Color(0.62, 0.85, 0.38), 0.0, 1.0, 9.0, 0.8],
	"ent_leather": ["leather", Color(1, 1, 1), 0.0, 1.0, 3.0, 0.8],
	"ent_stone": ["stone", Color(1, 1, 1), 0.0, 1.0, 1.2, 1.0],
	"ent_lamp": ["", Color(0.15, 0.15, 0.13), 0.0, 0.3, 1.0, 0.0],
}


static func has(mat_name: String) -> bool:
	return SPECS.has(mat_name)


## Builds a fresh material for a known name, or null (with an error) otherwise.
static func build(mat_name: String) -> StandardMaterial3D:
	if not SPECS.has(mat_name):
		push_error("material_library: unknown material '%s'" % mat_name)
		return null
	var s: Array = SPECS[mat_name]
	var m := StandardMaterial3D.new()
	m.resource_name = mat_name
	m.albedo_color = s[1]
	m.metallic = s[2]
	m.roughness = s[3]
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 4.0
	m.uv1_scale = Vector3.ONE * float(s[4])
	if s[0] != "":
		var base := "res://visuals/textures/m_%s_" % s[0]
		m.albedo_texture = load(base + "albedo.jpg")
		var orm: Texture2D = load(base + "orm.jpg")
		m.ao_enabled = true
		m.ao_texture = orm
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.roughness_texture = orm
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.normal_enabled = true
		m.normal_scale = s[5]
		m.normal_texture = load(base + "normal.jpg")
	if mat_name == "ent_lamp":
		m.emission_enabled = true
		m.emission = Color(0, 0, 0)
		m.emission_energy_multiplier = 0.0
	return m
