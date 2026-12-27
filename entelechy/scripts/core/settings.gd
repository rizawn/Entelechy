class_name Settings
extends RefCounted
## User settings, persisted to user://settings.cfg. Every loaded value is type-checked
## and clamped; a missing or damaged file silently falls back to defaults (and is logged).

const DEFAULT_PATH: String = "user://settings.cfg"
const RENDER_DISTANCE_MIN: int = 2
const RENDER_DISTANCE_MAX: int = 8
const SENSITIVITY_MIN: float = 0.25
const SENSITIVITY_MAX: float = 3.0
const FOV_MIN: float = 60.0
const FOV_MAX: float = 100.0
const FPS_STEPS: PackedInt32Array = [0, 30, 45, 60, 75, 90, 120, 144, 165]
const UI_SCALE_MIN: float = 0.8
const UI_SCALE_MAX: float = 1.5

const PRESET_NAMES: PackedStringArray = ["Performance", "Balanced", "High", "Ultra", "Custom", "Laptop"]
const CUSTOM: int = 4
const LAPTOP: int = 5 # after Custom, so that older settings files keep their meaning
const LAPTOP_FPS: int = 45
## Everything a graphics preset controls, in the order Performance, Balanced, High, Ultra, Laptop.
const PRESETS: Dictionary = {
	"render_distance": [2, 3, 4, 6, 3],
	"render_scale": [0.7, 0.85, 1.0, 1.0, 0.75],
	"antialiasing": [1, 1, 2, 3, 1],
	"shadow_quality": [0, 1, 2, 3, 1],
	"shadow_distance": [50.0, 90.0, 140.0, 220.0, 50.0],
	"terrain_detail": [0, 1, 2, 3, 1],
	"vegetation_density": [0.25, 0.5, 1.0, 1.4, 0.4],
	"vegetation_distance": [30.0, 45.0, 70.0, 100.0, 35.0],
	"texture_quality": [0, 1, 2, 2, 2],
	"ambient_occlusion": [0, 1, 1, 2, 0],
	"global_illumination": [0, 0, 1, 1, 0],
	"reflections": [0, 0, 1, 2, 0],
	"atmosphere": [0, 1, 1, 2, 0],
	"glow": [false, true, true, true, false],
}
## key -> [config section, minimum, maximum]. Numbers are clamped to the range; booleans
## use null. Order and names here are the file format: do not rename.
const SCHEMA: Dictionary = {
	"render_distance": ["game", RENDER_DISTANCE_MIN, RENDER_DISTANCE_MAX],
	"mouse_sensitivity": ["input", SENSITIVITY_MIN, SENSITIVITY_MAX],
	"camera_motion": ["input", null, null],
	"fov": ["video", FOV_MIN, FOV_MAX],
	"fullscreen": ["video", null, null],
	"vsync": ["video", null, null],
	"resolution": ["video", 0, 5],
	"fps_limit": ["video", 0, 240],
	"brightness": ["video", 0.6, 1.6],
	"preset": ["graphics", 0, LAPTOP],
	"render_scale": ["graphics", 0.5, 1.5],
	"antialiasing": ["graphics", 0, 3],
	"shadow_quality": ["graphics", 0, 3],
	"shadow_distance": ["graphics", 30.0, 300.0],
	"terrain_detail": ["graphics", 0, 3],
	"vegetation_density": ["graphics", 0.0, 1.6],
	"vegetation_distance": ["graphics", 20.0, 120.0],
	"texture_quality": ["graphics", 0, 2],
	"ambient_occlusion": ["graphics", 0, 2],
	"global_illumination": ["graphics", 0, 2],
	"reflections": ["graphics", 0, 2],
	"atmosphere": ["graphics", 0, 2],
	"glow": ["graphics", null, null],
	"volume_master": ["audio", 0.0, 1.0],
	"volume_ambience": ["audio", 0.0, 1.0],
	"volume_machines": ["audio", 0.0, 1.0],
	"volume_effects": ["audio", 0.0, 1.0],
	"volume_interface": ["audio", 0.0, 1.0],
	"show_fps": ["ui", null, null],
	"show_goals": ["ui", null, null],
	"electrical_help": ["ui", null, null],
	"ui_scale": ["ui", UI_SCALE_MIN, UI_SCALE_MAX],
}
## Window sizes for windowed mode; the first entry keeps whatever size the window has.
const RESOLUTIONS: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1280, 720), Vector2i(1600, 900),
	Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]

## Chunks (32 m each) kept loaded around the camera focus.
static var render_distance: int = 4
## Multiplier on the base look speed of 0.003 rad per pixel.
static var mouse_sensitivity: float = 1.0
## Head bob, landing dip and sway in first person.
static var camera_motion: bool = true
static var fov: float = 70.0
static var fullscreen: bool = false
static var vsync: bool = true
static var resolution: int = 0
static var fps_limit: int = 0
static var brightness: float = 1.0
static var preset: int = 2
static var render_scale: float = 1.0
static var antialiasing: int = 2 # off, FXAA, TAA, TAA + MSAA 2x
static var shadow_quality: int = 2
static var shadow_distance: float = 140.0
static var terrain_detail: int = 2
static var vegetation_density: float = 1.0
static var vegetation_distance: float = 70.0
static var texture_quality: int = 2
static var ambient_occlusion: int = 1
static var global_illumination: int = 1 # off, SSIL, SDFGI
static var reflections: int = 1
static var atmosphere: int = 1 # plain fog, + aerial perspective, + volumetric
static var glow: bool = true
static var volume_master: float = 0.8
static var volume_ambience: float = 0.6
static var volume_machines: float = 1.0
static var volume_effects: float = 1.0
static var volume_interface: float = 0.5
static var show_fps: bool = false
static var show_goals: bool = true
## Advice on cables and short readings; off: every figure of the circuit and no advice. The current is the same.
static var electrical_help: bool = true
static var ui_scale: float = 1.0

