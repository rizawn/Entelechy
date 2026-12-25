class_name TrainViews
extends Node3D
## Shows the cars on the rails. The simulation moves them ten times a second; between two of its steps
## a car glides from where it was to where it is.

const WHEEL: float = 0.155 # metres, radius
const AXLE_Y: float = 0.315

var world: WorldView = null
var _cars: Dictionary = {} # id -> {node, from, to, turn, axles, load}
var _seen: int = -1
var _since: float = 0.0


func setup(w: WorldView) -> void:
	world = w


func _process(delta: float) -> void:
	var trains: Trains = world.sim.plant.trains
	_since += delta
	if trains.steps != _seen:
		_seen = trains.steps
		_follow(trains)
		_since = 0.0
	var share: float = clampf(_since / Trains.STEP, 0.0, 1.0)
	for v: Dictionary in _cars.values():
		var node: Node3D = v["node"]
		node.transform = (v["from"] as Transform3D).interpolate_with(v["to"], share)
		v["car"]["shown"] = node.transform
		for x: Node3D in v["axles"]:
			x.rotation.z = -lerpf(v["was"], v["turn"], share) / WHEEL
		if v["drum"] != null: # geared down from the axle
			(v["drum"] as Node3D).rotation.x = lerpf(v["was"], v["turn"], share) / WHEEL * 0.1


func _follow(trains: Trains) -> void:
	var here: Dictionary = {}
	for t: Dictionary in world.session.trains:
		for car: Dictionary in t["cars"]:
			var id: int = car["id"]
			here[id] = true
			var to: Transform3D = trains.pose(car)
			if not _cars.has(id):
				_cars[id] = _make(car, to)
			var v: Dictionary = _cars[id]
			v["car"] = car
			v["from"] = v["to"]
			v["was"] = v["turn"]
			v["to"] = to
			v["turn"] = float(v["turn"]) + (to.origin - (v["from"] as Transform3D).origin).dot(to.basis.x)
			if v["load"] != null:
				var full: float = float(Trains.load_of(car)) / float(Rails.CARS[car["kind"]]["holds"])
				(v["load"] as Node3D).visible = full > 0.0
				(v["load"] as Node3D).position.y = lerpf(-0.45, 0.0, full)
	for id: int in _cars.keys():
		if not here.has(id):
			(_cars[id]["node"] as Node).queue_free()
			_cars.erase(id)


func _make(car: Dictionary, at: Transform3D) -> Dictionary:
	var node: Node3D = BuildManager.models.car(car["kind"])
	add_child(node)
	var body: Node = node.get_child(0)
	var axles: Array[Node3D] = []
	for name_: String in ["Axle_A", "Axle_B"]:
		var part: Node3D = body.get_node(name_)
		var pivot: Node3D = Node3D.new()
		pivot.position = Vector3(float(Rails.CARS[car["kind"]]["axle"]) * (1.0 if name_ == "Axle_A" else -1.0), AXLE_Y, 0.0)
		body.add_child(pivot)
		part.reparent(pivot, false)
		part.position = -pivot.position
		axles.append(pivot)
	var drum: Node3D = null
	if body.has_node("Drum"):
		drum = Node3D.new()
		drum.position.y = 1.18
		body.add_child(drum)
		body.get_node("Drum").reparent(drum, false)
		(drum.get_child(0) as Node3D).position.y = -1.18
	return {"drum": drum, "node": node, "from": at, "to": at, "turn": 0.0, "was": 0.0, "axles": axles, "load": body.get_node_or_null("Load"), "car": car}
