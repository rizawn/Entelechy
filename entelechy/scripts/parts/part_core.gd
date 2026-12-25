class_name PartCore
extends RefCounted
## Parts made to measure and how they fit together. One part on each line, then what is joined to what:
##
##   gear PINION steel teeth=16 module=2 width=20 bore=15
##   shaft IN steel diameter=15 length=120
##   join PINION IN                 the bore has to be as wide as the shaft is thick
##   join PINION WHEEL              two gears mesh when their module is the same
##   turn IN OUT                    the way of the power: first and last part of a train
##
## Measures are whole millimetres unless KINDS says something else. Every number that comes out follows from them and
## from the material: weight, what stock it takes, what it may carry. Sizes are of this world, not of a handbook.
##
## Tests: PINION.BORE=16  OK?0  PINION.KG?0.3~0.1  RATIO?-0.5  IN.RPM=1000  OUT.RPM?-500  OUT.NM?  SAFE?>1  CENTRE?48

## kg in a cm3, N/mm2 it bears in twist and in bending, how well it slides (share lost where it rubs), the stock it is cut from
const STUFF: Dictionary = {
	"steel": [7.85e-3, 60.0, 160.0, 0.02, "steel_stock"], "bronze": [8.8e-3, 30.0, 70.0, 0.02, "bronze_stock"], "polymer": [1.2e-3, 9.0, 30.0, 0.04, "polymer_stock"],
}
const PIECE_CM3: float = 100.0
## Widths a V-belt is made in, mm -> N it may pull with
const BELTS: Dictionary = {10: 120.0, 13: 250.0, 17: 480.0, 22: 900.0}
const THREADS: Array = [4, 5, 6, 8, 10, 12, 16, 20]
const PROFILES: Array = [40, 60, 80, 100]

## kind -> measure: [usual, least, most]. A usual one of null must be written.
const KINDS: Dictionary = {
	"gear": {"teeth": [null, 12, 120], "module": [null, 1, 6], "width": [20, 4, 120], "bore": [0, 0, 100]},
	"shaft": {"diameter": [null, 6, 120], "length": [null, 10, 2000]},
	"coupling": {"bore": [null, 6, 100], "other": [null, 6, 100], "rating": [null, 1, 5000]},
	"pulley": {"diameter": [null, 30, 600], "bore": [null, 6, 100], "profile": [13, 10, 22], "grooves": [1, 1, 6]},
	"belt": {"length": [null, 200, 6000], "profile": [13, 10, 22], "count": [1, 1, 6]},
	"bearing": {"bore": [null, 6, 120], "mount": [null, 30, 400], "hole": [9, 4, 22], "class": [1, 1, 3]},
	"bracket": {"width": [null, 20, 500], "height": [null, 20, 500], "thickness": [6, 2, 40], "holes": [2, 1, 8], "hole": [9, 4, 40], "edge": [15, 4, 200]},
	"flange": {"diameter": [null, 40, 400], "bore": [null, 6, 300], "circle": [null, 20, 380], "holes": [4, 3, 16], "hole": [9, 4, 40], "thickness": [12, 4, 60]},
	"spacer": {"diameter": [null, 8, 200], "bore": [null, 4, 190], "length": [null, 1, 500]},
	"bolt": {"thread": [null, 4, 20], "length": [null, 8, 200]},
	"plate": {"width": [null, 20, 1000], "height": [null, 20, 1000], "thickness": [10, 2, 60], "holes": [4, 0, 16], "hole": [9, 4, 60], "edge": [15, 4, 300]},
	"frame": {"span": [null, 100, 3000], "profile": [40, 40, 100], "mounts": [2, 2, 12], "thread": [8, 4, 20]},
	"screw": {"diameter": [null, 8, 80], "pitch": [null, 1, 40], "length": [null, 50, 3000]},
	"guide": {"length": [null, 50, 3000], "class": [1, 1, 3], "carriage": [60, 20, 400]},
	"housing": {"length": [null, 60, 800], "width": [null, 40, 800], "height": [null, 40, 800], "wall": [8, 2, 40]},
}
const LOADS: Array = [0.0, 2000.0, 8000.0, 25000.0] # N of a class of bearings and guides
const MOST: int = 40

