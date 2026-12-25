class_name BuildingIo
extends RefCounted
## Saving one placed machine, and strict reading of it from an untrusted file.
##
## Added by v0.3.6, each only where the machine has it:
##   water L, steam J, heat J, fuel J, burnt J since the last ash, volts, coals {fuel: n}, tray {item: n}
##   links [{to: cell, item: hose or cable, n: pieces used, fill: litres in a hose}], fit, tripped
##   board: components and wires, see Board
##   steam inserter: held item, phase, cycle s, drop side, reach;  custom transmission: gears


## Optional controls and contents of one building. Returns "" or what is wrong.
static func read(e: Dictionary, b: Dictionary) -> String:
	if e.has("on"):
		if typeof(e["on"]) != TYPE_BOOL:
			return "machine switch is not a boolean"
		b["on"] = e["on"]
	if e.has("gear"):
		var gear: Variant = GameSession._int_in(e["gear"], 0, BuildingDB.GEARBOX.size() - 1)
		if gear == null:
			return "gear out of range"
		b["gear"] = gear
	if e.has("link"):
		var l: Variant = e["link"]
		if BuildingDB.like(b["kind"]) != "pulley" or cell(l) == null:
			return "invalid belt"
		b["link"] = cell(l)
	if e.has("items"):
		var items: Variant = e["items"]
		if BuildingDB.is_crate(b["kind"]):
			if Inventory.validate(items) != "":
				return "crate: " + Inventory.validate(items)
			b["items"] = {}
			for id: String in items:
				b["items"][id] = int(items[id])
			if Logistics.crate_total(b) > int(BuildingDB.CRATES[b["kind"]]):
				return "crate holds too much"
		elif BuildingDB.MOVERS.has(b["kind"]):
			if typeof(items) != TYPE_ARRAY or (items as Array).size() > int(Logistics.CAPACITY[b["kind"]]):
				return "invalid items on a conveyor"
			b["items"] = []
			for it: Variant in items:
				if typeof(it) != TYPE_ARRAY or (it as Array).size() != 2 or typeof(it[0]) != TYPE_STRING \
						or not ItemDB.is_item(it[0]) or GameSession._int_in(it[1], 0, Logistics.FULL) == null:
					return "invalid item on a conveyor"
				(b["items"] as Array).append([String(it[0]), int(it[1])])
		else:
			return "items in a machine that holds none"
	if e.has("fixture"):
		b["fixture"] = Fixtures.read(e["fixture"], b["kind"])
		if b["fixture"] == null:
			return "unknown test fixture"
	for prop: Array in [["limit", 1, 9999], ["turn", 0, 3]]:
		if e.has(prop[0]):
			b[prop[0]] = GameSession._int_in(e[prop[0]], prop[1], prop[2])
			if b[prop[0]] == null:
				return "%s out of range" % prop[0]
	if e.has("filter"):
		if typeof(e["filter"]) != TYPE_STRING or not ItemDB.is_item(e["filter"]):
			return "sorter set to an unknown item"
		b["filter"] = e["filter"]
	var bench: String = Bench.read(e, b)
	if bench == "" and BuildingDB.INFO[b["kind"]].has("gadget"):
		bench = ElGadgets.read(e, b)
	if bench == "":
		bench = ElIo.read(e, b)
	return bench if bench != "" else _read_plant(e, b)


