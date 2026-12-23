class_name MechNetwork
extends RefCounted
## Translates placed machines into the native graph (genesis/network.h): which shaft ends meet,
## with which ratio and sign. No physics here. Pure and deterministic: the order of nodes and
## edges depends only on the cells.
##
## Every node turns about its machine's own +X axis (a conveyor about its own +Z). Two shaft
## ends that face each other are one rigid joint; opposite axes make the ratio -1.

## Node per cell: Vector2i(input half, output half); equal when the machine is one solid piece.
var node_of: Dictionary = {}
var cell_of_node: Array[Vector2i] = []
var nodes: PackedFloat64Array = PackedFloat64Array()
var edges: PackedFloat64Array = PackedFloat64Array()
## cells whose shaft end faces a machine that has none there, or a machine that is not level: text
var hints: Dictionary = {}
## cell -> Array of joined neighbour cells
var joined: Dictionary = {}
var _owner: Dictionary = {} # further cells of large machines -> their origin


## spin: node key "x:z:half" -> Vector2(omega, angle), carried over an edit.
static func solve(buildings: Dictionary, spin: Dictionary) -> MechNetwork:
	var net: MechNetwork = MechNetwork.new()
	var cells: Array[Vector2i] = []
	for c: Vector2i in buildings:
		if BuildingDB.turns(buildings[c]["kind"]):
			cells.append(c)
	cells.sort()
	for c: Vector2i in cells:
		net._add_machine(c, buildings[c], spin)
	for c: Vector2i in cells:
		if BuildingDB.INFO[buildings[c]["kind"]].has("covers"):
			for own: Vector2i in BuildingDB.cells_of(c, buildings[c]):
				net._owner[own] = c
	for c: Vector2i in cells:
		net._join_ports(c, buildings)
	for c: Vector2i in cells:
		net._join_belt(c, buildings)
	return net


static func key(cell: Vector2i, half: int) -> String:
	return "%d:%d:%d" % [cell.x, cell.y, half]


func _add_machine(c: Vector2i, b: Dictionary, spin: Dictionary) -> void:
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	var halves: int = 2 if info.get("halves", false) else 1
	var first: int = cell_of_node.size()
	node_of[c] = Vector2i(first, first + halves - 1)
	joined[c] = []
	for h in halves:
		var s: Vector2 = spin.get(key(c, h), Vector2.ZERO)
		nodes.append_array([float(info["inertia"]), float(info["friction"]), 0.0,
			float(info.get("source", 0)), s.x, s.y])
		cell_of_node.append(c)
	if halves == 2:
		match BuildingDB.like(b["kind"]):
			"gears":
				_edge(first, first + 1, false, -0.5, 0.95, 0.0)
			"gears_large":
				_edge(first, first + 1, false, -0.25, 0.95, 0.0)
			"gearbox":
				_edge(first, first + 1, false, BuildingDB.GEARBOX[int(b.get("gear", 0))], 0.95, 0.0)
			"clutch", "torque_limiter":
				_edge(first, first + 1, true, 1.0, 1.0, float(info.get("nm", BuildingDB.CLUTCH_NM)) if b.get("on", true) else 0.0)
			"steel_gears":
				_edge(first, first + 1, false, float(info["ratio"]), 0.96, 0.0)
			"custom_drive":
				if BuildingDB.drive_ratio(b) != 0.0:
					_edge(first, first + 1, false, BuildingDB.drive_ratio(b), 0.95, 0.0)


func _edge(a: int, b: int, coupling: bool, ratio: float, eff: float, capacity: float) -> void:
	edges.append_array([float(a), float(b), 1.0 if coupling else 0.0, ratio, eff, capacity])


