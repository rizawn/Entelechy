class_name StateOverlay
extends Node3D
## Words and marks above machines: where pieces go, which cables carry signals, what every machine does, only those that
## hold the factory back, and where the ground is ready to build on. Everything comes from the running simulation.

const RANGE: float = 45.0
const LABELS: int = 60
const GROUND: int = 9 # cells to each side
const GOOD: Color = Color(0.25, 0.95, 0.40)
const WAIT: Color = Color(1.0, 0.75, 0.25)
const BAD: Color = Color(1.0, 0.25, 0.18)
## How the state of a machine begins when something is wrong, and when it only waits. Everything else is in order.
const TROUBLE: PackedStringArray = ["NO ", "NOT ", "WRONG", "FAULT", "OUTPUT BLOCKED", "BLOCKED", "FULL", "OVERLOAD", "OVERHEATING", "LOW ", "BURNT", "OPEN END", "HEARS NOTHING", "FEELS NOTHING",
	"PROGRAM WITH", "INSUFFICIENT", "INCOMPLETE", "TOO ", "TOOL ", "PHASE", "MIXED", "MORE THAN", "DESIGN MISSING", "USED UP", "OUT OF", "OPPOSED", "SLIPPING", "STORE FULL", "ADDRESS TAKEN",
	"THE BOARDS", "WATER INSIDE", "ITS CONTROLLER", "LOST", "IN NO ROW", "RUNS BEHIND", "CURRENT WAS GONE", "HAS NO HOME", "SENSOR MISSING", "NOBODY", "HELD BACK"]
const SLOW: PackedStringArray = ["WAIT", "EMPTY", "IDLE", "STOPPED", "HELD", "SWITCHED OFF", "LOCKED", "BRAKE ON", "CLUTCH OPEN", "DAMPER", "DOOR OPEN", "NEEDS WATER", "HEATING", "AT REST", "STANDING"]

var world: WorldView = null
var _labels: Dictionary = {} # cell -> Label3D
var _said: Dictionary = {} # cell -> [text, colour], for tests and the labels
var _ready_at: Dictionary = {} # cell -> colour of the ground
var _next: float = 0.0


func clear() -> void:
	for c: Vector2i in _labels:
		(_labels[c] as Node).queue_free()
	_labels.clear()
	_said.clear()
	_ready_at.clear()
	_next = 0.0


static func color_of(state: String) -> Color:
	return BAD if Array(TROUBLE).any(state.begins_with) else WAIT if Array(SLOW).any(state.begins_with) else GOOD


func _near() -> Array:
	var here: Vector2 = Vector2(world.rig.stream_point().x, world.rig.stream_point().z)
	return world.session.buildings.keys().filter(func(c: Vector2i) -> bool: return Vector2(BuildingDB.ground(c)).distance_to(here) < RANGE)


func draw(im: ImmediateMesh, what: String) -> void:
	match what:
		"Item direction":
			_ways(im)
		"Signals":
			_signals(im)
		"Worksite":
			_ground(im)
		_:
			_states(im, what == "Bottlenecks")


# ---------------------------------------------------------------- marks

func _begin(im: ImmediateMesh) -> void:
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	OreOverlay._line(im, Vector3.ZERO, Vector3.ZERO, Color.WHITE) # a surface must not be empty


## An arrow from where pieces come in to where they leave. Red: the first piece cannot go on. Yellow: empty or still.
func _ways(im: ImmediateMesh) -> void:
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_flat(im, [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO], Color.WHITE)
	var all: Dictionary = world.session.buildings
	for c: Vector2i in _near():
		if not BuildingDB.MOVERS.has(all[c]["kind"]):
			continue
		var items: Array = Logistics.items_of(all[c])
		var color: Color = way_color(world.sim.logistics, c)
		var mid: Vector3 = world.build.model_position(c) + Vector3.UP * 0.75
		for to: Vector2i in world.sim.logistics.outs(c, all[c], items[0][0] if not items.is_empty() else ""):
			var d: Vector2 = Vector2(to - c).normalized()
			var ahead: Vector3 = Vector3(d.x, 0.0, d.y)
			var side: Vector3 = Vector3(-d.y, 0.0, d.x)
			_flat(im, [mid + ahead * 0.46, mid + side * 0.24, mid - side * 0.24], color)
			if BuildingDB.like(all[c]["kind"]) != "conveyor_corner":
				var back: Vector2 = Vector2(BuildingDB.dir_of(all[c]["rot"]))
				var start: Vector3 = mid - Vector3(back.x, 0.0, back.y) * 0.4
				var wide: Vector3 = Vector3(-back.y, 0.0, back.x) * 0.08
				_flat(im, [start - wide, start + wide, mid + wide, start - wide, mid + wide, mid - wide], color)
	im.surface_end()


static func _flat(im: ImmediateMesh, points: Array, color: Color) -> void:
	for p: Vector3 in points:
		im.surface_set_color(color)
		im.surface_add_vertex(p)


