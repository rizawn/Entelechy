class_name DriveCore
extends RefCounted
## A motor and what it turns, one thing behind the other, as a machine of one's own has it:
##
##   motor M 2.2 kW 1450 rpm         M.SPEED in thousandths of its speed, M.REV backwards
##   gearbox 1:12 96 %               slower and stronger, a few hundredths lost
##   then one of
##   shaft                           turns what is outside: LOAD in N*m
##   screw 5 mm 400 mm               pitch and way of a nut that pushes: LOAD in N, and weight it lifts: LIFT in N
##   belt 100 mm 3 m IN OUT          drum and length of a belt that carries things from place to place
##
## It says RPM, NM, KW, TRIP; HOME, END, MM, MMS, MET of a screw; MS (m/s) and COUNT of a belt; KJ_IN, KJ_OUT, KJ_HEAT.

const GAP: float = 0.4 # m between two things on a belt
const PIECE_KG: float = 5.0
const HOT: float = 60.0 # s of twice its torque until the motor protects itself

var kw: float = 0.0
var rated: float = 0.0 # rad/s
var ratio: float = 1.0
var good: float = 1.0
var end: String = "shaft"
var pitch: float = 0.0
var way: float = 0.0
var drum: float = 0.0
var long: float = 0.0
var from: String = ""
var to: String = ""
var faults: Array = []

var host: Object = null
var s: Dictionary = {"on": 0, "rev": 0, "speed": 1000.0, "w": 0.0, "x": 0.0, "hot": 0.0, "trip": 0, "load": 0.0, "lift": 0.0, "nm": 0.0, "met": 0, "count": 0, "in": 0.0, "out": 0.0, "heat": 0.0, "belt": []}
var outside: float = -1.0 # rad/s of a shaft that is part of a larger train, below 0: it is alone


static func read(text: String) -> DriveCore:
	var d: DriveCore = DriveCore.new()
	var rows: PackedStringArray = text.split("\n")
	var ended: bool = false
	for n in rows.size():
		var w: PackedStringArray = rows[n].get_slice("//", 0).strip_edges().split(" ", false)
		if w.is_empty():
			continue
		var bad: String = ""
		if ended:
			bad = "nothing comes behind the end of the train"
		elif d.kw == 0.0 and w[0] != "motor":
			bad = "a motor comes first"
		else:
			match w[0]:
				"motor":
					if d.kw > 0.0 or w.size() != 6 or w[3] != "kW" or w[5] != "rpm" or not w[2].is_valid_float() or not w[4].is_valid_float() or w[2].to_float() < 0.05 or w[2].to_float() > 15.0 or w[4].to_float() < 100.0 or w[4].to_float() > 6000.0:
						bad = "write it like: motor M 2.2 kW 1450 rpm; one of 0.05 to 15 kW, 100 to 6000 rpm"
					else:
						d.kw = w[2].to_float()
						d.rated = w[4].to_float() * TAU / 60.0
				"gearbox":
					var r: float = w[1].get_slice(":", 1).to_float() / maxf(w[1].get_slice(":", 0).to_float(), 0.001) if w.size() > 1 and w[1].contains(":") else 0.0
					if w.size() != 4 or w[3] != "%" or r < 1.0 or r > 100.0 or w[2].to_float() < 50.0 or w[2].to_float() > 98.0:
						bad = "write it like: gearbox 1:12 96 %; 1:1 to 1:100, 50 to 98 %"
					else:
						d.ratio *= r
						d.good *= w[2].to_float() / 100.0
				"shaft":
					ended = true
				"screw":
					if w.size() != 5 or w[2] != "mm" or w[4] != "mm" or w[1].to_float() < 0.5 or w[1].to_float() > 50.0 or w[3].to_float() < 10.0 or w[3].to_float() > 3000.0:
						bad = "write it like: screw 5 mm 400 mm; pitch and way"
					else:
						d.end = "screw"
						d.pitch = w[1].to_float()
						d.way = w[3].to_float()
						ended = true
				"belt":
					if w.size() != 7 or w[2] != "mm" or w[4] != "m" or w[1].to_float() < 30.0 or w[1].to_float() > 500.0 or w[3].to_float() < 0.5 or w[3].to_float() > 20.0 or not w[5].is_valid_ascii_identifier() or not w[6].is_valid_ascii_identifier():
						bad = "write it like: belt 100 mm 3 m IN OUT; drum, length and two places"
					else:
						d.end = "belt"
						d.drum = w[1].to_float()
						d.long = w[3].to_float()
						d.from = w[5]
						d.to = w[6]
						ended = true
				_:
					bad = "nobody knows %s here" % w[0]
		if bad != "":
			d.faults.append([n + 1, bad])
	if d.kw == 0.0 and d.faults.is_empty():
		d.faults.append([1, "it has no motor"])
	return d


