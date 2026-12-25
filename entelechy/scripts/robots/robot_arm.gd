class_name RobotArm
extends RefCounted
## What the arms can reach and how fast. A place is given in metres from the foot of the robot: ahead, to its right,
## up. tilt: 0 the tool points down, 90 straight ahead. turn: the tool round its own axis. Joints are metres for
## sliding axes and degrees for the others; every one has an end, and a place that needs more is refused.
## Simplified: a link has length and no thickness, and an arm needs no more room than its tool.

const KINDS: Dictionary = {
	"cartesian": {"name": "Cartesian", "kg": 10.0, "watts": 250.0, "joints": [["ahead", 0.4, 2.6, 0.8], ["right", -1.6, 1.6, 0.8], ["up", 0.3, 1.5, 0.6], ["turn", -180.0, 180.0, 180.0]], "home": [0.4, 0.0, 1.5, 0.0], "tilts": false},
	"gantry": {"name": "Gantry", "kg": 120.0, "watts": 900.0, "joints": [["ahead", 0.5, 4.5, 0.7], ["right", -1.6, 1.6, 0.6], ["up", 0.2, 2.2, 0.4], ["turn", -180.0, 180.0, 90.0]], "home": [0.5, 0.0, 2.2, 0.0], "tilts": false},
	"scara": {"name": "SCARA", "kg": 6.0, "watts": 300.0, "links": [1.1, 1.0], "joints": [["shoulder", -140.0, 140.0, 300.0], ["elbow", -150.0, 150.0, 360.0], ["up", 0.3, 1.3, 1.2], ["turn", -360.0, 360.0, 720.0]], "home": [0.0, 90.0, 1.3, 0.0], "tilts": false},
	"fouraxis": {"name": "Four-axis", "kg": 80.0, "watts": 1200.0, "foot": 0.8, "links": [1.5, 1.6, 0.25], "joints": [["base", -175.0, 175.0, 110.0], ["shoulder", 5.0, 150.0, 90.0], ["elbow", 15.0, 155.0, 90.0], ["turn", -300.0, 300.0, 200.0]], "home": [0.0, 100.0, 120.0, 0.0], "tilts": false},
	"sixaxis": {"name": "Six-axis", "kg": 20.0, "watts": 800.0, "foot": 0.7, "links": [1.25, 1.2, 0.25], "joints": [["base", -170.0, 170.0, 150.0], ["shoulder", -10.0, 160.0, 130.0], ["elbow", 10.0, 155.0, 150.0], ["wrist", -150.0, 90.0, 220.0], ["turn", -300.0, 300.0, 300.0]], "home": [0.0, 110.0, 130.0, -70.0, 0.0], "tilts": true},
	"inspection": {"name": "Inspection", "kg": 1.0, "watts": 150.0, "foot": 0.8, "links": [0.9, 0.9, 0.15], "joints": [["base", -175.0, 175.0, 200.0], ["shoulder", -10.0, 160.0, 160.0], ["elbow", 10.0, 155.0, 180.0], ["wrist", -150.0, 90.0, 250.0], ["turn", -300.0, 300.0, 300.0]], "home": [0.0, 110.0, 130.0, -70.0, 0.0], "tilts": true},
}
const LINE: float = 0.8 # metres a second when the tool goes in a straight line


## {j: joints} for a place, or {why}.
static func solve(kind: String, at: Vector3, tilt: float = 0.0, turn: float = 0.0) -> Dictionary:
	var k: Dictionary = KINDS[kind]
	if tilt != 0.0 and not k["tilts"]:
		return {"why": "a %s robot only reaches down from above" % String(k["name"]).to_lower()}
	var j: Array = []
	match kind:
		"cartesian", "gantry":
			j = [at.x, at.y, at.z, turn]
		"scara":
			var a: Variant = _two(Vector2(at.x, at.y), k["links"][0], k["links"][1], at.y < 0.0)
			if a != null and absf(wrapf(a.x, -180.0, 180.0)) > float(k["joints"][0][2]): # its elbow on the other side then
				a = _two(Vector2(at.x, at.y), k["links"][0], k["links"][1], at.y >= 0.0)
			if a == null:
				return {"why": _far(Vector2(at.x, at.y).length(), absf(k["links"][0] - k["links"][1]), k["links"][0] + k["links"][1])}
			j = [wrapf(a.x, -180.0, 180.0), a.y, at.z, wrapf(turn - a.x - a.y, -180.0, 180.0)]
		_:
			var flat: float = Vector2(at.x, at.y).length()
			var t: float = deg_to_rad(tilt)
			var tool_: Vector2 = Vector2(sin(t), -cos(t)) * float(k["links"][2])
			var w: Vector2 = Vector2(flat, at.z - float(k["foot"])) - tool_
			var a: Variant = _two(w, k["links"][0], k["links"][1], false)
			if a == null:
				return {"why": _far(w.length(), absf(k["links"][0] - k["links"][1]), k["links"][0] + k["links"][1])}
			j = [rad_to_deg(atan2(at.y, at.x)), a.x, -a.y]
			if j.size() < (k["joints"] as Array).size() - 1: # the four-axis arm keeps its tool level with rods
				j.append(wrapf(tilt - 90.0 - (a.x + a.y), -180.0, 180.0))
			j.append(wrapf(turn - j[0], -180.0, 180.0))
	for i in j.size():
		var x: Array = k["joints"][i]
		if j[i] < float(x[1]) - 1.0e-4 or j[i] > float(x[2]) + 1.0e-4:
			return {"why": "its %s would have to go to %s, it goes from %s to %s" % [x[0], _num(j[i]), _num(x[1]), _num(x[2])]}
	return {"j": j}