static func way_color(l: Logistics, c: Vector2i) -> Color:
	return color_of(l.diagnose(c))


## Data and sensor cables: green when both ends work, red when one of them does not.
func _signals(im: ImmediateMesh) -> void:
	_begin(im)
	var all: Dictionary = world.session.buildings
	for c: Vector2i in _near():
		for l: Dictionary in all[c].get("links", []):
			if not l["item"] in ["data_cable", "sensor_cable"] or not all.has(l["to"]):
				continue
			var states: Array = [world.sim.diagnose(c), world.sim.diagnose(l["to"])]
			var bad: Array = states.filter(func(t: String) -> bool: return color_of(t) == BAD)
			var a: Vector3 = world.build.model_position(c) + Vector3.UP
			var b: Vector3 = world.build.model_position(l["to"]) + Vector3.UP
			OreOverlay._line(im, a, b, GOOD if bad.is_empty() else BAD)
			for x: Array in [[a, states[0]], [b, states[1]]]:
				OreOverlay._line(im, x[0], x[0] + Vector3.UP * 0.5, color_of(x[1]))
	im.surface_end()


## Every machine with its state, or only those that hold the others back.
func _states(im: ImmediateMesh, only_bad: bool) -> void:
	_begin(im)
	_said = states(world.sim, _near(), only_bad)
	for c: Vector2i in _said:
		var p: Vector3 = world.build.model_position(c) + Vector3.UP * 0.4
		OreOverlay._line(im, p, p + Vector3.UP * 1.6, _said[c][1])
	im.surface_end()
	_write()


## cell -> [words, colour], the ones in trouble first when there are too many.
static func states(sim: MechSim, cells: Array, only_bad: bool) -> Dictionary:
	var rows: Array = []
	for c: Vector2i in cells:
		var kind: String = sim.session.buildings[c]["kind"]
		if not (BuildingDB.is_station(kind) or BuildingDB.INFO[kind].has("fire") or BuildingDB.INFO[kind].has("robot") or EraThree.el_of(kind).has("w")):
			if not BuildingDB.MOVERS.has(kind) or not only_bad:
				continue
		var state: String = sim.diagnose(c)
		var color: Color = color_of(state)
		if only_bad and (color == GOOD or BuildingDB.MOVERS.has(kind) and color == WAIT):
			continue
		var words: String = state if only_bad else state.get_slice(":", 0)
		if sim.session.crushers.has(c) and sim.stats.possible(c) > 0.0:
			words += "\n%.1f of %.1f a minute" % [sim.stats.measured(c), sim.stats.possible(c)]
		rows.append([c, words, color, 0 if color == BAD else 1 if color == WAIT else 2])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[3] < b[3] or a[3] == b[3] and a[0] < b[0])
	var out: Dictionary = {}
	for r: Array in rows.slice(0, LABELS):
		out[r[0]] = [r[1], r[2]]
	return out


func _write() -> void:
	for c: Vector2i in _labels.keys():
		if not _said.has(c):
			(_labels[c] as Node).queue_free()
			_labels.erase(c)
	for c: Vector2i in _said:
		if not _labels.has(c):
			var l: Label3D = Label3D.new()
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.fixed_size = true
			l.pixel_size = 0.0009
			l.font_size = 34
			l.outline_size = 14
			l.width = 480.0
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.position = world.build.model_position(c) + Vector3.UP * 2.3
			add_child(l)
			_labels[c] = l
		(_labels[c] as Label3D).text = _said[c][0]
		(_labels[c] as Label3D).modulate = (_said[c][1] as Color).lightened(0.25)


## Green ground carries a foundation as it is, yellow is taken, red has to be levelled or is water.
func _ground(im: ImmediateMesh) -> void:
	if _next <= 0.0: # asked anew once a second: it is the same question as when something is placed
		_next = 1.0
		_ready_at.clear()
		var here: Vector2i = BuildManager.cell_of(world.rig.stream_point())
		for x in range(-GROUND, GROUND + 1):
			for z in range(-GROUND, GROUND + 1):
				var c: Vector2i = here + Vector2i(x, z)
				_ready_at[c] = WAIT if world.build.where.machine_on(c, 0) != null else GOOD if world.build.check_place("workbench", c, 0)["ok"] else BAD
	_next -= 0.2
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_flat(im, [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO], Color.WHITE)
	for c: Vector2i in _ready_at:
		var color: Color = Color(_ready_at[c], 0.3)
		var p: Array = [Vector2(0.08, 0.08), Vector2(0.92, 0.08), Vector2(0.92, 0.92), Vector2(0.08, 0.92)].map(func(v: Vector2) -> Vector3: return Vector3(c.x + v.x, world.gen.height(c.x + v.x, c.y + v.y) + 0.06, c.y + v.y))
		_flat(im, [p[0], p[1], p[2], p[0], p[2], p[3]], color)
	im.surface_end()
