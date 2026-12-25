class_name ShopUnit
extends NetUnit
## What machine tools, measuring stations and machines of one's own have in common in the works: posts for signals, a
## small store of current that is emptied and never overdrawn, and goods that come from behind and go on to the front.
##
## building: bits: {tool: wear 0 to 1}, cool: cm3 it can still cut wet, cnc: {recipe, core}      a machine tool
##           feed: what came from behind;  built: "machine_d7", text: its plan, works: CellBench.kept(), owe: J      a stand

const FIRST: int = EraFour.FIRST_SIGNAL
const HOLDS: int = 20 # pieces of a kind that wait before a machine of one's own
const KEYS: PackedStringArray = ["pumped", "bits", "cool", "cnc", "feed", "built", "works", "owe", "want", "held_off", "slow_on", "resting"]


## Whether anything is wired to a signal post, and whether it carries a signal.
func wired(n: int) -> bool:
	return plant.current.tied(cell).has(FIRST + n)


func high(n: int) -> bool:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	return p != null and n < p.posts.size() and p.posts[n].volts > EraFour.GIVES * 0.5


func shows(first: int, values: Array) -> void:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	if p == null:
		return
	for i in p.posts.size():
		var gives: bool = i >= first and i - first < values.size() and on()
		p.posts[i].net_e = EraFour.GIVES if gives and values[i - first] else 0.0
		p.posts[i].net_r = ElBrain.OUT_OHM if gives else ElBrain.IN_OHM


func on() -> bool:
	return float(b.get("heat", 0.0)) > 20.0 and not b.get("tripped", false)


func energy(j: float) -> bool:
	return not b.get("tripped", false) and draw(j)


## The cell its goods leave to: 0 in front, 1 to the right.
func beside(side: int) -> Vector2i:
	return BuildingDB.beyond(cell, b, int(b["rot"]) + side)


func state() -> String:
	return "READY"


## Whether a click clears something that stopped it.
func stopped() -> bool:
	return false


func lines(_out: Array[String]) -> void:
	pass


## A click with something in the hand: "" when it was of use, else why not. null when it is not meant for it.
func serve(_id: String) -> Variant:
	return null


# ---------------------------------------------------------------- what does not need it to run

## What a machine tool cuts: {text, machine}.
static func job_of(recipe: String) -> Dictionary:
	var r: Dictionary = RecipeDB.RECIPES[recipe]
	return {"text": r["text"] if r.has("text") else JobBook.text_of(r["job"]), "machine": JobBook.AT.find_key(r["at"])}


static func room_for(b: Dictionary, id: String) -> bool:
	return int((b.get("feed", {}) as Dictionary).get(id, 0)) < (HOLDS if b["kind"] == "machine_stand" else 2) and (b["kind"] != "machine_stand" or b.has("built") and wants(b).has(id))


static var _wants: Dictionary = {} # text of a machine -> {item: true}, "*" when it takes anything

## What a machine of one's own can do anything with.
static func wants(b: Dictionary) -> Dictionary:
	var text: String = b.get("text", "")
	if not _wants.has(text):
		var out: Dictionary = {}
		for u: Array in CellBench.split("machine", text)["units"]:
			match String(u[1]):
				"machine":
					out.merge(RecipeDB.RECIPES.get(u[2], {}).get("in", {}))
				"lathe", "mill", "printer":
					var c: CncText = CncText.read(u[4], u[1])
					if c.from == "IN":
						out.merge(c.needs())
				"oil", "air":
					for r: Dictionary in FluidText.read(u[4], u[1] == "air")["rows"]:
						if r["k"] == "press" and "IN" in r["more"]:
							out.merge(RecipeDB.RECIPES.get(r["more"][-1], {}).get("in", {}))
						elif "IN" in r.get("more", []):
							out["*"] = true
				"drive":
					if DriveCore.read(u[4]).from == "IN":
						out["*"] = true
				"robot":
					if RobotText.read_robot(u[4]).places.has("IN"):
						out["*"] = true
		if _wants.size() > 60:
			_wants.clear()
		_wants[text] = out
	return _wants[text] if not _wants[text].has("*") else ItemDB.ITEMS


