class_name Rails
extends RefCounted
## The track: which piece leads to which, where a point on it lies, and what is wired to it.
## A place on the track is [cell, leg, metres along the leg, 1 or -1 for the way it looks].

## Kind -> its legs in its own frame: [cell and side it starts at, cell and side it ends at, metres].
## A switch has a second leg, taken while it is set over.
const RADIUS: float = 2.5
const PIECES: Dictionary = {
	"rail": [[[Vector2i.ZERO, 2], [Vector2i.ZERO, 0], 1.0]],
	"rail_buffer": [[[Vector2i.ZERO, 2], [], 0.6]],
	"rail_curve": [[[Vector2i.ZERO, 2], [Vector2i(2, 2), 1], RADIUS * PI / 2.0]],
	"rail_switch": [[[Vector2i.ZERO, 2], [Vector2i(2, 0), 0], 3.0], [[Vector2i.ZERO, 2], [Vector2i(2, 2), 1], RADIUS * PI / 2.0]],
	"rail_switch_left": [[[Vector2i.ZERO, 2], [Vector2i(2, 0), 0], 3.0], [[Vector2i.ZERO, 2], [Vector2i(2, -2), 3], RADIUS * PI / 2.0]],
}
const STEP_MAX: float = 0.3 # metres two pieces may differ in height
const WIRE_Y: float = 3.3 # contact wire above the foot of its mast
const REACH: float = 0.55 # how far beside its middle a collector still touches the wire

## What runs on it: metres between couplings, kg empty, pieces it holds.
const CARS: Dictionary = {
	"ore_wagon": {"length": 2.6, "axle": 0.75, "mass": 800.0, "holds": 200},
	"mixer_wagon": {"length": 3.2, "axle": 0.85, "mass": 1500.0, "holds": 120, "only": "wet_concrete", "pours": [4.0, 0.25]},
	"electric_locomotive": {"length": 3.2, "axle": 0.85, "mass": 2000.0, "el": {"type": "dc_motor", "posts": ["+", "-"], "v": 600.0, "w": 6000.0, "rpm": 600.0, "eff": 0.88}},
}

var session: GameSession = null
var height: Callable = Callable() # cell -> ground a machine stands on
var _heights: Dictionary = {} # what it said since the last change, for it is slow to work out
var group: Dictionary = {} # piece -> number of the track it belongs to
var feeders: Dictionary = {} # number of a track -> [rail feeders bonded to it]
var stations: Array = [] # [station, piece beside it]
var signals: Dictionary = {} # piece -> [signals beside it]
var wires: Array = [] # [from, to, mast, mast, cable] of every contact wire over the track

var _ends: Dictionary = {} # [cell, side] -> piece that ends there


static func is_track(kind: String) -> bool:
	return PIECES.has(kind)


## Call when buildings changed.
func refresh() -> void:
	_heights.clear()
	_ends.clear()
	group.clear()
	feeders.clear()
	wires.clear()
	stations.clear()
	signals.clear()
	var all: Dictionary = session.buildings
	for c: Vector2i in all:
		for leg: Array in PIECES.get(all[c]["kind"], []):
			for i in 2:
				if not (leg[i] as Array).is_empty():
					_ends[_end(c, leg[i])] = c
	for c: Vector2i in all:
		if is_track(all[c]["kind"]) and not group.has(c):
			var number: int = group.size()
			var open: Array[Vector2i] = [c]
			group[c] = number
			while not open.is_empty():
				var at: Vector2i = open.pop_back()
				for leg: Array in PIECES[all[at]["kind"]]:
					for i in 2:
						var n: Variant = _beyond(at, leg[i])
						if n != null and not group.has(n):
							group[n] = number
							open.append(n)
	for c: Vector2i in all:
		if all[c]["kind"] == "rail_feeder" and beside(c) != null:
			(feeders.get_or_add(group[beside(c)], []) as Array).append(c)
		elif all[c]["kind"] == "rail_station" and beside(c) != null:
			stations.append([c, beside(c)])
		elif all[c]["kind"] == "rail_signal" and beside(c) != null:
			(signals.get_or_add(beside(c), []) as Array).append(c)
		elif all[c]["kind"] == "catenary_mast":
			for l: Dictionary in all[c].get("links", []):
				if l["item"] == "contact_wire" and all[l["to"]]["kind"] == "catenary_mast":
					wires.append([over(c), over(l["to"]), c, l["to"], l])


## The piece of track in front of a machine beside it, or null.
func beside(c: Vector2i) -> Variant:
	var at: Vector2i = c + BuildingDB.dir_of(session.buildings[c]["rot"])
	at = session.covers.get(at, at)
	return at if session.buildings.has(at) and is_track(session.buildings[at]["kind"]) else null


## Where a mast holds its wire.
func over(mast: Vector2i) -> Vector3:
	var d: Vector2i = BuildingDB.dir_of(session.buildings[mast]["rot"])
	return Vector3(mast.x + 0.5 + d.x, float(_height(mast)) + WIRE_Y, mast.y + 0.5 + d.y)


func _end(c: Vector2i, e: Array) -> Array:
	var rot: int = session.buildings[c]["rot"]
	return [c + BuildingDB.turned(e[0], rot), posmod(int(e[1]) + rot, 4)]


