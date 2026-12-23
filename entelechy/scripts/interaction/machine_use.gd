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
	if BuildingDB.PROCESS.has(kind):
		_use_processor(cell, kind)
		return
	match kind:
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
		"crate":
			i.crate_opened.emit(cell)
			return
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


func _use_processor(cell: Vector2i, kind: String) -> void:
	var p: Dictionary = BuildingDB.PROCESS[kind]
	var e: Dictionary = i.session.crusher_entry(cell)
	var at: Vector3 = i.build.model_position(cell)
	var out_name: String = ItemDB.item_name(p["out"]).to_lower()
	if int(e["output"]) > 0:
		var n: int = int(e["output"])
		var stored: int = i.session.inventory.add(p["out"], n)
		e["output"] = n - stored
		i.session.dirty = true
		if stored > 0:
			i.acted.emit("collect", at)
		i.toast.emit("Collected %d %s" % [stored, out_name] if stored > 0 else "%s stack is full" % ItemDB.item_name(p["out"]), 1 if stored > 0 else 2)
		return
	if int(e["hopper"]) >= GameSession.HOPPER_MAX:
		i.toast.emit("Hopper is full", 2)
		return
	var in_name: String = ItemDB.item_name(p["in"]).to_lower()
	if not i.session.is_creative():
		if not i.session.inventory.remove(p["in"], 1):
			i.toast.emit("You need %s to feed the %s" % [in_name, BuildingDB.display_name(kind).to_lower()], 2)
			return
	e["hopper"] = int(e["hopper"]) + 1
	i.session.dirty = true
	i.acted.emit("feed", at)
	i.toast.emit("Fed 1 %s into the %s" % [in_name, BuildingDB.display_name(kind).to_lower()], 0)
