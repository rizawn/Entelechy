class_name SiteUse
extends RefCounted
## Concrete work by hand. The measuring tape marks where to cast; then every tool does its step on
## the marked site: carpenter's hammer, rebar cages, wet concrete, float or trowel, crowbar.

const TAPE: String = "measuring_tape"

var i: Interaction = null
var kind: String = "concrete_foundation" # what the tape marks
var corner: Variant = null
var _at: Vector2i = Vector2i.ZERO
var _plan: Dictionary = {}
var _seen: Array = []
var _frame: MeshInstance3D = null


func _init(interaction: Interaction) -> void:
	i = interaction


func active() -> bool:
	return i.held() == TAPE and i.build_kind == ""


func cancel() -> bool:
	var was: bool = corner != null
	corner = null
	hide()
	return was


func hide() -> void:
	if _frame != null and is_instance_valid(_frame):
		_frame.queue_free()
	_frame = null
	_seen = []


## Kinds the player may cast now.
func open_kinds() -> Array:
	return Concrete.kinds().filter(func(k: String) -> bool: return Quests.unlocked(i.session, k))


func next_kind() -> void:
	var all: Array = open_kinds()
	if not all.is_empty():
		kind = all[(all.find(kind) + 1) % all.size()]
		_seen = []


# ---------------------------------------------------------------- the tape

func mark_at(origin: Vector3, dir: Vector3) -> void:
	i._clear_highlights()
	i.build.hide_preview()
	if not open_kinds().has(kind):
		next_kind()
	if not open_kinds().has(kind):
		i.prompt = "The tape measures for concrete, which comes later"
		return
	var hit: Variant = i.hand.floor_hit(origin, dir)
	if hit == null or not i._in_reach(hit, 14.0 if i.rig.first_person else Interaction.BUILD_REACH_ENG):
		i.prompt = "Aim at the ground nearby   [T] %s" % BuildingDB.display_name(kind)
		hide()
		return
	_at = BuildManager.cell_of(hit)
	i.hover = {"type": "tape", "cell": _at}
	var piece: bool = BuildingDB.STRUCTURES[kind]["cast"]["over"] == "piece"
	var now: Array = [corner, _at, kind, i.build_rot, i.build.level, i.session.sites.size(), i.session.structures.size(), i.session.buildings.size(), i.session.terrain.size()]
	if now != _seen:
		_seen = now
		_plan = Concrete.outline(i.build, kind, corner if corner != null else _at, _at, i.build_rot, i.build.level)
		_show_frame()
	var name_: String = BuildingDB.display_name(kind)
	var n: int = (_plan["cells"] as Array).size()
	if corner == null and not piece:
		i.prompt = "%s   ground %.2f m, uneven by %.2f m%s   [T] other kind   [R] turn" % ["[LMB] First corner of the %s" % name_.to_lower() if _plan["ok"] else "Cannot cast here: %s" % _plan["reason"],
			i.build.base_y(_at), i.chunks.gen.cell_relief(_at), "   storey %d" % (i.build.level + 1) if i.build.level > 0 else ""]
		return
	var size: Vector2i = (_plan["cells"][-1] - _plan["cells"][0]).abs() + Vector2i.ONE
	if not _plan["ok"]:
		i.prompt = "Cannot cast %s %d x %d: %s" % [name_.to_lower(), size.x, size.y, _plan["reason"]]
		return
	i.prompt = "[LMB] Mark %s %d x %d: %s, cures %.0f s   [T] other kind   [R] turn" % [name_.to_lower(), size.x, size.y,
		ItemDB.cost_text(Concrete.needs(kind, _plan["cells"], i.build.level)), Concrete.cure_time(kind, n)]


func click() -> void:
	if i.hover.get("type") != "tape":
		return
	if corner == null and BuildingDB.STRUCTURES[kind]["cast"]["over"] != "piece":
		corner = _at
		return
	corner = null
	if not _plan["ok"]:
		i._toast(_plan["reason"], 2)
		return
	if (_plan["cells"] as Array).size() > Concrete.HAND_PLAN and not i.session.is_creative() and i.session.inventory.count("survey_marker") < 1:
		i._toast("More than %d cells need survey markers in the bag" % Concrete.HAND_PLAN, 2)
		return
	Concrete.mark(i.session, kind, _plan, i.build.level)
	_seen = []
	i._toast("Marked. Next: formwork, with a carpenter's hammer", 1)
	i.acted.emit("place", Vector3(_at.x + 0.5, _plan["y"][-1], _at.y + 0.5))