var parts: Dictionary = {} # name -> {kind, of, line, measure: value ...}
var joins: Array = [] # [a, b, line]
var train: Array = [] # [first, last]
var faults: Array = [] # [[line, words]]: what cannot be read or made
var rpm: float = 0.0
var nm: float = 0.0


static func read(text: String) -> PartCore:
	var c: PartCore = PartCore.new()
	var rows: PackedStringArray = text.split("\n")
	for n in rows.size():
		var w: PackedStringArray = rows[n].get_slice("//", 0).strip_edges().split(" ", false)
		if w.is_empty():
			continue
		var bad: String = c._row(w, n + 1)
		if bad != "":
			c.faults.append([n + 1, bad])
	if c.parts.is_empty():
		c.faults.append([1, "it has no part"])
	if c.parts.size() > MOST:
		c.faults.append([1, "at most %d parts" % MOST])
	if c.faults.is_empty():
		for name: String in c.parts:
			var bad: String = c.wrong(name)
			if bad != "":
				c.faults.append([c.parts[name]["line"], bad])
		for j: Array in c.joins:
			var bad: String = c.misfit(j[0], j[1])
			if bad != "":
				c.faults.append([j[2], bad])
		if c.faults.is_empty() and not c.train.is_empty() and c.path().is_empty():
			c.faults.append([c.train[2], "nothing leads from %s to %s" % [c.train[0], c.train[1]]])
	return c


func _row(w: PackedStringArray, line: int) -> String:
	if w[0] in ["join", "turn"]:
		if w.size() != 3 or not parts.has(w[1]) or not parts.has(w[2]) or w[1] == w[2]:
			return "write it like: %s ONE OTHER, both above this line" % w[0]
		if w[0] == "turn":
			train = [w[1], w[2], line]
		else:
			joins.append([w[1], w[2], line])
		return ""
	if not KINDS.has(w[0]):
		return "nobody knows %s" % w[0]
	if w.size() < 3 or not w[1].is_valid_ascii_identifier() or parts.has(w[1]) or w[1] in ["OK", "SAFE", "RATIO", "KG", "CENTRE", "EFF"]:
		return "write it like: %s NAME steel ...; every name once" % w[0]
	if not STUFF.has(w[2]):
		return "it is made of one of: %s" % ", ".join(PackedStringArray(STUFF.keys()))
	var p: Dictionary = {"kind": w[0], "of": w[2], "line": line}
	for x: String in w.slice(3):
		var k: String = x.get_slice("=", 0)
		if not (KINDS[w[0]] as Dictionary).has(k):
			return "a %s has no %s; it has %s" % [w[0], k, ", ".join(PackedStringArray(KINDS[w[0]].keys()))]
		if not x.get_slice("=", 1).is_valid_int():
			return "%s wants a whole number" % k
		p[k] = x.get_slice("=", 1).to_int()
	for k: String in KINDS[w[0]]:
		if not p.has(k):
			if KINDS[w[0]][k][0] == null:
				return "how much is its %s?" % k
			p[k] = KINDS[w[0]][k][0]
	parts[w[1]] = p
	return ""


# ---------------------------------------------------------------- one part

## Why it cannot be made like that, "" when it can.
func wrong(name: String) -> String:
	return wrong_of(parts[name])