static func contents(b: Dictionary, out: Dictionary) -> void:
	var boxes: Array = [b.get("feed", {})] if not BuildingDB.INFO[b["kind"]].has("fluid") else []
	if b.has("built"):
		out[b["built"]] = int(out.get(b["built"], 0)) + 1
		var w: Dictionary = b.get("works", {})
		boxes.append_array((w.get("store", {}) as Dictionary).values())
		for m: Dictionary in (w.get("machine", {}) as Dictionary).values():
			boxes.append_array([m["in"], m["out"]])
		for d: Dictionary in (w.get("drive", {}) as Dictionary).values():
			for x: Array in d["belt"]:
				boxes.append({x[0]: 1})
		for r: Dictionary in (w.get("robot", {}) as Dictionary).values():
			if r.get("held", "") != "":
				boxes.append({r["held"]: int(r.get("many", 1))})
	for t: String in b.get("bits", {}):
		if float(b["bits"][t]) < 0.05: # a tool that was used is not a new one again
			boxes.append({t: 1})
	var cut: Dictionary = b.get("cnc", {}).get("core", {}).get("s", {})
	if int(cut.get("at", -1)) >= 0 and cut.get("made", "") == "": # what is in its jaws is neither stock nor part
		boxes.append({"misfit_part": 1})
	elif cut.get("made", "") != "":
		boxes.append({cut["made"]: 1})
	for box: Dictionary in boxes:
		for id: String in box:
			if ItemDB.is_item(id):
				out[id] = int(out.get(id, 0)) + int(box[id])


static func write(b: Dictionary, row: Dictionary) -> void:
	for k: String in KEYS + (PackedStringArray(["text"]) if b.has("built") else PackedStringArray()):
		if b.has(k):
			row[k] = b[k].duplicate(true) if b[k] is Dictionary else b[k]


static func read(e: Dictionary, b: Dictionary) -> String:
	if e.get("feed") is Dictionary:
		if Inventory.validate(e["feed"]) != "":
			return "invalid goods before a machine"
		b["feed"] = {}
		for id: String in e["feed"]:
			b["feed"][id] = int(e["feed"][id])
	for k: String in ["cool", "owe"]:
		if e.has(k):
			if not GameSession._number(e[k], 1.0e7) or float(e[k]) < 0.0:
				return "invalid %s" % k
			b[k] = float(e[k])
	if e.has("want"):
		b["want"] = GameSession._int_in(e["want"], -1, 1_000_000)
		if b["want"] == null:
			return "invalid order of a drill"
	if e.has("pumped"):
		b["pumped"] = GameSession._int_in(e["pumped"], 0, 1_000_000_000)
		if b["pumped"] == null:
			return "invalid count of a pump"
	for k: String in ["held_off", "slow_on", "resting"]:
		if e.get(k) == true:
			b[k] = true
	if e.get("bits") is Dictionary:
		b["bits"] = {}
		for t: Variant in e["bits"]:
			if not t is String or not (CncText.TOOLS.has(t) or t == DrillUnit.CROWN) or not GameSession._number(e["bits"][t], 1.0) or float(e["bits"][t]) < 0.0:
				return "invalid tool in a machine"
			b["bits"][t] = float(e["bits"][t])
	if e.get("cnc") is Dictionary and e["cnc"].get("recipe") is String and e["cnc"].get("core") is Dictionary:
		b["cnc"] = (e["cnc"] as Dictionary).duplicate(true)
	if e.has("built"):
		if b["kind"] != "machine_stand" or not e["built"] is String or not ItemDB.is_item(e["built"]) or not e.get("text") is String or not CellBench.faults("machine", e["text"]).is_empty():
			return "invalid machine on a stand"
		b["built"] = String(e["built"])
		b["text"] = String(e["text"])
		if e.get("works") is Dictionary:
			var why: String = CellBench.new("machine", b["text"]).again(e["works"])
			if why != "":
				return "a machine on a stand: " + why
			b["works"] = (e["works"] as Dictionary).duplicate(true)
			for box: Dictionary in (b["works"]["store"] as Dictionary).values() + (b["works"]["machine"] as Dictionary).values().reduce(func(a: Array, m: Dictionary) -> Array: return a + [m["in"], m["out"]], []):
				for id: String in box:
					box[id] = int(box[id])
	return ""