func _show_frame() -> void:
	if _frame == null:
		_frame = MeshInstance3D.new()
		_frame.mesh = BoxMesh.new()
		_frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i.build.add_child(_frame)
	_frame.material_override = BuildManager._ghost_material(_plan["ok"])
	var a: Vector2i = _plan["cells"][0]
	var b: Vector2i = _plan["cells"][-1]
	var top: float = BuildParts.STOREY if BuildingDB.STRUCTURES[kind]["slot"] in ["edge", "post", "beam"] else 0.3
	var y: float = _plan["y"][0] if _plan["ok"] else i.build.base_y(a) + i.build.level * BuildParts.STOREY
	_frame.scale = Vector3(b.x - a.x + 1.0, top, b.y - a.y + 1.0)
	_frame.position = Vector3((a.x + b.x + 1.0) * 0.5, y + top * 0.5 - (0.2 if top < 1.0 else 0.0), (a.y + b.y + 1.0) * 0.5)
	var slot: String = BuildingDB.STRUCTURES[kind]["slot"]
	if slot == "edge": # the wall stands on one side of its cells
		var out: Vector2 = Vector2(BuildingDB.dir_of(_plan["rot"])) * 0.42
		_frame.position += Vector3(out.x, 0.0, out.y)
		_frame.scale = Vector3(0.18 if out.x != 0.0 else _frame.scale.x, top, 0.18 if out.y != 0.0 else _frame.scale.z)


# ---------------------------------------------------------------- the site

## Nearest site under a ray, {} or {key, t}.
func ray(origin: Vector3, dir: Vector3) -> Dictionary:
	var out: Dictionary = {}
	var d: Vector3 = dir.normalized()
	for key: Vector3i in i.session.sites:
		var t: Dictionary = i.session.sites[key]
		if Vector2(key.x - origin.x, key.y - origin.z).length() > 60.0:
			continue
		var tall: float = BuildParts.STOREY if BuildingDB.STRUCTURES[t["kind"]]["slot"] in ["edge", "post", "beam"] else 0.25
		for n in (t["cells"] as Array).size():
			var c: Vector2i = t["cells"][n]
			var at: float = BuildParts.ray_box(origin, d, Vector3(c.x, t["y"][n] - 0.6, c.y), Vector3(c.x + 1.0, t["y"][n] + tall, c.y + 1.0))
			if at >= 0.0 and at < float(out.get("t", INF)):
				out = {"key": key, "t": at}
	return out


## The site under the crosshair, when nothing nearer is in the way.
func pick(origin: Vector3, dir: Vector3, before: float) -> bool:
	hide()
	if i.session.sites.is_empty():
		return false
	var r: Dictionary = ray(origin, dir)
	if r.is_empty() or float(r["t"]) > before or not i._in_reach(origin + dir.normalized() * float(r["t"]), Interaction.REACH_FP + 1.5 if i.rig.first_person else Interaction.REACH_ENG):
		return false
	i.hover = {"type": "site", "key": r["key"]}
	var t: Dictionary = i.session.sites[r["key"]]
	i.prompt = "%s: %s" % [BuildingDB.display_name(t["kind"]), advice(t)]
	i.inspector = {"title": BuildingDB.display_name(t["kind"]), "lines": lines(t), "state": "", "graph": false}
	return true


## What comes next on a site, and with what.
func advice(t: Dictionary) -> String:
	var id: String = i.held()
	match Concrete.state(t):
		"planned":
			var need: String = ItemDB.cost_text(Concrete.formwork(t["kind"], t["cells"], t["level"]))
			return ("[LMB] Put up the formwork: %s" if id == "carpenter_hammer" else "formwork next, with a carpenter's hammer: %s") % need + "   [X] give up"
		"formwork", "partly":
			if int(t["bars"]) < Concrete.bars_needed(t):
				return ("[LMB] Lay rebar cages" if id == "rebar_cage" else "rebar cages next, take them in the hand") + "   (%d of %d)" % [t["bars"], Concrete.bars_needed(t)]
			return ("[LMB] Pour %d" % _load() if id == "wet_concrete" else "wet concrete next, take it in the hand or let a belt bring it") + "   (%d of %d)" % [t["poured"], Concrete.wet_needed(t)]
		"poured":
			var tool: String = Concrete.finisher(t["kind"])
			return "[LMB] Smooth it" if id == tool else "smooth it with a %s" % ItemDB.item_name(tool).to_lower()
		"curing":
			return "curing, %d%%, %.0f s left" % [_cured(t), ceilf(t["left"])]
	return "[LMB] Take the formwork off" if id == "crowbar" else "cured: take the formwork off with a crowbar"