static func wrong_of(p: Dictionary) -> String:
	var kind: String = p["kind"]
	for k: String in KINDS[kind]:
		if int(p[k]) < int(KINDS[kind][k][1]) or int(p[k]) > int(KINDS[kind][k][2]):
			return "the %s of a %s is %d to %d" % [k, kind, KINDS[kind][k][1], KINDS[kind][k][2]]
	match kind:
		"gear":
			if p["bore"] > p["module"] * (p["teeth"] - 2.5) - 4 * p["module"]:
				return "the bore leaves no ring below the teeth"
			if p["width"] > 20 * p["module"]:
				return "a tooth is at most twenty times as wide as its module"
		"shaft":
			if p["length"] > 60 * p["diameter"]:
				return "so thin and long it would whip: at most sixty times its diameter"
		"coupling":
			if p["rating"] > most_nm(p):
				return "its bore bears %d N*m, no more" % int(most_nm(p))
		"pulley", "belt":
			if not BELTS.has(p["profile"]):
				return "belts are 10, 13, 17 or 22 mm wide"
			if kind == "pulley" and p["bore"] > p["diameter"] * 0.6:
				return "the bore leaves nothing below the groove"
			if kind == "pulley" and p["diameter"] < p["profile"] * 5:
				return "a belt that wide does not bend round it: at least five times its width"
		"bearing":
			if p["mount"] < p["bore"] * 2 + p["hole"] * 2:
				return "the bolts would sit in the bearing: mount at least twice the bore and twice the hole"
		"bracket", "plate":
			if p["holes"] > 0 and (p["edge"] < p["hole"] * 0.75 or grid(p).is_empty()):
				return "a hole would run out of its edge or into another"
		"flange":
			if p["circle"] + p["hole"] * 2 > p["diameter"] or p["circle"] - p["hole"] * 2 < p["bore"]:
				return "the holes have to lie between bore and edge, one hole away from both"
			if PI * p["circle"] / p["holes"] < p["hole"] * 2:
				return "so many holes do not fit on that circle"
		"spacer":
			if p["bore"] > p["diameter"] - 2:
				return "its wall is at least a millimetre"
		"bolt":
			if not THREADS.has(p["thread"]):
				return "threads are %s" % ", ".join(PackedStringArray(THREADS.map(func(t: int) -> String: return str(t))))
			if p["length"] < p["thread"]:
				return "at least as long as its thread is thick"
		"frame":
			if not PROFILES.has(p["profile"]) or not THREADS.has(p["thread"]):
				return "profiles are 40, 60, 80 or 100 mm, their threads the usual ones"
			if p["span"] / (p["mounts"] - 1) < p["thread"] * 3:
				return "the mounts would touch each other"
		"screw":
			if p["pitch"] > p["diameter"]:
				return "a thread is not steeper than it is thick"
			if p["length"] > p["diameter"] * 50:
				return "so thin and long it would bend away: at most fifty times its diameter"
		"guide":
			if p["carriage"] > p["length"] - 10:
				return "the carriage needs a way to go"
		"housing":
			if p["wall"] * 4 > mini(p["width"], mini(p["length"], p["height"])):
				return "with such walls there is no room inside"
	return ""


## Middles of the holes of a plate or bracket: in the corners, then along the edges. [] when they do not fit.
static func grid(p: Dictionary) -> Array[Vector2]:
	var e: float = p["edge"]
	var w: float = p["width"] - 2.0 * e
	var h: float = p["height"] - 2.0 * e
	var many: int = p["holes"]
	if w < 0.0 or h < 0.0:
		return []
	var across: int = 1 if many == 1 else ceili(many / 2.0)
	var out: Array[Vector2] = []
	for i in many:
		var row: int = 0 if many <= 2 else i / across
		var col: int = i % across if many > 2 else i
		var cols: int = (across if row == 0 else many - across) if many > 2 else many
		out.append(Vector2(e + (w * col / (cols - 1) if cols > 1 else w * 0.5), e + (h * row if many > 2 else h * 0.5)))
	for i in out.size():
		for k in i:
			if out[i].distance_to(out[k]) < p["hole"] * 1.5:
				return []
	return out


static func _disc(d: float) -> float: # cm2
	return PI / 400.0 * d * d


