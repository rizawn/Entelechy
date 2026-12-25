class_name Designs
extends RefCounted
## What a player has designed: circuits, boards, chips, programs. Kept with the world, each under an id
## that never changes. A design is paper: making the thing costs what is in it, every time.
##
## session.designs: {id: {kind, name, ...}} with kind one of
##   "circuit"  bread: a breadboard design, for building the same again
##   "board"    pcb: a Pcb design;  ok: its rules were kept when it was released for making
##   "chip"     pins, logic: as in Chips;  gates: how many
##   "program"  text
##   "sheet"    a drawing with its tests and revisions, see SheetDesigns
##   "board" with lost: true stands for a design the file of the world names but does not hold, see find_lost
## A released board or chip has items and recipes of its own as long as this world is open.

const MOST: int = 200
const KINDS: PackedStringArray = ["circuit", "board", "chip", "program", "sheet", "plan"]
const CHIP_GATES: int = 64
const CHIP_PINS: int = 18 # and the two of its supply
## Stages of a board: prefix of its item -> name.
const STEPS: Dictionary = {"etched_": "Patterned board", "drilled_": "Drilled board", "bare_": "Finished board", "placed_": "Board with parts", "soldered_": "Soldered board", "board_": ""}
const MAKERS: Dictionary = {"etched_": "pcb_printer", "drilled_": "pcb_drill", "bare_": "pcb_finisher", "placed_": "component_placer", "soldered_": "reflow_oven", "board_": "board_tester"}

## A board out of the book that every world has, so that the board machines have something to make from the first day.
const PRACTICE: String = "d0"

static var _named: RegEx = RegEx.create_from_string("^(etched|drilled|bare|placed|soldered|board|make)_(d[1-9]\\d{0,5})$")
static var _practice: Dictionary = {}
static var _open: Dictionary = {} # the designs whose items are registered now


static func title(item: String) -> String:
	var d: Dictionary = _open.get(id_of(item), {})
	return String(d.get("name", "Unknown design"))


## "board_d7" -> "d7"
static func id_of(item: String) -> String:
	return item.get_slice("_", item.get_slice_count("_") - 1)


## The item whose model and picture an item of the player's own shares, itself for any other.
static func looks_like(item: String) -> String:
	if not _open.has(id_of(item)):
		return item
	match item.trim_suffix(id_of(item)):
		"chip_":
			return "ic_package"
		"etched_", "drilled_", "bare_":
			return "copper_clad_board"
		"placed_", "soldered_", "board_":
			return "motherboard"
		"part_":
			return "machine_plate"
		"machine_":
			return "machine_stand"
	return item


## A drawn circuit of the open world, {} when there is none under this id.
static func sheet_design(id: String) -> Dictionary:
	var d: Dictionary = _open.get(id, {})
	return d if d.get("kind", "") == "sheet" else {}


## A revision of it that was tested and closed, {} when it is missing.
static func revision(id: String, n: int) -> Dictionary:
	for r: Dictionary in sheet_design(id).get("revs", []):
		if r["n"] == n:
			return r
	return {}


## The design a finished board or its item belongs to, {} when it is none.
static func of(item: String) -> Dictionary:
	return _open.get(id_of(item), {}) if item.contains("_d") else {}


## Counts what goals ask for when boards or their blanks were made, by hand or by machine.
static func counted(s: GameSession, item: String, n: int) -> void:
	if EraFiveItems.BLANKS.has(item):
		s.count_stat("new_blanks", n)
	elif item.begins_with("board_") and of(item).has("from"):
		s.count_stat("made_drawn", n)


# ---------------------------------------------------------------- the library

## Adds a design and returns its id, "" when the library is full.
static func add(s: GameSession, d: Dictionary) -> String:
	if s.designs.size() >= MOST:
		return ""
	var n: int = 1
	for id: String in s.designs:
		n = maxi(n, id.substr(1).to_int() + 1)
	var id: String = "d%d" % n
	s.designs[id] = d
	s.dirty = true
	if d["kind"] != "board":
		s.count_stat("design:" + String(d["kind"]), 1)
	_register(id, d)
	return id


