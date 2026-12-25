class_name SheetShape
extends RefCounted
## How big a part is on a sheet and where its pins are, in steps of the grid. The editor draws it, the layout
## leaves room for it. Not the size of the real part: that is Pcb's.

static var _known: Dictionary = {}


## {w, h, pins: {name: Vector2i}} of a part as it is turned, from its upper left corner.
static func of(p: Dictionary) -> Dictionary:
	var key: String = p["k"] + (SheetText.values_text(p.get("v", {})) + str(p.get("rev", 0)) if Sheet.is_module(p["k"]) else "")
	if not _known.has(key):
		_known[key] = _flat(p)
	var s: Dictionary = _known[key]
	if int(p.get("r", 0)) == 0:
		return s
	var turned: Dictionary = {"w": s["h"] if int(p["r"]) % 2 == 1 else s["w"], "h": s["w"] if int(p["r"]) % 2 == 1 else s["h"], "pins": {}}
	for pin: String in s["pins"]:
		turned["pins"][pin] = _turn(s["pins"][pin], s, int(p["r"]))
	return turned


static func _turn(at: Vector2i, s: Dictionary, r: int) -> Vector2i:
	match r:
		1:
			return Vector2i(int(s["h"]) - at.y, at.x)
		2:
			return Vector2i(int(s["w"]) - at.x, int(s["h"]) - at.y)
		3:
			return Vector2i(at.y, int(s["w"]) - at.x)
	return at


## Where a pin is on the sheet.
static func at(p: Dictionary, pin: String) -> Vector2i:
	return Vector2i(p["x"], p["y"]) + Vector2i(of(p)["pins"].get(pin, Vector2i.ZERO))


## From the part as it is drawn upright to the sheet, turned and set down.
static func way(p: Dictionary) -> Transform2D:
	var s: Dictionary = of(p.merged({"r": 0}, true))
	var at_: Vector2 = Vector2(p["x"], p["y"])
	match int(p.get("r", 0)):
		1:
			return Transform2D(Vector2(0, 1), Vector2(-1, 0), at_ + Vector2(s["h"], 0))
		2:
			return Transform2D(Vector2(-1, 0), Vector2(0, -1), at_ + Vector2(s["w"], s["h"]))
		3:
			return Transform2D(Vector2(0, -1), Vector2(1, 0), at_ + Vector2(0, s["w"]))
	return Transform2D(0.0, at_)


static func box(p: Dictionary) -> Rect2i:
	var s: Dictionary = of(p)
	return Rect2i(p["x"], p["y"], s["w"], s["h"])


## Forget the modules of a world that is closed.
static func forget() -> void:
	_known.clear()


static func _flat(p: Dictionary) -> Dictionary:
	var kind: String = p["k"]
	var names: PackedStringArray = Sheet.pins(p)
	if Sheet.GATES.has(kind) and names.size() <= 3:
		return {"w": 6, "h": 4, "pins": {names[0]: Vector2i(0, 2), names[1]: Vector2i(6, 2)} if names.size() == 2 else {names[0]: Vector2i(0, 1), names[1]: Vector2i(0, 3), names[2]: Vector2i(6, 2)}}
	var e: Dictionary = ElParts.of(kind) if not Sheet.is_module(kind) and not Sheet.GATES.has(kind) else {}
	match e.get("as", ""): # as SchemeArt draws them
		"npn", "pnp", "nmos", "pmos":
			var up: bool = e["as"] in ["npn", "nmos"] # what is nearer to plus stands above
			return {"w": 4, "h": 8, "pins": {names[0]: Vector2i(0, 4), names[1]: Vector2i(4, 0 if up else 8), names[2]: Vector2i(4, 8 if up else 0)}}
		"pot":
			return {"w": 6, "h": 4, "pins": {names[0]: Vector2i(0, 1), names[1]: Vector2i(3, 4), names[2]: Vector2i(6, 1)}}
		"reg":
			return {"w": 8, "h": 6, "pins": {names[0]: Vector2i(0, 2), names[1]: Vector2i(4, 6), names[2]: Vector2i(8, 2)}}
		"amp":
			return {"w": 12, "h": 8, "pins": {"OUT": Vector2i(12, 3), "IN-": Vector2i(0, 5), "IN+": Vector2i(0, 3), "V+": Vector2i(6, 0), "V-": Vector2i(6, 8)}}
	if names.size() == 2:
		return {"w": 6, "h": 2, "pins": {names[0]: Vector2i(0, 1), names[1]: Vector2i(6, 1)}}
	var left: PackedStringArray = []
	var right: PackedStringArray = []
	var loose: PackedStringArray = []
	var out: Dictionary = {"pins": {}}
	for pin: String in names:
		if not SheetText.FEEDS.has(pin):
			var way: String = Sheet.way(p, pin)
			(left if way == "in" else right if way in ["out", "tri"] else loose).append(pin)
	for i in loose.size():
		if left.size() <= right.size():
			left.append(loose[i])
		else:
			right.append(loose[i])
	var words: int = maxi(name_length(left) + name_length(right), Sheet.name_of(p).length() - 2)
	out["w"] = maxi(8, 2 * ceili((words * 0.62 + 2.0) / 2.0))
	out["h"] = 2 * maxi(maxi(left.size(), right.size()), 1) + 2
	for i in left.size():
		out["pins"][left[i]] = Vector2i(0, 2 * i + 2)
	for i in right.size():
		out["pins"][right[i]] = Vector2i(out["w"], 2 * i + 2)
	var middle: int = int(out["w"]) / 2
	for pin: String in names:
		if SheetText.FEEDS.has(pin):
			out["pins"][pin] = Vector2i(middle + (1 if out["pins"].values().has(Vector2i(middle, 0)) else 0), 0) if SheetText.FEEDS[pin] == "+" else Vector2i(middle, out["h"])
	return out


static func name_length(names: PackedStringArray) -> int:
	return Array(names).reduce(func(most: int, n: String) -> int: return maxi(most, n.length()), 0)
