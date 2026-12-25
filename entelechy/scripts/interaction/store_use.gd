class_name StoreUse
extends RefCounted
## What a click does at racks, lanes and vehicles: fill a shelf, take from it, number a stop, put a vehicle on its lane.

const HANDFUL: int = 20
const VEHICLE: String = "guided_vehicle"

var i: Interaction = null


func _init(interaction: Interaction) -> void:
	i = interaction


func _means(cell: Vector2i, kind: String) -> String:
	if FleetUnit.LANES.has(kind) and i.held() == VEHICLE:
		return "put"
	if i.held() == "hydraulic_oil" and BuildingDB.INFO[kind].has("oil_l"):
		return "oil"
	if i.held() == "filter_element" and kind == "oil_filter":
		return "element"
	if BuildingDB.INFO[kind].has("shop") and i.sim.plant.boards.runs.has(cell):
		return _serves(cell, kind)
	if kind != "storage_rack" or BuildingDB.LINKS.has(i.held()):
		return ""
	if i.held() != "":
		return "fill"
	return "empty" if WarehouseUnit.bins(i.session.buildings[cell]).any(func(x: Array) -> bool: return int(x[1]) > 0) else ""


func _serves(cell: Vector2i, kind: String) -> String:
	var b: Dictionary = i.session.buildings[cell]
	var u: ShopUnit = i.sim.plant.boards.runs[cell]
	var id: String = i.held()
	if kind == "measuring_station" or BuildingDB.LINKS.has(id):
		return ""
	if id == "cutting_fluid" and BuildingDB.digs(kind):
		return ""
	if id == "":
		return "clear" if u.stopped() else ""
	if id.begins_with("machine_d") and kind == "machine_stand":
		return "mount" if not b.has("built") else ""
	if id == "cutting_fluid" and kind != "polymer_printer":
		return "wet"
	if BuildingDB.digs(kind):
		return "crown" if kind == "cnc_rig" and id == DrillUnit.CROWN else ""
	if CncText.TOOLS.has(id):
		return "tool"
	return "stock" if kind == "machine_stand" and b.has("built") and ShopUnit.wants(b).has(id) else ""


func prompt(cell: Vector2i, kind: String) -> String:
	match _means(cell, kind):
		"put":
			return "[LMB] Put the vehicle here"
		"fill":
			return "[LMB] Put %s on a shelf" % ItemDB.item_name(i.held()).to_lower()
		"oil":
			return "[LMB] Pour ten litres in"
		"element":
			return "[LMB] Put a new filter element in"
		"clear":
			return "[LMB] Clear the alarm"
		"mount":
			return "[LMB] Put your machine on the stand"
		"wet":
			return "[LMB] Pour cutting fluid in"
		"crown":
			return "[LMB] Screw the rock crown on"
		"tool":
			return "[LMB] Put the tool into the magazine"
		"stock":
			return "[LMB] Give it %s" % ItemDB.item_name(i.held()).to_lower()
		"empty":
			return "[LMB] Take what lies on the lowest shelf"
	return "[T] another number   (stop %d)" % int(i.session.buildings[cell].get("stop", 0)) if kind == "agv_stop" else "Take something in your hand to put it on a shelf" if kind == "storage_rack" else ""


func operate(cell: Vector2i, kind: String) -> bool:
	var b: Dictionary = i.session.buildings[cell]
	match _means(cell, kind):
		"put":
			if not FleetUnit.at(i.session, cell).is_empty():
				i._toast("Another vehicle stands here", 2)
				return true
			var v: Dictionary = FleetUnit.put(i.session, cell)
			i.plant._spend(VEHICLE, 1)
			i.session.count_stat("placed:" + VEHICLE, 1)
			i.sim.mark_dirty()
			i._toast("Vehicle %d. Its battery is empty: it charges at a stop with a charger beside it" % v["n"], 0)
			i.acted.emit("place", i.build.model_position(cell))
		"fill":
			var n: int = HANDFUL if i.session.is_creative() else mini(HANDFUL, i.session.inventory.count(i.held()))
			var went: int = WarehouseUnit.fill(b, i.held(), n)
			if went == 0:
				i._toast("No shelf has room for it: one kind on each", 2)
				return true
			i._toast("%d %s on the shelf" % [went, ItemDB.item_name(i.held()).to_lower()], 0)
			i.plant._spend(i.held(), went)
			i.session.dirty = true
			i.acted.emit("feed", i.build.model_position(cell))
		"oil":
			var why: String = i.sim.plant.fluids.pour(cell)
			if why != "":
				i._toast("Does not work: %s" % why, 2)
				return true
			i.plant._spend("hydraulic_oil", 1)
			i.session.count_stat("oil_cans", 1)
			i.session.dirty = true
			i.acted.emit("feed", i.build.model_position(cell))
		"element":
			if not i.sim.plant.fluids.clean(cell):
				i._toast("The old one is still good", 2)
				return true
			i.plant._spend("filter_element", 1)
			i.session.dirty = true
			i.acted.emit("feed", i.build.model_position(cell))
		"clear", "mount", "wet", "tool", "crown", "stock":
			var id: String = i.held()
			var many: int = 1
			if _means(cell, kind) == "stock":
				many = ShopUnit.HOLDS if i.session.is_creative() else mini(ShopUnit.HOLDS, i.session.inventory.count(id))
			var went: int = 0
			var no: Variant = null
			for _k in many:
				no = i.sim.plant.boards.runs[cell].serve(id)
				if no != "":
					break
				went += 1
			if went == 0:
				i._toast("Does not work: %s" % (no if no != null else "it has no use for that now"), 2)
				return true
			if id.begins_with("machine_d"):
				i.session.count_stat("machine_mounted", 1)
				i.sim.mark_dirty()
			if id != "":
				i.plant._spend(id, went)
			i.session.dirty = true
			i.acted.emit("feed", i.build.model_position(cell))
		"empty":
			for bin: Array in WarehouseUnit.bins(b):
				if int(bin[1]) > 0:
					if i.plant._give({bin[0]: int(bin[1])}):
						WarehouseUnit._shelve(bin, bin[0], -int(bin[1]))
						i.session.dirty = true
						i.acted.emit("operate", i.build.model_position(cell))
					break
		_:
			return false
	return true


