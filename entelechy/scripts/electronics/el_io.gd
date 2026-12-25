class_name ElIo
extends RefCounted
## Saving what is electronic in a machine, and strict reading of it from an untrusted file.

const KEYS: PackedStringArray = ["bread", "made", "live", "lab", "tools", "core", "rel", "duty", "node", "tag", "text", "cpu", "slots", "rack", "screen", "up", "watch", "log", "robot", "was", "kept", "memory", "peer", "outs", "wait_s", "uid", "told", "crane", "counted", "off", "homed", "jam", "seats", "bolt"]
const TAG: int = 24 # signs in the name of a device


static func write(b: Dictionary, row: Dictionary) -> void:
	for k: String in KEYS:
		if b.has(k):
			row[k] = b[k].duplicate(true) if b[k] is Dictionary or b[k] is Array else b[k]
	if b.has("x"): # the place of an axis; "x" in the row is the cell it stands on
		row["axis_x"] = b["x"]
	if b.get("paused", false): # a program that was stopped by hand
		row["paused"] = true


## Returns "" or what is wrong. Whatever cannot be is refused where items are at stake and dropped where not.
static func read(e: Dictionary, b: Dictionary) -> String:
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	if info.get("group", "") != "Electronics":
		for k: String in ["bread", "made", "slots", "cpu", "tools"]:
			if e.has(k):
				return "electronics in a machine that takes none"
		return ""
	if e.has("node"):
		var n: Variant = GameSession._int_in(e["node"], 1, DataNet.ADDRESSES)
		if n == null or not info.has("data"):
			return "invalid address"
		b["node"] = n
	if e.get("tag") is String and e["tag"] != "":
		b["tag"] = Designs.clean(e["tag"]).left(TAG)
	if e.get("paused") == true:
		b["paused"] = true
	if GameSession._int_in(e.get("rel"), 1, 15) != null:
		b["rel"] = int(e["rel"])
	if GameSession._number(e.get("duty"), 1.0):
		b["duty"] = float(e["duty"])
	if info.has("bench"):
		var bad: String = _bench(e, b)
		if bad != "":
			return bad
	if b["kind"] in ["plc_cpu", "control_station"] or info.has("robot"):
		for k: String in ["text", "was"]:
			if e.get(k) is String and String(e[k]).length() <= PlcText.TEXT_MAX:
				b[k] = String(e[k])
	if b["kind"] in ["plc_cpu", "control_station"]:
		b["memory"] = e.get("memory") == true
		b["kept"] = {}
		for name: Variant in e["kept"] if e.get("kept") is Dictionary else {}:
			if name is String and GameSession._int_in(e["kept"][name], -PlcText.BIG, PlcText.BIG) != null and (b["kept"] as Dictionary).size() < 200:
				b["kept"][name] = int(e["kept"][name])
			elif name is String and e["kept"][name] is Array and (e["kept"][name] as Array).size() <= PlcText.LONG and (e["kept"][name] as Array).all(func(x: Variant) -> bool: return GameSession._int_in(x, -PlcText.BIG, PlcText.BIG) != null) and (b["kept"] as Dictionary).size() < 200:
				b["kept"][name] = (e["kept"][name] as Array).map(func(x: Variant) -> int: return int(x))
	if b["kind"] in ["hmi_panel", "wall_display"] and GameSession._int_in(e.get("peer"), 1, DataNet.ADDRESSES) != null:
		b["peer"] = int(e["peer"])
	if info.has("robot") and e.has("robot"):
		b["robot"] = RobotUnit.read_state(e["robot"], info["robot"])
		if (b["robot"] as Dictionary).is_empty():
			return "invalid robot"
		b["counted"] = int(b["robot"]["sum"])
	if b["kind"] == "bus_node":
		BusUnit.read(e, b)
	if b["kind"] == "freight_port":
		PortUnit.read(e, b)
	if e.has("crane"):
		var bad: String = WarehouseUnit.read(e, b)
		if bad != "":
			return bad
	if info.has("motion"):
		var wrong: String = MotionUnit.read(e, b)
		if wrong != "":
			return wrong
	if info.has("own") or b["kind"] == "computer":
		if e.get("text") is String and String(e["text"]).length() <= Assembler.TEXT_MAX:
			b["text"] = String(e["text"])
		if e.get("cpu") is Dictionary:
			b["cpu"] = Processor.from_payload(e["cpu"]).to_payload()
	if e.has("slots"):
		if b["kind"] != "computer" or not e["slots"] is Dictionary:
			return "invalid sockets"
		b["slots"] = {}
		for id: Variant in e["slots"]:
			var n: Variant = GameSession._int_in(e["slots"][id], 0, int(ElComputer.SLOTS.get(id, -1)))
			if n == null:
				return "invalid chip in a socket"
			b["slots"][String(id)] = n
	if b["kind"] == "computer":
		if e.get("up") == true:
			b["up"] = true
		if e.get("screen") is String:
			b["screen"] = String(e["screen"]).left((ElComputer.COLUMNS + 1) * ElComputer.ROWS)
	if b["kind"] == "monitoring_station":
		_station(e, b)
	return ""


