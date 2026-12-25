class_name CircuitUse
extends RefCounted
## What a click does with current: choose the post a cable ends on, switch, press, set and mend, take a
## cable off, measure, and give an older machine a motor of its own.

const HOLD: float = 0.4 # seconds a push button stays down after a click

var i: Interaction = null
var way: int = 0 # posts chosen on the machine in sight
var _way_for: Array = [] # [cell, cable] it was chosen for


func _init(interaction: Interaction) -> void:
	i = interaction


## What a click means here, "" when it is not about current.
func means(cell: Vector2i, b: Dictionary, id: String) -> String:
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	if id in ["motor_kit", "heavy_motor_kit"]:
		return "kit" if electric_of(b["kind"]) != "" else ""
	if not info.has("wire"):
		return ""
	if id == "pliers" and not ends(cell).is_empty():
		return "cut"
	if id in ["multimeter", "digital_multimeter"]:
		return "test"
	var el: Dictionary = EraThree.el_of(b["kind"])
	if b.get("tripped", false) and not (EraThree.OLD.has(b["kind"]) and el.has("amps")):
		return "reset" if el.has("amps") else "mend"
	if info.has("board"):
		return "board"
	if BuildingDB.group(b["kind"]) == "Electronics" and ElText.tool(cell, b, id) != "":
		return ElText.tool(cell, b, id)
	match el.get("drive", ""):
		"hand":
			return "switch"
		"push":
			return "push"
	if info.get("shows", "") == "wave":
		return "wave"
	if info.get("shows", "") == "kJ":
		return "zero"
	return "set" if CircuitText.settings(b["kind"]) > 0 else ""


func prompt(cell: Vector2i, b: Dictionary, what: String) -> String:
	var name_: String = BuildingDB.display_name(b["kind"]).to_lower()
	match what:
		"kit":
			return "[LMB] Give it a motor of its own: %s" % BuildingDB.display_name(electric_of(b["kind"])).to_lower()
		"cut":
			var e: Array = ends(cell)[-1]
			return "[LMB] Take off the %s to the %s" % [ItemDB.item_name(e[1]["item"]).to_lower(), BuildingDB.display_name(i.session.buildings[e[2]]["kind"]).to_lower()]
		"test":
			return measure(cell)
		"reset":
			return "[LMB] Set the %s again%s" % [name_, _price(b["kind"])]
		"mend":
			return "[LMB] Mend the %s%s" % [name_, _price(b["kind"])]
		"board":
			return "[LMB] Work on the board"
		"lab":
			return "[LMB] %s   [T] switch it %s" % [ElText.does(b), "off" if b.get("on", true) else "on"] if b["kind"] == "computer" else "[LMB] %s" % ElText.does(b)
		"probe":
			return ElText.probe(i.sim.plant, cell)
		"lens":
			return "[LMB] Look at the board through the lens"
		"desolder":
			return "[LMB] Take the board out and apart"
		"switch":
			return "[LMB] Switch the %s %s%s" % [name_, "off" if _is_on(b) else "on", "   [T] set (%s)" % CircuitText.setting(b["kind"], b) if CircuitText.settings(b["kind"]) > 0 else ""]
		"push":
			return "[LMB] Press"
		"zero":
			return "[LMB] Set its counter to zero"
		"wave":
			return "[LMB] Look at the screen"
		"set":
			return "[LMB] Set it   (now %s)" % CircuitText.setting(b["kind"], b)
	return ""


