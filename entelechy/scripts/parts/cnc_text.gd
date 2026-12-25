class_name CncText
extends RefCounted
## Reads the job of a machine tool: what it is cut from, what shall come out, and step after step how.
##
##   bar steel 42 118            a round bar: diameter, length. It is held by 12 mm of it on a lathe
##   block steel 64 44 14        width, height, thickness. A printer has: wire
##   make shaft steel diameter=40 length=100      as in PartCore: what it has to be in the end
##   with pocket 10 10 30 20 8   what a part of PartCore cannot say: pocket or slot, x y width height depth
##   tol 0.10                    how far off a measure may be, mm
##   from STOCK   to OUT   bad BIN        places
##   tool 1 turning_tool         what is in its magazine; the job calls them by number
##   clamp   release             closes and opens what holds the piece
##   T1                          changes to this tool: the spindle stands first
##   face 1                      lathe, mill: so much off its end or top
##   turn 40 100                 lathe: down to this diameter over this length
##   drill 20 30                 lathe: a hole into its middle, diameter and depth
##   cut 100                     lathe: cuts the piece off at this length
##   outline 60 40 20            mill: width, height, depth; outline round 60 20 for a disc
##   pocket 10 10 30 20 8        mill: x y width height depth.  slot 10 20 40 8 5: x y length width depth
##   hole 20 20 9 14             mill: x y diameter depth.  circle 6 80 9 14: number, circle, diameter, depth
##   teeth 24 2                  mill: gear teeth of a module into a disc
##   print 40                    printer: lays down the part, this many hundredths full inside
##   probe                       feels the piece; out of tolerance the job stops
##   check                       a measuring station has only make, tol, from, to, bad and this

const OPS: Dictionary = { # word -> [machines, numbers, tool]
	"clamp": [["lathe", "mill"], 0, ""], "release": [["lathe", "mill"], 0, ""], "probe": [["lathe", "mill"], 0, ""], "face": [["lathe", "mill"], 1, "*"],
	"turn": [["lathe"], 2, "turning_tool"], "drill": [["lathe"], 2, "twist_drill"], "cut": [["lathe"], 1, "turning_tool"],
	"outline": [["mill"], 3, "end_mill"], "pocket": [["mill"], 5, "end_mill"], "slot": [["mill"], 5, "end_mill"], "hole": [["mill"], 4, "twist_drill"],
	"circle": [["mill"], 4, "twist_drill"], "teeth": [["mill"], 2, "gear_cutter"], "print": [["printer"], 1, ""], "check": [["gauge"], 0, ""],
}
const TOOLS: PackedStringArray = ["turning_tool", "twist_drill", "end_mill", "gear_cutter"]
const GRIP: int = 12 # mm that the jaws of a lathe hold
const PLACES: int = 8
const STEPS: int = 60

var on: String = "" # lathe, mill, printer, gauge
var stock: Dictionary = {} # {round, of, w, h, l}
var part: Dictionary = {} # as in PartCore
var also: Array = [] # [pocket or slot, x, y, w, h, depth]
var tol: float = 0.1
var from: String = "STOCK"
var to: String = "OUT"
var bad: String = "BIN"
var tools: Dictionary = {} # number -> item
var ops: Array = [] # [word, numbers..., line]
var faults: Array = []


static func read(text: String, machine: String) -> CncText:
	var c: CncText = CncText.new()
	c.on = machine
	var rows: PackedStringArray = text.split("\n")
	for n in rows.size():
		var w: PackedStringArray = rows[n].get_slice("//", 0).strip_edges().split(" ", false)
		if not w.is_empty():
			var why: String = c._row(w, n + 1)
			if why != "":
				c.faults.append([n + 1, why])
	if c.part.is_empty():
		c.faults.append([1, "it does not say what to make"])
	if c.stock.is_empty() and machine != "gauge":
		c.faults.append([1, "it does not say what it is made of: bar, block or wire"])
	if c.ops.is_empty():
		c.faults.append([1, "there is nothing to do"])
	if c.ops.size() > STEPS:
		c.faults.append([1, "at most %d steps" % STEPS])
	if c.faults.is_empty():
		c._walk()
	return c