## Fields of v0.3.6.
static func _read_plant(e: Dictionary, b: Dictionary) -> String:
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	for prop: Array in [["water", info.get("litres", 0.0)], ["steam", info.get("joules", 0.0)], ["heat", 1.0e7], ["fuel", 1.0e7], ["burnt", 1.0e7], ["volts", 20000.0], ["charge", 1.0e8], ["hot", 1.0e6], ["wait", 1000.0], ["push", 100.0], ["sum", 1.0e15], ["cycle", 100.0], ["ooze", 10.0]]:
		if e.has(prop[0]):
			if not GameSession._number(e[prop[0]], float(prop[1]) * 1.000001) or float(e[prop[0]]) < 0.0 and prop[0] != "volts": # up to 0.9.5 a switch tied the other way round wrote them below 0
				return "%s out of range" % prop[0]
			b[prop[0]] = minf(absf(float(e[prop[0]])), float(prop[1]))
	if e.has("vein"):
		if not (BuildingDB.digs(b["kind"]) or b["kind"] == "tree_tap") or typeof(e["vein"]) != TYPE_STRING or not RegEx.create_from_string("^-?\\d{1,6}:-?\\d{1,6}:\\d{4}$").search(e["vein"]):
			return "invalid deposit"
		b["vein"] = String(e["vein"])
	for prop: String in ["fit", "tripped", "in"]:
		if e.get(prop) == true:
			b[prop] = true
	for prop: Array in [["drop", 0, 3], ["reach", 1, 2], ["phase", 0, 3], ["grip", 1, 3], ["set", 0, 9]]:
		if e.has(prop[0]):
			b[prop[0]] = GameSession._int_in(e[prop[0]], prop[1], prop[2])
			if b[prop[0]] == null:
				return "%s out of range" % prop[0]
	if e.has("bins"):
		var bad: String = WarehouseUnit.read({"bins": e["bins"]}, b)
		if bad != "":
			return bad
	if info.has("fluid"):
		var wrong: String = FluidNet.read(e, b)
		if wrong != "":
			return wrong
	if info.has("shop"):
		var bad: String = ShopUnit.read(e, b)
		if bad != "":
			return bad
	if e.has("stop"):
		b["stop"] = GameSession._int_in(e["stop"], 1, 999)
		if b["stop"] == null or b["kind"] != "agv_stop":
			return "invalid number of a stop"
	for box: String in ["coals", "tray"]:
		if e.has(box):
			if Inventory.validate(e[box]) != "" or (box == "coals" and not BuildingDB.FUELS.has_all((e[box] as Dictionary).keys())):
				return "invalid %s" % box
			b[box] = {}
			for id: String in e[box]:
				b[box][id] = int(e[box][id])
	if e.has("board"):
		b["board"] = Board.read(e["board"], b["kind"])
		if b["board"] == null:
			return "invalid board"
	if e.has("held"): # what a gripper has in it
		if BuildingDB.like(b["kind"]) != "steam_inserter" or typeof(e["held"]) != TYPE_STRING or not ItemDB.is_item(e["held"]):
			return "invalid item in a gripper"
		b["held"] = String(e["held"])
	if e.has("gears"):
		if b["kind"] != "custom_drive" or typeof(e["gears"]) != TYPE_ARRAY or (e["gears"] as Array).size() > 2 or not BuildingDB.DRIVE_GEARS.has_all(e["gears"]):
			return "invalid gears"
		b["gears"] = (e["gears"] as Array).duplicate()
	if e.has("links"):
		if typeof(e["links"]) != TYPE_ARRAY or (e["links"] as Array).size() > Ports.links_max(b["kind"]):
			return "invalid cables"
		b["links"] = []
		for l: Variant in e["links"]:
			if typeof(l) != TYPE_DICTIONARY or cell(l.get("to")) == null or typeof(l.get("item")) != TYPE_STRING or not BuildingDB.LINKS.has(l["item"]) \
					or not info.has(BuildingDB.LINKS[l["item"]]) or GameSession._int_in(l.get("n"), 1, BuildingDB.SPAN_MAX + 4) == null \
					or not GameSession._number(l.get("fill", 0.0), 100.0) or float(l.get("fill", 0.0)) < 0.0:
				return "invalid cable or hose"
			(b["links"] as Array).append({"to": cell(l["to"]), "item": String(l["item"]), "n": int(l["n"]), "fill": float(l.get("fill", 0.0))})
			for end: String in ["a", "b"]:
				if l.has(end):
					var way: Variant = GameSession._int_in(l[end], 0, 63)
					if way == null:
						return "invalid end of a cable"
					b["links"][-1][end] = way
			if l.get("burnt") == true:
				b["links"][-1]["burnt"] = true
			if GameSession._number(l.get("hot", 0.0), 1000.0):
				b["links"][-1]["hot"] = float(l.get("hot", 0.0))
	return ""