## Does it. Returns the sound of it, "" for none.
func operate(cell: Vector2i, b: Dictionary, what: String) -> String:
	match what:
		"kit":
			return _convert(cell, b)
		"cut":
			return "operate" if take_off(ends(cell)[-1]) else ""
		"test":
			i._toast(measure(cell), 0)
			return ""
		"reset", "mend":
			var need: String = _mend_item(b["kind"])
			if need != "" and not i.session.is_creative():
				if i.session.inventory.count(need) < 1:
					i._toast("It takes one %s" % ItemDB.item_name(need).to_lower(), 2)
					return ""
				i.session.inventory.remove(need, 1)
			b.erase("hot")
			i.build.configure(cell, "tripped", null)
			if what == "reset":
				i.session.count_stat("breaker_reset", 1)
				i._toast("Set again. If it opens once more, the fault is still there.", 0)
			else:
				i._toast("As good as new", 1)
		"board", "wave", "lab":
			i.board_opened.emit(cell)
			return ""
		"probe", "lens":
			i._toast(ElText.probe(i.sim.plant, cell) if what == "probe" else ElText.lens(i.sim.plant, cell), 0)
			return ""
		"desolder":
			var why: String = ElText.desolder(i.session, b)
			if why != "":
				i._toast(why, 2)
				return ""
			i.build.configure(cell, "made", null)
			i._toast("Its components are back in your bag", 1)
		"switch":
			i.build.configure(cell, "on", not _is_on(b))
			i._toast("%s: %s" % [BuildingDB.display_name(b["kind"]), "on" if _is_on(b) else "off"], 0)
		"push":
			b["push"] = HOLD
		"zero":
			b.erase("sum")
		"set":
			next_setting(cell)
	return "operate"


static func _is_on(b: Dictionary) -> bool:
	return b.get("on", EraThree.el_of(b["kind"]).get("rest", false))


func next_setting(cell: Vector2i) -> bool:
	var b: Dictionary = i.session.buildings[cell]
	if b["kind"] == "computer":
		i.build.configure(cell, "on", not b.get("on", true))
		i._toast("Computer: %s" % ("on" if b.get("on", true) else "off"), 0)
		return true
	var n: int = CircuitText.settings(b["kind"])
	if n == 0:
		return false
	i.build.configure(cell, "set", (int(b.get("set", 0)) + 1) % n)
	i._toast("Set to %s" % CircuitText.setting(b["kind"], b), 0)
	return true


## What mending costs, "" for a breaker that only wants its lever moved.
static func _mend_item(kind: String) -> String:
	var el: Dictionary = EraThree.el_of(kind)
	if BuildingDB.INFO[kind].has("mends"):
		return BuildingDB.INFO[kind]["mends"]
	return "" if el.has("amps") else "copper_wire" if el["type"] in ["load", "draw"] else "coil"


static func _price(kind: String) -> String:
	var need: String = _mend_item(kind)
	return "   (takes one %s)" % ItemDB.item_name(need).to_lower() if need != "" else ""


# ---------------------------------------------------------------- a motor for an older machine

static func electric_of(kind: String) -> String:
	for id: String in EraThree.ELECTRIFIED:
		if EraThree.ELECTRIFIED[id][0] == kind:
			return id
	return ""


func _convert(cell: Vector2i, b: Dictionary) -> String:
	var to: String = electric_of(b["kind"])
	var kit: String = EraThreeItems.kit_for(to)
	if i.held() != kit:
		i._toast("This one takes a %s" % ItemDB.item_name(kit).to_lower(), 2)
		return ""
	if not Quests.unlocked(i.session, to):
		i._toast("%s comes later" % BuildingDB.display_name(to), 2)
		return ""
	if not i.session.is_creative():
		i.session.inventory.remove(kit, 1)
	i.build.replace(to, cell)
	i.session.count_stat("placed:" + to, 1)
	i._toast("%s now. Tie a cable to it." % BuildingDB.display_name(to), 1)
	return "place"


# ---------------------------------------------------------------- posts and cables

## Every cable that ends here: [owner, link, the machine at its other end].
func ends(cell: Vector2i) -> Array:
	var out: Array = []
	for c: Vector2i in i.session.buildings:
		for l: Dictionary in i.session.buildings[c].get("links", []):
			if EraThree.CABLES.has(l["item"]) and (c == cell or l["to"] == cell):
				out.append([c, l, l["to"] if c == cell else c])
	return out


## Cables and hoses that have ends to choose from.
static func has_ways(item: String) -> bool:
	return EraThree.CABLES.has(item) or FluidNet.HOSES.has(item)


static func ways_on(kind: String, item: String) -> Array:
	return FluidNet.ways(kind) if FluidNet.HOSES.has(item) else EraThree.ways_of(kind, EraThree.CABLES[item]["cores"])


## The posts a cable in the hand would be tied to: chosen with [T], else the first free ones.
func way_on(cell: Vector2i, item: String) -> int:
	if _way_for != [cell, item]:
		_way_for = [cell, item]
		way = _free(cell, item)
	return way