func _numbers(w: PackedStringArray, many: int) -> Variant:
	if w.size() != many or not Array(w).all(func(x: String) -> bool: return x.is_valid_float() and absf(x.to_float()) <= 3000.0 and x.to_float() >= 0.0):
		return null
	return Array(w).map(func(x: String) -> float: return x.to_float())


func _row(w: PackedStringArray, line: int) -> String:
	match w[0]:
		"bar", "block":
			var v: Variant = _numbers(w.slice(2), 2 if w[0] == "bar" else 3) if w.size() > 2 else null
			if v == null or not PartCore.STUFF.has(w[1]) or (v as Array).min() < 1.0 or on == "printer":
				return "write it like: %s" % ("bar steel 42 118" if w[0] == "bar" else "block steel 64 44 14")
			stock = {"round": w[0] == "bar", "of": w[1], "w": v[0], "h": v[0] if w[0] == "bar" else v[1], "l": v[-1]}
			return ""
		"wire":
			if on != "printer":
				return "only a printer works with wire"
			stock = {"round": false, "of": "polymer", "w": 0.0, "h": 0.0, "l": 0.0}
			return ""
		"make":
			if w.size() < 3:
				return "write it like: make shaft steel diameter=40 length=100"
			var c: PartCore = PartCore.read("%s MADE %s" % [w[1], " ".join(w.slice(2))])
			if not c.faults.is_empty():
				return c.faults[0][1]
			part = c.parts["MADE"]
			return ""
		"with":
			var v: Variant = _numbers(w.slice(2), 5) if w.size() > 2 else null
			if v == null or not w[1] in ["pocket", "slot"]:
				return "write it like: with pocket 10 10 30 20 8"
			also.append([w[1]] + v)
			return ""
		"tol":
			tol = w[1].to_float() if w.size() == 2 else 0.0
			return "" if tol >= 0.01 and tol <= 2.0 else "a tolerance is 0.01 to 2 mm"
		"from", "to", "bad":
			if w.size() != 2 or not w[1].is_valid_ascii_identifier():
				return "write it like: %s PLACE" % w[0]
			set(w[0], w[1])
			return ""
		"tool":
			if w.size() != 3 or not w[1].is_valid_int() or w[1].to_int() < 1 or w[1].to_int() > PLACES or not TOOLS.has(w[2]):
				return "write it like: tool 1 turning_tool; places 1 to %d, tools %s" % [PLACES, ", ".join(TOOLS)]
			tools[w[1].to_int()] = w[2]
			return ""
	if w[0].begins_with("T") and w[0].substr(1).is_valid_int():
		if not tools.has(w[0].substr(1).to_int()):
			return "no tool has the number %s" % w[0].substr(1)
		ops.append(["tool", w[0].substr(1).to_int(), line])
		return ""
	if not OPS.has(w[0]):
		return "nobody knows %s" % w[0]
	if not on in OPS[w[0]][0]:
		return "a %s cannot do that" % on
	var disc: bool = w[0] == "outline" and w.size() > 1 and w[1] == "round"
	var v: Variant = _numbers(w.slice(2 if disc else 1), 2 if disc else OPS[w[0]][1])
	if v == null:
		return "%s takes %d numbers" % [w[0], OPS[w[0]][1]]
	ops.append([w[0]] + ([-1.0] if disc else []) + v + [line])
	return ""