## Opens a board for making: every rule is kept. Its copper does not change any more.
static func release(s: GameSession, id: String) -> bool:
	if s.designs[id]["kind"] != "board" or s.designs[id].get("ok", false) or not Pcb.check(s.designs[id]["pcb"]).is_empty():
		return false
	s.designs[id]["ok"] = true
	s.count_stat("design:board", 1)
	s.dirty = true
	_register(id, s.designs[id])
	return true


static func rename(s: GameSession, id: String, name: String) -> void:
	s.designs[id]["name"] = clean(name)
	s.dirty = true
	_register(id, s.designs[id])


static func clean(name: String) -> String:
	var t: String = name
	for c: String in ["[", "]", "\n", "\t"]:
		t = t.replace(c, " ")
	t = t.strip_edges().left(32).strip_edges()
	return t if t != "" else "Design"


## Whether anything in the world is made after it; such a design stays.
static func in_use(s: GameSession, id: String) -> bool:
	var tail: String = "_" + id
	var has: Callable = func(k: Variant) -> bool: return k is String and (k as String).ends_with(tail)
	for slot: Variant in s.inventory.slots:
		if slot is Dictionary and slot.values().any(has) or slot is Array and slot.any(has):
			return true
	for b: Dictionary in s.buildings.values():
		if b.get("items") is Dictionary and b["items"].keys().any(has) or b.get("items") is Array and b["items"].any(func(x: Array) -> bool: return has.call(x[0])):
			return true
		if (b.get("rack", []) as Array).any(func(x: Variant) -> bool: return x is Dictionary and (has.call(x["made"]))):
			return true
		if ["bins", "feed", "works", "in"].any(func(k: String) -> bool: return b.has(k) and str(b[k]).contains(tail + "\"")):
			return true
		if has.call(b.get("built")) or has.call(b.get("held")) or has.call(b.get("filter")) or has.call(b.get("made")):
			return true
		if b.has("bread") and (b["bread"].get("parts", []) as Array).any(func(p: Dictionary) -> bool: return has.call(p["k"])):
			return true
	for e: Dictionary in s.crushers.values():
		if has.call(e["recipe"]) or (e.get("queue", []) as Array).any(func(x: Array) -> bool: return has.call(x[0])) or e["in"].keys().any(has) or e["out"].keys().any(has):
			return true
	for t: Variant in s.trains + s.vehicles:
		if str(t).contains(tail + "\""):
			return true
	if s.designs[id]["kind"] == "sheet":
		return not SheetDesigns.users(s, id).is_empty()
	var parts: Callable = func(all: Array) -> bool: return all.any(func(p: Dictionary) -> bool: return has.call(p["k"]))
	return s.designs.values().any(func(d: Dictionary) -> bool: return d["kind"] == "board" and parts.call(d["pcb"]["parts"]) or d["kind"] == "sheet" and (parts.call(d["sheet"]["parts"]) or (d["revs"] as Array).any(func(r: Dictionary) -> bool: return parts.call(r["sheet"]["parts"]))))


static func remove(s: GameSession, id: String) -> bool:
	if in_use(s, id):
		return false
	_unregister(id)
	s.designs.erase(id)
	s.dirty = true
	return true


# ---------------------------------------------------------------- a chip of one's own

