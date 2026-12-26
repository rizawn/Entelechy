class_name PlanUse
extends RefCounted
## Drawing a plan on a blueprint sheet and building from one. The sheet in the hand marks two
## corners; a plan chosen in the book hangs in the air until it is placed or put away.

const SHEET: String = "blueprint_sheet"

var i: Interaction = null
var plans: Array = [] # the player's library
var plan: Dictionary = {} # being placed, {} for none
var corner: Variant = null # first marked corner
var _at: Vector2i = Vector2i.ZERO
var _seen: Array = [] # what the ghost shows: [plan, corner, machines, parts]
var _trial: Dictionary = {}
var lack: Dictionary = {} # what the bag has not got of it
var _ghost: Node3D = null
var _frame: MeshInstance3D = null


func _init(interaction: Interaction) -> void:
	i = interaction
	plans = Blueprints.load_all()


## The plan layer has the mouse now.
func active() -> bool:
	return not plan.is_empty() or (i.held() == SHEET and i.build_kind == "")


func start(p: Dictionary) -> void:
	hide()
	i.cancel_build()
	plan = p.duplicate(true)


func cancel() -> bool:
	var was: bool = not plan.is_empty() or corner != null
	plan = {}
	corner = null
	hide()
	return was


func hide() -> void:
	for n: Variant in [_ghost, _frame]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_ghost = null
	_frame = null
	_seen = []


func turn() -> void:
	plan = Blueprints.turned(plan)


func pick(origin: Vector3, dir: Vector3) -> void:
	i._clear_highlights()
	i.build.hide_preview()
	var hit: Variant = i.chunks.raycast_terrain(origin, dir, 200.0)
	if hit == null or not i._in_reach(hit, 14.0 if i.rig.first_person else Interaction.BUILD_REACH_ENG):
		i.prompt = "Aim at the ground nearby"
		hide()
		return
	var cell: Vector2i = BuildManager.cell_of(hit)
	i.hover = {"type": "plan", "cell": cell}
	if plan.is_empty():
		_at = cell
		_show_frame(corner if corner != null else cell, cell)
		var size: Vector2i = ((corner if corner != null else cell) - cell).abs() + Vector2i.ONE
		i.prompt = "[LMB] First corner of the plan" if corner == null else "[LMB] Second corner: %d x %d cells   [Esc] stop" % [size.x, size.y]
		return
	_at = cell - Vector2i(plan["w"], plan["d"]) / 2
	preview(plan, _at)
	i.prompt = "%s   [R] turn   [Esc] stop" % ("Cannot build: " + String(_trial["reason"]) if not _trial["ok"] else "[LMB] Build %s" % plan["name"] if lack.is_empty() else "[LMB] Build what your bag holds of it. Still missing %s" % _some(lack))


## Hangs a plan in the air and says whether it can stand there; `lack` is what the bag has not got of it.
func preview(p: Dictionary, at: Vector2i) -> Dictionary:
	var now: Array = [p, at, i.session.buildings.size(), i.session.structures.size(), i.session.inventory.slots.hash()]
	if now != _seen:
		_trial = Blueprints.trial(i.build, p, at)
		lack = Blueprints.missing(i.session, Blueprints.rest(i.session, p, at))
		_show_ghost(p, at)
		_seen = now
	return _trial


## The beginning of a long list.
static func _some(items: Dictionary) -> String:
	var few: Dictionary = {}
	for id: String in items.keys().slice(0, 5):
		few[id] = items[id]
	return ItemDB.cost_text(few) + (" and %d more kinds" % (items.size() - 5) if items.size() > 5 else "")


func click() -> void:
	if i.hover.get("type") != "plan":
		return
	if not plan.is_empty():
		var r: Dictionary = Blueprints.build_all(i.build, plan, _at, true)
		if not r["ok"]:
			i._toast(String(r["reason"]), 2)
			return
		i.hand.remember(r["built"])
		i.acted.emit("place", Vector3(_at.x + 0.5, i.build.base_y(_at), _at.y + 0.5))
		var bare: String = ", ".join((r["boards"] as Dictionary).keys().map(func(n: String) -> String: return "%d %s" % [r["boards"][n], n]))
		bare = "" if bare == "" else ". Boards that were not in the bag, still to be put in: %s" % bare
		if r["waits"] > 0: # the plan stays in the air, right where it is
			i._toast("Built %d pieces of %s, %d pieces and cables are still to come. Bring them and place the plan here again%s" % [(r["built"] as Array).size(), plan["name"], r["waits"], bare if bare != "" else "."], 1)
			return
		i.session.count_stat("plan_built", 1)
		i._toast("Built %s: %d pieces%s" % [plan["name"], (r["built"] as Array).size(), bare], 1)
		cancel()
		return
	if corner == null:
		corner = _at
		return
	_draw(corner, _at)
	corner = null


func _draw(a: Vector2i, b: Vector2i) -> void:
	var s: GameSession = i.session
	if plans.size() >= Blueprints.PLANS_MAX:
		i._toast("Your book of plans is full: throw one away first", 2)
		return
	if not s.is_creative() and s.inventory.count("charcoal_mark") < 1:
		i._toast("Needs a marking stick in the bag", 2)
		return
	var p: Dictionary = Blueprints.capture(s, a, b, "Plan %d" % (plans.size() + 1))
	if p.has("why"):
		i._toast(p["why"], 2)
		return
	plans.append(p)
	if not Blueprints.save_all(plans):
		plans.pop_back()
		i._toast("The plan could not be written to disk", 2)
		return
	if not s.is_creative():
		s.inventory.remove(SHEET, 1)
	s.count_stat("plan_drawn", 1)
	i.acted.emit("operate", Vector3(b.x + 0.5, i.build.base_y(b), b.y + 0.5))
	i._toast("Drew %s with %d pieces. Build it from the book: Plans." % [p["name"], (p["pieces"] as Array).size()], 1)


func _show_frame(a: Vector2i, b: Vector2i) -> void:
	if _frame == null:
		_frame = MeshInstance3D.new()
		_frame.mesh = BoxMesh.new()
		_frame.material_override = BuildManager._ghost_material(true)
		_frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i.build.add_child(_frame)
	var lo: Vector2i = a.min(b)
	var size: Vector2i = a.max(b) - lo + Vector2i.ONE
	_frame.scale = Vector3(size.x, 0.5, size.y)
	_frame.position = Vector3(lo.x + size.x * 0.5, i.build.base_y(b) + 0.15, lo.y + size.y * 0.5)


func _show_ghost(shown: Dictionary, at: Vector2i) -> void:
	var fresh: bool = _ghost == null or _seen.is_empty() or _seen[0] != shown
	if fresh:
		hide()
		_ghost = Node3D.new()
		i.build.add_child(_ghost)
	var pieces: Array = shown["pieces"]
	for n in pieces.size():
		var p: Dictionary = pieces[n]
		if fresh:
			var made: Node3D = BuildManager.models.make(p["kind"])
			made.rotation.y = -int(p["rot"]) * PI * 0.5
			_ghost.add_child(made)
		var model: Node3D = _ghost.get_child(n)
		var c: Vector2i = at + Vector2i(p["x"], p["z"])
		model.visible = not (_trial["stands"] as Array).has(n)
		model.position = Vector3(c.x + 0.5, _trial["y"].get(n, i.build.base_y(c) + int(p["level"]) * BuildParts.STOREY), c.y + 0.5)
		BuildManager._apply_overlay(model, BuildManager._ghost_material((_trial["y"] as Dictionary).has(n)))
