class_name LineUse
extends RefCounted
## Belts, shafts and pipes laid by dragging: the button goes down where the line begins and up where it ends. It is a plan of
## one line, so it is tried, shown, counted and paid like any plan from the book.

## What can be dragged -> what stands at its bend, "" when it only goes straight.
const CORNERS: Dictionary = {"conveyor": "conveyor_corner", "fast_conveyor": "fast_corner", "rapid_conveyor": "rapid_corner", "precision_conveyor": "rapid_corner", "heavy_conveyor": "rapid_corner",
	"electric_conveyor": "", "shaft": "", "shaft_bearing": "", "steel_shaft": "", "water_pipe": "", "steam_pipe": "", "steam_main": ""}
const LONGEST: int = 64 # cells

var i: Interaction = null
var from: Variant = null # where it begins, null while nothing is dragged
var other_way: bool = false # the other leg first
var _arrows: Array[MeshInstance3D] = []


func _init(interaction: Interaction) -> void:
	i = interaction


## The button went down: true when a line begins here.
func begin() -> bool:
	if not CORNERS.has(i.build_kind) or not i._has_target or not i._place_ok:
		return false
	from = i._target_cell
	other_way = false
	return true


## The button went up: builds what the bag pays for, from the beginning of the line on.
func end() -> void:
	if from == null:
		return
	var lay: Dictionary = plan(i.build_kind, from, i._target_cell, i.build_rot, other_way, i.build.level)
	var at: Vector2i = lay["at"]
	stop()
	if (lay["pieces"] as Array).size() == 1:
		i.hand.place()
		return
	var r: Dictionary = Blueprints.build_all(i.build, lay, at, true)
	if not r["ok"]:
		i._toast(String(r["reason"]), 2)
		return
	i.hand.remember(r["built"])
	i.acted.emit("place", i.build.model_position(i._target_cell))
	i._toast("Placed %d pieces%s" % [(r["built"] as Array).size(), "" if r["waits"] == 0 else ", %d more need material" % r["waits"]], 1)
	i.state_changed.emit()


func stop() -> void:
	from = null
	i.plans.hide()
	for a: MeshInstance3D in _arrows:
		a.queue_free()
	_arrows = []


## Shows the line up to the cell under the pointer, with what it takes.
func pick() -> void:
	i.build.hide_preview()
	var lay: Dictionary = plan(i.build_kind, from, i._target_cell, i.build_rot, other_way, i.build.level)
	var trial: Dictionary = i.plans.preview(lay, lay["at"])
	_point(lay)
	var bent: bool = (from as Vector2i).x != i._target_cell.x and (from as Vector2i).y != i._target_cell.y and CORNERS[i.build_kind] != ""
	i.prompt = "%s   takes %s%s   [Esc] stop" % ["Let go to place %d" % (lay["pieces"] as Array).size() if trial["ok"] else "Cannot place: %s" % trial["reason"],
		ItemDB.cost_text(Blueprints.cost(lay)) + ("" if i.plans.lack.is_empty() else ", still missing %s" % ItemDB.cost_text(i.plans.lack)), "   [R] bend the other way" if bent else ""]


## The line as a plan with the corner it stands at. A single piece keeps the turn of the hand.
static func plan(kind: String, a: Vector2i, b: Vector2i, rot: int, other: bool, level: int) -> Dictionary:
	a = BuildingDB.ground(a)
	b = a + (BuildingDB.ground(b) - a).clampi(-LONGEST / 2, LONGEST / 2 - 1)
	var by: Vector2i = b - a
	var x_first: bool = (absi(by.x) >= absi(by.y)) != other
	if CORNERS[kind] == "": # straight only: the longer way
		by = Vector2i(by.x, 0) if absi(by.x) >= absi(by.y) else Vector2i(0, by.y)
		b = a + by
	var legs: Array[Vector2i] = [Vector2i(by.x, 0), Vector2i(0, by.y)]
	if not x_first:
		legs.reverse()
	legs.assign(legs.filter(func(l: Vector2i) -> bool: return l != Vector2i.ZERO))
	var lo: Vector2i = a.min(b)
	var pieces: Array = []
	var c: Vector2i = a
	for l: Vector2i in legs:
		var way: int = BuildingDB.DIRS.find(l.sign())
		for n in absi(l.x + l.y):
			pieces.append({"kind": CORNERS[kind] if n == 0 and l != legs[0] else kind, "x": c.x - lo.x, "z": c.y - lo.y, "rot": way, "level": level})
			c += l.sign()
	pieces.append({"kind": kind, "x": b.x - lo.x, "z": b.y - lo.y, "rot": rot if legs.is_empty() else BuildingDB.DIRS.find(legs[-1].sign()), "level": level})
	return {"name": BuildingDB.display_name(kind), "w": absi(b.x - a.x) + 1, "d": absi(b.y - a.y) + 1, "pieces": pieces, "at": lo}


## Arrows over what carries things, the way they go.
func _point(lay: Dictionary) -> void:
	var pieces: Array = (lay["pieces"] as Array).filter(func(p: Dictionary) -> bool: return BuildingDB.MOVERS.has(p["kind"]))
	while _arrows.size() > pieces.size():
		_arrows.pop_back().queue_free()
	while _arrows.size() < pieces.size():
		_arrows.append(arrow())
		i.build.add_child(_arrows[-1])
	for n in pieces.size():
		aim(_arrows[n], i.build.model_position(Blueprints.cell_of(pieces[n], lay["at"])), pieces[n]["rot"])


static func arrow() -> MeshInstance3D:
	var a: MeshInstance3D = MeshInstance3D.new()
	var m: PrismMesh = PrismMesh.new()
	m.size = Vector3(0.36, 0.42, 0.03)
	a.mesh = m
	var paint: StandardMaterial3D = StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color(1.0, 0.72, 0.2)
	a.material_override = paint
	a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return a


static func aim(a: MeshInstance3D, at: Vector3, rot: int) -> void:
	var way: Vector2i = BuildingDB.dir_of(rot)
	a.basis = Basis(Vector3(-way.y, 0, way.x), Vector3(way.x, 0, way.y), Vector3.UP) # the tip of the prism is its y
	a.position = at + Vector3.UP * 0.95