## A chip from a breadboard of logic chips: {kind, name, pins, logic, gates}, or {why}.
static func chip_from(bread: Dictionary, name: String) -> Dictionary:
	var n: Dictionary = Bread.nets(bread, ElExamples.SCREWS.size())
	var plus: int = n["strip"][0]
	var minus: int = n["strip"][1]
	var rows: PackedStringArray = []
	var driven: Dictionary = {}
	var listens: Dictionary = {}
	var word: Callable = func(node: int) -> String: return "one" if node == plus else "nil" if node == minus else "n%d" % node
	for i in (bread["parts"] as Array).size():
		var kind: String = bread["parts"][i]["k"]
		var e: Dictionary = ElParts.of(kind)
		if e["as"] in ["led", "leds", "r"]:
			continue # lamps and what holds back their current stay on the breadboard
		var s: Dictionary = Chips.spec(e["chip"]) if e["as"] == "chip" else {}
		if s.is_empty() or s["clock"] >= 0 or s["inner"] > 0 or s["ohm"] != 50.0 or kind in ["microcontroller", "pulse_button", "serial_interface", "character_display", "binary_display", "ic_adc", "ic_timer"]:
			return {"why": "%s cannot go into a chip: only gates and memories can" % e["name"]}
		var pin: Dictionary = {}
		for k in (e["pins"] as Array).size():
			pin[e["pins"][k]] = n["pins"][i][k]
		if pin["VCC"] != plus or pin["GND"] != minus:
			return {"why": "%s %d is not fed from + and -" % [e["name"], i + 1]}
		var wire: Dictionary = {}
		for w: int in (s["names"] as Array).size():
			var own: String = String(s["names"][w]).trim_suffix("<")
			wire[w] = word.call(pin[own]) if pin.has(own) else "i%d.%s" % [i, own]
		for g: Array in s["gates"]:
			var out: String = wire[g[2]]
			if out in ["one", "nil"]:
				return {"why": "An output of %s %d stands on the supply" % [e["name"], i + 1]}
			if driven.has(out) and not (g[0] == Chips.GATES.find("TRI") and driven[out]):
				return {"why": "Two outputs drive one line"}
			driven[out] = g[0] == Chips.GATES.find("TRI")
			for w: int in g[1]:
				listens[wire[w]] = true
			rows.append("%s=%s(%s)" % [out, Chips.GATES[g[0]], ",".join((g[1] as Array).map(func(w: int) -> String: return wire[w]))])
	if rows.is_empty():
		return {"why": "There is no gate on this breadboard"}
	var pins: PackedStringArray = []
	var renamed: Dictionary = {}
	for i in range(2, EDGE):
		var net: String = word.call(n["strip"][i])
		if net in ["one", "nil"] or not (driven.has(net) or listens.has(net)):
			continue
		if not renamed.has(net):
			renamed[net] = "P%d" % (i - 1)
			pins.append(renamed[net])
	if pins.is_empty():
		return {"why": "Nothing leads to the signal screws: they become its pins"}
	if pins.size() > CHIP_PINS:
		return {"why": "No more than %d signal pins" % CHIP_PINS}
	var kept: PackedStringArray = _reached(rows, renamed) # gates that nothing outside can notice are left out
	if kept.size() > CHIP_GATES:
		return {"why": "%d gates are too many: %d fit on a die" % [kept.size(), CHIP_GATES]}
	for net: String in listens:
		if not driven.has(net) and not renamed.has(net) and not net in ["one", "nil"] and "\n".join(kept).contains(net):
			return {"why": "An input inside floats"}
	var text: String = " ".join(kept)
	var words: RegEx = RegEx.create_from_string("[\\w.]+")
	var out: String = ""
	var from: int = 0
	for m: RegExMatch in words.search_all(text):
		out += text.substr(from, m.get_start() - from) + String(renamed.get(m.get_string(), m.get_string()))
		from = m.get_end()
	out += text.substr(from) + (" one=ONE()" if listens.has("one") else "") + (" nil=ZERO()" if listens.has("nil") else "")
	while pins.size() % 2 == 1:
		pins.append("NC")
	var half: int = pins.size() / 2
	return {"kind": "chip", "name": clean(name), "pins": " ".join(pins.slice(0, half)) + " GND " + " ".join(pins.slice(half)) + " VCC", "logic": out, "gates": kept.size()}


const EDGE: int = ElExamples.HOUSING


static func _reached(rows: PackedStringArray, pins: Dictionary) -> PackedStringArray:
	var need: Dictionary = pins.duplicate()
	var keep: Dictionary = {}
	var more: bool = true
	while more:
		more = false
		for i in rows.size():
			if keep.has(i) or not need.has(rows[i].get_slice("=", 0)):
				continue
			keep[i] = true
			more = true
			for w: String in rows[i].get_slice("(", 1).trim_suffix(")").split(",", false):
				need[w] = true
	var out: PackedStringArray = []
	for i in rows.size():
		if keep.has(i):
			out.append(rows[i])
	return out