func _beyond(c: Vector2i, e: Array) -> Variant:
	if e.is_empty():
		return null
	var end: Array = _end(c, e)
	var n: Variant = _ends.get([end[0] + BuildingDB.DIRS[end[1]], posmod(int(end[1]) + 2, 4)])
	return n if n != null and absf(_height(n) - _height(c)) <= STEP_MAX else null


# ---------------------------------------------------------------- places

## The way from a place, `by` 1 as it looks or -1 back: {segs: [[piece, leg, from, 1 or -1, metres so far, metres of it]],
## end: metres to the end of the track, INF when it is farther than `far`}.
func path(at: Array, by: int, far: float) -> Dictionary:
	var segs: Array = []
	var here: Array = at.duplicate()
	here[3] = int(here[3]) * by
	var way: float = 0.0
	while way < far:
		var rest: float = length(here) - float(here[2]) if int(here[3]) > 0 else float(here[2])
		segs.append([here[0], here[1], here[2], here[3], way, rest])
		way += rest
		if walk(here, rest + 0.0001) > 0.0:
			return {"segs": segs, "end": way}
	return {"segs": segs, "end": INF}


func _height(c: Vector2i) -> float:
	if not _heights.has(c):
		_heights[c] = float(height.call(c))
	return _heights[c]


func length(at: Array) -> float:
	return PIECES[session.buildings[at[0]]["kind"]][at[1]][2]


## Moves a place `by` metres (back when below zero). Returns the metres it could not go.
func walk(at: Array, by: float) -> float:
	at[2] = float(at[2]) + by * int(at[3])
	while true:
		var long: float = length(at)
		var past: float = -float(at[2]) if float(at[2]) < 0.0 else float(at[2]) - long if float(at[2]) > long else 0.0
		if past <= 0.0:
			return 0.0
		var out: int = 0 if float(at[2]) < 0.0 else 1
		var leg: Array = PIECES[session.buildings[at[0]]["kind"]][at[1]]
		var n: Variant = _beyond(at[0], leg[out])
		if n == null:
			at[2] = 0.0 if out == 0 else long
			return past * signf(by)
		var from: Array = _end(at[0], leg[out])
		var came: Array = [from[0] + BuildingDB.DIRS[from[1]], posmod(int(from[1]) + 2, 4)]
		var legs: Array = PIECES[session.buildings[n]["kind"]]
		var into: Array = [] # [leg, end] that begin here
		for i in legs.size():
			for k in 2:
				if not (legs[i][k] as Array).is_empty() and _end(n, legs[i][k]) == came:
					into.append([i, k])
		var way: Array = into[mini(int(session.buildings[n].get("on", false)), into.size() - 1)]
		var forward: int = 1 if by > 0.0 else -1
		at[0] = n
		at[1] = way[0]
		at[2] = past if way[1] == 0 else float(legs[way[0]][2]) - past
		at[3] = (1 if way[1] == 0 else -1) * forward
	return 0.0


## A place `by` metres on; {at, left} with the metres that were missing.
func ahead(at: Array, by: float) -> Dictionary:
	var to: Array = at.duplicate()
	return {"left": walk(to, by), "at": to}


## The point in the world, on top of the sleepers.
func point(at: Array) -> Vector3:
	var c: Vector2i = at[0]
	var b: Dictionary = session.buildings[c]
	var leg: Array = PIECES[b["kind"]][at[1]]
	var s: float = at[2]
	var own: Vector2 = Vector2(s - 0.5, 0.0)
	if not (leg[1] as Array).is_empty() and int(leg[1][1]) % 2 == 1:
		var turn: float = s / RADIUS
		own = Vector2(-0.5 + RADIUS * sin(turn), (RADIUS - RADIUS * cos(turn)) * (1.0 if int(leg[1][1]) == 1 else -1.0))
	own = own.rotated(int(b["rot"]) * PI * 0.5)
	var share: float = s / float(leg[2])
	return Vector3(c.x + 0.5 + own.x, lerpf(_edge(c, leg[0]), _edge(c, leg[1]), share), c.y + 0.5 + own.y)


## Height of the rail where two pieces meet.
func _edge(c: Vector2i, e: Array) -> float:
	var y: float = _height(c)
	var n: Variant = _beyond(c, e)
	return y if n == null else (y + _height(n)) * 0.5


## Metres gained per metre along the way it looks.
func slope(at: Array) -> float:
	var leg: Array = PIECES[session.buildings[at[0]]["kind"]][at[1]]
	return (_edge(at[0], leg[1]) - _edge(at[0], leg[0])) / float(leg[2]) * int(at[3])


## A place in the middle of a piece, looking the way of its leg.
func middle(c: Vector2i) -> Array:
	return [c, 0, float(PIECES[session.buildings[c]["kind"]][0][2]) * 0.5, 1]


## The contact wire over a point, [] for none; the nearer mast comes first.
func wire_over(p: Vector3) -> Array:
	for w: Array in wires:
		if w[4].get("burnt", false):
			continue
		var a: Vector3 = w[0]
		var b: Vector3 = w[1]
		var on: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(a.x, a.z), Vector2(b.x, b.z))
		if on.distance_to(Vector2(p.x, p.z)) <= REACH and absf(lerpf(a.y, b.y, 0.5) - p.y - WIRE_Y) < 1.0:
			return [w[2], w[3]] if on.distance_squared_to(Vector2(a.x, a.z)) < on.distance_squared_to(Vector2(b.x, b.z)) else [w[3], w[2]]
	return []
