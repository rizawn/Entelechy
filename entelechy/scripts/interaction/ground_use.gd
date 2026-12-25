class_name GroundUse
extends RefCounted
## What a click does with the ground itself: gathering what grows and lies there, digging with a
## shovel, filling up with soil, levelling with a hoe, and measuring with a spirit level.

const STEP: float = 0.25 # metres per spit of the shovel, one piece of soil
const FAR: float = 1.5 # from the height nature gave
const HOES: Dictionary = {"iron_hoe": [1, 0.5], "steel_hoe": [2, 0.4]} # cells around the middle, seconds a stroke
const SHOVELS: PackedStringArray = ["wooden_shovel", "iron_shovel", "steel_shovel"]

var i: Interaction = null
var level_y: Variant = null # height the spirit level was set to
var _frame: MeshInstance3D = null


func _init(interaction: Interaction) -> void:
	i = interaction


func hide() -> void:
	i.level.hide()
	if _frame != null and is_instance_valid(_frame):
		_frame.queue_free()
	_frame = null


func gather(id: String) -> void:
	if i._gather_cd > 0.0:
		return
	var src: Dictionary = i.chunks.get_resource(id)
	if src.is_empty():
		return
	var def: Dictionary = ItemDB.RESOURCES[src["kind"]]
	var tool: Dictionary = ItemDB.TOOLS.get(i.held(), {"for": [], "wait": 0.0})
	var fitting: bool = (tool["for"] as Array).has(src["kind"])
	var got: Dictionary = {def["item"]: int(def["per_hit"]) * int(i.session.rules["hand"])}
	got.merge(def["extra"])
	if not i.session.inventory.fits(got):
		i._gather_cd = ItemDB.BARE_HANDS_WAIT
		i._toast("No room for %s" % ItemDB.cost_text(got), 2)
		return
	var r: Dictionary = i.chunks.gather(id)
	if not r["ok"]:
		i._toast(String(r["reason"]), 2)
		return
	i._gather_cd = tool["wait"] if fitting else (0.45 if i.session.is_creative() else ItemDB.BARE_HANDS_WAIT)
	i.acted.emit(String(src["kind"]), src["pos"])
	if src["kind"] in ["tree", "latex_tree"] and int(r["remaining"]) <= 0:
		i.felled.emit(src["pos"])
	for item: String in got:
		i.session.count_stat("gathered:" + item, i.session.inventory.add(item, int(got[item])))
	i.session.dirty = true
	i._toast("+%s" % ItemDB.cost_text(got), 1)


# ---------------------------------------------------------------- earth work

func works(id: String) -> bool:
	return HOES.has(id) or SHOVELS.has(id) or id in ["soil", "spirit_level"]


func pick(origin: Vector3, dir: Vector3) -> void:
	var id: String = i.held()
	var hit: Variant = i.chunks.raycast_terrain(origin, dir, i.rig.reach()) if works(id) else null
	if hit == null or not i._in_reach(hit, Interaction.REACH_FP + 1.0 if i.rig.first_person else Interaction.REACH_ENG):
		hide()
		return
	var cell: Vector2i = BuildManager.cell_of(hit)
	i.hover = {"type": "ground", "cell": cell}
	var r: int = HOES.get(id, [0])[0]
	var here: float = i.chunks.gen.cell_height(cell)
	if HOES.has(id):
		i.prompt = "[Hold LMB] Level %d x %d cells to %.2f m" % [2 * r + 1, 2 * r + 1, _aim(cell)]
	elif id == "soil":
		i.prompt = "[Hold LMB] Fill up by %.2f m   (ground %.2f m)" % [STEP, here]
	elif id == "spirit_level":
		i.prompt = "[LMB] Take this height for the hoe: %.2f m   (uneven by %.2f m%s)" % [here, i.chunks.gen.cell_relief(cell), ", set to %.2f m" % level_y if level_y != null else ""]
	else:
		i.prompt = "[Hold LMB] Dig %.2f m   (ground %.2f m)" % [STEP, here]
	frame(Vector3(cell.x + 0.5, _aim(cell) if HOES.has(id) else here, cell.y + 0.5), Vector3(2 * r + 1, 0.06, 2 * r + 1), true)


## A plate where the work would be done.
func frame(at: Vector3, size: Vector3, ok: bool) -> void:
	if _frame == null or not is_instance_valid(_frame):
		_frame = MeshInstance3D.new()
		_frame.mesh = BoxMesh.new()
		_frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i.build.add_child(_frame)
	_frame.material_override = BuildManager._ghost_material(ok)
	_frame.scale = size
	_frame.position = at


## Whether a level is at hand that keeps its height.
func has_level() -> bool:
	return i.session.is_creative() or i.session.inventory.count("spirit_level") + i.session.inventory.count("laser_level") > 0


