class_name MachineUse
extends RefCounted
## What a click does to a placed machine (everything except holding a crank).

var i: Interaction = null
var belt_from: Variant = null # first pulley picked while hanging a belt


func _init(interaction: Interaction) -> void:
	i = interaction


## Click on a machine that is not a crank.
func operate(cell: Vector2i, kind: String) -> void:
	var b: Dictionary = i.session.buildings[cell]
	var at: Vector3 = i.build.model_position(cell)
	var name_: String = BuildingDB.display_name(kind)
	if i.plant.operate(cell, kind) or i.rail.operate(cell, kind) or i.store.operate(cell, kind):
		return
	if BuildingDB.is_station(kind):
		_use_processor(cell, kind)
		return
	if BuildingDB.is_crate(kind):
		i.crate_opened.emit(cell)
		return
	match BuildingDB.like(kind):
		"clutch":
			var closed: bool = not b.get("on", true)
			if absf(i.sim.rpm_of(cell)) > 1.0 or absf(float(i.sim.readings(cell).get("rpm_in", 0.0))) > 1.0:
				i.session.count_stat("clutch_closed" if closed else "clutch_open", 1)
			i.build.configure(cell, "on", closed)
			i.toast.emit("Clutch closed: the shafts turn together" if closed else "Clutch open: the shafts are separate", 0)
		"brake":
			var applied: bool = not b.get("on", false)
			if applied and absf(i.sim.rpm_of(cell)) > 1.0:
				i.session.count_stat("braked", 1)
			i.build.configure(cell, "on", applied)
			i.toast.emit("Brake applied" if applied else "Brake released", 0)
		"gearbox":
			var r: Dictionary = i.sim.readings(cell)
			if maxf(absf(float(r.get("rpm", 0.0))), absf(float(r.get("rpm_in", 0.0)))) * TAU / 60.0 > BuildingDB.SHIFT_MAX_RAD_S:
				i.toast.emit("The gearbox is turning. Open a clutch between it and the power source, or stop the line, then shift.", 2)
				return
			var gear: int = (int(b.get("gear", 0)) + 1) % BuildingDB.GEARBOX.size()
			i.build.configure(cell, "gear", gear)
			i.toast.emit("Gearbox set to %s" % BuildingDB.GEARBOX_NAMES[gear], 0)
		"pulley":
			_use_pulley(cell)
			return
		"workbench":
			i.machine_opened.emit(cell)
			return
		"sorter", "measuring_station":
			var id: String = i.held()
			if i.session.is_creative(): # no materials in the hand there: step through them
				var all: Array = ItemDB.ITEMS.keys()
				id = all[(all.find(b.get("filter", "")) + 1) % all.size()]
			i.build.configure(cell, "filter", id if id != "" else null)
			i.toast.emit("%s: %s goes ahead" % [name_, ItemDB.item_name(id).to_lower()] if id != "" else "%s: nothing chosen, %s" % [name_, "everything goes to the right" if kind == "sorter" else "only misfit parts go to the right"], 0)
		_:
			i.toast.emit("%s has no direct action" % name_, 0)
			return
	i.acted.emit("operate", at)


func _use_pulley(cell: Vector2i) -> void:
	var at: Vector3 = i.build.model_position(cell)
	if belt_from == null:
		for c: Vector2i in i.session.buildings: # a belt that ends here comes off
			if i.session.buildings[c].get("link") == cell or (c == cell and i.session.buildings[c].has("link")):
				i.build.configure(c, "link", null)
				i.toast.emit("Belt taken off", 0)
				i.acted.emit("operate", at)
				return
		belt_from = cell
		i.toast.emit("Belt in hand: now click the second pulley (Esc cancels)", 0)
		return
	var from: Vector2i = belt_from
	belt_from = null
	var why: String = MechNetwork.belt_problem(i.session.buildings, from, cell)
	for c: Vector2i in i.session.buildings:
		if i.session.buildings[c].get("link") == cell or (c == cell and i.session.buildings[c].has("link")):
			why = "that pulley already has a belt"
	if why != "":
		i.toast.emit("Belt does not fit: %s" % why, 2)
		return
	i.build.configure(from, "link", cell)
	i.toast.emit("Belt hung", 1)
	i.acted.emit("operate", at)


