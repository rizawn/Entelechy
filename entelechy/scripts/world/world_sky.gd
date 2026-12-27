class_name WorldSky
extends Node3D
## Sun, sky, atmosphere, lake surface and the screen-space effects that follow the graphics
## settings.

## The sun painted in sky.hdr sits at this heading and height; shadows must agree with it.
const SUN_PITCH: float = -48.0
const SUN_YAW: float = -35.0

var sun: DirectionalLight3D = DirectionalLight3D.new()
var env: Environment = Environment.new()
var _water: MeshInstance3D = null
var _water_y: float = 0.0


func setup(water_level: float, river: Vector3 = Vector3.ZERO) -> void:
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(SUN_PITCH, SUN_YAW, 0.0)
	sun.light_color = Color(1.0, 0.945, 0.86)
	sun.light_energy = 2.1
	sun.shadow_enabled = true
	sun.directional_shadow_fade_start = 0.85
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.4
	add_child(sun)
	var mat: PanoramaSkyMaterial = PanoramaSkyMaterial.new()
	mat.panorama = load("res://visuals/textures/sky.hdr")
	var sky: Sky = Sky.new()
	sky.sky_material = mat
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.3
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 6.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.12
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.72, 0.84)
	env.fog_sun_scatter = 0.12
	env.fog_sky_affect = 0.0
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.ssil_intensity = 0.8
	env.ssil_radius = 4.0
	env.volumetric_fog_density = 0.0025
	env.volumetric_fog_albedo = Color(0.85, 0.9, 1.0)
	env.volumetric_fog_length = 120.0
	env.volumetric_fog_sky_affect = 0.0
	env.glow_intensity = 0.25
	env.glow_bloom = 0.02
	env.glow_hdr_threshold = 1.4
	var we: WorldEnvironment = WorldEnvironment.new()
	we.name = "Environment"
	we.environment = env
	add_child(we)
	WorldAssets.ground_material().set_shader_parameter("water_level", water_level)
	WorldAssets.ground_material().set_shader_parameter("river", river)
	WorldAssets.ground_material().set_shader_parameter("paint_river", 4.5) # its shallow bed looks like a road from the air
	WorldAssets.ground_material().set_shader_parameter("paint_from", 0.6)
	if water_level > -1000.0:
		_make_water(water_level, river)
	apply_settings()


func _make_water(y: float, river: Vector3) -> void:
	_water_y = y
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = load("res://visuals/shaders/water_plain.gdshader")
	m.set_shader_parameter("ripple", WorldAssets.noise_texture(true, 0.03))
	m.set_shader_parameter("river", river)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(2.0, 2.0)
	plane.subdivide_width = 24
	plane.subdivide_depth = 24
	plane.material = m
	_water = MeshInstance3D.new()
	_water.name = "Lakes"
	_water.mesh = plane
	_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_water)


func apply_settings() -> void:
	sun.directional_shadow_max_distance = Settings.shadow_distance
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if Settings.shadow_quality > 0 \
		else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	# Both read the shadow map many more times for every pixel of the picture.
	sun.directional_shadow_blend_splits = Settings.shadow_quality > 1
	sun.light_angular_distance = 0.5 if Settings.shadow_quality > 1 else 0.0
	env.glow_enabled = Settings.glow
	env.tonemap_exposure = Settings.brightness
	env.ssao_enabled = Settings.ambient_occlusion > 0
	RenderingServer.environment_set_ssao_quality(
		RenderingServer.ENV_SSAO_QUALITY_HIGH if Settings.ambient_occlusion > 1 else RenderingServer.ENV_SSAO_QUALITY_MEDIUM,
		Settings.ambient_occlusion < 2, 0.5, 2, 50, 300)
	env.ssil_enabled = Settings.global_illumination == 1
	env.sdfgi_enabled = Settings.global_illumination == 2
	env.ssr_enabled = Settings.reflections > 0
	env.ssr_max_steps = 48 if Settings.reflections < 2 else 96
	if _water != null:
		var m: ShaderMaterial = _water.mesh.surface_get_material(0)
		m.shader = load("res://visuals/shaders/water.gdshader" if Settings.reflections > 0 else "res://visuals/shaders/water_plain.gdshader")
		m.set_shader_parameter("reflection_steps", [0, 24, 48][Settings.reflections])
	env.volumetric_fog_enabled = Settings.atmosphere == 2
	env.fog_aerial_perspective = 0.0 if Settings.atmosphere == 0 else 0.55


## Follow the camera: haze thins as the view rises, and the lake plane always reaches the horizon.
func follow(cam: Camera3D, altitude: float, under_water: bool = false) -> void:
	env.fog_density = 0.16 if under_water else 0.00016 / maxf(1.0, altitude / 350.0)
	env.fog_light_color = Color(0.05, 0.20, 0.24) if under_water else Color(0.62, 0.72, 0.84)
	env.fog_sky_affect = 1.0 if under_water else 0.0
	env.fog_aerial_perspective = 0.0 if under_water or Settings.atmosphere == 0 else 0.55
	if _water != null:
		var s: float = maxf(FarTerrain.tile_size(FarTerrain.level_count(altitude) - 1) * 4.0, 4000.0)
		_water.scale = Vector3(s, 1.0, s)
		_water.position = Vector3(cam.global_position.x, _water_y, cam.global_position.z)