## cm3 it has when it is done.
static func volume(p: Dictionary) -> float:
	match String(p["kind"]):
		"gear":
			return (_disc(p["module"] * p["teeth"]) - _disc(p["bore"])) * p["width"] / 10.0
		"shaft":
			return _disc(p["diameter"]) * p["length"] / 10.0
		"coupling":
			var d: float = maxi(p["bore"], p["other"]) * 2.0
			return (_disc(d) * d * 1.5 - (_disc(p["bore"]) + _disc(p["other"])) * d * 0.75) / 10.0
		"pulley":
			return (_disc(p["diameter"]) - _disc(p["bore"])) * p["grooves"] * p["profile"] * 1.2 / 10.0 * 0.8
		"belt":
			return p["length"] * p["profile"] * p["profile"] * 0.6 / 1000.0 * p["count"]
		"bearing":
			return (p["mount"] + 3.0 * p["hole"]) * p["bore"] * 1.2 * p["bore"] * 0.8 / 1000.0
		"bracket":
			return (p["width"] + p["height"]) * 40.0 * p["thickness"] / 1000.0 - _disc(p["hole"]) * p["thickness"] / 10.0 * p["holes"]
		"plate":
			return p["width"] * p["height"] * p["thickness"] / 1000.0 - _disc(p["hole"]) * p["thickness"] / 10.0 * p["holes"]
		"flange":
			return (_disc(p["diameter"]) - _disc(p["bore"]) - _disc(p["hole"]) * p["holes"]) * p["thickness"] / 10.0
		"spacer":
			return (_disc(p["diameter"]) - _disc(p["bore"])) * p["length"] / 10.0
		"bolt":
			return _disc(p["thread"]) * p["length"] / 10.0 + _disc(p["thread"] * 1.7) * p["thread"] * 0.065
		"frame":
			return p["span"] * p["profile"] * p["profile"] * 0.28 / 1000.0
		"screw":
			return _disc(p["diameter"]) * p["length"] / 10.0 * 0.85
		"guide":
			return p["length"] * _guide_mm(p) * _guide_mm(p) * 0.7 / 1000.0
	var t: float = p["wall"] * 2.0
	return (p["length"] * p["width"] * p["height"] - (p["length"] - t) * (p["width"] - t) * (p["height"] - t)) / 1000.0


## The block or bar it is cut from: [round, x, y or 0, length] in mm.
static func blank(p: Dictionary) -> Array:
	match String(p["kind"]):
		"gear":
			return [true, p["module"] * (p["teeth"] + 2) + 2, 0, p["width"] + 2]
		"shaft", "screw":
			return [true, p["diameter"] + 2, 0, p["length"] + 2]
		"coupling":
			return [true, maxi(p["bore"], p["other"]) * 2 + 2, 0, maxi(p["bore"], p["other"]) * 3 + 2]
		"pulley":
			return [true, p["diameter"] + 2, 0, roundi(p["grooves"] * p["profile"] * 1.2) + 2]
		"flange":
			return [true, p["diameter"] + 2, 0, p["thickness"] + 2]
		"spacer":
			return [true, p["diameter"] + 2, 0, p["length"] + 2]
		"bolt":
			return [true, p["thread"] * 2, 0, p["length"] + p["thread"] + 2]
		"plate":
			return [false, p["width"] + 4, p["height"] + 4, p["thickness"] + 2]
		"bracket": # two legs, bent
			return [false, p["width"] + p["height"] + 4, 44, p["thickness"] + 2]
		"bearing":
			return [false, p["mount"] + 3 * p["hole"] + 4, roundi(p["bore"] * 1.2) + 4, roundi(p["bore"] * 0.8) + 2]
	var v: float = volume(p) * 1000.0
	return [false, maxi(roundi(pow(v, 1.0 / 3.0)), 1), maxi(roundi(pow(v, 1.0 / 3.0)), 1), maxi(roundi(pow(v, 1.0 / 3.0)), 1)]


static func stock_cm3(p: Dictionary) -> float:
	var b: Array = blank(p)
	return _disc(b[1]) * b[3] / 10.0 if b[0] else b[1] * b[2] * b[3] / 1000.0


## Pieces of stock of 100 cm3 that one takes.
static func pieces(p: Dictionary) -> int:
	return maxi(ceili(stock_cm3(p) / PIECE_CM3 - 0.001), 1)


static func _guide_mm(p: Dictionary) -> float:
	return [0, 15.0, 25.0, 40.0][p["class"]]


## N*m it may carry for years, 0 when it carries none.
static func most_nm(p: Dictionary) -> float:
	var twist: float = STUFF[p["of"]][1]
	match String(p["kind"]):
		"gear": # one tooth as a beam, and the ring round its shaft
			var tooth: float = STUFF[p["of"]][2] * p["width"] * p["module"] * 0.35 * p["module"] * p["teeth"] / 2000.0
			return minf(tooth, _of_bore(p["bore"], twist)) if p["bore"] > 0 else tooth
		"shaft":
			return _of_bore(p["diameter"], twist) * 1.0
		"coupling":
			return _of_bore(mini(p["bore"], p["other"]), twist)
		"pulley":
			return minf(BELTS.get(p["profile"], 0.0) * p["grooves"] * p["diameter"] / 2000.0, _of_bore(p["bore"], twist))
		"flange": # its bolts hold it by friction
			return p["holes"] * most_n({"kind": "bolt", "of": "steel", "thread": _thread_in(p["hole"])}) * 0.15 * p["circle"] / 2000.0
	return 0.0


