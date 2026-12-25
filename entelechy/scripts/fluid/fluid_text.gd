class_name FluidText
extends RefCounted
## Reads what is written about a circuit of oil or air. One thing on each line, its lines (nodes) by name, numbers
## with their units. TANK is the reservoir of oil, AIR the open air.
##
##   pump P1 TANK P 20 l/min 200 bar 5.5 kW     compressor C1 AIR P 100 l/min 8 bar 0.75 kW
##   relief RV P TANK 160 bar                   above this pressure it lets go
##   check CV A B 40 l/min                      only from A to B
##   reducer R P Q 40 bar                       holds Q at this pressure
##   flow F A B 4 l/min                         no more than this from A to B, freely back
##   line L A B 40 l/min                        a hose or a hand valve: L.OPEN, in thousandths
##   valve V P TANK A B                         two coils V.A and V.B; a last word says what the middle does:
##                                              shut, vent (A and B let go), idle (P runs back). spring: one coil,
##                                              without it B is fed
##   valve3 V P TANK A                          one coil: A is fed, without it A is let go
##   filter F A B 40 l/min     cooler K A B 40 l/min 4 kW     meter M A B 100 l/min     gauge G P
##   store S P 2 l 60 bar      gas in a bladder                vessel B P 50 l           of air
##   motor M A B 25 cm3 30 N*m [0.1 N*m*s]      leak L P 5 l/min
##   cylinder C A B 63 36 400 mm                bore, rod, stroke. load C 20 kN  spring C 5 N/mm
##   wall C 100 mm                              there it meets something that does not give way
##   work C 300 mm 150 kN 5 mm                  there it meets a piece that gives way by 5 mm
##   press T C IN OUT recipe_id                 a piece from IN lies under it, what it becomes goes to OUT
##   jaws J G C FROM TO 4 bar                   fed by line G on the rod of C: hold one thing while there is pressure
##   push E C FROM TO                           shoves what lies at FROM over to TO
##   gate D C FROM LEFT RIGHT                   what comes goes left when the rod is in, right when it is out
##   lift H C LOW HIGH 10                       carries up to ten things up while its rod goes out

## ports, units it must have, units it may have
const WORDS: Dictionary = {
	"pump": [2, ["l/min", "bar", "kW"]], "compressor": [2, ["l/min", "bar", "kW"]], "relief": [2, ["bar"]], "check": [2, ["l/min"]],
	"reducer": [2, ["bar"]], "flow": [2, ["l/min"]], "line": [2, ["l/min"]], "valve": [4, []], "valve3": [3, []],
	"filter": [2, ["l/min"]], "cooler": [2, ["l/min", "kW"]], "meter": [2, ["l/min"]], "gauge": [1, []], "store": [1, ["l", "bar"]],
	"vessel": [1, ["l"]], "motor": [2, ["cm3", "N*m"]], "leak": [1, ["l/min"]], "cylinder": [2, ["mm", "mm", "mm"]],
	"load": [0, ["kN"]], "spring": [0, ["N/mm"]], "wall": [0, ["mm"]], "work": [0, ["mm", "kN", "mm"]],
	"press": [0, []], "jaws": [1, []], "push": [0, []], "gate": [0, []], "lift": [0, []],
}
## Those that change a cylinder which is there already.
const ON: PackedStringArray = ["load", "spring", "wall", "work"]
## Those that move goods, and the words behind their name: C a cylinder, a place, or a recipe.
const GOODS: Dictionary = {"press": ["C", "place", "place", "recipe"], "jaws": ["C", "place", "place"], "push": ["C", "place", "place"], "gate": ["C", "place", "place", "place"], "lift": ["C", "place", "place"]}
const MIDDLES: PackedStringArray = ["shut", "vent", "idle", "spring"]
const UNITS: PackedStringArray = ["l/min", "bar", "kW", "l", "cm3", "N*m", "N*m*s", "mm", "kN", "N/mm"]
const ONLY_AIR: PackedStringArray = ["compressor", "vessel", "jaws"]
const ONLY_OIL: PackedStringArray = ["pump", "store", "cooler"]
const MOST: int = 48


## {rows: [{k, name, at: [nodes], v: {unit: [numbers]}, more: [words], line}], faults: [[line, words]]}
static func read(text: String, air: bool) -> Dictionary:
	var out: Dictionary = {"rows": [], "faults": []}
	var names: Dictionary = {}
	var all: PackedStringArray = text.split("\n")
	for n in all.size():
		var w: PackedStringArray = all[n].get_slice("//", 0).strip_edges().split(" ", false)
		if w.is_empty():
			continue
		var r: Dictionary = _row(w, names, air)
		if r.has("why"):
			out["faults"].append([n + 1, r["why"]])
			continue
		r["line"] = n + 1
		if not ON.has(r["k"]):
			names[r["name"]] = r["k"]
		out["rows"].append(r)
	if out["rows"].size() > MOST:
		out["faults"].append([1, "too much for one circuit: at most %d things" % MOST])
	return out