## World direction (0..3) of each shaft end.
static func ports(b: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for p: int in BuildingDB.INFO[b["kind"]]["ports"]:
		out.append((p + int(b["rot"])) % 4)
	return out


## +1 when the shaft end pointing in world direction `d` turns about +X/+Z of the world for a
## positive node speed, -1 when about -X/-Z.
static func _axis_sign(b: Dictionary, d: int) -> float:
	var local: int = posmod(d - int(b["rot"]), 4) # 0 and 2 lie on the machine's X axis, 1 and 3 on its Z
	var axis: int = (int(b["rot"]) + (local % 2)) % 4 # world direction of that axis
	return 1.0 if axis < 2 else -1.0


func _node_at(c: Vector2i, b: Dictionary, d: int) -> int:
	return (node_of[c] as Vector2i).y if posmod(d - int(b["rot"]), 4) == 0 else (node_of[c] as Vector2i).x


func _join_ports(c: Vector2i, buildings: Dictionary) -> void:
	var b: Dictionary = buildings[c]
	for d: int in ports(b):
		var n: Vector2i = BuildingDB.beyond(c, b, d)
		n = _owner.get(n, n)
		if not buildings.has(n):
			continue
		var o: Dictionary = buildings[n]
		if not BuildingDB.turns(o["kind"]):
			continue
		var back: Vector2i = BuildingDB.beyond(n, o, d + 2)
		if not ports(o).has((d + 2) % 4) or _owner.get(back, back) != c:
			hints[c] = "%s next to it has no shaft end on this side" % BuildingDB.display_name(o["kind"])
			continue
		(joined[c] as Array).append(n)
		if d < 2: # each joint is seen from both sides; add it once
			_edge(_node_at(c, b, d), _node_at(n, o, (d + 2) % 4), false,
				_axis_sign(b, d) * _axis_sign(o, (d + 2) % 4), 1.0, 0.0)
	if BuildingDB.like(b["kind"]) in ["conveyor", "inclined_conveyor"]:
		var ahead: Vector2i = BuildingDB.ahead_of(c, b)
		if buildings.has(ahead) and BuildingDB.like(buildings[ahead]["kind"]) in ["conveyor", "inclined_conveyor"] and buildings[ahead]["rot"] == b["rot"]:
			(joined[c] as Array).append(ahead)
			(joined[ahead] as Array).append(c)
			_edge((node_of[c] as Vector2i).x, (node_of[ahead] as Vector2i).x, false, 1.0, 0.98, 0.0)
	if BuildingDB.like(b["kind"]) == "conveyor_corner": # driven by the belt that feeds it, drives the one it feeds
		var feed: Vector2i = corner_feed(c, buildings)
		var ahead: Vector2i = c + BuildingDB.dir_of(b["rot"])
		var to: Array[Vector2i] = []
		if feed != c and BuildingDB.like(buildings[feed]["kind"]).begins_with("conveyor"):
			to.append(feed)
		if buildings.has(ahead) and BuildingDB.like(buildings[ahead]["kind"]) == "conveyor" and buildings[ahead]["rot"] == b["rot"]:
			to.append(ahead)
		for n: Vector2i in to:
			(joined[c] as Array).append(n)
			(joined[n] as Array).append(c)
			_edge((node_of[c] as Vector2i).x, (node_of[n] as Vector2i).x, false, 1.0, 0.95, 0.0)


## The cell beside a corner whose mover points into it, or the corner itself when there is none.
static func corner_feed(c: Vector2i, buildings: Dictionary) -> Vector2i:
	for turn: int in [1, 3]:
		var n: Vector2i = c + BuildingDB.dir_of(int(buildings[c]["rot"]) + turn)
		if buildings.has(n) and BuildingDB.MOVERS.has(buildings[n]["kind"]) and n + BuildingDB.dir_of(buildings[n]["rot"]) == c:
			return n
	return c


func _join_belt(c: Vector2i, buildings: Dictionary) -> void:
	var b: Dictionary = buildings[c]
	if BuildingDB.like(b["kind"]) != "pulley" or not b.has("link"):
		return
	var other: Vector2i = b["link"]
	if belt_problem(buildings, c, other) != "":
		hints[c] = "Belt is off: %s" % belt_problem(buildings, c, other)
		return
	(joined[c] as Array).append(other)
	(joined[other] as Array).append(c)
	_edge((node_of[c] as Vector2i).x, (node_of[other] as Vector2i).x, true,
		_axis_sign(b, b["rot"]) * _axis_sign(buildings[other], buildings[other]["rot"]),
		BuildingDB.BELT_EFF, minf(belt_nm(b["kind"]), belt_nm(buildings[other]["kind"])))


static func belt_nm(kind: String) -> float:
	return BuildingDB.INFO[kind].get("nm", BuildingDB.BELT_NM)


## Why a belt cannot run between two pulleys, or "".
static func belt_problem(buildings: Dictionary, a: Vector2i, b: Vector2i) -> String:
	if a == b:
		return "a belt needs two pulleys"
	for c: Vector2i in [a, b]:
		if not buildings.has(c) or BuildingDB.like(buildings[c]["kind"]) != "pulley":
			return "the other pulley is gone"
	var ra: int = buildings[a]["rot"]
	if ra % 2 != int(buildings[b]["rot"]) % 2:
		return "the pulleys must be parallel"
	var d: Vector2i = b - a
	var along: int = d.x if ra % 2 == 0 else d.y
	var across: int = absi(d.y if ra % 2 == 0 else d.x)
	if along != 0:
		return "the pulleys must sit side by side, not one behind the other"
	if across > BuildingDB.BELT_MAX:
		return "too far apart (%d m, at most %d m)" % [across, BuildingDB.BELT_MAX]
	var step: Vector2i = Vector2i(signi(d.x), signi(d.y))
	for i in range(1, across):
		if buildings.has(a + step * i):
			return "%s is in the way" % BuildingDB.display_name(buildings[a + step * i]["kind"])
	return ""


## Text for a native node status (MECH_NET_LOOP ...), "" when sound.
static func status_text(status: int) -> String:
	match status:
		0: return ""
		-20: return "The shafts form a closed loop, so they lock each other. Remove one connection."
		-22: return "Too many gear steps in a row: the speed ratio is beyond what the parts can take."
	return "The mechanics core rejected this line (%d)" % status