# ---------------------------------------------------------------- items and recipes

## Registers what belongs to this world and forgets what belonged to the last one.
## A world that names boards whose design it does not hold (a file that was damaged or edited) keeps them: they stand
## as boards of a missing design, do nothing, and work again when the design is read in. what: any part of a save.
static func find_lost(s: GameSession, what: Variant) -> void:
	if what is Dictionary:
		for k: Variant in what:
			_look(s, k)
			find_lost(s, what[k])
	elif what is Array:
		for x: Variant in what:
			find_lost(s, x)
	else:
		_look(s, what)


static func _look(s: GameSession, x: Variant) -> void:
	if not x is String or (x as String).length() > 24 or not (x as String).contains("_d") or s.designs.size() >= MOST:
		return
	var m: RegExMatch = _named.search(x)
	if m == null or s.designs.has(m.get_string(2)):
		return
	var id: String = m.get_string(2)
	s.designs[id] = {"kind": "board", "name": "Missing design %s" % id, "ok": false, "lost": true, "pcb": {"parts": [], "nets": [], "w": Pcb.SIZES[0][0], "h": Pcb.SIZES[0][1], "layers": 1, "place": [], "tracks": [], "vias": []}}
	_register(id, s.designs[id])


## Designs that boards of this world were made after and that are not here.
static func lost(s: GameSession) -> Array:
	return s.designs.keys().filter(func(id: String) -> bool: return s.designs[id].get("lost", false))


static func open(s: GameSession) -> void:
	for id: String in _open.keys():
		_unregister(id)
	if _practice.is_empty():
		_practice = {"kind": "board", "name": "Practice board", "ok": true, "pcb": Pcb.from_bread(ElExamples.lay("led"))}
		Pcb.make_all(_practice["pcb"])
	_register(PRACTICE, _practice)
	for id: String in s.designs:
		_register(id, s.designs[id])


## Reading any file registers the designs of that file. Whoever only looked into one gives the open world its own back.
static func hold(s: GameSession) -> void:
	if _open.size() != s.designs.size() + 1 or not s.designs.keys().all(func(id: String) -> bool: return is_same(_open.get(id), s.designs[id])):
		open(s)


static func _unregister(id: String) -> void:
	_open.erase(id)
	for prefix: String in STEPS.keys() + ["chip_"]:
		ItemDB.ITEMS.erase(prefix + id)
		RecipeDB.RECIPES.erase(prefix + id)
	for prefix: String in ["part_", "machine_"]:
		ItemDB.ITEMS.erase(prefix + id)
		RecipeDB.RECIPES.erase(prefix + id)
	RecipeDB.RECIPES.erase("by_hand_" + id)
	RecipeDB.RECIPES.erase("make_" + id)
	RecipeDB.RECIPES.erase("etch_by_hand_" + id)
	Chips.forget("chip_" + id)
	ElParts.forget("chip_" + id)
	RecipeDB.changed()