static func _row(w: PackedStringArray, names: Dictionary, air: bool) -> Dictionary:
	var k: String = w[0]
	if not WORDS.has(k):
		return {"why": "nobody knows %s" % k}
	if air and k in ONLY_OIL or not air and k in ONLY_AIR:
		return {"why": "a %s belongs into a circuit of %s" % [k, "oil" if air else "air"]}
	if w.size() < 2 or not w[1].is_valid_ascii_identifier() or w[1] in ["TANK", "AIR"]:
		return {"why": "it needs a name"}
	if ON.has(k):
		if names.get(w[1], "") != "cylinder":
			return {"why": "%s is no cylinder above this line" % w[1]}
	elif names.has(w[1]):
		return {"why": "%s is there already" % w[1]}
	var r: Dictionary = {"k": k, "name": w[1], "at": [], "v": {}, "more": []}
	var ports: int = WORDS[k][0]
	if w.size() < 2 + ports:
		return {"why": "a %s has %d ends" % [k, ports]}
	for i in ports:
		var node: String = w[2 + i]
		if not node.is_valid_ascii_identifier() or node == ("TANK" if air else "AIR"):
			return {"why": "%s is no line here" % node}
		r["at"].append(node)
	if ports > 1 and k != "valve" and r["at"][0] == r["at"][1]:
		return {"why": "both its ends are the same line"}
	var numbers: Array = []
	for x: String in w.slice(2 + ports):
		if x.is_valid_float():
			numbers.append(x.to_float())
			if not is_finite(numbers[-1]) or absf(numbers[-1]) > 1.0e6:
				return {"why": "%s is no size" % x}
		elif UNITS.has(x):
			if numbers.is_empty():
				return {"why": "%s of what?" % x}
			(r["v"].get_or_add(x, []) as Array).append_array(numbers)
			numbers = []
		else:
			r["more"].append(x)
	if k == "lift" and numbers.size() == 1:
		r["v"]["n"] = numbers
		numbers = []
	if not numbers.is_empty():
		return {"why": "%s of what? A number needs its unit" % str(numbers[0])}
	var need: Dictionary = {}
	for u: String in WORDS[k][1]:
		need[u] = int(need.get(u, 0)) + 1
	for u: String in need:
		if (r["v"].get(u, []) as Array).size() != need[u]:
			return {"why": "a %s needs %s" % [k, ", ".join(PackedStringArray(WORDS[k][1]))]}
	for u: String in r["v"]:
		if u != "kN" and (r["v"][u] as Array).any(func(x: float) -> bool: return x < 0.0 or x == 0.0 and not u in ["mm", "N*m", "N*m*s"]):
			return {"why": "a size is more than nothing"}
	return _more(r, names, air)


static func _more(r: Dictionary, names: Dictionary, air: bool) -> Dictionary:
	var more: Array = r["more"]
	match String(r["k"]):
		"valve":
			if more.size() > 1 or more.size() == 1 and not MIDDLES.has(more[0]):
				return {"why": "the middle of a valve is one of: %s" % ", ".join(MIDDLES)}
		"cylinder":
			var mm: Array = r["v"]["mm"]
			if mm[0] < 8 or mm[0] > 400 or mm[1] >= mm[0] * 0.9 or mm[2] < 5 or mm[2] > 3000:
				return {"why": "bore 8 to 400 mm, a rod thinner than nine tenths of it, a stroke of 5 to 3000 mm"}
			var most: float = 16.0 if air else 350.0
			r["most"] = most
		"press", "jaws", "push", "gate", "lift":
			var want: Array = GOODS[r["k"]]
			if more.size() != want.size():
				return {"why": "write it like: %s NAME%s cylinder, then %s" % [r["k"], " line" if r["k"] == "jaws" else "", ", ".join(PackedStringArray(want.slice(1)))]}
			if names.get(more[0], "") != "cylinder":
				return {"why": "%s is no cylinder above this line" % more[0]}
			if r["k"] == "press" and not RecipeDB.RECIPES.get(more[3], {}).has("kn"):
				return {"why": "no press makes %s" % more[3]}
		_:
			if not more.is_empty():
				return {"why": "nobody knows what %s means here" % more[0]}
	return r
