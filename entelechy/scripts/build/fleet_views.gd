class_name FleetViews
extends Node3D
## Shows the vehicles on their lanes, gliding between the steps of the simulation.

var world: WorldView = null
var _all: Dictionary = {} # number -> {node, load}


func setup(w: WorldView) -> void:
	world = w


## Where a vehicle is and which way it looks.
static func pose(build: BuildManager, v: Dictionary) -> Transform3D:
	var at: Vector3 = build.model_position(v["cell"])
	if v["path"].is_empty():
		return Transform3D(Basis(Vector3.UP, float(v.get("yaw", 0.0))), at + Vector3.UP * 0.03)
	var to: Vector3 = build.model_position(v["path"][0]) if build.session.buildings.has(v["path"][0]) else at
	if to != at:
		v["yaw"] = -atan2(to.z - at.z, to.x - at.x)
	return Transform3D(Basis(Vector3.UP, float(v.get("yaw", 0.0))), at.lerp(to, float(v["x"])) + Vector3.UP * 0.03)


func _process(delta: float) -> void:
	var here: Dictionary = {}
	for v: Dictionary in world.session.vehicles:
		var n: int = v["n"]
		here[n] = true
		var to: Transform3D = pose(world.build, v)
		if not _all.has(n):
			var node: Node3D = BuildManager.models.car("guided_vehicle")
			add_child(node)
			node.transform = to
			_all[n] = {"node": node, "load": node.find_child("Load", true, false)}
		var node_: Node3D = _all[n]["node"]
		node_.transform = to if node_.position.distance_to(to.origin) > 2.0 else node_.transform.interpolate_with(to, minf(delta * 9.0, 1.0))
		if _all[n]["load"] != null:
			(_all[n]["load"] as Node3D).visible = not v["items"].is_empty()
	for n: int in _all.keys():
		if not here.has(n):
			(_all[n]["node"] as Node).queue_free()
			_all.erase(n)
