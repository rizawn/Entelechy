class_name PlcRack
extends RefCounted
## A controller is a processor and the modules that stand in a row to its right, side by side and turned the same way.
## The row is their backplane: it carries 10 V and the signals. Only modules with channels are numbered, from 1;
## supplies, panels and links are not. A supply may also stand to the left of the processor. A rack link goes on
## with the row behind another link that a data cable joins to it.

const MOST: int = 12 # modules with channels
const LONG: int = 40
## kind -> [what PlcText calls it, channels]
const MODULES: Dictionary = {"plc_inputs": ["inputs", 8], "plc_outputs": ["outputs", 8], "plc_relays": ["relays", 4], "plc_analog_in": ["analog_in", 4], "plc_analog_out": ["analog_out", 4], "plc_counter": ["counter", 4]}
const ALSO: PackedStringArray = ["plc_supply", "plc_link", "plc_port", "hmi_panel"]


## {slots: cells of the modules in order, all: every cell of the row, why} of the processor at a cell.
static func row(s: GameSession, cpu: Vector2i) -> Dictionary:
	var out: Dictionary = {"slots": [], "all": [cpu], "why": ""}
	var rot: int = s.buildings[cpu]["rot"]
	var by: Vector2i = BuildingDB.dir_of(rot + 1)
	if s.buildings.get(cpu - by, {}).get("kind", "") == "plc_supply" and int(s.buildings[cpu - by]["rot"]) == rot:
		out["all"].append(cpu - by)
	var c: Vector2i = cpu + by
	var seen: Dictionary = {}
	for _i in LONG:
		var b: Dictionary = s.buildings.get(c, {})
		if b.is_empty() or not (MODULES.has(b["kind"]) or ALSO.has(b["kind"])) or int(b["rot"]) != rot:
			break
		out["all"].append(c)
		if MODULES.has(b["kind"]):
			if (out["slots"] as Array).size() >= MOST:
				out["why"] = "MORE THAN %d MODULES: the last ones are not read" % MOST
				break
			out["slots"].append(c)
		if b["kind"] == "plc_link":
			var to: Variant = partner(s, c)
			if to == null or seen.has(to) or seen.has(c):
				break
			seen[c] = true
			seen[to] = true
			out["all"].append(to)
			c = to
			rot = s.buildings[to]["rot"]
			by = BuildingDB.dir_of(rot + 1)
		c += by
	return out


## The other rack link at its data cable.
static func partner(s: GameSession, c: Vector2i) -> Variant:
	for l: Dictionary in s.buildings[c].get("links", []):
		if l["item"] == "data_cable" and s.buildings.get(l["to"], {}).get("kind", "") == "plc_link":
			return l["to"]
	for other: Vector2i in s.buildings:
		if s.buildings[other]["kind"] == "plc_link" and other != c:
			for l: Dictionary in s.buildings[other].get("links", []):
				if l["item"] == "data_cable" and l["to"] == c:
					return other
	return null


## Cells that share one backplane: [[cell, ...], ...]. They are joined at + and - like by a cable.
static func rows(s: GameSession, cells: Array) -> Array:
	return cells.filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "plc_cpu").map(func(c: Vector2i) -> Array: return row(s, c)["all"])


## Where + is among the posts of a kind.
static func plus(kind: String) -> int:
	return (EraThree.el_of(kind)["posts"] as Array).find("+")
