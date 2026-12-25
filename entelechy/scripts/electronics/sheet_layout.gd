class_name SheetLayout
extends RefCounted
## Puts the parts of a sheet where a reader looks for them: inputs on the left, outputs on the right, everything
## else in columns by how many parts a signal has passed. Only looks: no net changes.

const GAP: Vector2i = Vector2i(9, 4)
const WIDE: int = 90
const COLUMN: int = 52 # height after which a column begins again beside itself


## Behind what it listens to, or in rings where that would make a drawing nobody can read for its width.
static func arrange(s: Dictionary) -> void:
	var on: Dictionary = Sheet.nets(s)
	var depth: PackedInt32Array = _by_signal(s, on)
	if depth.is_empty() or _place(s, depth) > WIDE:
		_place(s, _by_rings(s, on))


## Returns how wide the drawing is.
static func _place(s: Dictionary, depth: PackedInt32Array) -> int:
	var parts: Array = s["parts"]
	var level: int = 0
	for d: int in depth:
		level = maxi(level, d + 1)
	var x: int = 0
	var high: Dictionary = {} # net -> where it was last met
	var y: int = 0
	for q: Dictionary in s["ports"]:
		if q["d"] != "out":
			q["x"] = 0
			q["y"] = y
			high[q["n"]] = y
			y += 3
	x = 6 + (SheetShape.name_length(PackedStringArray((s["ports"] as Array).map(func(q: Dictionary) -> String: return q["n"] if q["d"] != "out" else ""))) * 2) / 3
	for d in level:
		var here: Array = range(parts.size()).filter(func(i: int) -> bool: return depth[i] == d)
		var want: Dictionary = {}
		for i: int in here:
			var sum: float = 0.0
			var n: int = 0
			for net: String in parts[i]["n"].values():
				if high.has(net):
					sum += high[net]
					n += 1
			want[i] = sum / n if n > 0 else 1000.0 + i
		here.sort_custom(func(a: int, b: int) -> bool: return want[a] < want[b] if want[a] != want[b] else a < b)
		var wide: int = 0
		y = 0
		for i: int in here:
			var shape: Dictionary = SheetShape.of(parts[i])
			if y > 0 and y + int(shape["h"]) > COLUMN:
				x += wide + GAP.x
				wide = 0
				y = 0
			elif want[i] < 1000.0: # level with what it listens to
				y = maxi(y, mini(roundi(want[i]) - int(shape["h"]) / 2, COLUMN - int(shape["h"])))
			parts[i]["x"] = x
			parts[i]["y"] = y
			parts[i]["r"] = 0
			for pin: String in parts[i]["n"]:
				if parts[i]["n"][pin] != "" and not parts[i]["n"][pin] in ["+", "-"]:
					high[parts[i]["n"][pin]] = y + Vector2i(shape["pins"].get(pin, Vector2i.ZERO)).y
			y += int(shape["h"]) + GAP.y
			wide = maxi(wide, shape["w"])
		if not here.is_empty():
			x += wide + GAP.x
	y = 0
	for q: Dictionary in s["ports"]:
		if q["d"] == "out":
			y = maxi(y, int(high.get(q["n"], 0)))
			q["x"] = x
			q["y"] = y
			y += 3
	return x


## As rings around the inputs: how many parts a signal passed at least. For circuits of bare transistors.
static func _by_rings(s: Dictionary, on: Dictionary) -> PackedInt32Array:
	var parts: Array = s["parts"]
	var depth: PackedInt32Array = []
	depth.resize(parts.size())
	depth.fill(-1)
	var now: Dictionary = {}
	for q: Dictionary in s["ports"]:
		if q["d"] != "out":
			now[q["n"]] = true
	if now.is_empty():
		now["+"] = true
	var seen: Dictionary = {"+": true, "-": true}
	var level: int = 0
	while not now.is_empty(): # as rings around the inputs
		var next: Dictionary = {}
		for net: String in now:
			seen[net] = true
			for end: Array in on.get(net, []):
				if end[0] >= 0 and depth[end[0]] < 0:
					depth[end[0]] = level
					for other: String in parts[end[0]]["n"].values():
						if other != "" and not seen.has(other):
							next[other] = true
		level += 1
		now = next
		if now.is_empty(): # what hangs on the supply only
			var left: int = depth.find(-1)
			if left >= 0:
				depth[left] = level
				for other: String in parts[left]["n"].values():
					if other != "" and not seen.has(other):
						now[other] = true
	return depth


## Behind all that drives it: a gate stands to the right of the gates it listens to. What has no direction, like a
## resistor, stands with the part it hangs on. [] when nothing here has a direction.
static func _by_signal(s: Dictionary, on: Dictionary) -> PackedInt32Array:
	var parts: Array = s["parts"]
	var drives: Dictionary = {} # net -> parts
	var hears: Array = [] # nets each part listens to
	for i in parts.size():
		hears.append([])
		for pin: String in parts[i]["n"]:
			var net: String = parts[i]["n"][pin]
			if net in ["", "+", "-"]:
				continue
			match Sheet.way(parts[i], pin):
				"out", "tri":
					(drives.get_or_add(net, []) as Array).append(i)
				"in":
					hears[i].append(net)
	if drives.is_empty():
		return []
	var depth: PackedInt32Array = []
	depth.resize(parts.size())
	depth.fill(-1)
	var way: Dictionary = {}
	for i in parts.size():
		if not (hears[i] as Array).is_empty():
			_behind(i, hears, drives, depth, way)
	for again in 6: # the rest beside its neighbours
		for i in parts.size():
			if depth[i] >= 0:
				continue
			var least: int = 1000
			for net: String in parts[i]["n"].values():
				if net in ["", "+", "-"]:
					continue
				for end: Array in on.get(net, []):
					least = mini(least, 0 if end[0] < 0 and s["ports"][end[1]]["d"] != "out" else depth[end[0]] if end[0] >= 0 and depth[end[0]] >= 0 else 1000)
			if least < 1000:
				depth[i] = least
	for i in parts.size():
		depth[i] = maxi(depth[i], 0)
	return depth


static func _behind(i: int, hears: Array, drives: Dictionary, depth: PackedInt32Array, way: Dictionary) -> int:
	if depth[i] >= 0:
		return depth[i]
	way[i] = true
	var d: int = 0
	for net: String in hears[i]:
		for j: int in drives.get(net, []):
			if not way.has(j): # a loop is closed by going back
				d = maxi(d, _behind(j, hears, drives, depth, way) + 1)
	way.erase(i)
	depth[i] = d
	return d