static func _bench(e: Dictionary, b: Dictionary) -> String:
	if e.has("bread"):
		b["bread"] = Bread.read(e["bread"], ElExamples.SCREWS.size())
		if (b["bread"] as Dictionary).is_empty():
			return "invalid breadboard"
	elif e.has("made"):
		if not e["made"] is String or not String(e["made"]).begins_with("board_") or Designs.of(e["made"]).is_empty() or not e.get("live") is Array:
			return "invalid circuit board"
		b["made"] = String(e["made"])
		var parts: Array = Designs.of(b["made"])["pcb"]["parts"]
		b["live"] = live_parts(b["made"])
		for i in mini(parts.size(), (e["live"] as Array).size()):
			var p: Dictionary = Bread.read_part(e["live"][i])
			if not p.is_empty() and p["k"] == parts[i]["k"]:
				p.erase("h")
				b["live"][i] = p
	if BuildingDB.INFO[b["kind"]].has("rack"):
		var bad: String = ElRack.read(e, b)
		if bad != "":
			return bad
	if e.get("core") is String and String(e["core"]).length() < 400000:
		b["core"] = String(e["core"])
	if e.has("tools"):
		if not e["tools"] is Array or b["kind"] != "electronics_workbench":
			return "invalid instruments"
		b["tools"] = []
		for id: Variant in e["tools"]:
			if not id is String or not EraFourItems.INSTRUMENTS.has(id) or b["tools"].has(id):
				return "invalid instrument"
			b["tools"].append(id)
	if e.get("lab") is Dictionary:
		var l: Dictionary = ElHouse.LAB.duplicate(true)
		for k: Array in [["volts", 0.0, 30.0], ["amps", 0.01, 3.0], ["hz", 0.5, 500.0], ["peak", 0.0, 12.0]]:
			if GameSession._number(e["lab"].get(k[0]), 1000.0):
				l[k[0]] = clampf(float(e["lab"][k[0]]), k[1], k[2])
		l["on"] = e["lab"].get("on") == true
		l["shape"] = int(e["lab"].get("shape") is float and int(e["lab"]["shape"]) == 1)
		if e["lab"].get("in") is Array:
			for i in mini(12, (e["lab"]["in"] as Array).size()):
				var v: Variant = GameSession._int_in(e["lab"]["in"][i], 0, 3)
				l["in"][i] = 0 if v == null else v
		b["lab"] = l
	return ""


## The parts of a finished board as they leave the tester: a copy, so that every board lives for itself.
static func live_parts(item: String) -> Array:
	return (Designs.of(item)["pcb"]["parts"] as Array).duplicate(true)


static func _station(e: Dictionary, b: Dictionary) -> void:
	for k: String in ["watch", "log"]:
		if not e.get(k) is Dictionary:
			continue
		var out: Dictionary = {}
		for line: Variant in e[k]:
			if out.size() >= ElStation.LINES or not line is String or not RegEx.create_from_string("^\\d{1,3}\\.[1-8]$").search(line):
				continue
			var v: Variant = e[k][line]
			if k == "log" and v is Array:
				out[line] = (v as Array).slice(-ElStation.KEEP).map(func(x: Variant) -> int: return clampi(int(x), -1, 255) if x is float or x is int else -1)
			elif k == "watch" and v is Dictionary:
				out[line] = {"name": Designs.clean(str(v.get("name", ""))), "what": v["what"] if ElSensors.SCALES.has(v.get("what")) else "", "end": clampf(float(v["end"]), 1.0, 10000.0) if v.get("end") is float or v.get("end") is int else 100.0}
		b[k] = out