static var _defaults: Dictionary = {}


static func value(key: String) -> Variant:
	return (Settings as GDScript).get(key)


static func assign(key: String, v: Variant) -> void:
	(Settings as GDScript).set(key, v)


static func _remember_defaults() -> void:
	if _defaults.is_empty():
		for key: String in SCHEMA:
			_defaults[key] = value(key)


static func reset_defaults() -> void:
	_remember_defaults()
	for key: String in SCHEMA:
		assign(key, _defaults[key])


## Every preset copies its column; Custom leaves the current values alone. Laptop also limits the frames.
static func apply_preset(index: int) -> void:
	preset = clampi(index, 0, LAPTOP)
	if preset != CUSTOM:
		for key: String in PRESETS:
			assign(key, PRESETS[key][mini(preset, CUSTOM)])
	if preset == LAPTOP and (fps_limit == 0 or fps_limit > 60):
		fps_limit = LAPTOP_FPS


## What a new player begins with: graphics inside the processor get the preset made for them.
static func fit_card(type: int = RenderingServer.get_video_adapter_type()) -> void:
	if type == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU:
		apply_preset(LAPTOP)


static func clamp_all() -> void:
	for key: String in SCHEMA:
		var lo: Variant = SCHEMA[key][1]
		if lo is int:
			assign(key, clampi(value(key), lo, SCHEMA[key][2]))
		elif lo is float:
			assign(key, clampf(value(key), lo, SCHEMA[key][2]))
	if not FPS_STEPS.has(fps_limit): # older files had any multiple of ten
		fps_limit = Array(FPS_STEPS).reduce(func(a: int, n: int) -> int: return n if absi(n - fps_limit) < absi(a - fps_limit) else a)


## Frames a second for menus and the pause screen; `limit` 0 gives the player's own setting.
static func pace(limit: int) -> void:
	var most: int = fps_limit if limit == 0 else limit if fps_limit == 0 else mini(limit, fps_limit)
	if Engine.max_fps != most:
		Engine.max_fps = most


static func look_speed() -> float:
	return 0.003 * mouse_sensitivity


## Returns true when a valid file was read. On any problem defaults are kept.
static func load_from(path: String = DEFAULT_PATH) -> bool:
	reset_defaults()
	if not FileAccess.file_exists(path):
		return false
	var cfg: ConfigFile = ConfigFile.new()
	var err: Error = cfg.load(path)
	if err != OK:
		AppLog.warn("settings", "unreadable settings file (%s), using defaults" % error_string(err))
		return false
	var used: Variant = cfg.get_value("graphics", "preset", CUSTOM)
	for key: String in SCHEMA:
		var missing: Variant = value(key)
		if PRESETS.has(key) and used is int and used != CUSTOM and used >= 0 and used <= LAPTOP: # a setting newer than the file
			missing = PRESETS[key][mini(used, CUSTOM)]
		var v: Variant = cfg.get_value(SCHEMA[key][0], key, missing)
		match typeof(value(key)):
			TYPE_FLOAT:
				if (v is float and is_finite(v)) or v is int:
					assign(key, float(v))
			TYPE_INT:
				if v is int:
					assign(key, v)
			TYPE_BOOL:
				if v is bool:
					assign(key, v)
	clamp_all()
	return true


static func save_to(path: String = DEFAULT_PATH) -> bool:
	clamp_all()
	var cfg: ConfigFile = ConfigFile.new()
	for key: String in SCHEMA:
		cfg.set_value(SCHEMA[key][0], key, value(key))
	var err: Error = cfg.save(path)
	if err != OK:
		AppLog.error("settings", "could not save settings: %s" % error_string(err))
		return false
	return true


## Apply window- and viewport-level settings. Safe to call with the root window in headless runs.
static func apply(window: Window) -> void:
	clamp_all()
	if window == null:
		return
	window.content_scale_factor = ui_scale
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume_master, 0.0001)))
	for bus: String in ["Machines", "Effects", "Interface"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(maxf(value("volume_" + bus.to_lower()), 0.0001)))
	Engine.max_fps = fps_limit
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	if not fullscreen and resolution > 0:
		DisplayServer.window_set_size(RESOLUTIONS[resolution])
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	window.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if render_scale < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR
	window.scaling_3d_scale = render_scale
	window.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if antialiasing == 1 else Viewport.SCREEN_SPACE_AA_DISABLED
	window.use_taa = antialiasing >= 2
	window.msaa_3d = Viewport.MSAA_2X if antialiasing == 3 else Viewport.MSAA_DISABLED
	window.mesh_lod_threshold = [3.0, 2.4, 1.0, 0.7][terrain_detail]
	window.texture_mipmap_bias = [1.5, 0.5, 0.0][texture_quality]
	window.anisotropic_filtering_level = [Viewport.ANISOTROPY_2X, Viewport.ANISOTROPY_4X, Viewport.ANISOTROPY_16X][texture_quality]
	RenderingServer.directional_shadow_atlas_set_size([2048, 2048, 4096, 8192][shadow_quality], shadow_quality < 2)
	RenderingServer.directional_soft_shadow_filter_set_quality([
		RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW,
		RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][shadow_quality])
