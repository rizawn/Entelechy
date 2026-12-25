class_name ToolUnit
extends ShopUnit
## A machine tool or printer in the works. What it makes is its recipe; the job behind it runs step by step in CncCore,
## with stock out of its tray, tools somebody put in and current from the line. It begins by itself when nothing is
## wired to START. Its own jaws hold the piece, or a clamp behind it, or whatever CLAMPED says.

const POSTS: Array = ["START", "STOP", "CLAMPED", "RESET", "READY", "RUN", "DONE", "ALARM"]
const CAN: float = 2000.0 # cm3 that can be cut wet with one can of cutting fluid

var recipe: String = ""


func begin() -> void:
	_load()


func e() -> Dictionary:
	return plant.session.crusher_entry(cell)


func _load() -> void:
	recipe = e()["recipe"]
	var j: Dictionary = job_of(recipe)
	core = CncCore.new(CncText.read(j["text"], j["machine"]), self)
	core.wear = plant.session.rules["wear"]
	core.item = (RecipeDB.RECIPES[recipe]["out"] as Dictionary).keys()[0]
	if b.get("cnc", {}).get("recipe", "") == recipe:
		core.again(b["cnc"]["core"])
	core.s["cool"] = float(b.get("cool", 0.0))
	core.tools.clear()
	for n: int in core.prog.tools:
		if (b.get("bits", {}) as Dictionary).has(core.prog.tools[n]):
			core.tools[n] = b["bits"][core.prog.tools[n]]


func step(_dt: float) -> void:
	if e()["recipe"] != recipe:
		b.erase("cnc")
		_load()
	var c: CncCore = core
	if int(c.s["alarm"]) == 7 and Processing.has_room(e()):
		c.s["alarm"] = 0
	var ask: bool = high(0) if wired(0) else true
	c.takes["START"] = int(ask and Processing.has_inputs(e()) and int(e().get("left", 1)) > 0)
	c.takes["STOP"] = int(high(1) or b.get("halt", false))
	c.takes["CLAMPED"] = 0 if b.get("loose", false) else int(high(2)) if wired(2) else -1
	if high(3) and int(c.s["alarm"]) > 0:
		c.reset()
	var was: int = c.s["at"]
	var good: int = c.s["good"]
	c.step(0.1)
	for n: int in c.prog.tools:
		if c.tools.has(n):
			b.get_or_add("bits", {})[c.prog.tools[n]] = c.tools[n]
		elif b.has("bits"):
			b["bits"].erase(c.prog.tools[n])
	b["cool"] = c.s["cool"]
	if int(e()["out"].get("steel_scrap", 0)) < Processing.BUFFER_MAX and c.sweep() == 1:
		Processing._change(e()["out"], "steel_scrap", 1)
	if int(c.s["good"]) > good:
		plant.sim.finished(cell, 1)
		plant.session.count_stat("cnc_parts", 1)
		if e().has("left"):
			e()["left"] = int(e()["left"]) - 1
	plant.session.dirty = plant.session.dirty or int(c.s["at"]) != was
	shows(4, [c.read_("READY") == 1, c.read_("RUN") == 1, c.read_("DONE") == 1, int(c.s["alarm"]) > 0])


func keep() -> void:
	b["cnc"] = {"recipe": recipe, "core": core.kept()}


func many(_place: String, id: String) -> int:
	return int(e()["in"].get(id, 0))


func take(_place: String, id: String) -> bool:
	if many("", id) < 1:
		return false
	Processing._change(e()["in"], id, -1)
	return true


func put(_place: String, id: String) -> bool:
	if int(e()["out"].get(id, 0)) >= Processing.BUFFER_MAX:
		return false
	Processing._change(e()["out"], id, 1)
	e()["sum"] = int(e().get("sum", 0)) + 1
	return true


func look(_place: String) -> String:
	return ""


## Tools that this job wants and that are not in the magazine.
func lacks() -> Array:
	return core.prog.tools.values().filter(func(t: String) -> bool: return not (b.get("bits", {}) as Dictionary).has(t))


func state() -> String:
	if not on():
		return "WAITING FOR POWER: it wants %d V" % int(EraThree.el_of(b["kind"])["v"])
	var c: CncCore = core
	if int(c.s["at"]) < 0 and int(c.s["alarm"]) == 0:
		if not lacks().is_empty():
			return "NO TOOL: this job wants %s. Click it with one in the hand" % ", ".join(lacks().map(func(t: String) -> String: return ItemDB.item_name(t).to_lower()))
		var why: String = Processing.problem(e())
		if why != "":
			return why + (_blank() if why.begins_with("WAITING FOR INPUT") else "")
	return c.state() + (". Click it to clear the alarm" if int(c.s["alarm"]) > 0 else "")


## What the job is cut from, said when there is too little of it.
func _blank() -> String:
	var k: Dictionary = core.prog.stock
	if float(k.get("l", 0.0)) <= 0.0:
		return ""
	return ". The job is cut from a %s of %.0f x %s%.0f mm" % [["block", "bar"][int(k["round"])], k["w"], "" if k["round"] else "%.0f x " % k["h"], k["l"]]


func stopped() -> bool:
	return int(core.s["alarm"]) > 0


func lines(out: Array[String]) -> void:
	var c: CncCore = core
	if int(c.s["at"]) >= 0:
		out.append("%d %% done" % roundi(c.progress() * 100.0))
	for n: int in c.prog.tools:
		out.append("T%d %s: %s" % [n, ItemDB.item_name(c.prog.tools[n]).to_lower(), "missing" if not c.tools.has(n) else "%d %% worn" % roundi(float(c.tools[n]) * 100.0)])
	if c.prog.on in ["lathe", "mill"]:
		out.append("Cutting fluid for %d cm3%s" % [c.s["cool"], "" if c.s["cool"] > 0.0 else ": dry, its tools wear three times as fast"])
	out.append("Made %d good, %d bad. Off by %.2f mm, allowed %.2f" % [c.s["good"], c.s["bad"], float(c.s["err"]) / 1.0, c.prog.tol])


func serve(id: String) -> Variant:
	if id == "" and int(core.s["alarm"]) > 0:
		core.reset()
		plant.session.dirty = true
		return ""
	if id == "cutting_fluid" and core.prog.on in ["lathe", "mill"]:
		if float(core.s["cool"]) > CAN:
			return "its tank is full enough"
		core.s["cool"] = float(core.s["cool"]) + CAN
		b["cool"] = core.s["cool"]
		return ""
	if not CncText.TOOLS.has(id) or core.prog.on == "printer":
		return null
	if core.running():
		return "wait until it stands"
	if float(b.get("bits", {}).get(id, 1.0)) < 0.3:
		return "the one in its magazine is still good"
	if id == "turning_tool" and b["kind"] != "cnc_lathe" or id in ["end_mill", "gear_cutter"] and b["kind"] != "cnc_mill":
		return "that tool does not belong into this machine"
	b.get_or_add("bits", {})[id] = 0.0
	for n: int in core.prog.tools:
		if core.prog.tools[n] == id:
			core.tools[n] = 0.0
	if int(core.s["alarm"]) == 3 and not core.running() and lacks().is_empty():
		core.reset()
	return ""
