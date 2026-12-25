class_name LevelUse
extends RefCounted
## Making room for a works by hand: the blasting charge takes a marked piece of ground down to one level, the laser
## level gives that level from afar and paints what stands above and below it. Both share the height with the hoe, see
## GroundUse.level_y.

const REACH: float = 14.0
const LASER: float = 60.0 # metres it reaches
const PAINT: int = 15 # cells to each side it paints

var i: Interaction = null
var corner: Variant = null

var _at: Vector2i = Vector2i.ZERO
var _plan: Dictionary = {}
var _seen: Array = []
var _paint: MultiMeshInstance3D = null
var _painted: Array = []


func _init(interaction: Interaction) -> void:
	i = interaction


func works(id: String) -> bool:
	return id in ["blasting_charge", "laser_level"]


func hide() -> void:
	if _paint != null and is_instance_valid(_paint):
		_paint.queue_free()
	_paint = null
	_painted = []


## Forgets the first corner. False when there was none.
func cancel() -> bool:
	var was: bool = corner != null
	corner = null
	_seen = []
	return was


## The height to work to: the one that was set, else that of the first corner.
func aim() -> float:
	return i.ground.level_y if i.ground.level_y != null and i.ground.has_level() else i.chunks.gen.cell_height(corner if corner != null else _at)


func pick(origin: Vector3, dir: Vector3) -> void:
	var id: String = i.held()
	var hit: Variant = i.chunks.raycast_terrain(origin, dir, LASER if id == "laser_level" else 200.0)
	if hit == null or id == "blasting_charge" and not i._in_reach(hit, REACH if i.rig.first_person else Interaction.BUILD_REACH_ENG):
		i.prompt = "Aim at the ground%s" % (" nearby" if id == "blasting_charge" else "")
		i.ground.hide()
		return
	_at = BuildManager.cell_of(hit)
	i.hover = {"type": "level", "cell": _at}
	if id == "laser_level":
		_laser()
	else:
		_charge()


func _laser() -> void:
	var here: float = i.chunks.gen.cell_height(_at)
	i.prompt = "[LMB] Take this height for hoe and charge: %.2f m%s" % [here, "   set to %.2f m, this place stands %+.2f m" % [i.ground.level_y, here - float(i.ground.level_y)] if i.ground.level_y != null else ""]
	i.ground.frame(Vector3(_at.x + 0.5, here, _at.y + 0.5), Vector3(1.0, 0.06, 1.0), true)
	if i.ground.level_y != null:
		_show(_at, i.ground.level_y)


func _charge() -> void:
	hide()
	var y: float = aim()
	if corner == null:
		i.prompt = "[LMB] First corner. The ground will be taken down to %.2f m%s" % [y, "" if i.ground.level_y != null and i.ground.has_level() else ", the height of this place"]
		i.ground.frame(Vector3(_at.x + 0.5, y, _at.y + 0.5), Vector3(1.0, 0.06, 1.0), true)
		return
	var lo: Vector2i = _at.min(corner)
	var hi: Vector2i = _at.max(corner)
	var now: Array = [lo, hi, y, i.session.terrain.size(), i.session.buildings.size(), i.session.structures.size(), i.session.sites.size()]
	if now != _seen:
		_seen = now
		_plan = {"why": "At most %d by %d cells at once" % [Earthworks.CHARGE_SIDE, Earthworks.CHARGE_SIDE]}
		if hi.x - lo.x < Earthworks.CHARGE_SIDE and hi.y - lo.y < Earthworks.CHARGE_SIDE:
			_plan = Earthworks.survey(i.build, lo, hi, y, Earthworks.CHARGE_DEEP)
			_plan["why"] = why(_plan)
	var size: Vector2i = hi - lo + Vector2i.ONE
	i.ground.frame(Vector3(lo.x + size.x * 0.5, y, lo.y + size.y * 0.5), Vector3(size.x, 0.12, size.y), _plan["why"] == "")
	if _plan["why"] != "":
		i.prompt = "%s   [X] begin again" % _plan["why"]
		return
	i.prompt = "[LMB] Take %d x %d cells down to %.2f m: %.0f m3, %s%s   [X] begin again" % [size.x, size.y, y, ceilf(_plan["volume"]), ItemDB.cost_text({"blasting_charge": charges(_plan)}), remarks(_plan)]


static func charges(plan: Dictionary) -> int:
	return maxi(ceili(float(plan["volume"]) / Earthworks.CHARGE_M3), 1)