static func _num(x: float) -> String:
	return String.num(x, 1)


static func _far(need: float, least: float, most: float) -> String:
	return "%s m away: too %s, it reaches from %s to %s m" % [_num(need), "far" if need > most else "near", _num(least), _num(most)]


## Angles of two links that end at p: the first against ahead, the second against the first. Bent up, or down.
static func _two(p: Vector2, a: float, b: float, other: bool) -> Variant:
	var c: float = (p.length_squared() - a * a - b * b) / (2.0 * a * b)
	if c > 1.0 or c < -1.0:
		return null
	var e: float = acos(c) * (1.0 if other else -1.0)
	return Vector2(rad_to_deg(atan2(p.y, p.x) - atan2(b * sin(e), a + b * cos(e))), rad_to_deg(e))


## Where the tool is with these joints.
static func place(kind: String, j: Array) -> Vector3:
	var k: Dictionary = KINDS[kind]
	match kind:
		"cartesian", "gantry":
			return Vector3(j[0], j[1], j[2])
		"scara":
			var a: float = deg_to_rad(j[0])
			var b: float = a + deg_to_rad(j[1])
			return Vector3(k["links"][0] * cos(a) + k["links"][1] * cos(b), k["links"][0] * sin(a) + k["links"][1] * sin(b), j[2])
	var s: float = deg_to_rad(j[1])
	var e: float = s - deg_to_rad(j[2])
	var t: float = e + deg_to_rad(j[3]) if j.size() > 4 else -PI / 2.0
	var flat: float = k["links"][0] * cos(s) + k["links"][1] * cos(e) + k["links"][2] * cos(t)
	return Vector3(flat * cos(deg_to_rad(j[0])), flat * sin(deg_to_rad(j[0])), float(k["foot"]) + k["links"][0] * sin(s) + k["links"][1] * sin(e) + k["links"][2] * sin(t))


## Its joints as places, from the foot to the tool, for drawing. The last one is where the tool is.
static func bones(kind: String, j: Array) -> PackedVector3Array:
	var k: Dictionary = KINDS[kind]
	match kind:
		"cartesian", "gantry":
			var top: float = float(k["joints"][2][2]) + 0.3
			return [Vector3(0, 0, top), Vector3(j[0], 0, top), Vector3(j[0], j[1], top), Vector3(j[0], j[1], j[2])]
		"scara":
			var top: float = float(k["joints"][2][2]) + 0.2
			var a: float = deg_to_rad(j[0])
			var elbow: Vector3 = Vector3(k["links"][0] * cos(a), k["links"][0] * sin(a), top)
			var tool_: Vector3 = place(kind, j)
			return [Vector3.ZERO, Vector3(0, 0, top), elbow, Vector3(tool_.x, tool_.y, top), tool_]
	var s: float = deg_to_rad(j[1])
	var e: float = s - deg_to_rad(j[2])
	var out: PackedVector3Array = [Vector3.ZERO, Vector3(0, 0, k["foot"])]
	var flat: float = k["links"][0] * cos(s)
	var up: float = float(k["foot"]) + k["links"][0] * sin(s)
	for _i in 2:
		out.append(Vector3(flat * cos(deg_to_rad(j[0])), flat * sin(deg_to_rad(j[0])), up))
		flat += k["links"][1] * cos(e)
		up += k["links"][1] * sin(e)
	out.append(place(kind, j))
	return out


static func home(kind: String) -> Array:
	return (KINDS[kind]["home"] as Array).duplicate()


## Seconds from one set of joints to another: the slowest joint decides. A load makes it slower.
static func seconds(kind: String, from: Array, to: Array, load_share: float = 0.0) -> float:
	var t: float = 0.0
	for i in from.size():
		t = maxf(t, absf(float(to[i]) - float(from[i])) / float(KINDS[kind]["joints"][i][3]))
	return (t + 0.25) * (1.0 + 0.6 * clampf(load_share, 0.0, 1.0)) if t > 1.0e-4 else 0.0


static func between(from: Array, to: Array, t: float) -> Array:
	return range(from.size()).map(func(i: int) -> float: return lerpf(from[i], to[i], t))