static func _cured(t: Dictionary) -> int:
	return int(100.0 * (1.0 - float(t["left"]) / Concrete.cure_time(t["kind"], (t["cells"] as Array).size())))


static func lines(t: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var n: int = (t["cells"] as Array).size()
	out.append({"planned": "PLANNED: no formwork yet", "formwork": "FORMWORK STANDS: ready to be filled", "partly": "PARTLY POURED", "poured": "FULLY POURED: smooth it to let it cure",
		"curing": "CURING: keep machines off it", "cured": "CURED: the formwork can come off"}[Concrete.state(t)])
	if t["form"] and int(t["bars"]) < Concrete.bars_needed(t):
		out[0] = "FORMWORK STANDS: rebar is missing"
	out.append("%d cell%s, %.2f m deep" % [n, "" if n == 1 else "s", BuildingDB.STRUCTURES[t["kind"]]["cast"]["deep"]])
	out.append("Concrete %d of %d" % [t["poured"], Concrete.wet_needed(t)])
	if Concrete.bars_needed(t) > 0:
		out.append("Rebar cages %d of %d" % [t["bars"], Concrete.bars_needed(t)])
	out.append("Cures in %.0f s" % Concrete.cure_time(t["kind"], n) if not t["smooth"] else "Cured %d%%, %.0f s left" % [_cured(t), ceilf(t["left"])])
	return out


## Pieces poured per click: by hand, from a construction bucket, from a wheelbarrow.
func _load() -> int:
	var inv: Inventory = i.session.inventory
	return 24 if i.session.is_creative() or inv.count("wheelbarrow") > 0 else 8 if inv.count("construction_bucket") > 0 else 4


func use(key: Vector3i) -> void:
	var t: Dictionary = i.session.sites[key]
	var free: bool = i.session.is_creative()
	var inv: Inventory = i.session.inventory
	var id: String = i.held()
	var done: String = ""
	match Concrete.state(t):
		"planned":
			if id == "carpenter_hammer" or free:
				var need: Dictionary = Concrete.formwork(t["kind"], t["cells"], t["level"])
				if not free and not inv.spend(need):
					i._toast("It takes %s" % ItemDB.cost_text(need), 2)
					return
				Concrete.set_formwork(t)
				done = "place"
		"formwork", "partly":
			var bars: bool = int(t["bars"]) < Concrete.bars_needed(t)
			if id == ("rebar_cage" if bars else "wet_concrete") or free:
				var n: int = Concrete.lay(t, 9999 if free else inv.count(id)) if bars else Concrete.pour(t, _load() if free else mini(_load(), inv.count(id)))
				if not free:
					inv.remove(id, n)
				done = "place" if bars else "pour"
		"poured":
			if id == Concrete.finisher(t["kind"]) or free:
				Concrete.smooth(t)
				done = "operate"
		"cured":
			if id == "crowbar" or free:
				var r: Dictionary = Concrete.strip(i.build, key)
				if not r["ok"]:
					i._toast(r["reason"], 2)
					return
				i._toast("%s stands" % BuildingDB.display_name(t["kind"]), 1)
				i.hover = {}
				done = "remove"
	if done == "":
		i._toast(advice(t).left(1).to_upper() + advice(t).substr(1), 0)
		return
	i.session.dirty = true
	i.acted.emit(done, Vector3(key.x + 0.5, t["y"][0], key.y + 0.5))


func give_up(key: Vector3i) -> void:
	var r: Dictionary = Concrete.give_up(i.session, key)
	i._toast("Site given up" if r["ok"] else String(r["reason"]), 0 if r["ok"] else 2)
	if r["ok"]:
		i.hover = {}