## Why a charge would be of no use here, "" when it is.
static func why(plan: Dictionary) -> String:
	if not (plan["cut"] as Dictionary).is_empty():
		return ""
	if int(plan["kept"]) > 0:
		return "What stands higher here carries a building: take that away first"
	if int(plan["wet"]) > 0:
		return "Too close to the water: the ground stays as it is"
	if int(plan["deep"]) > 0:
		return "At most %.0f m below the ground as nature made it" % Earthworks.CHARGE_DEEP
	return "Nothing here stands above %.2f m: no charge is needed" % plan["y"]


## What will not be as it was asked for.
static func remarks(plan: Dictionary) -> String:
	var out: PackedStringArray = []
	for x: Array in [["kept", "with buildings stay"], ["wet", "at the water stay"], ["deep", "would have to go deeper than it can"]]:
		if int(plan[x[0]]) > 0:
			out.append("%d places %s" % [plan[x[0]], x[1]])
	return "" if out.is_empty() else "   (%s)" % ", ".join(out)


func click() -> void:
	if i.held() == "laser_level":
		i.ground.level_y = i.chunks.gen.cell_height(_at)
		i._toast("Level set to %.2f m" % i.ground.level_y, 1)
		return
	if corner == null:
		corner = _at
		_seen = []
		return
	if _plan.get("why", "") != "" or _plan.is_empty():
		i._toast(_plan.get("why", "Aim at the second corner"), 2)
		return
	var free: bool = i.session.is_creative()
	if i.session.terrain.size() + (_plan["cut"] as Dictionary).size() > GameSession.MAX_EDITS:
		i._toast("So much ground has been moved in this world that no more can be stored", 2)
		return
	if not free and not i.session.inventory.spend({"blasting_charge": charges(_plan)}):
		i._toast("It takes %s" % ItemDB.cost_text({"blasting_charge": charges(_plan)}), 2)
		return
	var mid: Vector3 = Vector3((_at.x + corner.x + 1) * 0.5, _plan["y"], (_at.y + corner.y + 1) * 0.5)
	var got: int = floori(Earthworks.cut(i.build, _plan, INF) + 0.001)
	i.session.count_stat("levelled_m3", got)
	i.session.count_stat("blasted", 1)
	var kept: int = i.session.inventory.add("soil", got) if not free else 0 # what the bag cannot hold lies scattered and is lost
	i._toast("%d m3 taken away%s" % [got, ", %d soil kept" % kept if kept > 0 else ""], 1)
	i.acted.emit("blast", mid)
	i.felled.emit(mid)
	_dust(mid)
	corner = null
	_seen = []


func _dust(mid: Vector3) -> void:
	var p: GPUParticles3D = PlantViews._make_puff(true)
	var m: ParticleProcessMaterial = p.process_material
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(3.5, 0.3, 3.5)
	m.initial_velocity_max = 3.5
	m.scale_max = 6.0
	p.amount = 60
	p.explosiveness = 0.9
	p.one_shot = true
	i.build.add_child(p)
	p.global_position = mid
	p.emitting = true
	p.finished.connect(p.queue_free)


## Paints the ground around: red above the level, blue below it, green on it.
func _show(mid: Vector2i, y: float) -> void:
	var now: Array = [mid, y, i.session.terrain.size()]
	if now == _painted and is_instance_valid(_paint):
		return
	_painted = now
	if not is_instance_valid(_paint):
		var quad: PlaneMesh = PlaneMesh.new()
		quad.size = Vector2(0.8, 0.8)
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.vertex_color_use_as_albedo = true
		_paint = MultiMeshInstance3D.new()
		_paint.multimesh = MultiMesh.new()
		_paint.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		_paint.multimesh.use_colors = true
		_paint.multimesh.mesh = quad
		_paint.multimesh.instance_count = (2 * PAINT + 1) * (2 * PAINT + 1)
		_paint.material_override = mat
		_paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i.build.add_child(_paint)
	var n: int = 0
	for z in range(-PAINT, PAINT + 1):
		for x in range(-PAINT, PAINT + 1):
			var h: float = i.chunks.gen.height(mid.x + x + 0.5, mid.y + z + 0.5)
			var off: float = h - y
			_paint.multimesh.set_instance_transform(n, Transform3D(Basis.IDENTITY, Vector3(mid.x + x + 0.5, h + 0.06, mid.y + z + 0.5)))
			_paint.multimesh.set_instance_color(n, Color(0.3, 0.8, 0.35, 0.55) if absf(off) < 0.13 else Color(0.9, 0.3, 0.15, clampf(0.25 + off * 0.12, 0.25, 0.75)) if off > 0.0 else Color(0.2, 0.45, 0.95, clampf(0.25 - off * 0.12, 0.25, 0.75)))
			n += 1