## A round bar of so many mm, twisted: pi/16 d^3 tau.
static func _of_bore(d: float, twist: float) -> float:
	return PI / 16.0 * d * d * d * twist / 1000.0


static func _thread_in(hole: float) -> int:
	var best: int = THREADS[0]
	for t: int in THREADS:
		if t < hole:
			best = t
	return best


## N it may be pulled, pressed or loaded with.
static func most_n(p: Dictionary) -> float:
	var pull: float = STUFF[p["of"]][2]
	match String(p["kind"]):
		"bolt":
			return PI / 4.0 * p["thread"] * p["thread"] * 0.75 * pull * 1.5
		"bearing", "guide":
			return LOADS[p["class"]] * (1.0 if p["of"] == "steel" else 0.5)
		"bracket": # its upright leg bends at the corner
			return pull * 40.0 * p["thickness"] * p["thickness"] / 6.0 / (p["height"] * 0.5)
		"plate":
			return pull * p["height"] * p["thickness"] * p["thickness"] / 6.0 * 4.0 / maxf(p["width"], 1.0)
		"frame": # held at both ends, loaded in the middle
			return pull * p["profile"] * p["profile"] * p["profile"] * 0.09 * 4.0 / p["span"]
		"screw": # it buckles before it tears
			var core: float = p["diameter"] - p["pitch"] * 0.5
			return minf(PI / 4.0 * core * core * pull * 0.5, 9.87 * 2.0e5 * PI / 64.0 * pow(core, 4.0) / (p["length"] * p["length"]) / 3.0)
		"spacer":
			return (_disc(p["diameter"]) - _disc(p["bore"])) * 100.0 * pull
	return 0.0


# ---------------------------------------------------------------- two parts

## Why two parts do not go together, "" when they do.
func misfit(a: String, b: String) -> String:
	var x: Dictionary = parts[a]
	var y: Dictionary = parts[b]
	for turn in 2:
		var found: Variant = _pair(x, y, a, b)
		if found != null:
			return found
		x = parts[b]
		y = parts[a]
		var t: String = a
		a = b
		b = t
	return "a %s and a %s have nothing to do with each other" % [x["kind"], y["kind"]]