## Height the hoe works to: the one the spirit level was set to while it is in the bag and near, else
## that of the cell in the middle.
func _aim(cell: Vector2i) -> float:
	var here: float = i.chunks.gen.cell_height(cell)
	return level_y if level_y != null and absf(level_y - here) <= FAR and has_level() else here


## One stroke on a cell. True when the ground changed.
func work(cell: Vector2i) -> bool:
	if i._gather_cd > 0.0:
		return false
	var id: String = i.held()
	var free: bool = i.session.is_creative()
	if id == "spirit_level":
		level_y = i.chunks.gen.cell_height(cell)
		i._gather_cd = 0.3
		i._toast("Level set to %.2f m" % level_y, 1)
		return false
	var r: int = HOES.get(id, [0])[0]
	i._gather_cd = HOES[id][1] if HOES.has(id) else 0.3 if free or id == "soil" else float(ItemDB.TOOLS[id]["wait"])
	var to: Dictionary = {}
	for z in range(-r, r + 2):
		for x in range(-r, r + 2):
			var v: Vector2i = cell + Vector2i(x, z)
			var was: float = i.chunks.gen.height(v.x, v.y)
			to[v] = _aim(cell) if HOES.has(id) else was + STEP if id == "soil" else was - STEP
	var why: String = problem(i.build, to)
	if why != "":
		i._toast(why, 2)
		return false
	for v: Vector2i in to.keys():
		if absf(float(to[v]) - i.chunks.gen.height(v.x, v.y)) < 0.005:
			to.erase(v)
	if to.is_empty():
		i._toast("It is level already", 0)
		return false
	if not free:
		if id == "soil":
			i.session.inventory.remove("soil", 1)
		elif SHOVELS.has(id) and i.session.inventory.add("soil", 1) != 1:
			i._toast("No room for the soil", 2)
			return false
	if HOES.has(id):
		var done: int = 0
		for z in range(-r, r + 1):
			for x in range(-r, r + 1):
				done += 1 if [Vector2i(x, z), Vector2i(x + 1, z), Vector2i(x, z + 1), Vector2i(x + 1, z + 1)].any(func(o: Vector2i) -> bool: return to.has(cell + o)) else 0
		i.session.count_stat("levelled", done)
	i.chunks.reshape(to)
	i.session.dirty = true
	i.acted.emit("dig", Vector3(cell.x + 0.5, i.chunks.gen.cell_height(cell), cell.y + 0.5))
	return true


## Why these grid points may not get these heights, "" when they may.
static func problem(build: BuildManager, to: Dictionary) -> String:
	var gen: WorldGen = build.chunks.gen
	var s: GameSession = build.session
	if s.terrain.size() + to.size() > GameSession.MAX_EDITS:
		return "So much ground has been moved in this world that no more can be stored"
	for v: Vector2i in to:
		if absf(float(to[v]) - gen.height(v.x, v.y)) < 0.005:
			continue
		var nature: float = gen.raw(v.x, v.y)
		if absf(float(to[v]) - nature) > maxf(FAR, absf(gen.height(v.x, v.y) - nature)) + 0.001: # where a machine went further, a hand may not
			return "At most %.1f m %s the ground as nature made it" % [FAR, "above" if float(to[v]) > nature else "below"]
		if minf(nature, float(to[v])) < gen.water_level() + 0.2:
			return "Too close to the water"
		for o: Vector2i in [Vector2i.ZERO, Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
			var c: Vector2i = v + o
			if s.buildings.has(c) or s.covers.has(c) or build.rules.by_cell.get(c, []).any(func(k: Vector3i) -> bool: return k.z < BuildParts.SLOT_COUNT) or s.site_cells.keys().any(func(k: Vector3i) -> bool: return k.x == c.x and k.y == c.y):
				return "Something is built here: take it away first"
	return ""


## A tree, rock or bush the player looks at.
func describe(res: Dictionary, in_reach: bool) -> void:
	hide()
	var def: Dictionary = ItemDB.RESOURCES[res["kind"]]
	var node_src: Dictionary = i.chunks.get_resource(String(res["id"]))
	i._highlight_resource(node_src.get("node", null) if in_reach else null)
	i.hover = {"type": "resource", "id": res["id"], "kind": res["kind"]}
	var title: String = String(def["name"])
	if int(def["hits"]) <= 0:
		i.hover = {"type": "decor", "kind": res["kind"]}
		i.prompt = title
	elif in_reach:
		var left: int = int(node_src.get("remaining", def["hits"]))
		i.prompt = "[Hold LMB] %s %s  (%d of %d left, %d %s each)" % [
			def["verb"], title, left, int(def["hits"]), int(def["per_hit"]), ItemDB.item_name(String(def["item"])).to_lower()]
	else:
		i.hover = {}
		i.prompt = "%s (too far away)" % title
