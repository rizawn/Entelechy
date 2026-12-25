class_name LabDisplay
extends Node3D
## What lies on an electronics workbench or behind the window of a housing: the board as BreadCanvas and PcbCanvas
## draw it, and the instruments on the shelf. Lives in the machine's own node.

const WIDE: int = 640
const SHELF: Vector3 = Vector3(-0.32, 1.21, -0.34)
const APART: float = 0.27
## kind -> [middle of the picture, its largest size in metres, turned to]
const PLACE: Dictionary = {"electronics_workbench": [Vector3(0.30, 0.8845, 0.16), Vector2(1.14, 0.50), Vector3(-PI * 0.5, 0.0, 0.0)],
	"electronics_housing": [Vector3(0.143, 1.0, 0.03), Vector2(0.42, 0.32), Vector3(0.0, PI * 0.5, 0.0)]}

var _view: SubViewport = null
var _picture: MeshInstance3D = null
var _canvas: Control = null
var _tools: Array = []
var _shelf: Node3D = Node3D.new()


func _init() -> void:
	add_child(_shelf)


func show_all(b: Dictionary) -> void:
	_stand(b.get("tools", []))
	var pcb: bool = b.has("made")
	if not pcb and not b.has("bread"):
		if _view != null:
			_view.queue_free()
			_picture.queue_free()
			_view = null
			_canvas = null
		return
	var size: Vector2 = Vector2(BreadCanvas.wide_of(b["bread"]) + 1.0, BreadCanvas.TALL + 0.6) if not pcb else Vector2(float(Designs.of(b["made"])["pcb"]["w"]) + 4.0, float(Designs.of(b["made"])["pcb"]["h"]) + 4.0)
	if _view == null:
		_view = SubViewport.new()
		_view.transparent_bg = true
		add_child(_view)
		_picture = MeshInstance3D.new()
		var quad: QuadMesh = QuadMesh.new()
		var look: StandardMaterial3D = StandardMaterial3D.new()
		look.albedo_texture = _view.get_texture()
		look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		look.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		look.albedo_color = Color(0.62, 0.62, 0.62) # drawn for the screen, too bright for daylight
		look.roughness = 0.7
		quad.material = look
		_picture.mesh = quad
		_picture.visibility_range_end = 12.0
		_picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_picture)
	if _canvas != null and (_canvas is PcbCanvas) != pcb:
		_canvas.queue_free()
		_canvas = null
	if _canvas == null:
		_canvas = PcbCanvas.new() if pcb else BreadCanvas.new()
		if not pcb:
			_canvas.alone = true
			_canvas.screws = 17 if b["kind"] == "electronics_workbench" else ElExamples.HOUSING
		_view.add_child(_canvas)
	var place: Array = PLACE[b["kind"]]
	var scale_: float = minf(place[1].x / size.x, place[1].y / size.y)
	(_picture.mesh as QuadMesh).size = size * scale_
	_picture.position = place[0]
	_picture.rotation = place[2]
	_view.size = Vector2i(WIDE, roundi(WIDE * size.y / size.x))
	_canvas.size = _view.size
	draw_now(b, null)


## Draws it once more, with the lamps as they burn now.
func draw_now(b: Dictionary, run: ElHouse) -> void:
	if _canvas == null:
		return
	var c: ElCircuit = run.c if run != null and run.fed() and not run.c.seen.is_empty() else null
	if _canvas is PcbCanvas:
		_canvas.show_design(Designs.of(b["made"])["pcb"], b["live"], c)
	else:
		_canvas.show_design(b["bread"], c)
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _stand(tools: Array) -> void:
	if tools == _tools:
		return
	_tools = tools.duplicate()
	for n: Node in _shelf.get_children():
		n.queue_free()
	for i in tools.size():
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = BuildManager.models.item_mesh(tools[i])
		var box: AABB = mi.mesh.get_aabb()
		var by: float = 0.21 / maxf(maxf(box.size.x, box.size.z), 0.01)
		mi.scale = Vector3.ONE * by
		mi.position = SHELF + Vector3(APART * i - box.get_center().x * by, -box.position.y * by, -box.get_center().z * by)
		mi.visibility_range_end = 40.0
		_shelf.add_child(mi)