func _pair(x: Dictionary, y: Dictionary, a: String, b: String) -> Variant:
	match [String(x["kind"]), String(y["kind"])]:
		["gear", "gear"]:
			return "" if x["module"] == y["module"] else "module %d does not mesh with module %d" % [x["module"], y["module"]]
		["gear", "shaft"], ["pulley", "shaft"], ["bearing", "shaft"], ["gear", "screw"], ["bearing", "screw"], ["pulley", "screw"]:
			return "" if x["bore"] == y["diameter"] else "a bore of %d mm on a shaft of %d mm" % [x["bore"], y["diameter"]]
		["coupling", "shaft"], ["coupling", "screw"]:
			var ends: Array = [x["bore"], x["other"]]
			var used: int = joins.filter(func(j: Array) -> bool: return a in [j[0], j[1]] and parts[j[1] if j[0] == a else j[0]].get("diameter", 0) == y["diameter"]).size()
			return "" if ends.count(y["diameter"]) >= used and ends.has(y["diameter"]) else "neither end of %s takes a shaft of %d mm" % [a, y["diameter"]]
		["spacer", "shaft"]:
			return "" if x["bore"] >= y["diameter"] and x["bore"] <= y["diameter"] + 1 else "a sleeve of %d mm on a shaft of %d mm" % [x["bore"], y["diameter"]]
		["belt", "pulley"]:
			if x["profile"] != y["profile"]:
				return "a belt of %d mm in a groove for %d mm" % [x["profile"], y["profile"]]
			if x["count"] > y["grooves"]:
				return "%d belts on %d grooves" % [x["count"], y["grooves"]]
			var two: Array = _wheels(a)
			if two.size() == 2 and reach(a) < (parts[two[0]]["diameter"] + parts[two[1]]["diameter"]) * 0.55:
				return "the belt is too short to go round both"
			return ""
		["bolt", "bracket"], ["bolt", "plate"], ["bolt", "flange"], ["bolt", "bearing"]:
			if y["hole"] <= x["thread"] or y["hole"] > x["thread"] + 2:
				return "a thread of %d mm through a hole of %d mm" % [x["thread"], y["hole"]]
			return "" if x["length"] >= int(y.get("thickness", 0)) + x["thread"] else "it is too short: %d mm of plate and as much thread as it is thick" % int(y.get("thickness", 0))
		["bolt", "frame"]:
			return "" if x["thread"] == y["thread"] else "a thread of %d mm in one of %d mm" % [x["thread"], y["thread"]]
		["flange", "flange"]:
			return "" if [x["circle"], x["holes"], x["hole"]] == [y["circle"], y["holes"], y["hole"]] else "their holes do not meet"
		["flange", "shaft"]:
			return "" if x["bore"] >= y["diameter"] else "the shaft does not go through"
		["plate", "frame"], ["bracket", "frame"], ["bearing", "frame"]:
			var gap: float = float(x["mount"]) if x["kind"] == "bearing" else grid(x)[1].distance_to(grid(x)[0]) if x["holes"] > 1 else 0.0
			var step: float = float(y["span"]) / (y["mounts"] - 1)
			return "" if gap > 0.0 and absf(gap / step - roundf(gap / step)) * step < 1.0 and gap <= y["span"] + 0.5 else "its holes are %.0f mm apart, the mounts %.0f mm" % [gap, step]
		["bearing", "plate"]:
			return "" if y["holes"] > 1 and grid(y).any(func(g: Vector2) -> bool: return grid(y).any(func(h: Vector2) -> bool: return absf(g.distance_to(h) - x["mount"]) < 1.0)) else "no two holes of the plate are %d mm apart" % x["mount"]
		["screw", "guide"]:
			return "" if x["length"] <= y["length"] + 100 else "the screw is longer than the guide beside it"
		["bearing", "housing"], ["guide", "frame"], ["guide", "plate"]:
			var room: int = y["length"] if y["kind"] == "housing" else y["span"] if y["kind"] == "frame" else y["width"]
			var need: int = x["mount"] if x["kind"] == "bearing" else x["length"]
			return "" if need <= room else "%d mm do not fit into %d mm" % [need, room]
		["gear", "housing"]:
			return "" if x["module"] * (x["teeth"] + 2) <= y["height"] - 2 * y["wall"] else "the gear is higher than the housing inside"
	return null


## The pulleys a belt runs on.
func _wheels(belt: String) -> Array:
	return joins.filter(func(j: Array) -> bool: return belt in [j[0], j[1]]).map(func(j: Array) -> String: return j[1] if j[0] == belt else j[0]).filter(func(p: String) -> bool: return parts[p]["kind"] == "pulley")


## mm between the shafts of two pulleys that a belt goes round.
func reach(belt: String) -> float:
	var two: Array = _wheels(belt)
	if two.size() != 2:
		return 0.0
	var a: float = parts[two[0]]["diameter"]
	var b: float = parts[two[1]]["diameter"]
	var free: float = parts[belt]["length"] - PI * (a + b) / 2.0
	return (free + sqrt(maxf(free * free - 2.0 * (a - b) * (a - b), 0.0))) / 4.0


func bad() -> int:
	return parts.keys().filter(func(n: String) -> bool: return wrong(n) != "").size() + joins.filter(func(j: Array) -> bool: return misfit(j[0], j[1]) != "").size()


# ---------------------------------------------------------------- a train that turns

## Names from the first to the last part of the train, [] when nothing leads there.
func path() -> Array:
	if train.is_empty():
		return []
	var from: Dictionary = {train[0]: ""}
	var queue: Array = [train[0]]
	while not queue.is_empty():
		var n: String = queue.pop_front()
		if n == train[1]:
			var out: Array = [n]
			while from[out[0]] != "":
				out.push_front(from[out[0]])
			return out
		for j: Array in joins:
			for x: Array in [[j[0], j[1]], [j[1], j[0]]]:
				if x[0] == n and not from.has(x[1]) and parts[x[1]]["kind"] in ["gear", "shaft", "coupling", "pulley", "belt", "screw", "flange"]:
					from[x[1]] = n
					queue.append(x[1])
	return []