## The second key on a stop: the next number nobody else has.
func configure(cell: Vector2i) -> bool:
	var b: Dictionary = i.session.buildings[cell]
	if b["kind"] != "agv_stop":
		return false
	var used: Dictionary = {}
	for c: Vector2i in i.session.buildings:
		if c != cell and i.session.buildings[c].has("stop"):
			used[int(i.session.buildings[c]["stop"])] = true
	var n: int = int(b.get("stop", 0)) % 99 + 1
	while used.has(n) and n < 999:
		n += 1
	i.build.configure(cell, "stop", n)
	i._toast("Stop %d" % n, 0)
	return true


# ---------------------------------------------------------------- vehicles

## Marks the vehicle a ray meets before `limit`.
func pick(origin: Vector3, dir: Vector3, limit: float) -> bool:
	var best: float = minf(limit, i.rig.reach() + 1.0)
	var found: Dictionary = {}
	for v: Dictionary in i.session.vehicles:
		var pose: Transform3D = FleetViews.pose(i.build, v)
		if pose.origin.distance_to(origin) > best + 2.0:
			continue
		var back: Transform3D = pose.affine_inverse()
		var hit: Variant = AABB(Vector3(-0.42, 0.0, -0.32), Vector3(0.84, 0.62, 0.64)).intersects_ray(back * origin, back.basis * dir)
		if hit != null and (pose * (hit as Vector3)).distance_to(origin) < best:
			best = (pose * (hit as Vector3)).distance_to(origin)
			found = v
	if found.is_empty():
		return false
	i.hover = {"type": "vehicle", "vehicle": int(found["n"])}
	var core: FleetCore = _office(found)
	var state: String = core.state(found) if core != null else "VEHICLE %d: nobody tells it anything. Put vehicle control beside its lanes" % found["n"]
	var lines: Array[String] = [state, String(ItemDB.ITEMS[VEHICLE]["desc"]), "Drove %.0f m" % float(found["m"])]
	for id: String in found["items"]:
		lines.append("  %s %d" % [ItemDB.item_name(id), int(found["items"][id])])
	i.inspector = {"title": "Vehicle %d" % found["n"], "lines": lines, "state": state, "graph": false}
	i.prompt = "%s   [X] take off" % ("[LMB] Load %s" % ItemDB.item_name(i.held()).to_lower() if i.held() != "" else "[LMB] Unload it by hand" if not found["items"].is_empty() else "Vehicle %d" % found["n"])
	return true


func _office(v: Dictionary) -> FleetCore:
	for r: Object in i.sim.plant.boards.runs.values():
		if r is FleetUnit and r.core.all.any(func(x: Dictionary) -> bool: return is_same(x, v)):
			return r.core
	return null


func click(n: int) -> void:
	var v: Dictionary = FleetUnit.of(i.session, n)
	if v.is_empty():
		return
	if v["phase"] != 0:
		i._toast("Wait until it stands", 2)
		return
	if i.held() != "":
		var many: int = mini(HANDFUL if i.session.is_creative() else mini(HANDFUL, i.session.inventory.count(i.held())), FleetCore.HOLDS - FleetCore.load_of(v))
		if many <= 0:
			i._toast("It is full", 2)
			return
		Processing._change(v["items"], i.held(), many)
		i.plant._spend(i.held(), many)
	elif not v["items"].is_empty() and i.plant._give((v["items"] as Dictionary).duplicate()):
		v["items"].clear()
	i.session.dirty = true
	i.acted.emit("operate", FleetViews.pose(i.build, v).origin)


func take(n: int) -> void:
	var v: Dictionary = FleetUnit.of(i.session, n)
	if v.is_empty():
		return
	if float(v["x"]) > 0.0:
		i._toast("Wait until it stands", 2)
		return
	var back: Dictionary = (v["items"] as Dictionary).duplicate()
	back[VEHICLE] = int(back.get(VEHICLE, 0)) + 1
	if i.plant._give(back):
		FleetUnit.remove(i.session, n)
		i.sim.mark_dirty()
		i.hover = {}
		i._toast("Took vehicle %d off its lane. What was in its battery is lost" % n, 0)