static func _register(id: String, d: Dictionary) -> void:
	_open[id] = d
	if d["kind"] == "chip":
		Chips.own("chip_" + id, d)
		ElParts.forget("chip_" + id)
		ItemDB.ITEMS["chip_" + id] = {"name": d["name"], "group": "component", "desc": "A chip of your own: %d gates, %d pins." % [d["gates"], Chips.pins_of("chip_" + id).size()]}
		RecipeDB.RECIPES["chip_" + id] = {"in": {"mounted_logic_die": ceili(int(d["gates"]) / 32.0), "ic_package": 1}, "out": {"chip_" + id: 1}, "at": "packaging_press", "load": 14.0, "work": 2, "own": true}
	elif d["kind"] == "plan":
		_plan(id, d)
	elif d.get("lost", false):
		var step: String = ""
		for prefix: String in STEPS:
			ItemDB.ITEMS[prefix + id] = {"name": "%s: %s" % [STEPS[prefix] if prefix != "board_" else "Board", d["name"]], "group": "component" if prefix == "board_" else "part", "desc": "Nobody knows what is on it: its design is missing. Read in the file it was written to, and it works again."}
			RecipeDB.RECIPES[prefix + id] = {"in": {"copper_clad_board": 1} if step == "" else {step + id: 1}, "out": {prefix + id: 1}, "at": MAKERS[prefix], "load": 8.0, "work": 2, "own": true, "lost": true}
			step = prefix
		RecipeDB.RECIPES["make_" + id] = {"in": {"copper_clad_board": 1}, "out": {"board_" + id: 1}, "at": "industrial_electronics_assembler", "load": 60.0, "work": 3, "own": true, "lost": true}
	elif d["kind"] == "board" and d.get("ok", false):
		var size: int = maxi(1, ceili(Pcb.area(d["pcb"]) / 30.0))
		for prefix: String in STEPS:
			ItemDB.ITEMS[prefix + id] = {"name": d["name"] if prefix == "board_" else "%s: %s" % [STEPS[prefix], d["name"]], "group": "component" if prefix == "board_" else "part",
				"desc": ("A lamp, a resistor and copper between them: the first board of every workshop. A housing makes it glow." if id == PRACTICE else "A tested circuit board of your own. Put it into an electronics housing.") if prefix == "board_" else "On its way to becoming \"%s\"." % d["name"]}
		var parts: Dictionary = Pcb.bill(d["pcb"])
		var r: Dictionary = RecipeDB.RECIPES
		var stuff: Dictionary = Pcb.stuff_of(d["pcb"])
		var works: Dictionary = {stuff["blank"]: size, "etch_resist": 1, stuff["coat"]: 1, "solder_paste": 1 + (d["pcb"]["parts"] as Array).size() / 25}
		r["make_" + id] = {"in": works.merged(parts), "out": {"board_" + id: 1}, "at": "industrial_electronics_assembler", "load": 60.0, "work": 3 + (d["pcb"]["parts"] as Array).size() / 12, "own": true}
		r["etched_" + id] = {"in": {stuff["blank"]: size, "etch_resist": 1}, "out": {"etched_" + id: 1}, "at": "pcb_printer", "load": 8.0, "work": 2, "own": true}
		r["drilled_" + id] = {"in": {"etched_" + id: 1}, "out": {"drilled_" + id: 1}, "at": "pcb_drill", "load": 10.0, "work": 2, "own": true}
		r["bare_" + id] = {"in": {"drilled_" + id: 1, stuff["coat"]: 1}, "out": {"bare_" + id: 1}, "at": "pcb_finisher", "heat": 30000.0, "own": true}
		r["placed_" + id] = {"in": {"bare_" + id: 1, "solder_paste": 1}.merged(parts), "out": {"placed_" + id: 1}, "at": "component_placer", "load": 8.0, "work": 2, "own": true}
		r["soldered_" + id] = {"in": {"placed_" + id: 1}, "out": {"soldered_" + id: 1}, "at": "reflow_oven", "heat": 40000.0, "own": true}
		r["board_" + id] = {"in": {"soldered_" + id: 1}, "out": {"board_" + id: 1}, "at": "board_tester", "load": 4.0, "own": true}
		r["etch_by_hand_" + id] = {"in": {stuff["blank"]: size, "etch_resist": 2, stuff["coat"]: 1}, "out": {"bare_" + id: 1}, "at": "electronics_workbench", "needs": "hand_drill", "own": true}
		r["by_hand_" + id] = {"in": {"bare_" + id: 1, "solder_wire": 1 + (d["pcb"]["parts"] as Array).size() / 8, "flux": 1}.merged(parts), "out": {"board_" + id: 1}, "at": "electronics_workbench", "needs": "fine_soldering_iron", "own": true}
	RecipeDB.changed()


