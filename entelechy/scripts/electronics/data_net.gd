class_name DataNet
extends RefCounted
## Data cables. Whoever hangs on one has an address from 1 to 250 and may send single bytes to another address, or
## to 0 for all. A byte is good for 60 m of cable, through any number of controllers; a hub with current sends it
## on as fresh as it came. All that hangs together shares 200 bytes a second. Newer machines send frames, see PlcTalk:
## a frame takes as long as its bytes, and nobody else can speak meanwhile.

const REACH: float = 60.0
const RATE: int = 20 # bytes in one step, for each net
const QUEUE: int = 64
const ADDRESSES: int = 250

var boards: Electronics = null
var lost: Dictionary = {} # sender -> address that nobody answers to

var _next_to: Dictionary = {} # cell -> [[cell, metres]]
var _net_of: Dictionary = {}
var _waiting: Dictionary = {} # cell -> [[to, byte]]
var _reach: Dictionary = {} # cell -> cells it reaches
var _hubs: Dictionary = {} # cell -> had current
var _turn: int = 0
var _debt: Dictionary = {} # net -> bytes of a long frame that are still on their way
var used: Dictionary = {} # net -> share of what it can carry, over the last seconds


func _init(e: Electronics) -> void:
	boards = e


func refresh(cells: Array) -> void:
	var all: Dictionary = boards.plant.session.buildings
	_next_to.clear()
	_net_of.clear()
	_reach.clear()
	_hubs.clear()
	var taken: Dictionary = {}
	_debt.clear()
	used.clear()
	var fresh: Array = []
	for c: Vector2i in cells:
		if not BuildingDB.INFO[all[c]["kind"]].has("data"):
			continue
		_next_to.get_or_add(c, [])
		if all[c]["kind"] == "data_hub":
			_hubs[c] = powered(c)
		elif int(all[c].get("node", 0)) > 0:
			taken[int(all[c]["node"])] = true
		else:
			fresh.append(c)
	for c: Vector2i in fresh:
		var n: int = 1
		while taken.has(n) and n < ADDRESSES:
			n += 1
		taken[n] = true
		all[c]["node"] = n
	for c: Vector2i in _next_to.keys():
		for l: Dictionary in all[c].get("links", []):
			if BuildingDB.LINKS.get(l["item"], "") == "data" and _next_to.has(l["to"]):
				_next_to[c].append([l["to"], float(l["n"])])
				_next_to[l["to"]].append([c, float(l["n"])])
	for c: Vector2i in _next_to:
		if _net_of.has(c):
			continue
		var group: Array = [c]
		_net_of[c] = c
		for at: Vector2i in group: # grows while it is walked
			for x: Array in _next_to[at]:
				if not _net_of.has(x[0]):
					_net_of[x[0]] = c
					group.append(x[0])


func powered(c: Vector2i) -> bool:
	return float(boards.plant.session.buildings[c].get("heat", 0.0)) > 1.0


## Everyone a byte from here still reaches.
func reach(from: Vector2i) -> Dictionary:
	if _reach.has(from):
		return _reach[from]
	var best: Dictionary = {from: 0.0}
	var todo: Array = [from]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_front()
		if _hubs.has(c) and not _hubs[c]:
			continue
		var gone: float = 0.0 if _hubs.has(c) else best[c]
		for x: Array in _next_to[c]:
			var far: float = gone + float(x[1])
			if far <= REACH and far < float(best.get(x[0], INF)):
				best[x[0]] = far
				todo.append(x[0])
	best.erase(from)
	_reach[from] = best
	return best


## Whether somebody with this address answers from here.
func finds(c: Vector2i, a: int) -> bool:
	return _next_to.has(c) and reach(c).keys().any(func(n: Vector2i) -> bool: return boards.runs.has(n) and int(boards.plant.session.buildings[n].get("node", 0)) == a)


## Everyone who hangs on the same cables: how many.
func others(c: Vector2i) -> int:
	return reach(c).keys().filter(func(n: Vector2i) -> bool: return not _hubs.has(n)).size() if _next_to.has(c) else 0


func same_address(c: Vector2i) -> bool:
	var all: Dictionary = boards.plant.session.buildings
	return _next_to.has(c) and reach(c).keys().any(func(n: Vector2i) -> bool: return not _hubs.has(n) and all[n].get("node", 0) == all[c].get("node", 0))


func step() -> void:
	if _next_to.is_empty():
		return
	for c: Vector2i in _hubs:
		if powered(c) != _hubs[c]:
			_hubs[c] = not _hubs[c]
			_reach.clear()
	var all: Dictionary = boards.plant.session.buildings
	var left: Dictionary = {}
	for net: Vector2i in _debt.keys():
		left[net] = RATE - int(_debt[net])
		_debt.erase(net)
	var cells: Array = boards.runs.keys()
	_turn += 1
	for i in cells.size():
		var c: Vector2i = cells[(i + _turn) % cells.size()]
		if not _next_to.has(c):
			boards.runs[c].post() if boards.runs[c].has_method("post") else null
			continue
		var queue: Array = _waiting.get_or_add(c, [])
		queue.append_array(boards.runs[c].post())
		queue.resize(mini(queue.size(), QUEUE))
		var net: Vector2i = _net_of[c]
		var sent: int = 0
		while not queue.is_empty() and int(left.get(net, RATE)) > 0:
			var x: Array = queue.pop_front()
			left[net] = int(left.get(net, RATE)) - (PlcTalk.size_of(x[1]) if x[1] is Dictionary else 1)
			var found: bool = false
			for n: Vector2i in reach(c):
				if boards.runs.has(n) and (x[0] == 0 or all[n].get("node", 0) == x[0]):
					found = true
					if not x[1] is Dictionary:
						boards.runs[n].hear(int(all[c]["node"]), x[1])
					elif boards.runs[n].has_method("hear_frame"):
						boards.runs[n].hear_frame(int(all[c]["node"]), x[1])
			if found:
				sent += 1
				lost.erase(c)
			else:
				lost[c] = x[0]
		if sent > 0:
			boards.plant.session.count_stat("bytes_sent", sent)
	for net: Vector2i in left:
		if int(left[net]) < 0:
			_debt[net] = -int(left[net])
	for net: Vector2i in _net_of.values():
		used[net] = lerpf(used.get(net, 0.0), (RATE - int(left.get(net, RATE))) / float(RATE), 0.02)


## How full the cable of a machine is, 0 to 1.
func busy(c: Vector2i) -> float:
	return clampf(used.get(_net_of.get(c), 0.0), 0.0, 1.0)


func has(c: Vector2i) -> bool:
	return _next_to.has(c)
