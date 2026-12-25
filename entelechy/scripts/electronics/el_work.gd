class_name ElWork
extends RefCounted
## What a player does at an electronics workbench, housing or computer, with everything it costs and gives back.
## Every call returns "" or why it was not done, and then nothing has changed. Screens and tests both go through here.

const WIRE: String = "jumper_wire"
const STRIP: int = 17 # screws of a bench, ElExamples.SCREWS


# ---------------------------------------------------------------- items

static func pay(s: GameSession, cost: Dictionary) -> String:
	if s.is_creative():
		return ""
	for id: String in cost:
		if s.inventory.count(id) < int(cost[id]):
			return "You need %s" % ItemDB.cost_text(cost) if cost.size() < 4 else "You need %d more: %s" % [int(cost[id]) - s.inventory.count(id), ItemDB.item_name(id)]
	for id: String in cost:
		s.inventory.remove(id, int(cost[id]))
	return ""


static func give(s: GameSession, items: Dictionary) -> String:
	if s.is_creative() or items.is_empty():
		return ""
	if not s.inventory.fits(items):
		return "No room for %s" % ItemDB.cost_text(items) if items.size() < 4 else "No room in your bag for all of it"
	for id: String in items:
		s.inventory.add(id, int(items[id]))
	return ""


## What a machine holds besides itself. Burnt parts are worth nothing.
static func contents(b: Dictionary, out: Dictionary) -> void:
	if b.has("bread"):
		_add(out, b["bread"]["board"], 1)
		for id: String in on_board(b["bread"]):
			_add(out, id, on_board(b["bread"])[id])
	elif b.has("made"):
		_made(out, b["made"], b.get("live", []))
	for x: Variant in b.get("rack", []):
		if x is Dictionary:
			_made(out, x["made"], x["live"])
	for id: String in b.get("tools", []):
		_add(out, id, 1)
	for id: String in b.get("slots", {}):
		_add(out, id, int(b["slots"][id]))


## A finished board, or, when something on it has burnt out, the bare board and what still works.
static func _made(out: Dictionary, item: String, live: Array) -> void:
	if not live.any(func(p: Dictionary) -> bool: return p.get("burnt", false)):
		_add(out, item, 1)
		return
	_add(out, "bare_" + Designs.id_of(item), 1)
	for p: Dictionary in live:
		_add(out, p["k"], int(not p.get("burnt", false)))


## Puts new parts in place of the burnt ones of a finished board. live: its parts.
static func mend(s: GameSession, live: Array) -> String:
	var need: Dictionary = {}
	for p: Dictionary in live:
		_add(need, p["k"], int(p.get("burnt", false)))
	if need.is_empty():
		return "Nothing on it has burnt out"
	if not s.is_creative() and s.inventory.count("fine_soldering_iron") < 1:
		return "It takes a fine soldering iron"
	var why: String = pay(s, need)
	if why == "":
		for p: Dictionary in live:
			p.erase("burnt")
			p.erase("hot")
		s.dirty = true
	return why


static func _add(out: Dictionary, id: String, n: int) -> void:
	if n > 0:
		out[id] = int(out.get(id, 0)) + n