## What a closed job makes on a machine tool, and the machine that a closed plan becomes at the assembly bench.
static func _plan(id: String, d: Dictionary) -> void:
	var rev: Dictionary = Plans.last(d)
	if rev.is_empty() or not d["sort"] in ["job", "machine"] or not CellBench.faults(d["sort"], rev["text"]).is_empty():
		return
	if d["sort"] == "machine":
		ItemDB.ITEMS["machine_" + id] = {"name": "Machine: %s" % d["name"], "group": "part", "desc": "A machine of your own. Put it on a machine stand."}
		RecipeDB.RECIPES["machine_" + id] = {"in": MachineBill.of(rev["text"]), "out": {"machine_" + id: 1}, "at": "machine_bench", "load": 60.0, "work": 4, "own": true}
		return
	for u: Array in CellBench.split("job", rev["text"])["units"]:
		if JobBook.AT.has(u[1]):
			var c: CncText = CncText.read(u[4], u[1])
			var item: String = JobBook.item_of(c)
			if item == "part":
				item = "part_" + id
				ItemDB.ITEMS[item] = {"name": "Part: %s" % d["name"], "group": "part", "desc": "A part of your own: %s of %s." % [c.part["kind"], c.stock["of"]]}
			RecipeDB.RECIPES["part_" + id] = {"in": c.needs(), "out": {item: 1}, "at": JobBook.AT[u[1]], "text": u[4], "own": true}
			return


# ---------------------------------------------------------------- save

static func write(s: GameSession) -> Dictionary:
	return s.designs.duplicate(true)


## Reads the library before anything that may name its items. What makes no sense is an error: buildings may refer to it.
static func read(v: Variant, s: GameSession) -> String:
	if v == null:
		open(s)
		return ""
	if not v is Dictionary or v.size() > MOST:
		return "designs is not a list of designs"
	var ids: Array = v.keys()
	ids.sort_custom(func(a: Variant, b: Variant) -> bool: return str(v[a].get("kind", "") if v[a] is Dictionary else "") == "chip" and str(v[b].get("kind", "") if v[b] is Dictionary else "") != "chip")
	s.designs = {}
	open(s) # chips come first: boards may use them
	for id: Variant in ids:
		var raw: Variant = v[id]
		if not id is String or not RegEx.create_from_string("^d[1-9]\\d{0,5}$").search(id) or not raw is Dictionary or not KINDS.has(raw.get("kind", "")) or not raw.get("name") is String:
			return "invalid design"
		var d: Dictionary = {"kind": raw["kind"], "name": clean(raw["name"])}
		match d["kind"]:
			"circuit":
				d["bread"] = Bread.read(raw.get("bread"), ElExamples.SCREWS.size())
				if d["bread"].is_empty():
					return "invalid circuit in a design"
			"board":
				d["pcb"] = Pcb.read(raw.get("pcb"))
				d["ok"] = raw.get("ok") == true and raw.get("lost") != true
				if raw.get("lost") == true:
					d["lost"] = true
				if d["pcb"].is_empty():
					return "invalid board in a design"
				if raw.get("from") is String and Modules.sound(raw["from"]) and raw.get("fp") is String:
					d.merge({"from": raw["from"], "rev": clampi(Sheet._int(raw.get("rev")), 0, 9999), "fp": String(raw["fp"]).left(64)})
			"chip":
				if not raw.get("pins") is String or not raw.get("logic") is String or not Chips.sound(raw["pins"], raw["logic"], CHIP_GATES + 2, CHIP_PINS + 4):
					return "invalid chip in a design"
				d.merge({"pins": raw["pins"], "logic": raw["logic"], "gates": String(raw["logic"]).split(" ", false).size()})
			"program":
				if not raw.get("text") is String or String(raw["text"]).length() > Assembler.TEXT_MAX:
					return "invalid program in a design"
				d["text"] = raw["text"]
			"plan":
				d = Plans.read(raw)
				if d.is_empty():
					return "invalid plan"
			"sheet":
				d = SheetDesigns.read(raw)
				if d.is_empty():
					return "invalid drawing in a design"
		s.designs[id] = d
		_register(id, d)
	SheetDesigns.settle(s.designs)
	return ""
