class_name LabDisplay
extends Node3D
## What lies on an electronics workbench, behind the window of a housing or in the places of a rack: boards as
## BreadCanvas and PcbCanvas draw them, and the instruments on the shelf. Lives in the machine's own node.

const SHELF: Vector3 = Vector3(-0.32, 1.21, -0.34)
const APART: float = 0.27
## kind -> [middle of the picture, its largest size in metres, turned to, dots across, next place]
const PLACE: Dictionary = {"electronics_workbench": [Vector3(0.30, 0.8845, 0.16), Vector2(1.14, 0.50), Vector3(-PI * 0.5, 0.0, 0.0), 640, Vector3.ZERO],
	"electronics_housing": [Vector3(0.143, 1.0, 0.03), Vector2(0.42, 0.32), Vector3(0.0, PI * 0.5, 0.0), 640, Vector3.ZERO],
	"control_rack": [Vector3(0.01, 0.124, 0.0), Vector2(0.56, 0.34), Vector3(-PI * 0.5, PI * 0.5, 0.0), 320, Vector3(0.0, 0.27, 0.0)]}

var _shots: Dictionary = {} # place -> Shot
var _tools: Array = []
var _shelf: Node3D = Node3D.new()


func _init() -> void:
	add_child(_shelf)


## What there is to see: place -> [design of a board, its parts] or [a breadboard].
static func _boards(b: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if b.has("made"):
		out[0] = [Designs.of(b["made"])["pcb"], b["live"]]
	elif b.has("bread"):
		out[0] = [b["bread"]]
	var rack: Array = b.get("rack", [])
	for i in rack.size():
		if rack[i] != null and not Designs.of(rack[i]["made"]).is_empty():
			out[i] = [Designs.of(rack[i]["made"])["pcb"], rack[i]["live"]]
	return out


func show_all(b: Dictionary) -> void:
	_stand(b.get("tools", []))
	var all: Dictionary = _boards(b)
	for i: int in _shots.keys():
		if not all.has(i) or _shots[i].is_pcb != (all[i].size() == 2):
			_shots[i].queue_free()
			_shots.erase(i)
	for i: int in all:
		if not _shots.has(i):
			_shots[i] = Shot.new(all[i].size() == 2, 17 if b["kind"] == "electronics_workbench" else ElExamples.HOUSING)
			add_child(_shots[i])
		_shots[i].lay(all[i][0], PLACE[b["kind"]], i)
	draw_now(b, null)


## Draws them once more, with the lamps as they burn now.
func draw_now(b: Dictionary, run: ElHouse) -> void:
	var c: ElCircuit = run.c if run != null and run.fed() and not run.c.seen.is_empty() else null
	var all: Dictionary = _boards(b)
	for i: int in _shots:
		if all.has(i):
			_shots[i].draw_now(all[i], c if not b.has("rack") else null)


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


## One board: a drawing of it, seen by a camera of its own, on a flat piece where the board lies.
class Shot extends Node3D:
	var is_pcb: bool
	var _view: SubViewport = SubViewport.new()
	var _picture: MeshInstance3D = MeshInstance3D.new()
	var _canvas: Control = null

	func _init(pcb: bool, screws: int) -> void:
		is_pcb = pcb
		_view.transparent_bg = true
		add_child(_view)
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
		_canvas = PcbCanvas.new() if pcb else BreadCanvas.new()
		if not pcb:
			_canvas.alone = true
			_canvas.screws = screws
		_view.add_child(_canvas)

	func lay(d: Dictionary, place: Array, i: int) -> void:
		var size_: Vector2 = Vector2(float(d["w"]) + 4.0, float(d["h"]) + 4.0) if is_pcb else Vector2(BreadCanvas.wide_of(d) + 1.0, BreadCanvas.TALL + 0.6)
		var by: float = minf(place[1].x / size_.x, place[1].y / size_.y)
		(_picture.mesh as QuadMesh).size = size_ * by
		_picture.position = place[0] + place[4] * i
		_picture.rotation = place[2]
		_view.size = Vector2i(place[3], roundi(place[3] * size_.y / size_.x))
		_canvas.size = _view.size

	func draw_now(what: Array, c: ElCircuit) -> void:
		if is_pcb:
			_canvas.show_design(what[0], what[1], c)
		else:
			_canvas.show_design(what[0], c)
		_view.render_target_update_mode = SubViewport.UPDATE_ONCE
