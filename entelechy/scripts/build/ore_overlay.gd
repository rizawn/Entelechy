class_name OreOverlay
extends Node3D
## The mining view (key N): the edge of every field that was discovered, what it still holds, and the ground each drill
## stands on with a line to the field it takes from. Two lines to one field are two drills on one store.

const RANGE: float = 160.0
const POINTS: int = 40

var world: WorldView = null
var _edges: Dictionary = {} # field id -> its outline on the ground
var _names: Dictionary = {} # field id -> Label3D


func draw(im: ImmediateMesh) -> void:
	var here: Vector2 = Vector2(world.rig.stream_point().x, world.rig.stream_point().z)
	var seen: Dictionary = {}
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	_line(im, Vector3.ZERO, Vector3.ZERO, Color.WHITE) # a surface must not be empty
	for c: Vector2i in world.session.found:
		if here.distance_to(WorldGen.chunk_origin(c)) > RANGE:
			continue
		for f: Dictionary in world.gen.fields_in(c):
			seen[f["id"]] = true
			var edge: PackedVector3Array = _edge(f)
			var color: Color = _color(f)
			for k in POINTS:
				_line(im, edge[k], edge[(k + 1) % POINTS], color)
			_label(f, color)
	for cell: Vector2i in world.session.crushers:
		var b: Dictionary = world.session.buildings[cell]
		if not b.has("vein") or not Fields.is_id(b["vein"]) or here.distance_to(Vector2(cell)) > RANGE:
			continue
		var f: Dictionary = world.build.chunks.field(b["vein"])
		if f.is_empty():
			continue
		var color: Color = MachineViews.OVERLAY_COLORS["invalid" if world.session.crusher_entry(cell).get("spent", false) else "running" if world.sim.stats.measured(cell) > 0.0 else "idle"]
		var y: float = world.build.model_position(cell).y + 0.1
		for g: Vector2i in BuildingDB.cells_of(cell, b):
			var p: Array[Vector3] = [Vector3(g.x, y, g.y), Vector3(g.x + 1, y, g.y), Vector3(g.x + 1, y, g.y + 1), Vector3(g.x, y, g.y + 1)]
			for k in 4:
				_line(im, p[k], p[(k + 1) % 4], color)
		_line(im, Vector3(cell.x + 0.5, y, cell.y + 0.5), Vector3(f["pos"].x, world.gen.height(f["pos"].x, f["pos"].y) + 0.3, f["pos"].y), color)
	im.surface_end()
	for id: String in _names.keys():
		if not seen.has(id):
			(_names[id] as Label3D).queue_free()
			_names.erase(id)


static func _line(im: ImmediateMesh, a: Vector3, b: Vector3, color: Color) -> void:
	for p: Vector3 in [a, b]:
		im.surface_set_color(color)
		im.surface_add_vertex(p)


static func _color(f: Dictionary) -> Color:
	return (Fields.COLORS[f["kind"]] as Color).lightened(0.45)


func _edge(f: Dictionary) -> PackedVector3Array:
	if not _edges.has(f["id"]):
		var out: PackedVector3Array = []
		for k in POINTS:
			var way: Vector2 = Vector2.from_angle(k * TAU / POINTS)
			var r: float = 1.0
			while r < Fields.REACH and Fields.inside(world.gen, f, f["pos"].x + way.x * r, f["pos"].y + way.y * r) > 0.0:
				r += 0.5
			var p: Vector2 = (f["pos"] as Vector2) + way * r
			out.append(Vector3(p.x, world.gen.height(p.x, p.y) + 0.25, p.y))
		_edges[f["id"]] = out
	return _edges[f["id"]]


func _label(f: Dictionary, color: Color) -> void:
	if not _names.has(f["id"]):
		var l: Label3D = Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.fixed_size = true
		l.pixel_size = 0.0011
		l.font_size = 28
		l.outline_size = 10
		l.modulate = color.lightened(0.3)
		l.position = Vector3(f["pos"].x, world.gen.height(f["pos"].x, f["pos"].y) + 3.0, f["pos"].y)
		add_child(l)
		_names[f["id"]] = l
	(_names[f["id"]] as Label3D).text = Fields.title(f) + "\n" + Fields.stock(f, world.session.depleted)