## Everything of a building that is not its place, as plain JSON values.
static func write(b: Dictionary, row: Dictionary) -> void:
	for prop: String in ["on", "gear", "items", "limit", "turn", "filter", "water", "steam", "heat", "fuel", "burnt", "volts", "charge", "hot", "wait", "push", "sum", "in", "set", "cycle", "ooze",
			"fit", "tripped", "drop", "reach", "phase", "grip", "coals", "tray", "held", "gears", "vein", "job", "sheet", "scrap", "bins", "stop", "fixture"]:
		if b.has(prop):
			row[prop] = b[prop].duplicate(true) if b[prop] is Dictionary or b[prop] is Array else b[prop]
	if row.get("held") is bool:
		row.erase("held")
	ElIo.write(b, row)
	if BuildingDB.INFO[b["kind"]].has("fluid"):
		FluidNet.write(b, row)
	if BuildingDB.INFO[b["kind"]].has("shop"):
		ShopUnit.write(b, row)
	for k: String in ElGadgets.KEYS if BuildingDB.INFO[b["kind"]].has("gadget") else []:
		if b.has(k):
			row[k] = b[k].duplicate() if b[k] is Array else b[k]
	if b.has("board"):
		row["board"] = Board.copy(b["board"])
	if b.has("link"):
		row["link"] = [(b["link"] as Vector2i).x, (b["link"] as Vector2i).y]
	if b.has("links"):
		row["links"] = (b["links"] as Array).map(func(l: Dictionary) -> Dictionary:
			var cable: Dictionary = {"to": [l["to"].x, l["to"].y], "item": l["item"], "n": l["n"], "fill": l["fill"]}
			for k: String in ["a", "b", "burnt", "hot"]:
				if l.has(k):
					cable[k] = l[k]
			return cable)


## A cell on any storey from [x, z], or null.
static func cell(v: Variant) -> Variant:
	if typeof(v) != TYPE_ARRAY or (v as Array).size() != 2:
		return null
	var x: Variant = GameSession._int_in(v[0], -GameSession.COORD_LIMIT, GameSession.COORD_LIMIT)
	var z: Variant = GameSession._int_in(v[1], -GameSession.COORD_LIMIT, GameSession.COORD_LIMIT + BuildingDB.STRIDE * BuildParts.LEVELS)
	if x == null or z == null or absi(BuildingDB.ground(Vector2i(x, z)).y) > GameSession.COORD_LIMIT:
		return null
	return Vector2i(x, z)


## What a processing machine holds. Up to version 2 it was one number in, one number out.
static func read_work(e: Dictionary, into: Dictionary, kind: String) -> String:
	var recipe: Variant = e.get("recipe", into["recipe"])
	if typeof(recipe) != TYPE_STRING or not RecipeDB.at(kind).has(recipe):
		return "machine works on an unknown recipe"
	into["recipe"] = recipe
	var bad: String = Orders.read(e, into, kind)
	if bad != "":
		return bad
	var r: Dictionary = RecipeDB.RECIPES[recipe]
	var done: Variant = GameSession._int_in(e.get("done", 0), 0, 1000)
	if done == null:
		return "machine progress out of range"
	into["done"] = done
	if e.has("joule"):
		if not GameSession._number(e["joule"], 1.0e7) or float(e["joule"]) < 0.0:
			return "machine heat out of range"
		into["joule"] = float(e["joule"])
	if e.has("hopper") or e.has("output"):
		e["in"] = {r["in"].keys()[0]: e.get("hopper")} if e.get("hopper") != 0 else {}
		e["out"] = {r["out"].keys()[0]: e.get("output")} if e.get("output") != 0 else {}
	for side: String in ["in", "out"]:
		if typeof(e.get(side)) != TYPE_DICTIONARY:
			return "machine buffer is not an object"
		for id: Variant in e[side]:
			if r.has("lost") and id is String and ItemDB.is_item(id):
				r[side][id] = 1 # what lies in it was right once
			var n: Variant = GameSession._int_in(e[side][id], 1, Processing.most(into, id) if id is String else 0)
			if n == null or not ((r[side] as Dictionary).has(id) or (side == "out" and id == "ash" and BuildingDB.INFO[kind].has("fire")) or (side == "out" and BuildingDB.INFO[kind].has("shop") and id in ["misfit_part", "steel_scrap"]) or (side == "out" and Orders.takes(kind) and id is String and ItemDB.is_item(id))):
				return "machine buffer out of range"
			into[side][String(id)] = n
	return ""
