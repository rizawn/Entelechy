class_name Earthworks
extends RefCounted
## Taking ground down to a level, and no deeper. A grid point lowered by one metre is one cubic metre and one piece of
## soil, the same as a spade gives. What is built stays, and so does the ground at the water's edge.

const CHARGE_SIDE: int = 8
const CHARGE_DEEP: float = 6.0
const CHARGE_M3: float = 16.0
const EDGE: float = 0.2 # metres above the water that stay
const GROWS: PackedStringArray = ["tree", "latex_tree", "rock", "bush"] # what goes with the ground; ore stays
const BENCH: float = 0.5 # metres off one point in one run


## What there is to do on these cells for the level y:
##   {y, cut: {grid point: height it goes down to}, low: {grid point: height it could be filled to}, kept: points
##    that stay because something is built there, wet: because of the water, deep: that would have to go deeper than
##    `deep`, volume: m3 to take away, fill: m3 missing, grows: [[id, grid point]]}
static func survey(build: BuildManager, lo: Vector2i, hi: Vector2i, y: float, deep: float) -> Dictionary:
	var gen: WorldGen = build.chunks.gen
	var water: float = gen.water_level() + EDGE
	var built: Dictionary = {}
	var s: GameSession = build.session
	for k: Vector3i in s.site_cells:
		built[Vector2i(k.x, k.y)] = true
	for z in range(lo.y - 1, hi.y + 2):
		for x in range(lo.x - 1, hi.x + 2):
			var c: Vector2i = Vector2i(x, z)
			if s.buildings.has(c) or s.covers.has(c) or build.rules.by_cell.get(c, []).any(func(k: Vector3i) -> bool: return k.z < BuildParts.SLOT_COUNT):
				built[c] = true
	var out: Dictionary = {"y": y, "cut": {}, "low": {}, "kept": 0, "wet": 0, "deep": 0, "volume": 0.0, "fill": 0.0, "grows": []}
	for z in range(lo.y, hi.y + 2):
		for x in range(lo.x, hi.x + 2):
			var v: Vector2i = Vector2i(x, z)
			var now: float = gen.height(x, z)
			var off: bool = absf(now - y) > 0.005
			if [v, v - Vector2i(1, 0), v - Vector2i(0, 1), v - Vector2i.ONE].any(func(c: Vector2i) -> bool: return built.has(c)):
				out["kept"] += int(off)
				built[[v]] = true
				continue
			if not off:
				continue
			var nature: float = gen.raw(x, z)
			if minf(nature, y) < water:
				out["wet"] += 1
				continue
			var to: float = clampf(y, nature - deep, nature + deep)
			out["deep"] += int(to != y)
			if to < now - 0.005:
				out["cut"][v] = to
				out["volume"] += now - to
			elif to > now + 0.005:
				out["low"][v] = to
				out["fill"] += to - now
	var a: Vector2i = WorldGen.chunk_of(Vector3(lo.x, 0, lo.y))
	var b: Vector2i = WorldGen.chunk_of(Vector3(hi.x + 1, 0, hi.y + 1))
	for cz in range(a.y, b.y + 1):
		for cx in range(a.x, b.x + 1):
			for r: Dictionary in build.chunks.growth(Vector2i(cx, cz)):
				var at: Vector2i = Vector2i(roundi(r["pos"].x), roundi(r["pos"].z))
				if GROWS.has(r["kind"]) and at.x >= lo.x and at.y >= lo.y and at.x <= hi.x + 1 and at.y <= hi.y + 1 and not built.has([at]):
					out["grows"].append([r["id"], at])
	return out


## Takes up to `most` cubic metres off the highest places. Returns how many it were.
static func cut(build: BuildManager, work: Dictionary, most: float) -> float:
	var gen: WorldGen = build.chunks.gen
	var goal: Dictionary = work["cut"]
	var now: Dictionary = {}
	for v: Vector2i in goal.keys():
		var h: float = gen.height(v.x, v.y)
		if h <= float(goal[v]) + 0.005:
			goal.erase(v)
		else:
			now[v] = h
	var order: Array = now.keys()
	order.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return now[p] > now[q])
	var got: float = 0.0
	var to: Dictionary = {}
	while got < most - 0.0001 and not goal.is_empty():
		for v: Vector2i in order:
			var off: float = minf(minf(float(now[v]) - float(goal.get(v, now[v])), BENCH), most - got)
			if off > 0.0:
				now[v] -= off
				to[v] = now[v]
				got += off
				if now[v] <= float(goal[v]) + 0.0001:
					to[v] = goal[v]
					goal.erase(v)
	_shape(build, work, to)
	return got


## Fills low places with up to `most` cubic metres, from below. Returns how many went in.
static func fill(build: BuildManager, work: Dictionary, most: float) -> float:
	var gen: WorldGen = build.chunks.gen
	var goal: Dictionary = work["low"]
	var order: Array = goal.keys()
	order.sort_custom(func(p: Vector2i, q: Vector2i) -> bool: return gen.height(p.x, p.y) < gen.height(q.x, q.y))
	var used: float = 0.0
	var to: Dictionary = {}
	for v: Vector2i in order:
		var h: float = gen.height(v.x, v.y)
		var by: float = minf(float(goal[v]) - h, most - used)
		if by > 0.0:
			to[v] = h + by
			used += by
		if h + maxf(by, 0.0) >= float(goal[v]) - 0.0001:
			goal.erase(v)
	_shape(build, work, to)
	return used


static func _shape(build: BuildManager, work: Dictionary, to: Dictionary) -> void:
	var done: bool = work["cut"].is_empty()
	work["grows"] = (work["grows"] as Array).filter(func(g: Array) -> bool:
		if done or to.has(g[1]):
			build.chunks.clear(g[0])
			return false
		return true)
	if not to.is_empty():
		build.chunks.reshape(to)
		build.session.dirty = true


## The square behind an excavator, [lowest cell, highest cell].
static func square(cell: Vector2i, b: Dictionary) -> Array:
	var side: int = BuildingDB.INFO[b["kind"]]["levels"][0]
	var back: Vector2i = -BuildingDB.dir_of(b["rot"])
	var near: Vector2i = BuildingDB.ground(BuildingDB.beyond(cell, b, int(b["rot"]) + 2))
	var across: Vector2i = Vector2i(back.y, back.x).abs() * (side / 2)
	var p: Vector2i = near - across
	var q: Vector2i = near + back * (side - 1) + across
	return [p.min(q), p.max(q)]


## The level an excavator works to.
static func level_of(build: BuildManager, cell: Vector2i) -> float:
	var y: float = build.base_y(cell) + SiteWork.LIFTS[int(build.session.buildings[cell].get("set", 0)) % SiteWork.LIFTS.size()]
	return maxf(y, build.chunks.gen.water_level() + EDGE)
