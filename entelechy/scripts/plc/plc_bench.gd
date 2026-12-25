class_name PlcBench
extends RefCounted
## Tries a program without a machine. The same words as the tests of a drawing:
##   START=1  LEVEL=50%  PIECES=12  LEVEL=~ (no reading)  START^3 (pressed three times)
##   wait=2   PUMP?1  SPEED?40%  C.n?3  MIX?FILL  MILL.READY=1  MILL=~ (does not answer)  off=2 (no current for 2 s)

const TOKENS: int = 400
const LONGEST: float = 600.0


static func check(p: PlcText, text: String) -> Dictionary:
	if not p.good():
		return {"ok": false, "why": "line %d: %s" % p.faults[0], "rows": 0}
	var core: PlcCore = PlcCore.new(p)
	for name: String in p.tags:
		if p.tags[name]["k"] == "ok" and p.tags[name.trim_suffix(".ok")]["how"] != "count" or p.tags[name]["k"] == "node":
			core.put(name, 1) # a counter tells nothing before its first number
	core.scan(1)
	var rows: int = 0
	var time: float = 0.0
	var words: PackedStringArray = text.split(" ", false)
	if words.size() > TOKENS:
		return {"ok": false, "why": "the test is too long", "rows": 0}
	for n in words.size():
		var w: String = words[n]
		var why: String = ""
		if w.begins_with("wait=") or w.begins_with("off="):
			var long: float = clampf(w.get_slice("=", 1).to_float(), 0.0, LONGEST)
			time += long
			if time > LONGEST * 4.0:
				return {"ok": false, "why": "the test takes too long", "rows": rows}
			if w.begins_with("off="):
				var ins: Dictionary = {}
				for name: String in p.tags:
					if p.tags[name]["k"] in ["in", "ok", "node", "far"]:
						ins[name] = core.get_(name)
				core.reset(core.kept(true))
				for name: String in ins:
					core.put(name, ins[name])
				core.scan(1)
			else:
				for _i in roundi(long * 10.0):
					core.scan(1)
		elif w.contains("^"):
			var name: String = w.get_slice("^", 0)
			for _i in maxi(w.get_slice("^", 1).to_int(), 1):
				why = _put(core, name, "1") if why == "" else why
				core.scan(1)
				_put(core, name, "0")
				core.scan(1)
		elif w.contains("?"):
			rows += 1
			var name: String = w.get_slice("?", 0)
			if core.place(name) < 0:
				why = "nobody knows %s" % name
			else:
				why = _asked(core, name, w.get_slice("?", 1))
		elif w.contains("="):
			why = _put(core, w.get_slice("=", 0), w.get_slice("=", 1))
			core.scan(1)
			core.scan(1)
		else:
			why = "what does %s mean" % w
		if why != "":
			return {"ok": false, "why": why, "rows": rows, "at": n}
	return {"ok": rows > 0, "why": "" if rows > 0 else "the test asks for nothing", "rows": rows}


static func _put(core: PlcCore, name: String, word: String) -> String:
	var p: PlcText = core.prog
	if not p.tags.has(name):
		return "nobody knows %s" % name
	var t: Dictionary = p.tags[name]
	if not t["k"] in ["in", "key", "switch", "set", "far", "node"] and name != "ACK":
		return "%s is not given from outside" % name
	if word == "~":
		core.put(name, 0 if t["k"] == "node" or not t.has("ok") else core.get_(name))
		if t.has("ok"):
			core.vals[t["ok"]] = 0
		return ""
	var x: Variant = PlcText.code_of(word) if ItemDB.is_item(word) else PlcText.value(word)
	if x == null:
		return "%s is no number" % word
	core.put(name, clampi(int(x), t.get("lo", -PlcText.BIG), t.get("hi", PlcText.BIG)))
	if t.has("ok"):
		core.vals[t["ok"]] = 1
	return ""


static func _asked(core: PlcCore, name: String, word: String) -> String:
	var got: int = core.get_(name)
	var p: PlcText = core.prog
	for r: Dictionary in p.rungs:
		if r["k"] == "sequence" and r["name"] == name and p.tags.has(name) and not PlcText.value(word.trim_prefix("<").trim_prefix(">")) is int:
			var at: int = (r["steps"] as Array).find_custom(func(s: Dictionary) -> bool: return s["name"] == word) + 1
			return "" if got == at and (at > 0 or word == "rest") else "%s is at %s, it should be %s" % [name, "rest" if got == 0 else r["steps"][got - 1]["name"], word]
	var x: Variant = PlcText.code_of(word) if ItemDB.is_item(word) else PlcText.value(word.trim_prefix("<").trim_prefix(">"))
	if x == null:
		return "%s is no number" % word
	var ok: bool = got < int(x) if word.begins_with("<") else got > int(x) if word.begins_with(">") else absi(got - int(x)) <= (5 if word.ends_with("%") else 0)
	return "" if ok else "%s is %d, it should be %s" % [name, got, word]
