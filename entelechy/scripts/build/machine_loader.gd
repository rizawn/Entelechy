class_name MachineLoader
extends RefCounted
## Loads machine visuals dynamically: res://visuals/machines.gd (Prism) when present,
## otherwise the built-in placeholder. Contract:
##   new().make(kind: String) -> Node3D          kinds: crank shaft gears load crusher
##   new().animate(model: Node3D, angle: float)  absolute signed radians of the OUTPUT shaft
## Models are 1 m grid cells with the output along +X; gameplay yaws them about Y.

const VISUALS_PATH: String = "res://visuals/machines.gd"

static var _impl: Object = null
static var _fallback: Object = null
static var _source: String = ""
static var _resolved: bool = false


static func source_name() -> String:
	_resolve()
	return _source


## Forget the cached provider (tests / hot swap of the visuals script).
static func reset(force_placeholder: bool = false) -> void:
	_impl = null
	_source = ""
	_resolved = false
	if force_placeholder:
		_fallback = PlaceholderMachines.new()
		_impl = _fallback
		_source = "placeholder (forced)"
		_resolved = true


static func make(kind: String) -> Node3D:
	_resolve()
	if _impl != _fallback:
		var made: Variant = _impl.call("make", kind)
		if made is Node3D:
			return made
		AppLog.warn("visuals", "machines.gd make(%s) returned no Node3D, using placeholder" % kind)
	return _fallback.call("make", kind)


static func indicate(model: Node3D, state: String, linked_in: bool, linked_out: bool) -> void:
	if _impl != null and _impl.has_method("set_state"):
		_impl.call("set_state", model, state)
		_impl.call("set_connections", model, linked_in, linked_out)


static func animate(model: Node3D, angle: float) -> void:
	if model == null or not is_instance_valid(model):
		return
	_resolve()
	_impl.call("animate", model, angle)


static func _resolve() -> void:
	if _resolved:
		return
	_resolved = true
	if _fallback == null:
		_fallback = PlaceholderMachines.new()
	_impl = _fallback
	_source = "placeholder"
	if not ResourceLoader.exists(VISUALS_PATH):
		AppLog.info("visuals", "%s not present, using placeholder machines" % VISUALS_PATH)
		return
	var script: Variant = load(VISUALS_PATH)
	if script is GDScript and (script as GDScript).can_instantiate():
		var inst: Variant = (script as GDScript).new()
		if inst is Object and (inst as Object).has_method("make") and (inst as Object).has_method("animate"):
			_impl = inst
			_source = VISUALS_PATH
			AppLog.info("visuals", "loaded %s" % VISUALS_PATH)
			return
	AppLog.warn("visuals", "%s does not provide make()/animate(), using placeholder" % VISUALS_PATH)