## N*m of the motor at its plate.
func plate_nm() -> float:
	return kw * 1000.0 / rated


## Torque a rad/s behind what it is told: a tenth of its speed behind gives twice its torque.
func stiff() -> float:
	return plate_nm() * 20.0 / rated


func told() -> float:
	return rated * float(s["speed"]) / 1000.0 * (-1.0 if s["rev"] == 1 else 1.0) if s["on"] == 1 and s["trip"] == 0 else 0.0


## m the end goes for one radian of the motor.
func _metres() -> float:
	return pitch / 1000.0 / TAU / ratio if end == "screw" else drum / 2000.0 / ratio


## Torque at rest and its fall per rad/s of the shaft outside, for whoever works out the whole train.
func line() -> Vector2:
	if told() == 0.0:
		return Vector2.ZERO
	return Vector2(minf(stiff() * absf(told()), plate_nm() * 2.5) * ratio * good * signf(told()), stiff() * ratio * ratio * good)


func step(dt: float = 0.1) -> void:
	var want: float = told()
	var live: bool = want != 0.0 and host.energy(20.0 * dt)
	if not live:
		want = 0.0
	var holds: float = 0.0 # N*m at the motor that stands against it
	match end:
		"shaft":
			holds = absf(float(s["load"])) / ratio / good
		"screw":
			holds = (absf(float(s["load"])) + float(s["lift"]) * (1.0 if want > 0.0 else -0.2)) * _metres() / good / 0.6
		"belt":
			holds = ((s["belt"] as Array).size() * PIECE_KG * 9.81 * 0.05 + 10.0 * long) * _metres() / good
	holds = maxf(holds, 0.0) + plate_nm() * 0.02
	var t: float = 0.0
	var w: float = s["w"]
	if outside >= 0.0:
		w = outside * ratio * signf(want)
		t = clampf(stiff() * (want - w), -2.5 * plate_nm(), 2.5 * plate_nm()) if live else 0.0
	else:
		var j: float = plate_nm() / rated * 0.3 # it comes up to speed in a third of a second
		for _i in 10: # a stiff motor wants short steps
			t = clampf(stiff() * (want - w), -2.5 * plate_nm(), 2.5 * plate_nm()) if live else 0.0
			var against: float = holds * signf(w if absf(w) > 0.01 else t)
			var net: float = t - against if absf(t) > holds or absf(w) > 0.01 else 0.0
			var next: float = w + net / (j + stiff() * dt / 10.0) * dt / 10.0
			w = 0.0 if signf(next) != signf(w) and absf(w) > 0.01 and absf(t) < holds else next
			if not live:
				w = move_toward(w, 0.0, rated * dt / 3.0)
	s["met"] = 0
	if end == "screw":
		var x: float = float(s["x"]) + w * _metres() * 1000.0 * dt
		if x < 0.0 or x > way:
			s["met"] = 1
			w = 0.0
			t = plate_nm() * 2.5 * signf(want)
		s["x"] = clampf(x, 0.0, way)
	elif end == "belt":
		_carry(w * _metres() * dt)
	s["w"] = w
	s["nm"] = t
	var gives: float = holds * absf(w) * good * dt if live else 0.0
	var takes: float = (absf(t * w) / 0.88 + t * t / maxf(plate_nm(), 0.01) * rated * 0.02) * dt if live else 0.0
	if takes > 0.0 and not host.energy(takes):
		s["w"] = 0.0
	s["in"] = float(s["in"]) + takes
	s["out"] = float(s["out"]) + minf(gives, takes)
	s["heat"] = float(s["heat"]) + maxf(takes - gives, 0.0)
	var much: float = absf(t) / plate_nm()
	s["hot"] = clampf(float(s["hot"]) + ((much * much - 1.0) / 3.0 if much > 1.1 else -0.5) * dt / HOT * 4.0, 0.0, 1.0)
	if s["hot"] >= 1.0:
		s["trip"] = 1


