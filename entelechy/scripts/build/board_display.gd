class_name BoardDisplay
extends Node3D
## What is mounted and wired on one board, as it stands in the world. Lives in the machine's own node.

const COLOURS: Array[Color] = [Color(0.72, 0.12, 0.08), Color(0.10, 0.18, 0.42), Color(0.08, 0.08, 0.08), Color(0.62, 0.46, 0.08), Color(0.12, 0.34, 0.16), Color(0.48, 0.47, 0.44)]
static var _paint: Array[StandardMaterial3D] = []
static var _light: StandardMaterial3D = null

var _glows: Array = [] # [part number, its light]


## Board steps -> the machine's own frame: x along the board, y out of it, z down to the strip.
static func frame(kind: String) -> Transform3D:
	if kind == "control_cabinet":
		return Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN).scaled(Vector3.ONE * 0.03), Vector3(-0.36, 1.55, 0.02))
	return Transform3D(Basis.from_scale(Vector3.ONE * 0.04), Vector3(-0.3, 0.87, -0.42))


func show_board(b: Dictionary) -> void:
	for n: Node in get_children():
		n.queue_free()
	_glows.clear()
	transform = frame(b["kind"])
	var board: Dictionary = Board.of(b)
	for i in (board["parts"] as Array).size():
		var p: Dictionary = board["parts"][i]
		var r: Rect2i = Board.rect(p)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = BuildManager.models.item_mesh(p["kind"])
		mi.basis = Basis(Vector3.UP, -int(p["r"]) * PI * 0.5).scaled(Vector3.ONE * 25.0) # modelled for steps of 4 cm
		mi.position = Vector3(r.position.x + r.size.x * 0.5, 0.0, r.position.y + r.size.y * 0.5)
		mi.visibility_range_end = 14.0 / 0.04
		add_child(mi)
		if EraThreeParts.PARTS[p["kind"]]["sign"] == "lamp":
			_glows.append([i, _glow(mi.position)])
	for i in (board["wires"] as Array).size():
		var w: Array = board["wires"][i]
		_wire(Board.post_at(b["kind"], board, w[0], w[1]), Board.post_at(b["kind"], board, w[2], w[3]), i)


func _glow(at: Vector3) -> MeshInstance3D:
	if _light == null:
		_light = StandardMaterial3D.new()
		_light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_light.albedo_color = Color(1.0, 0.86, 0.5)
	var mi: MeshInstance3D = MeshInstance3D.new()
	var ball: SphereMesh = SphereMesh.new()
	ball.radius = 0.36
	ball.height = 0.72
	ball.radial_segments = 12
	ball.rings = 6
	mi.mesh = ball
	mi.material_override = _light
	mi.position = at + Vector3.UP * 0.75
	mi.visible = false
	add_child(mi)
	return mi


func _wire(a: Vector2, b: Vector2, n: int) -> void:
	if _paint.is_empty():
		for c: Color in COLOURS:
			var m: StandardMaterial3D = StandardMaterial3D.new()
			m.albedo_color = c
			m.roughness = 0.7
			_paint.append(m)
	var mi: MeshInstance3D = MeshInstance3D.new()
	var from: Vector3 = Vector3(a.x, 0.35, a.y)
	mi.mesh = PlantViews.tube(from, Vector3(b.x, 0.35, b.y), 0.07, -0.05 - 0.4 / maxf(a.distance_to(b), 1.0))
	mi.material_override = _paint[n % _paint.size()]
	mi.position = from
	mi.visibility_range_end = 14.0 / 0.04
	add_child(mi)


## Lamps burn while they have current.
func update(b: Dictionary) -> void:
	var parts: Array = Board.of(b)["parts"]
	for g: Array in _glows:
		if g[0] < parts.size():
			var p: Dictionary = parts[g[0]]
			(g[1] as Node3D).visible = not p.get("tripped", false) and float(p.get("volts", 0.0)) > float(EraThree.el_of(p["kind"])["v"]) * 0.4