## [{n, rpm, nm}] along the train, for `rpm` and `nm` at its beginning. share: of the power that is still there.
func run() -> Array:
	var way: Array = path()
	var out: Array = []
	var w: float = rpm
	var t: float = nm
	for i in way.size():
		if i > 0:
			var a: Dictionary = parts[way[i - 1]]
			var b: Dictionary = parts[way[i]]
			if a["kind"] == "gear" and b["kind"] == "gear":
				var share: float = 1.0 - maxf(STUFF[a["of"]][3], STUFF[b["of"]][3])
				t *= -float(b["teeth"]) / a["teeth"] * share
				w *= -float(a["teeth"]) / b["teeth"]
			elif a["kind"] == "belt" and i > 1:
				var first: Dictionary = parts[way[i - 2]]
				var pull: float = absf(t) * 2000.0 / first["diameter"]
				var slip: float = 0.02 * clampf(pull / (BELTS[a["profile"]] * a["count"]), 0.0, 1.5) # it slips more the harder it pulls
				if pull > BELTS[a["profile"]] * a["count"] * 1.5:
					slip = 1.0
				t *= float(b["diameter"]) / first["diameter"] * 0.97
				w *= float(first["diameter"]) / b["diameter"] * (1.0 - slip)
		out.append({"n": way[i], "rpm": w, "nm": t})
	return out


func ratio() -> float:
	var was: Array = [rpm, nm]
	rpm = 1000.0
	nm = 0.0
	var all: Array = run()
	rpm = was[0]
	nm = was[1]
	return all[-1]["rpm"] / 1000.0 if not all.is_empty() else 0.0


## How often what the weakest part of the train bears goes into what it has to: below 1 it breaks.
func safe() -> float:
	var least: float = 1000.0
	for x: Dictionary in run():
		var most: float = most_nm(parts[x["n"]])
		if parts[x["n"]]["kind"] == "coupling":
			most = parts[x["n"]]["rating"]
		elif parts[x["n"]]["kind"] == "screw":
			most = _of_bore(parts[x["n"]]["diameter"] - parts[x["n"]]["pitch"] * 0.5, STUFF[parts[x["n"]]["of"]][1])
		if most > 0.0 and absf(x["nm"]) > 0.001:
			least = minf(least, most / absf(x["nm"]))
	return least


# ---------------------------------------------------------------- what tests ask

func tell(tag: String, v: float) -> String:
	var name: String = tag.get_slice(".", 0)
	var f: String = tag.get_slice(".", 1).to_lower() if tag.contains(".") else ""
	if not parts.has(name):
		return "there is no %s" % name
	if f == "rpm":
		rpm = v
	elif f == "nm":
		nm = v
	elif f in ["n", "load"]:
		parts[name]["load"] = v
	elif (KINDS[parts[name]["kind"]] as Dictionary).has(f):
		parts[name][f] = int(v)
	else:
		return "a %s has no %s" % [parts[name]["kind"], f]
	return ""


