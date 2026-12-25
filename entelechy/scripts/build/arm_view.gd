class_name ArmView
extends RefCounted
## Bends the model of an arm to its joints, moves carriages and tables, and shows what they hold. The models are drawn
## stretched out ahead; their joint groups hang side by side, so every one gets its whole place here.

const SMALL: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, -0.06, 0.0))
const LARGE: Transform3D = Transform3D(Basis(Vector3(0.34, 0, 0), Vector3(0, 0.34, 0), Vector3(0, 0, 0.34)), Vector3(0.0, -0.34, 0.0))


static func arm(node: Node3D, parts: Dictionary, u: RobotUnit, delta: float) -> void:
	var goal: Array = u.core.s["j"]
	var j: Array = node.get_meta("joints", goal)
	if j.size() != goal.size():
		j = goal
	j = range(j.size()).map(func(i: int) -> float: return lerpf(j[i], goal[i], minf(delta * 12.0, 1.0)))
	node.set_meta("joints", j)
	var at: Dictionary = pose(u.arm(), j)
	for g: String in at:
		(parts[g] as Node3D).transform = at[g]
	var hand: Node3D = parts["Tool"]
	var straight: bool = u.arm() in ["cartesian", "gantry", "scara"]
	var tip: Transform3D = Transform3D.IDENTITY if straight else Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3(RobotArm.KINDS[u.arm()]["links"][2], 0.0, 0.0))
	_hang(hand, "Work", u.core.s["tool"], tip)
	_hang(hand, "Held", u.core.s["held"], tip * (SMALL if ItemDB.ITEMS.has(u.core.s["held"]) else LARGE))


## Group -> its transform in the space of the machine.
static func pose(kind: String, j: Array) -> Dictionary:
	var k: Dictionary = RobotArm.KINDS[kind]
	match kind:
		"cartesian", "gantry":
			var over: Vector3 = Vector3(j[0], 0.0, j[1])
			return {"J0": Transform3D(Basis.IDENTITY, over if kind == "cartesian" else Vector3(j[0], 0.0, 0.0)), "J1": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, j[1]) if kind == "cartesian" else over),
				"J2": Transform3D(Basis.IDENTITY, over + Vector3.UP * float(j[2])), "Tool": Transform3D(Basis(Vector3.UP, -deg_to_rad(j[3])), over + Vector3.UP * float(j[2]))}
		"scara":
			var a: Basis = Basis(Vector3.UP, -deg_to_rad(j[0]))
			var b: Basis = Basis(Vector3.UP, -deg_to_rad(float(j[0]) + float(j[1])))
			var elbow: Vector3 = a * Vector3(k["links"][0], 0.0, 0.0)
			var hand: Vector3 = elbow + b * Vector3(k["links"][1], 0.0, 0.0) + Vector3.UP * float(j[2])
			return {"J0": Transform3D(a, Vector3.ZERO), "J1": Transform3D(b, elbow), "J2": Transform3D(b, hand), "Tool": Transform3D(b * Basis(Vector3.UP, -deg_to_rad(j[3])), hand)}
	var base: Basis = Basis(Vector3.UP, -deg_to_rad(j[0]))
	var up: float = deg_to_rad(j[1])
	var fore: float = up - deg_to_rad(j[2])
	var last: float = fore + deg_to_rad(j[3]) if j.size() > 4 else -PI / 2.0
	var shoulder: Vector3 = Vector3(0.0, k["foot"], 0.0)
	var one: Basis = base * Basis(Vector3.BACK, up)
	var two: Basis = base * Basis(Vector3.BACK, fore)
	var elbow_: Vector3 = shoulder + one * Vector3(k["links"][0], 0.0, 0.0)
	return {"J0": Transform3D(base, Vector3.ZERO), "J1": Transform3D(one, shoulder), "J2": Transform3D(two, elbow_),
		"Tool": Transform3D(base * Basis(Vector3.BACK, last) * Basis(Vector3.RIGHT, -deg_to_rad(j[-1])), elbow_ + two * Vector3(k["links"][1], 0.0, 0.0))}


static func axis(b: Dictionary, parts: Dictionary, delta: float) -> void:
	var car: Node3D = parts["Car"]
	car.position.x = lerpf(car.position.x, float(b.get("x", 0.0)) * 3.0, minf(delta * 12.0, 1.0))
	var id: String = (b.get("tray", {}) as Dictionary).keys()[0] if not (b.get("tray", {}) as Dictionary).is_empty() else ""
	_hang(car, "Held", id, _lies(id, Vector3(0.0, 0.74, 0.0)))


static func table(b: Dictionary, parts: Dictionary, delta: float) -> void:
	var disc: Node3D = parts["Disc"]
	disc.rotation.y = lerp_angle(disc.rotation.y, -float(b.get("x", 0.0)) * PI / 2.0, minf(delta * 12.0, 1.0))
	var seats: Array = b.get("seats", ["", "", "", ""])
	for i in seats.size(): # seat 0 is in front when the table is at 0
		_hang(disc, "Held%d" % i, seats[i], _lies(seats[i], Basis(Vector3.UP, -i * PI / 2.0) * Vector3(0.62, 0.0, 0.0) + Vector3(0.0, 0.66, 0.0)))


static func _lies(id: String, at: Vector3) -> Transform3D:
	return Transform3D(Basis.IDENTITY if id == "" or ItemDB.ITEMS.has(id) else LARGE.basis, at)


static func _hang(on: Node3D, name: String, id: String, at: Transform3D) -> void:
	var mi: MeshInstance3D = on.get_node_or_null(name)
	if mi == null:
		if id == "":
			return
		mi = MeshInstance3D.new()
		mi.name = name
		on.add_child(mi)
	if mi.get_meta("id", "") != id:
		mi.set_meta("id", id)
		mi.mesh = BuildManager.models.item_mesh(id) if id != "" else null
	mi.transform = at