## Goes through the job once in thought: every cut has to lie in the piece, have its tool and be held.
func _walk() -> void:
	var s: Dictionary = fresh()
	for op: Array in ops:
		var why: String = cut(s, op)
		if why != "":
			faults.append([op[-1], why])
			return
	if on in ["lathe", "mill"] and s["held"]:
		faults.append([ops[-1][-1], "nobody lets go of the piece in the end"])
	var off: String = differs(s, 0.0)
	if on in ["lathe", "mill"] and off != "":
		faults.append([ops[-1][-1], "that is not the part it shall be: %s" % off])


## What a piece is like before the first cut.
func fresh() -> Dictionary:
	return {"held": false, "tool": 0, "round": stock.get("round", false), "w": stock.get("w", 0.0), "h": stock.get("h", 0.0), "l": stock.get("l", 0.0), "bore": 0.0, "deep": 0.0, "off": on != "lathe", "steps": false, "teeth": [], "holes": [], "also": [], "cm3": 0.0}


## Does one step to a piece, or says why it cannot be done. cm3 is what it took away.
func cut(s: Dictionary, op: Array) -> String:
	var k: String = op[0]
	s["cm3"] = 0.0
	if k == "tool":
		s["tool"] = op[1]
		return ""
	if k in ["clamp", "release"]:
		if s["held"] == (k == "clamp"):
			return "it is %s already" % ("held" if s["held"] else "loose")
		s["held"] = k == "clamp"
		return ""
	if k in ["print", "check"]:
		if k == "print" and (op[1] < 10.0 or op[1] > 100.0):
			return "it is 10 to 100 hundredths full"
		return ""
	if k == "probe":
		return "" if s["held"] else "nothing holds the piece"
	if not s["held"]:
		return "nothing holds the piece"
	var has: String = tools.get(s["tool"], "")
	var want: String = OPS[k][2]
	if want == "*" and not has in ["turning_tool", "end_mill"] or want != "*" and has != want:
		return "that needs %s in the spindle" % ("a turning tool or an end mill" if want == "*" else "a " + want.replace("_", " "))
	var d: float = op[1]
	match k:
		"face":
			if d <= 0.0 or d > minf(10.0, s["l"] * 0.5):
				return "at most 10 mm and half of the piece at once"
			s["cm3"] = _area(s) * d / 10.0
			s["l"] -= d
		"turn":
			var free: float = s["l"] - (GRIP if not s["off"] else 0)
			if d < 4.0 or d >= s["w"] or op[2] <= 0.0 or op[2] > free:
				return "the diameter lies between 4 mm and that of the bar, the length within the %.0f mm that stand out" % free
			if d < s["bore"] + 2.0 and s["deep"] > 0.0:
				return "nothing would be left of its wall"
			s["cm3"] = (PartCore._disc(s["w"]) - PartCore._disc(d)) * op[2] / 10.0
			if op[2] >= free - 0.001 or op[2] >= float(part.get("length", part.get("width", part.get("thickness", 0)))) - 0.001:
				s["w"] = d
				s["h"] = d
			else:
				s["steps"] = true
		"drill":
			if d < 3.0 or d > 80.0 or d >= s["w"] - 2.0 or op[2] <= 0.0 or op[2] > s["l"] or op[2] > d * 12.0:
				return "3 to 80 mm, not through its wall and at most twelve times as deep as wide"
			s["cm3"] = PartCore._disc(d) * op[2] / 10.0
			s["bore"] = d
			s["deep"] = op[2]
		"cut":
			if d <= 0.0 or d > s["l"] - GRIP:
				return "the jaws hold the last %d mm" % GRIP
			s["cm3"] = _area(s) * 0.3
			s["l"] = d
			s["off"] = true
		"outline":
			var round_: bool = d < 0.0
			var w: float = op[2] if round_ else d
			var h: float = op[2]
			if w > s["w"] or h > s["h"] or op[3] > s["l"] or minf(w, h) < 8.0 or op[3] <= 0.0:
				return "it runs out of the piece, which is %.0f x %.0f x %.0f mm now" % [s["w"], s["h"], s["l"]]
			var now: float = _area(s)
			s["round"] = round_
			s["w"] = w
			s["h"] = h
			s["cm3"] = maxf(now - _area(s), 0.0) * op[3] / 10.0
		"pocket", "slot":
			var w: float = op[3]
			var h: float = op[4]
			if not _inside(s, d, op[2], w, h) or op[5] > s["l"] - 1.0 or op[5] <= 0.0:
				return "it runs out of the piece or through its bottom"
			if minf(w, h) < 4.0 or op[5] > minf(minf(w, h), 20.0) * 4.0:
				return "no tool gets in there: at least 4 mm wide, at most four times as deep as wide"
			s["cm3"] = w * h * op[5] / 1000.0
			(s["also"] as Array).append([k, d, op[2], w, h, op[5]])
		"hole":
			var r: float = op[3] / 2.0
			if op[3] < 3.0 or op[3] > 80.0 or not _inside(s, d - r, op[2] - r, r * 2.0, r * 2.0) or op[4] > s["l"] + 0.001 or op[4] > op[3] * 12.0 or op[4] <= 0.0:
				return "3 to 80 mm, inside the piece and at most twelve times as deep as wide"
			s["cm3"] = PartCore._disc(op[3]) * op[4] / 10.0
			if absf(d - s["w"] * 0.5) < 0.01 and absf(op[2] - s["h"] * 0.5) < 0.01:
				s["bore"] = op[3]
				s["deep"] = op[4]
			else:
				(s["holes"] as Array).append([d, op[2], op[3], op[4]])
		"circle":
			if d < 2.0 or d > 24.0 or op[2] + op[3] >= minf(s["w"], s["h"]) or op[2] - op[3] <= s["bore"] or PI * op[2] / d < op[3] * 1.5 or op[3] < 3.0 or op[4] > s["l"] + 0.001 or op[4] > op[3] * 12.0:
				return "the holes run out of the piece, into its bore or into each other"
			s["cm3"] = PartCore._disc(op[3]) * op[4] / 10.0 * d
			for i in int(d):
				(s["holes"] as Array).append([s["w"] * 0.5 + op[2] * 0.5 * cos(TAU * i / d), s["h"] * 0.5 + op[2] * 0.5 * sin(TAU * i / d), op[3], op[4]])
		"teeth":
			if not s["round"] or absf(s["w"] - op[2] * (d + 2.0)) > 0.01:
				return "a gear of %d teeth and module %d is cut from a disc of %d mm" % [d, op[2], op[2] * (d + 2.0)]
			if d < 12.0 or op[2] < 1.0 or op[2] > 6.0 or op[2] != floorf(op[2]) or d != floorf(d):
				return "12 teeth or more, module 1 to 6"
			s["cm3"] = _area(s) * s["l"] / 10.0 * 4.0 / d
			s["teeth"] = [d, op[2]]
	return ""