func next_way(cell: Vector2i, item: String) -> void:
	way = (way_on(cell, item) + 1) % ways_on(i.session.buildings[cell]["kind"], item).size()


func forget() -> void:
	_way_for = []


func _free(cell: Vector2i, item: String) -> int:
	var kind: String = i.session.buildings[cell]["kind"]
	if FluidNet.HOSES.has(item):
		var taken: Dictionary = {}
		for c: Vector2i in i.session.buildings:
			for l: Dictionary in i.session.buildings[c].get("links", []):
				if FluidNet.HOSES.has(l["item"]) and (c == cell or l["to"] == cell):
					taken[int(l.get("a" if c == cell else "b", 0))] = true
		for n in FluidNet.ports(kind).size():
			if not taken.has(n):
				return n
		return 0
	var el: Dictionary = EraThree.el_of(kind)
	if el["type"] == "joint" and (el["posts"] as Array).size() <= 3:
		return 0 # all cables of a pole lie on the same bars
	var used: Dictionary = {}
	for e: Array in ends(cell):
		for p: int in EraThree.posts_of(kind, int(e[1].get("a" if e[0] == cell else "b", 0)), EraThree.CABLES[e[1]["item"]]["cores"]):
			used[p] = true
	var ways: Array = EraThree.ways_of(kind, EraThree.CABLES[item]["cores"])
	for n in ways.size():
		if not (ways[n][1] as Array).any(func(p: int) -> bool: return used.has(p)):
			return n
	return 0


func way_text(cell: Vector2i, item: String) -> String:
	var ways: Array = ways_on(i.session.buildings[cell]["kind"], item)
	return " to %s%s" % [ways[way_on(cell, item)][0], "   [T] other posts" if ways.size() > 1 else ""] + (advice(cell, item) if Settings.electrical_help and EraThree.CABLES.has(item) else "")


## Whether this cable stands what is written on the rating plate, and which one would.
func advice(cell: Vector2i, item: String) -> String:
	var need: Vector2 = CircuitText.plate(i.session.buildings[cell]["kind"])
	var cable: Dictionary = EraThree.CABLES[item]
	if need == Vector2.ZERO or way > 0 or cable["cores"] == 1 or (need.x <= cable["volts"] and need.y <= cable["amps"]):
		return ""
	var fit: Array = EraThree.CABLES.keys().filter(func(k: String) -> bool: return EraThree.CABLES[k]["cores"] == cable["cores"] and EraThree.CABLES[k]["volts"] >= need.x and EraThree.CABLES[k]["amps"] >= need.y)
	return "\nToo weak for %.0f V and %.0f A%s" % [need.x, need.y, ". Take %s" % ItemDB.item_name(fit[0]).to_lower() if not fit.is_empty() else ""]


## Takes one cable off. Its pieces come back unless it is burnt.
func take_off(e: Array) -> bool:
	var l: Dictionary = e[1]
	if not l.get("burnt", false) and not i.plant._give({l["item"]: int(l["n"])}):
		return false
	var rest: Array = (i.session.buildings[e[0]]["links"] as Array).filter(func(x: Dictionary) -> bool: return not is_same(x, l))
	i.build.configure(e[0], "links", rest if not rest.is_empty() else null)
	i._toast("The burnt cable is gone" if l.get("burnt", false) else "Taken off", 0)
	return true


## What the test meter shows.
func measure(cell: Vector2i) -> String:
	var kind: String = i.session.buildings[cell]["kind"]
	var c: Circuits = i.sim.plant.current
	var p: CircuitNet.Part = c.by_cell.get(cell)
	if p == null:
		return "Test meter: no cable ends here"
	var out: PackedStringArray = []
	for w: Array in EraThree.ways_of(kind, 2):
		if (w[1] as Array).size() == 2:
			out.append("%s %.0f V" % [w[0], c.between(p, w[1][0], w[1][1])])
	out.append("%.2f A" % p.amps)
	if ends(cell).any(func(e: Array) -> bool: return e[1].get("burnt", false)):
		out.append("a cable here is burnt")
	return "Test meter: %s" % ", ".join(out)
