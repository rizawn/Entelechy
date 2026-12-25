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
	"ent_coal", "ent_brick", "ent_clay", "ent_sand", "ent_iron_ore", "ent_copper_ore", "ent_ceramic", "ent_ember", "ent_glow_lamp", "ent_glow_green", "ent_glow_yellow", "ent_glow_red", "ent_water",
	"ent_concrete", "ent_limestone", "ent_firebrick", "ent_tin_ore", "ent_silica", "ent_soil", "ent_glass", "ent_paint_slate", "ent_paint_red", "ent_sheet",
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
	"ent_coal": ["stone", Color(0.13, 0.13, 0.14), 0.0, 0.7, 2.2, 1.4],
	"ent_brick": ["stone", Color(0.86, 0.42, 0.28), 0.0, 1.0, 2.4, 1.0],
	"ent_clay": ["stone", Color(0.8, 0.66, 0.54), 0.0, 0.95, 1.4, 0.5],
	"ent_sand": ["stone", Color(1.35, 1.16, 0.8), 0.0, 1.0, 4.0, 0.4],
	"ent_iron_ore": ["stone", Color(0.92, 0.4, 0.22), 0.1, 0.9, 1.8, 1.4],
	"ent_copper_ore": ["stone", Color(0.44, 0.74, 0.6), 0.15, 0.85, 1.8, 1.4],
	"ent_ceramic": ["", Color(0.50, 0.485, 0.44), 0.0, 0.25, 1.0, 0.0],
	"ent_ember": ["", Color(1.0, 0.36, 0.08), 0.0, 1.0, 1.0, 0.0],
	"ent_glow_lamp": ["", Color(1.0, 0.86, 0.6), 0.0, 1.0, 1.0, 0.0],
	"ent_glow_green": ["", Color(0.35, 1.0, 0.45), 0.0, 1.0, 1.0, 0.0],
	"ent_glow_yellow": ["", Color(1.0, 0.78, 0.2), 0.0, 1.0, 1.0, 0.0],
	"ent_glow_red": ["", Color(1.0, 0.2, 0.12), 0.0, 1.0, 1.0, 0.0],
	"ent_water": ["", Color(0.20, 0.42, 0.50, 0.78), 0.1, 0.08, 1.0, 0.0],
	"ent_concrete": ["stone", Color(0.86, 0.92, 1.0), 0.0, 1.0, 0.7, 0.25],
	"ent_limestone": ["stone", Color(1.25, 1.28, 1.22), 0.0, 1.0, 1.6, 1.2],
	"ent_firebrick": ["stone", Color(1.45, 1.16, 0.74), 0.0, 1.0, 2.4, 0.8],
	"ent_tin_ore": ["stone", Color(0.3, 0.26, 0.29), 0.3, 0.6, 1.8, 1.4],
	"ent_silica": ["stone", Color(1.7, 1.64, 1.5), 0.0, 1.0, 4.0, 0.3],
	"ent_soil": ["stone", Color(0.42, 0.29, 0.18), 0.0, 1.0, 3.0, 1.2],
	"ent_glass": ["", Color(0.72, 0.86, 0.88, 0.32), 0.0, 0.06, 1.0, 0.0],
	"ent_paint_slate": ["steel", Color(0.36, 0.45, 0.53), 0.05, 0.9, 2.4, 0.6],
	"ent_paint_red": ["steel", Color(0.66, 0.17, 0.11), 0.05, 0.9, 2.4, 0.6],
	"ent_sheet": ["steel", Color(0.72, 0.76, 0.78), 0.7, 0.9, 2.0, 0.6],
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
	elif mat_name == "ent_ember" or mat_name.begins_with("ent_glow_"):
		m.emission_enabled = true
		m.emission = s[1]
		m.emission_energy_multiplier = 3.0
	elif mat_name in ["ent_water", "ent_glass"]:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m