func read_(tag: String) -> Variant:
	match tag:
		"OK":
			return int(bad() == 0)
		"SAFE":
			return safe()
		"RATIO":
			return ratio()
		"EFF":
			var all: Array = run()
			return all[-1]["rpm"] * all[-1]["nm"] / (all[0]["rpm"] * all[0]["nm"]) * 100.0 if not all.is_empty() and rpm * nm != 0.0 else 0.0
		"KG":
			return parts.values().reduce(func(m: float, p: Dictionary) -> float: return m + volume(p) * STUFF[p["of"]][0], 0.0)
	var name: String = tag.get_slice(".", 0)
	var f: String = tag.get_slice(".", 1).to_lower() if tag.contains(".") else ""
	if not parts.has(name):
		return null
	var p: Dictionary = parts[name]
	match f:
		"ok":
			return int(wrong(name) == "" and joins.all(func(j: Array) -> bool: return not name in [j[0], j[1]] or misfit(j[0], j[1]) == ""))
		"kg":
			return volume(p) * STUFF[p["of"]][0]
		"cm3":
			return volume(p)
		"stock":
			return stock_cm3(p)
		"pieces":
			return pieces(p)
		"chips":
			return maxf(stock_cm3(p) - volume(p), 0.0)
		"most":
			return most_nm(p)
		"mostn":
			return most_n(p)
		"safe":
			return most_n(p) / maxf(float(p.get("load", 0.0)), 0.001)
		"rpm", "nm":
			for x: Dictionary in run():
				if x["n"] == name:
					return x[f]
			return 0.0
		"outer":
			return p["module"] * (p["teeth"] + 2) if p["kind"] == "gear" else null
		"root": # what is left below the teeth
			return p["module"] * (p["teeth"] - 2.5) if p["kind"] == "gear" else null
		"centre": # mm to the wheel it runs with
			if p["kind"] == "belt":
				return reach(name)
			for j: Array in joins:
				if name in [j[0], j[1]] and parts[j[0]]["kind"] == "gear" and parts[j[1]]["kind"] == "gear":
					return parts[j[0]]["module"] * (parts[j[0]]["teeth"] + parts[j[1]]["teeth"]) / 2.0
			return null
		"travel": # mm to go, for a guide or a screw with the guide beside it
			if p["kind"] == "guide":
				return p["length"] - p["carriage"]
			var way: float = p["length"] - 2 * p["diameter"] if p["kind"] == "screw" else 0.0
			for j: Array in joins:
				var other: String = j[1] if j[0] == name else j[0] if j[1] == name else ""
				if other != "" and parts[other]["kind"] == "guide":
					way = minf(way, parts[other]["length"] - parts[other]["carriage"])
			return way
		"mms": # mm a second its nut goes
			return absf(_at(name, "rpm")) * p["pitch"] / 60.0 if p["kind"] == "screw" else null
		"push": # N at the nut
			return absf(_at(name, "nm")) * TAU * 1000.0 / p["pitch"] * (0.4 if p["pitch"] * 6 < p["diameter"] else 0.7) if p["kind"] == "screw" else null
		"gap":
			return float(p["span"]) / (p["mounts"] - 1) if p["kind"] == "frame" else grid(p)[0].distance_to(grid(p)[1]) if p["kind"] in ["plate", "bracket"] and grid(p).size() > 1 else null
	return p[f] if p.has(f) else null


func _at(name: String, f: String) -> float:
	for x: Dictionary in run():
		if x["n"] == name:
			return x[f]
	return rpm if f == "rpm" else nm


## The line that says one part, for a drawing or an order.
static func line_of(name: String, p: Dictionary) -> String:
	return "%s %s %s %s" % [p["kind"], name, p["of"], " ".join(PackedStringArray(KINDS[p["kind"]].keys().map(func(k: String) -> String: return "%s=%d" % [k, p[k]])))]


## A number against what is asked of it: 12, >12, <12, or 12~3 for 9 to 15.
static func near(v: float, word: String) -> bool:
	if word.begins_with(">"):
		return v > word.substr(1).to_float()
	if word.begins_with("<"):
		return v < word.substr(1).to_float()
	return absf(v - word.get_slice("~", 0).to_float()) <= (word.get_slice("~", 1).to_float() if word.contains("~") else 0.0005)


static func check(text: String, x: String) -> Dictionary:
	var c: PartCore = read(text)
	if not c.faults.is_empty():
		return {"ok": false, "why": "line %d: %s" % c.faults[0], "rows": 0}
	var rows: int = 0
	var words: PackedStringArray = x.split(" ", false)
	for n in words.size():
		var sign_: String = "?" if words[n].contains("?") else "="
		var tag: String = words[n].get_slice(sign_, 0)
		var word: String = words[n].substr(tag.length() + 1)
		var bad_: String = ""
		if sign_ == "=":
			bad_ = c.tell(tag, word.to_float())
		else:
			rows += 1
			var v: Variant = c.read_(tag)
			bad_ = "nobody knows %s" % tag if v == null else "" if near(float(v), word) else "%s is %s, it should be %s" % [tag, String.num(float(v), 3), word]
		if bad_ != "":
			return {"ok": false, "why": bad_, "rows": rows, "at": n}
	return {"ok": rows > 0, "why": "" if rows > 0 else "the test asks for nothing", "rows": rows}