## One click collects what is finished, else loads the materials of one run, else opens the machine.
func _use_processor(cell: Vector2i, kind: String) -> void:
	var e: Dictionary = i.session.crusher_entry(cell)
	var at: Vector3 = i.build.model_position(cell)
	var inv: Inventory = i.session.inventory
	if not (e["out"] as Dictionary).is_empty():
		var got: Dictionary = {}
		for id: String in (e["out"] as Dictionary).keys():
			var n: int = inv.add(id, int(e["out"][id]))
			if n > 0:
				got[id] = Processing.take_out(e, id, n)
		if got.is_empty():
			i.toast.emit("No room in your inventory", 2)
			return
		i.session.dirty = true
		i.acted.emit("collect", at)
		i.toast.emit("Collected %s" % ItemDB.cost_text(got), 1)
		return
	var fed: Dictionary = {}
	var need: Dictionary = Processing.recipe_of(e)["in"]
	for id: String in need:
		var n: int = int(need[id]) if i.session.is_creative() else mini(int(need[id]), inv.count(id))
		n = Processing.put(e, id, n)
		if n > 0:
			fed[id] = n
			if not i.session.is_creative():
				inv.remove(id, n)
	if fed.is_empty():
		i.machine_opened.emit(cell)
		return
	i.session.dirty = true
	i.acted.emit("feed", at)
	i.toast.emit("Fed %s into the %s" % [ItemDB.cost_text(fed), BuildingDB.display_name(kind).to_lower()], 0)


## What a click does, for the line under the crosshair.
func prompt(cell: Vector2i, kind: String) -> String:
	var b: Dictionary = i.session.buildings[cell]
	var other: String = i.plant.prompt(cell, kind)
	if other == "":
		other = i.rail.prompt(cell, kind)
	if other == "":
		other = i.store.prompt(cell, kind)
	if other != "":
		return other
	if BuildingDB.is_station(kind):
		var e: Dictionary = i.session.crusher_entry(cell)
		if not (e["out"] as Dictionary).is_empty():
			return "[LMB] Collect output   [T] open   (%s)" % BuildingDB.display_name(kind)
		var need: Dictionary = Processing.recipe_of(e)["in"]
		var can: bool = need.keys().any(func(id: String) -> bool: return i.session.is_creative() or i.session.inventory.count(id) > 0)
		return "%s   (%s)" % ["[LMB] Feed %s   [T] open" % ItemDB.cost_text(need) if can else "[LMB] Open", BuildingDB.display_name(kind)]
	if BuildingDB.is_crate(kind):
		return "[LMB] Open the %s" % BuildingDB.display_name(kind).to_lower()
	match BuildingDB.like(kind):
		"crank":
			return "Hold [LMB / F] to turn the crank"
		"hand_water_pump":
			return "Hold [LMB / F] to pump"
		"workbench":
			return "[E / LMB] Work at the bench"
		"clutch":
			return "[LMB] %s the clutch" % ("Open" if b.get("on", true) else "Close")
		"brake":
			return "[LMB] %s the brake" % ("Release" if b.get("on", false) else "Apply")
		"gearbox":
			return "[LMB] Next gear   (now %s)" % BuildingDB.GEARBOX_NAMES[int(b.get("gear", 0))]
		"pulley":
			return "[LMB] %s" % ("Hang the belt here" if belt_from != null else "Hang or take off a belt")
		"sorter", "measuring_station":
			return "[LMB] Sort out what you hold   (now %s)" % (ItemDB.item_name(b["filter"]).to_lower() if b.has("filter") else "nothing")
	return BuildingDB.display_name(kind)


## Where to stand to turn a crank: beside the handle, on the player's side of the shaft.
func crank_spot(cell: Vector2i) -> Variant:
	var origin: Vector3 = i.build.model_position(cell)
	var turn: Basis = Basis(Vector3.UP, -int(i.session.buildings[cell]["rot"]) * PI * 0.5)
	var a: Vector3 = origin + turn * Vector3(BuildingDB.CRANK_GRIP.x, 0.0, 0.82)
	var b: Vector3 = origin + turn * Vector3(BuildingDB.CRANK_GRIP.x, 0.0, -0.82)
	if i.rig.fp_pos.distance_squared_to(b) < i.rig.fp_pos.distance_squared_to(a):
		var swap: Vector3 = a
		a = b
		b = swap
	for spot: Vector3 in [a, b]:
		if not i.rig.is_blocked_at(spot):
			return spot
	return null