## Parts that still work and wires of a breadboard: {item: n}.
static func on_board(d: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for p: Dictionary in d["parts"]:
		if not p.get("burnt", false):
			_add(out, p["k"], 1)
	_add(out, WIRE, (d["wires"] as Array).size())
	return out


static func bench(b: Dictionary) -> bool:
	return b["kind"] == "electronics_workbench"


# ---------------------------------------------------------------- the board

static func lay_board(s: GameSession, b: Dictionary, item: String) -> String:
	if b.has("bread") or b.has("made"):
		return "Take the board off first"
	if not Bread.BOARDS.has(item) and Designs.of(item).is_empty():
		return "This is no board"
	var why: String = pay(s, {item: 1})
	if why != "":
		return why
	if Bread.BOARDS.has(item):
		b["bread"] = Bread.fresh(item)
	else:
		b["made"] = item
		b["live"] = ElIo.live_parts(item)
	return ""


## Takes the board with everything on it.
static func take_board(s: GameSession, b: Dictionary) -> String:
	var out: Dictionary = {}
	contents({"bread": b["bread"]} if b.has("bread") else {"made": b["made"], "live": b.get("live", [])} if b.has("made") else {}, out)
	if not b.has("bread") and not b.has("made"):
		return "There is no board"
	var why: String = give(s, out)
	if why == "":
		empty(b)
	return why


static func empty(b: Dictionary) -> void:
	for k: String in ["bread", "made", "live", "core", "rel", "bad"]:
		b.erase(k)


## Takes parts and wires off and leaves the empty breadboard.
static func clear(s: GameSession, b: Dictionary) -> String:
	var why: String = give(s, on_board(b["bread"]))
	if why == "":
		b["bread"] = Bread.fresh(b["bread"]["board"])
		b.erase("core")
	return why


static func mount(s: GameSession, b: Dictionary, part: Dictionary) -> String:
	var why: String = Bread.problem(b["bread"], part, STRIP)
	if why == "":
		why = pay(s, {part["k"]: 1})
	if why == "":
		(b["bread"]["parts"] as Array).append(part)
	return why


static func take(s: GameSession, b: Dictionary, part: int) -> String:
	var p: Dictionary = b["bread"]["parts"][part]
	var why: String = "" if p.get("burnt", false) else give(s, {p["k"]: 1})
	if why == "":
		(b["bread"]["parts"] as Array).remove_at(part)
	return why


## Another place for a part that is on the board already.
static func move(b: Dictionary, part: int, to: Dictionary) -> String:
	var p: Dictionary = b["bread"]["parts"][part]
	var why: String = Bread.problem(b["bread"], p.merged(to, true), STRIP, part)
	if why == "":
		p.merge(to, true)
	return why


static func wire(s: GameSession, b: Dictionary, from: int, to: int, colour: int = 2) -> String:
	var why: String = Bread.wire_problem(b["bread"], from, to, STRIP)
	if why == "":
		why = pay(s, {WIRE: 1})
	if why == "":
		(b["bread"]["wires"] as Array).append([from, to, colour])
	return why


static func unwire(s: GameSession, b: Dictionary, n: int) -> String:
	var why: String = give(s, {WIRE: 1})
	if why == "":
		(b["bread"]["wires"] as Array).remove_at(n)
	return why


## For the drawing: joins two points of the circuit with one wire, wherever there are free holes.
static func join(s: GameSession, b: Dictionary, a: int, c: int) -> String:
	var d: Dictionary = b["bread"]
	var used: Dictionary = Bread.taken(d)
	var ends: PackedInt32Array = []
	var net: Dictionary = Bread.nets(d, STRIP)
	for h: int in [a, c]:
		var at: int = h if h / Bread.WIDE == Bread.STRIP else Bread.free_on(d, used, Bread.metal(d, h))
		if at < 0:
			at = Bread.free_hole(d, net, Bread.node_at(d, net, h), STRIP)
		if at < 0:
			return "Every hole of this point is taken"
		ends.append(at)
	if Bread.node_at(d, net, a) == Bread.node_at(d, net, c) and Bread.node_at(d, net, a) >= 0:
		return "They are joined already"
	return wire(s, b, ends[0], ends[1], 2 + (ends[0] + ends[1]) % 5)


## Builds a whole circuit, as an example or a saved design shows it, out of the bag.
static func build(s: GameSession, b: Dictionary, d: Dictionary) -> String:
	if not b.has("bread"):
		return "Lay a breadboard on the bench first"
	if not (b["bread"]["parts"] as Array).is_empty() or not (b["bread"]["wires"] as Array).is_empty():
		return "There is something on the breadboard: clear it first"
	if Bread.BOARDS[b["bread"]["board"]]["columns"] < Bread.columns(d) or (Bread.BOARDS[d["board"]]["rails"] and not Bread.BOARDS[b["bread"]["board"]]["rails"]):
		return "It needs a %s" % String(Bread.BOARDS[d["board"]]["name"]).to_lower()
	var lay: Dictionary = plan(d)
	var why: String = pay(s, on_board(lay))
	if why != "":
		return why
	lay["board"] = b["bread"]["board"]
	var fits: Dictionary = Bread.read(lay, STRIP)
	b["bread"] = fits if (fits["wires"] as Array).size() == (lay["wires"] as Array).size() else lay
	b.erase("core")
	return ""


## A circuit as a plan: without what its parts have been through.
static func plan(d: Dictionary) -> Dictionary:
	var out: Dictionary = d.duplicate(true)
	for p: Dictionary in out["parts"]:
		for k: String in ["burnt", "hot", "in", "charge", "speed", "cpu", "push"]:
			p.erase(k)
	return out


## What of a circuit is missing in the bag: {item: n}.
static func missing(s: GameSession, d: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if not s.is_creative():
		var need: Dictionary = on_board(plan(d))
		for id: String in need:
			_add(out, id, int(need[id]) - s.inventory.count(id))
	return out


# ---------------------------------------------------------------- instruments, sockets, desoldering

static func add_tool(s: GameSession, b: Dictionary, id: String) -> String:
	if not bench(b) or not EraFourItems.INSTRUMENTS.has(id):
		return "This does not belong here"
	if (b.get("tools", []) as Array).has(id):
		return "There is one on the bench already"
	var why: String = pay(s, {id: 1})
	if why == "":
		(b.get_or_add("tools", []) as Array).append(id)
	return why


static func take_tool(s: GameSession, b: Dictionary, id: String) -> String:
	var why: String = give(s, {id: 1})
	if why == "":
		(b["tools"] as Array).erase(id)
	return why


static func fit(s: GameSession, b: Dictionary, chip: String) -> String:
	var most: int = int(ElComputer.SLOTS.get(chip, 0))
	var in_it: Dictionary = b.get("slots", {})
	if most == 0 or b["kind"] != "computer":
		return "There is no socket for this"
	if int(in_it.get(chip, 0)) >= most:
		return "Its sockets are full"
	var why: String = pay(s, {chip: 1})
	if why == "":
		(b.get_or_add("slots", {}) as Dictionary)[chip] = int(in_it.get(chip, 0)) + 1
	return why


static func pull(s: GameSession, b: Dictionary, chip: String) -> String:
	var why: String = give(s, {chip: 1})
	if why == "":
		b["slots"][chip] = int(b["slots"][chip]) - 1
		if b["slots"][chip] == 0:
			b["slots"].erase(chip)
	return why


## A finished board of the bag back into bare board and components. The solder is lost.
static func desolder(s: GameSession, item: String) -> String:
	var d: Dictionary = Designs.of(item)
	if d.is_empty() or not item.begins_with("board_"):
		return "This is no soldered board"
	if d.get("lost", false):
		return "Its design is missing: nobody knows what is on it"
	if not s.is_creative() and s.inventory.count("desoldering_pump") < 1:
		return "It takes a desoldering pump"
	var back: Dictionary = Pcb.bill(d["pcb"])
	back["bare_" + Designs.id_of(item)] = 1
	if not s.is_creative() and s.inventory.count(item) < 1:
		return "You have none"
	var why: String = give(s, back)
	if why == "" and not s.is_creative():
		s.inventory.remove(item, 1)
	return why


# ---------------------------------------------------------------- proving

## Tries the circuit against a task and counts it once it does what it should.
static func prove(s: GameSession, b: Dictionary, id: String) -> String:
	if not b.has("bread"):
		return "There is no breadboard on the bench"
	var why: String = ElProof.of(id, b["bread"])
	if why == "":
		s.count_stat("bench:" + id, 1)
	return why


## Remembers that the bench had something to complain about, and counts a repair when it no longer has.
static func watch(s: GameSession, b: Dictionary, faults: PackedStringArray, running: bool) -> void:
	if not faults.is_empty():
		b["bad"] = true
	elif running and b.get("bad", false) and not (b.get("bread", {}).get("parts", []) as Array).is_empty():
		b.erase("bad")
		s.count_stat("bench:repair", 1)