static func _area(s: Dictionary) -> float: # cm2
	return PartCore._disc(s["w"]) if s["round"] else s["w"] * s["h"] / 100.0


static func _inside(s: Dictionary, x: float, y: float, w: float, h: float) -> bool:
	if x < 1.0 or y < 1.0 or x + w > s["w"] - 1.0 or y + h > s["h"] - 1.0:
		return false
	if not s["round"]:
		return true
	return [Vector2(x, y), Vector2(x + w, y), Vector2(x, y + h), Vector2(x + w, y + h)].all(func(p: Vector2) -> bool: return p.distance_to(Vector2(s["w"], s["w"]) * 0.5) < s["w"] * 0.5 - 0.5)


## What of the finished piece is not as it shall be, "" when all is. err: mm its measures are off.
func differs(s: Dictionary, err: float) -> String:
	var p: Dictionary = part
	var want: Dictionary = {"bore": float(p.get("bore", 0)), "l": 0.0, "w": 0.0, "h": 0.0, "round": true, "holes": []}
	match String(p["kind"]):
		"gear":
			want.merge({"w": p["module"] * (p["teeth"] + 2.0), "l": p["width"], "teeth": [float(p["teeth"]), float(p["module"])]}, true)
		"shaft", "spacer":
			want.merge({"w": p["diameter"], "l": p["length"]}, true)
		"flange":
			want.merge({"w": p["diameter"], "l": p["thickness"]}, true)
			for i in int(p["holes"]):
				want["holes"].append([p["diameter"] * 0.5 + p["circle"] * 0.5 * cos(TAU * i / p["holes"]), p["diameter"] * 0.5 + p["circle"] * 0.5 * sin(TAU * i / p["holes"]), float(p["hole"])])
		"plate":
			want.merge({"round": false, "w": p["width"], "h": p["height"], "l": p["thickness"], "holes": PartCore.grid(p).map(func(v: Vector2) -> Array: return [v.x, v.y, float(p["hole"])])}, true)
		_:
			return "a %s makes no %s" % [on, p["kind"]] if on in ["lathe", "mill"] else ""
	if on == "printer" or on == "gauge":
		return "" if absf(err) <= tol else "%.2f mm off" % err
	if s["steps"]:
		return "it has a step where none shall be"
	if want["round"] != s["round"]:
		return "one is round, the other is not"
	want["h"] = want["w"] if want["round"] else want["h"]
	for k: Array in [["w", "diameter" if want["round"] else "width"], ["h", "height"], ["l", "length"]]:
		if absf(float(s[k[0]]) + err - float(want[k[0]])) > maxf(tol, 0.001):
			return "%s %.2f instead of %.2f mm" % [k[1], float(s[k[0]]) + err, want[k[0]]]
	if absf(s["bore"] - want["bore"]) > tol or want["bore"] > 0.0 and s["deep"] < s["l"] - 0.01:
		return "bore %.1f mm wide and %.0f deep instead of %.1f right through" % [s["bore"], s["deep"], want["bore"]]
	if s["teeth"] != want.get("teeth", []):
		return "teeth and module are not those of the gear" if want.has("teeth") else "nobody wanted teeth"
	if (s["holes"] as Array).size() != (want["holes"] as Array).size() or not (want["holes"] as Array).all(func(h: Array) -> bool:
			return (s["holes"] as Array).any(func(g: Array) -> bool: return Vector2(g[0] - h[0], g[1] - h[1]).length() + absf(g[2] - h[2]) < maxf(tol, 0.01) + 0.5 and g[3] >= s["l"] - 0.01)):
		return "its holes are not where they shall be, or not through"
	if (s["also"] as Array).size() != also.size() or not also.all(func(a: Array) -> bool: return (s["also"] as Array).any(func(g: Array) -> bool: return g[0] == a[0] and range(1, 6).all(func(i: int) -> bool: return absf(float(g[i]) - float(a[i])) < 0.05))):
		return "its pockets or slots are others"
	return ""


## {item: n} of stock that one piece takes.
func needs() -> Dictionary:
	if on == "gauge":
		return {}
	if on == "printer":
		return {"print_wire": maxi(ceili(printed() / 10.0 - 0.001), 1)}
	return {PartCore.STUFF[stock["of"]][4]: maxi(ceili((PartCore._disc(stock["w"]) if stock["round"] else stock["w"] * stock["h"] / 100.0) * stock["l"] / 10.0 / PartCore.PIECE_CM3 - 0.001), 1)}


## cm3 of wire a print takes: a shell and what is asked inside.
func printed() -> float:
	return PartCore.volume(part) * (0.25 + 0.75 * float(ops[0][1]) / 100.0)


## What it makes, as a line of PartCore, for comparing.
func drawing() -> String:
	return PartCore.line_of("X", part) + "".join(PackedStringArray(also.map(func(a: Array) -> String: return " " + " ".join(PackedStringArray(a.map(func(v: Variant) -> String: return str(v) if v is String else String.num(v, 2)))))))

