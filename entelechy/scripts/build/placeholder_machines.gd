class_name PlaceholderMachines
extends RefCounted
## Primitive stand-in for res://visuals/machines.gd so the game is playable before the
## production models are integrated. Same contract: make(kind) / animate(model, angle).
## Origin = centre of the 1 m cell at ground level, output shaft along +X.

const IRON: Color = Color(0.28, 0.29, 0.32)
const STEEL: Color = Color(0.62, 0.64, 0.68)
const BRASS: Color = Color(0.72, 0.58, 0.28)
const WOOD: Color = Color(0.45, 0.31, 0.18)
const BRICK: Color = Color(0.48, 0.34, 0.30)


func make(kind: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Placeholder_" + kind
	match kind:
		"crank":
			_box(root, Vector3(0.6, 0.3, 0.6), Vector3(0, 0.15, 0), WOOD)
			var rotor: Node3D = _rotor(root, "Rotor", Vector3(0, 0.55, 0))
			_cyl(rotor, 0.05, 0.9, Vector3(0, 0, 0), STEEL, true)
			_box(rotor, Vector3(0.08, 0.4, 0.08), Vector3(-0.15, 0.2, 0), STEEL)
			_box(rotor, Vector3(0.22, 0.08, 0.08), Vector3(-0.15, 0.4, 0), WOOD)
		"shaft":
			_box(root, Vector3(0.12, 0.35, 0.3), Vector3(-0.4, 0.175, 0), IRON)
			_box(root, Vector3(0.12, 0.35, 0.3), Vector3(0.4, 0.175, 0), IRON)
			var rotor: Node3D = _rotor(root, "Rotor", Vector3(0, 0.5, 0))
			_cyl(rotor, 0.07, 1.0, Vector3.ZERO, STEEL, true)
			_box(rotor, Vector3(0.1, 0.05, 0.03), Vector3(0, 0.07, 0), BRASS) # keyway, shows rotation
		"gears":
			_box(root, Vector3(0.9, 0.12, 0.5), Vector3(0, 0.06, 0), IRON)
			var input: Node3D = _rotor(root, "Input", Vector3(-0.22, 0.5, 0))
			_cyl(input, 0.22, 0.12, Vector3.ZERO, BRASS, true, 12)
			_box(input, Vector3(0.16, 0.08, 0.05), Vector3(0, 0.0, 0.2), IRON)
			var rotor: Node3D = _rotor(root, "Rotor", Vector3(0.22, 0.5, 0))
			_cyl(rotor, 0.3, 0.12, Vector3.ZERO, BRASS, true, 16)
			_box(rotor, Vector3(0.16, 0.08, 0.05), Vector3(0, 0.0, 0.26), IRON)
		"load":
			_box(root, Vector3(0.12, 0.35, 0.3), Vector3(-0.4, 0.175, 0), IRON)
			_box(root, Vector3(0.12, 0.35, 0.3), Vector3(0.4, 0.175, 0), IRON)
			var rotor: Node3D = _rotor(root, "Rotor", Vector3(0, 0.5, 0))
			_cyl(rotor, 0.04, 1.0, Vector3.ZERO, STEEL, true)
			_cyl(rotor, 0.3, 0.4, Vector3.ZERO, IRON, true, 14)
			_box(root, Vector3(0.5, 0.06, 0.16), Vector3(0, 0.88, 0), BRASS) # brake band
		"crusher":
			_box(root, Vector3(0.85, 0.55, 0.85), Vector3(0, 0.275, 0), BRICK)
			_box(root, Vector3(0.85, 0.12, 0.85), Vector3(0, 0.61, 0), IRON)
			var hopper: MeshInstance3D = _cyl(root, 0.1, 0.4, Vector3(0, 0.87, 0), IRON, false, 4)
			(hopper.mesh as CylinderMesh).top_radius = 0.38
			var rotor: Node3D = _rotor(root, "Rotor", Vector3(0.5, 0.4, 0))
			_cyl(rotor, 0.3, 0.1, Vector3.ZERO, STEEL, true, 12)
			_box(rotor, Vector3(0.06, 0.5, 0.06), Vector3(0, 0, 0), BRASS)
		_:
			_box(root, Vector3(0.6, 0.6, 0.6), Vector3(0, 0.3, 0), IRON)
	return root


func animate(model: Node3D, angle: float, _angle_in: float = 0.0) -> void:
	var rotor: Node3D = model.get_node_or_null("Rotor") as Node3D
	if rotor != null:
		rotor.rotation.x = angle
	var input: Node3D = model.get_node_or_null("Input") as Node3D
	if input != null:
		input.rotation.x = -2.0 * angle


func _rotor(parent: Node3D, node_name: String, pos: Vector3) -> Node3D:
	var n: Node3D = Node3D.new()
	n.name = node_name
	n.position = pos
	parent.add_child(n)
	return n


func _mat(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.7
	m.metallic = 0.5 if color == STEEL or color == BRASS else 0.1
	return m


func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.material_override = _mat(color)
	parent.add_child(mi)
	return mi


## Cylinder along +X when `along_x`, otherwise along Y.
func _cyl(parent: Node3D, radius: float, length: float, pos: Vector3, color: Color,
		along_x: bool = false, segments: int = 12) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = length
	cm.radial_segments = segments
	mi.mesh = cm
	mi.position = pos
	if along_x:
		mi.rotation.z = PI * 0.5
	mi.material_override = _mat(color)
	parent.add_child(mi)
	return mi