func _carry(by: float) -> void:
	var b: Array = s["belt"] # [item, metres from its beginning]
	if by <= 0.0:
		return
	var free: float = long
	for i in b.size():
		b[i][1] = minf(float(b[i][1]) + by, free)
		free = float(b[i][1]) - GAP
	if not b.is_empty() and float(b[0][1]) >= long - 0.001 and host.put(to, b[0][0]):
		b.pop_front()
		s["count"] = int(s["count"]) + 1
	if b.is_empty() or float(b[-1][1]) >= GAP:
		var id: String = host.look(from)
		if id != "" and host.take(from, id):
			b.append([id, 0.0])


const TAGS: Array = ["M", "M.SPEED", "M.REV", "LOAD", "LIFT", "RESET", "RPM", "NM", "KW", "TRIP", "HOME", "END", "MM", "MMS", "MET", "MS", "COUNT", "KJ_IN", "KJ_OUT", "KJ_HEAT", "RUNS", "ON_BELT"]


func tell(tag: String, v: float) -> String:
	match tag:
		"M":
			s["on"] = int(v != 0.0)
		"M.SPEED":
			s["speed"] = clampf(v, 0.0, 1000.0)
		"M.REV":
			s["rev"] = int(v != 0.0)
		"LOAD":
			s["load"] = maxf(v, 0.0)
		"LIFT":
			s["lift"] = maxf(v, 0.0)
		"RESET":
			if v != 0.0 and s["hot"] < 0.9:
				s["trip"] = 0
		_:
			return "it takes no %s" % tag
	return ""


func read_(tag: String) -> Variant:
	var w: float = s["w"]
	match tag:
		"M":
			return s["on"]
		"M.SPEED":
			return s["speed"]
		"M.REV":
			return s["rev"]
		"RPM":
			return w / ratio * 60.0 / TAU
		"NM":
			return float(s["nm"]) * ratio * good
		"KW":
			return absf(w * float(s["nm"])) / 1000.0
		"TRIP":
			return s["trip"]
		"RUNS":
			return int(absf(w) > rated * 0.02)
		"HOME":
			return int(end == "screw" and s["x"] <= 0.5)
		"END":
			return int(end == "screw" and s["x"] >= way - 0.5)
		"MM":
			return s["x"]
		"MMS":
			return w * _metres() * 1000.0 if end == "screw" else null
		"MET":
			return s["met"]
		"MS":
			return w * _metres() if end == "belt" else null
		"COUNT":
			return s["count"]
		"ON_BELT":
			return (s["belt"] as Array).size()
		"KJ_IN", "KJ_OUT", "KJ_HEAT":
			return float(s[tag.substr(3).to_lower()]) / 1000.0
	return null


func again(v: Variant) -> bool:
	if not v is Dictionary or not (v as Dictionary).has_all(s.keys()) or not v["belt"] is Array:
		return false
	for k: String in s:
		if k == "belt":
			if (v[k] as Array).size() > 60 or not (v[k] as Array).all(func(x: Variant) -> bool: return x is Array and x.size() == 2 and x[0] is String and ItemDB.is_item(x[0]) and GameSession._number(x[1], 20.0)):
				return false
			s[k] = (v[k] as Array).map(func(x: Array) -> Array: return [String(x[0]), float(x[1])])
		elif not GameSession._number(v[k], 1.0e12):
			return false
		else:
			s[k] = int(v[k]) if s[k] is int else float(v[k])
	return true
