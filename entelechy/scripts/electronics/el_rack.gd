class_name ElRack
extends RefCounted
## Finished boards side by side on one backplane. Plus, minus and lines 1 to 12 run past all of them. Each screw of a
## board is led to one line: at first that of its own number, else the one that was chosen, or none. Everything in the
## rack is one circuit, so two outputs on one line fight each other here as they would on copper.
##
## building: rack: [{made: item of a finished board, live: its parts, to: the line of each screw, 0 for none} or null, ...]

const LINES: int = 12


## Parts, nodes of their pins and of the backplane, as ElHouse.layout gives them; {} for an empty rack.
static func layout(rack: Array) -> Dictionary:
	var up: Array = range(ElExamples.HOUSING) # which node each one was joined to; the backplane first
	var top: Callable = func(n: int) -> int:
		var at: int = n
		while up[at] != at:
			at = up[at]
		return at
	var out: Dictionary = {"parts": [], "pins": [], "cool": PackedFloat32Array(), "of": PackedInt32Array()}
	for k in rack.size():
		if rack[k] == null:
			continue
		var d: Dictionary = Designs.of(rack[k]["made"])
		if d.is_empty():
			continue
		var n: Dictionary = Pcb.nodes(d["pcb"])
		var first: int = up.size()
		up.append_array(range(first, first + int(n["count"])))
		for i in ElExamples.HOUSING:
			var line: int = i if i < 2 else int(rack[k]["to"][i - 2]) + 1
			if i < 2 or line > 1:
				var a: int = top.call(first + int(n["strip"][i]))
				var b: int = top.call(line)
				up[maxi(a, b)] = mini(a, b)
		for i in (rack[k]["live"] as Array).size():
			out["parts"].append(rack[k]["live"][i])
			out["pins"].append(Array(n["pins"][i]).map(func(x: int) -> int: return first + x))
			out["cool"].append(Pcb.stuff_of(d["pcb"])["cool"])
			out["of"].append(k)
	if (out["parts"] as Array).is_empty():
		return {}
	var number: Dictionary = {}
	var strip: PackedInt32Array = []
	for i in ElExamples.HOUSING:
		strip.append(number.get_or_add(top.call(i), number.size()))
	for i in (out["pins"] as Array).size():
		var on: PackedInt32Array = []
		for x: int in out["pins"][i]:
			on.append(number.get_or_add(top.call(x), number.size()))
		out["pins"][i] = on
	out["strip"] = strip
	out["count"] = number.size()
	return out


## The finished boards of a housing or rack: [[item, its parts], ...].
static func all_in(b: Dictionary) -> Array:
	var out: Array = [[b["made"], b.get("live", [])]] if b.has("made") else []
	for x: Variant in b.get("rack", []):
		if x is Dictionary:
			out.append([x["made"], x["live"]])
	return out


static func put(s: GameSession, b: Dictionary, slot: int, item: String) -> String:
	if slot < 0 or slot >= EraFive.RACK or not item.begins_with("board_") or Designs.of(item).is_empty():
		return "This is no finished board"
	if b.has("rack") and b["rack"][slot] != null:
		return "Take the board in this place out first"
	var why: String = ElWork.pay(s, {item: 1})
	if why == "":
		if not b.has("rack"):
			b["rack"] = range(EraFive.RACK).map(func(_i: int) -> Variant: return null)
		b["rack"][slot] = {"made": item, "live": ElIo.live_parts(item), "to": range(1, LINES + 1)}
		_changed(s, b)
	return why


static func take(s: GameSession, b: Dictionary, slot: int) -> String:
	if not b.has("rack") or b["rack"][slot] == null:
		return "There is no board"
	var out: Dictionary = {}
	ElWork.contents({"rack": [b["rack"][slot]]}, out)
	var why: String = ElWork.give(s, out)
	if why == "":
		b["rack"][slot] = null
		if (b["rack"] as Array).all(func(x: Variant) -> bool: return x == null):
			b.erase("rack")
		_changed(s, b)
	return why


## Leads screw 1 to 12 of a board to a line, or to none with 0.
static func lead(s: GameSession, b: Dictionary, slot: int, screw: int, line: int) -> void:
	b["rack"][slot]["to"][screw - 1] = posmod(line, LINES + 1)
	_changed(s, b)


## The rack is without current while a hand is in it: whatever its boards remembered is gone.
static func _changed(s: GameSession, b: Dictionary) -> void:
	b.erase("core")
	s.dirty = true


static func read(e: Dictionary, b: Dictionary) -> String:
	for k: String in ["bread", "made"]:
		if b.has(k):
			return "a rack takes boards in its places only"
	if not e.has("rack"):
		return ""
	if not e["rack"] is Array or (e["rack"] as Array).size() != EraFive.RACK:
		return "invalid rack"
	var out: Array = []
	for x: Variant in e["rack"]:
		if x == null:
			out.append(null)
			continue
		if not x is Dictionary or not x.get("made") is String or not String(x["made"]).begins_with("board_") or Designs.of(x["made"]).is_empty() or not x.get("live") is Array:
			return "invalid board in a rack"
		var live: Array = ElIo.live_parts(x["made"])
		for i in mini(live.size(), (x["live"] as Array).size()):
			var p: Dictionary = Bread.read_part(x["live"][i])
			if not p.is_empty() and p["k"] == live[i]["k"]:
				p.erase("h")
				live[i] = p
		var to: Array = range(1, LINES + 1)
		for i in LINES if x.get("to") is Array and (x["to"] as Array).size() == LINES else 0:
			to[i] = GameSession._int_in(x["to"][i], 0, LINES)
		if to.has(null):
			return "invalid line in a rack"
		out.append({"made": String(x["made"]), "live": live, "to": to})
	b["rack"] = out
	return ""
