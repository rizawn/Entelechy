class_name Circuits
extends CircuitNet
## Everything that carries current, ten times a second. Writes the state of every part into its branches
## and reads the answer; volts and amperes come from the native core (genesis/circuit.h), torque and back
## force of motors and generators as well (genesis/emachine.h).
## Between shaft and wire lie a few joules: neither side can take what the other has not given.

const STEP: float = PlantSim.STEP
const OVER: float = 1.3 # of its rated volts a part survives
const BURN: float = 2.5 # heat at which a winding or cable is gone; rated current warms to 1


# ---------------------------------------------------------------- one step

func step() -> void:
	if parts.is_empty():
		return
	_runs += 1
	for p: Part in parts:
		if p.type == CONTACT and _picks(p) != p.b.get("in", false):
			p.b["in"] = not p.b.get("in", false)
			if p.el.get("opens", false): # a magnetic valve
				p.b["on"] = p.b["in"]
				plant.sim.mark_dirty()
			plant.session.dirty = true
			_stale = true
			_note(p)
	if _stale or (_runs % 10 == 0 and _alternators > 0): # one may have come into step
		_settle_contacts()
	_drive()
	_r = SimBridge.plant_step(4, _w, _t)
	if _r.is_empty():
		AppLog.error("plant", "the core refused a current step")
		_r.resize(1 + 3 * _nodes + 3 * _a.size() + _t.size() / 7 * 2)
	status = int(_r[0])
	_read()
	_read_wires()


## What the goals count when a contact moves by itself.
func _note(p: Part) -> void:
	var s: GameSession = plant.session
	if p.el["drive"] == "coil":
		s.count_stat("relay_switched", 1)
		if p.kind == "load_shedder":
			s.count_stat("shed", 1)
		elif p.kind == "transfer_switch" and not p.b["in"]:
			s.count_stat("transferred", 1)
	elif p.kind == "float_switch" and parts.any(func(q: Part) -> bool: return q.el.has("coil") and q.zone != null and not q.zone.sources.is_empty()) \
			and parts.any(func(q: Part) -> bool: return q.index < 0 and BuildingDB.like(q.kind) == "beam_water_pump"):
		s.count_stat("auto_pump", 1)


## Whether a contact is in its worked position.
func _picks(p: Part) -> bool:
	var b: Dictionary = p.b
	match p.el["drive"]:
		"hand":
			return b.get("on", p.el.get("rest", false)) and not b.get("tripped", false)
		"trip":
			return b.get("tripped", false)
		"push":
			b["push"] = maxf(float(b.get("push", 0.0)) - STEP, 0.0)
			return float(b["push"]) > 0.0
		"sense":
			return Sensors.reads(plant, p.cell, b, b.get("in", false))
	# a coil
	var was: bool = b.get("in", false)
	var v: float = absf(p.volts) / float(p.el["v"])
	var pulls: bool = v >= float(p.el.get("drop", 0.35) if was else p.el.get("pick", 0.7))
	if p.el.has("reset"):
		return (was or v >= 0.7) and p.va < 0.7 # its second coil lets go
	if p.el.has("delay"):
		var wait: float = float(p.el["delay"]) * (int(b.get("set", 0)) % 5 + 1)
		b["wait"] = minf(float(b.get("wait", 0.0)) + STEP, wait) if pulls else 0.0
		return pulls and float(b["wait"]) >= wait - 0.001
	return pulls


func _source(i: int, r: float, x: float, e_re: float, e_im: float, most: float, most_in: float) -> void:
	i = 1 + i * 8
	_w[i + 2] = maxf(r, 1.0e-4)
	_w[i + 3] = x
	_w[i + 4] = e_re
	_w[i + 5] = e_im
	_w[i + 6] = most
	_w[i + 7] = most_in


func _drive() -> void:
	var plates: PackedFloat64Array = PackedFloat64Array()
	var turning: Array[Part] = []
	for p: Part in parts:
		if p.left_out:
			p.line = Vector2.ZERO
		match p.type:
			DC_MOTOR, MOTOR, MOTOR3, DYNAMO, ALTERNATOR, ALTERNATOR3:
				p.omega = plant.sim.rpm_of(p.cell) * TAU / 60.0 if p.index < 0 else p.omega if p.index >= ROLLING else _spin(p)
				turning.append(p)
				plates.append_array([EMACH[p.type], p.el["v"], p.el["w"], float(p.el["rpm"]) * TAU / 60.0, p.el.get("eff", 0.85),
					p.volts if p.type == DC_MOTOR else absf(p.volts) if p.feed.hz > 2.0 else 0.0, p.feed.hz if p.feed.ac else 0.0, p.omega if p.type == DC_MOTOR else absf(p.omega)])
			LOAD:
				if p.el.has("steps"):
					_w[1 + p.first * 8 + 2] = p.el["steps"][int(p.b.get("set", 0)) % (p.el["steps"] as Array).size()]
				p.want = 0.0 if p.left_out or not p.el.has("w") else float(p.el["w"])
			COIL, CAPACITOR:
				var f: float = p.zone.hz if p.zone.ac else 0.0
				if p.type == COIL:
					_w[1 + p.first * 8 + 3] = TAU * f * float(p.el["henry"])
				else:
					_w[1 + p.first * 8 + 2] = 0.05 if f > 0.0 else 1.0e8 # it blocks direct current
					_w[1 + p.first * 8 + 3] = -1.0 / (TAU * f * float(p.el["farad"])) if f > 0.0 else 0.0
			DRAW:
				var room: float = maxf(float(p.el["store"]) - float(p.b.get(p.el["into"], 0.0)), 0.0) / STEP if p.el.get("on", true) else 0.0
				var v: float = maxf(absf(p.volts), float(p.el["v"]) * 0.3)
				p.want = minf(room, p.el["w"])
				_w[1 + p.first * 8 + 2] = clampf(v * v / maxf(room, 0.001), float(p.el["v"]) * float(p.el["v"]) / float(p.el["w"]), 1.0e8)
			CHARGER:
				var v: float = maxf(absf(p.volts), float(p.el["from"]) * 0.3)
				# it takes less from a line that sags, so that it does not pull its own source down
				var room: float = minf(maxf(float(p.el.get("reserve", float(p.el["w"]) * 0.5)) - float(p.b.get("heat", 0.0)), 0.0) / STEP, p.el["w"]) * clampf((v / float(p.el["from"]) - 0.7) / 0.2, 0.05, 1.0)
				room = minf(room, lerpf(p.want, room, 0.2) + 5.0)
				p.want = room
				_w[1 + p.first * 8 + 2] = clampf(v * v / maxf(room, 0.001), float(p.el["from"]) * float(p.el["from"]) / float(p.el["w"]), 1.0e8)
				p.cap = minf(float(p.el["w"]) * 0.8, float(p.b.get("heat", 0.0)) / STEP)
				_source(p.first + 1, 0.02, 0.0, float(p.el["v"]), 0.0, p.cap / float(p.el["v"]), 0.0)
			STEAM:
				var e: float = float(p.el["v"]) * minf(PlantSim.pressure(p.b) / 0.25, 1.0)
				p.cap = minf(p.el["w"], float(p.b.get("steam", 0.0)) * PlantSim.STEAM_EFF * 0.75 / STEP)
				# the turbine inside gives so many watts, whatever the volts; the mean of two steps keeps that calm
				var most: float = p.cap / maxf(absf(p.volts), maxf(e * 0.4, 1.0))
				_source(p.first, 0.1, 0.0, e, 0.0, sqrt(most * maxf(_w[1 + p.first * 8 + 6], 0.1)), 0.0)
			BATTERY:
				var full: float = float(p.el["kj"]) * 1000.0
				var has: float = p.b.get("charge", 0.0)
				var e: float = float(p.el["v"]) * (0.9 + 0.2 * has / full)
				p.cap = minf(float(p.el["amps"]) * e, has / STEP)
				_source(p.first, p.el["ohm"], 0.0, e, 0.0, p.cap / e, minf(float(p.el["amps"]) * 0.5, (full - has) / STEP / e))
			TRAFO, TRAFO3:
				var f: float = maxf(p.zone.hz, 5.0) / 50.0
				for i in (1 if p.type == TRAFO else 3):
					_t[(p.trafo + i) * 7 + 6] = 0.04 * float(p.el["v"]) * float(p.el["v"]) / float(p.el["va"]) * (1.0 if p.type == TRAFO else 3.0) * f
	if turning.is_empty():
		return
	var m: PackedFloat64Array = SimBridge.plant_step(5, plates, PackedFloat64Array())
	if m.size() != turning.size() * 7:
		AppLog.error("plant", "the core refused the motors")
		return
	for i in turning.size():
		_turn(turning[i], m, i * 7)


## Speed of a small machine on a board: a hand turns the generator, the motor drives only its fan.
func _spin(p: Part) -> float:
	var full: float = float(p.el["rpm"]) * TAU / 60.0
	if p.type == DYNAMO:
		p.b["push"] = maxf(float(p.b.get("push", 0.0)) - STEP, 0.0)
		if float(p.b["push"]) > 0.0:
			p.b["heat"] = minf(float(p.b.get("heat", 0.0)) + float(p.el["w"]) * 1.2 * STEP, float(p.el["w"]) * 0.3)
			return full
		p.b["heat"] = 0.0
		return 0.0
	var fan: float = float(p.el["w"]) / full # torque it asks for at full speed
	var j: float = fan * 0.5 / full # half a second to come up to speed
	p.debt = 0.0
	return (p.omega + p.line.x / j * STEP) / (1.0 + (p.line.y + fan / full * absf(p.omega) / full) / j * STEP)


## A motor or generator at its present speed.
func _turn(p: Part, m: PackedFloat64Array, at: int) -> void:
	var w: float = p.el["w"]
	match p.type:
		DC_MOTOR:
			p.want = w / float(p.el.get("eff", 0.85))
			_source(p.first, m[at], 0.0, m[at + 2], 0.0, 0.0, -1.0) # it never feeds the line
			p.line = Vector2(m[at + 4], m[at + 5]) if p.debt <= 0.0 and not _dead(p) else Vector2.ZERO
		MOTOR, MOTOR3:
			p.want = w / float(p.el.get("eff", 0.85))
			var turns: bool = absf(p.omega) > float(p.el["rpm"]) * TAU / 120.0
			var z: Vector2 = _beside(Vector2(m[at], m[at + 1]), m[at + 3])
			for i in (3 if p.type == MOTOR3 else 1):
				_source(p.first + i, z.x, z.y, 0.0, 0.0, -1.0, -1.0)
			p.line = Vector2(m[at + 4], m[at + 5]) if p.debt <= 0.0 and not _dead(p) and absf(p.volts) > 1.0 and (turns or not p.lame) else Vector2.ZERO
		_:
			var share: float = absf(p.omega) / (float(p.el["rpm"]) * TAU / 60.0)
			var e: float = minf(absf(m[at + 2]), float(p.el["v"]) * 1.05) # its regulator weakens the field above rated speed
			p.hz = m[at + 6]
			if p.zone.main == p:
				p.zone.hz = p.hz
			var peak: float = float(p.el.get("peak", 1.5)) if float(p.b.get("hot", 0.0)) < 1.6 else 1.0
			p.cap = w * minf(share, 1.0)
			var most: float = minf(peak * w / float(p.el["v"]), float(p.b.get("heat", 0.0)) / STEP / maxf(e, 1.0))
			if p.type == ALTERNATOR3:
				for i in 3:
					var angle: float = -TAU / 3.0 * i
					_source(p.first + i, m[at], m[at + 1], e / sqrt(3.0) * cos(angle), e / sqrt(3.0) * sin(angle), most / sqrt(3.0), most / sqrt(3.0)) # one phase may take back what the others give
			else:
				_source(p.first, m[at], m[at + 1], e, 0.0, most, 0.0)


## A fan, cooler or lamp that has enough current to do its work.
static func runs(b: Dictionary) -> bool:
	return not b.get("tripped", false) and float(b.get("volts", 0.0)) > float(EraThree.el_of(b["kind"])["v"]) * 0.7


## How much more a winding or cable on this cell carries: a fan beside it blows on it.
func _blown(c: Vector2i) -> float:
	for d: Vector2i in BuildingDB.DIRS:
		var n: Dictionary = plant.session.buildings.get(c + d, {})
		if n.get("kind", "") == "ventilation_fan" and runs(n):
			return 1.2
	return 1.0


static func _dead(p: Part) -> bool:
	return p.left_out or p.b.get("tripped", false)


## Impedance of r + jx with a reactance beside it.
static func _beside(z: Vector2, xm: float) -> Vector2:
	if xm <= 0.0:
		return z
	var top: Vector2 = Vector2(-z.y * xm, z.x * xm)
	var low: Vector2 = Vector2(z.x, z.y + xm)
	return Vector2(top.x * low.x + top.y * low.y, top.y * low.x - top.x * low.y) / low.length_squared()


# ---------------------------------------------------------------- the answer

func _v(a: int, b: int) -> Vector2:
	return Vector2(_r[1 + a * 3] - _r[1 + b * 3], _r[2 + a * 3] - _r[2 + b * 3])


func _i(branch: int) -> Vector2:
	var at: int = 1 + _nodes * 3 + branch * 3
	return Vector2(_r[at], _r[at + 1])


## Volts between two posts of a part.
func between(p: Part, a: int, b: int) -> float:
	return _v(p.node + a, p.node + b).length() if p.node + maxi(a, b) < _nodes and not _r.is_empty() else 0.0


## Volts between any two posts of one circuit.
func volts_of(p: Part, a: int, q: Part, b: int) -> float:
	return _v(p.node + a, q.node + b).length() if maxi(p.node + a, q.node + b) < _nodes and not _r.is_empty() else 0.0


func _read() -> void:
	for p: Part in parts:
		if p.type == JOINT:
			p.amps = 0.0
			p.b["volts"] = _v(p.node, p.node + 1).length() if (p.el["posts"] as Array).size() > 1 else 0.0
			continue
		var v: Vector2 = _v(p.node, p.node + 1)
		var i: Vector2 = _i(p.first)
		p.volts = v.x if v.y == 0.0 else v.length()
		p.amps = i.length()
		p.watts = v.dot(i)
		p.va = v.length() * p.amps
		var rated: float = 0.0
		match p.type:
			LOAD, COIL, CAPACITOR:
				plant.count("current_used", p.watts * STEP)
			DRAW:
				plant.count("current_used", p.watts * STEP)
				p.b[p.el["into"]] = float(p.b.get(p.el["into"], 0.0)) + p.watts * STEP
			DC_MOTOR, MOTOR, MOTOR3:
				if p.type == MOTOR3:
					_three(p)
				plant.count("current_used", p.watts * STEP)
				var paid: float = float(p.b.get("heat", 0.0)) + p.watts * STEP - p.debt
				p.debt = maxf(-paid, 0.0)
				p.b["heat"] = clampf(paid, 0.0, float(p.el["w"]) * 0.3)
				rated = float(p.el["w"]) / float(p.el.get("eff", 0.85)) / float(p.el["v"]) * (1.15 if p.type != DC_MOTOR else 1.0)
			DYNAMO, ALTERNATOR, ALTERNATOR3:
				_give(p)
				rated = float(p.el["w"]) / float(p.el["v"])
			STEAM:
				p.watts = maxf(-p.watts, 0.0)
				var used: float = p.amps * p.amps * _w[1 + p.first * 8 + 2] + p.watts
				plant.use_steam(p.b, used * STEP / (PlantSim.STEAM_EFF * 0.75))
				plant.count("current_made", used * STEP)
				plant.count("wire_loss", (used - p.watts) * STEP)
			BATTERY:
				var e: float = _w[1 + p.first * 8 + 4]
				plant.count("wire_loss", i.x * (v.x - e) * STEP) # at its limit it warms more than its resistance alone would
				plant.count("battery_in" if i.x > 0.0 else "battery_out", absf(i.x) * e * STEP)
				p.b["charge"] = clampf(float(p.b.get("charge", 0.0)) + i.x * e * STEP * (0.85 if i.x > 0.0 else 1.0), 0.0, float(p.el["kj"]) * 1000.0)
			CHARGER:
				plant.count("current_used", p.watts * STEP)
				var out: Vector2 = _i(p.first + 1)
				var given: float = -out.x * _v(p.node + 2, p.node + 3).x + out.length_squared() * 0.02
				plant.count("current_made", given * STEP)
				plant.count("wire_loss", out.length_squared() * 0.02 * STEP)
				p.va = given
				p.b["heat"] = maxf(float(p.b.get("heat", 0.0)) + (p.watts * 0.8 - given) * STEP, 0.0)
			CONTACT:
				_read_contact(p)
				continue
			TRAFO, TRAFO3:
				var amps: float = 0.0
				for k in (1 if p.type == TRAFO else 3):
					var at: int = 1 + _nodes * 3 + _a.size() * 3 + (p.trafo + k) * 2
					var out: Vector2 = Vector2(_r[at], _r[at + 1])
					amps = maxf(amps, out.length())
					var iron: float = _i(p.first + k).length_squared() * _w[1 + (p.first + k) * 8 + 2]
					plant.count("wire_loss", (out.length_squared() * _t[(p.trafo + k) * 7 + 5] + iron) * STEP)
				p.va = amps * float(p.el["v"]) * (1.0 if p.type == TRAFO else 3.0)
				p.amps = amps
				rated = float(p.el["va"]) / float(p.el["v"]) / (1.0 if p.type == TRAFO else 3.0)
				p.b["volts"] = absf(p.volts)
			METER:
				_read_meter(p)
		p.b["volts"] = absf(p.volts)
		_wear(p, rated)


func _three(p: Part) -> void:
	var sum: float = 0.0
	var amps: float = 0.0
	var low: float = INF
	var high: float = 0.0
	for k in 3:
		sum += _v(p.node + k, p.node + 3).dot(_i(p.first + k))
		amps += _i(p.first + k).length() / 3.0
		low = minf(low, _v(p.node + k, p.node + (k + 1) % 3).length())
		high = maxf(high, _v(p.node + k, p.node + (k + 1) % 3).length())
	p.lame = low < high * 0.7 # two phases carry on a motor that turns, but do not start one
	p.watts = sum
	p.amps = amps
	p.volts = low
	p.va = sqrt(3.0) * low * amps


## A generator: what left it comes out of its field, and the shaft has to put it back.
func _give(p: Part) -> void:
	var made: float = 0.0
	var out: float = 0.0
	var amps: float = 0.0
	for k in (3 if p.type == ALTERNATOR3 else 1):
		var i: Vector2 = _i(p.first + k)
		var v: Vector2 = _v(p.node + k, p.node + 3) if p.type == ALTERNATOR3 else _v(p.node, p.node + 1)
		out -= v.dot(i)
		made += -v.dot(i) + i.length_squared() * _w[1 + (p.first + k) * 8 + 2]
		amps = maxf(amps, i.length())
	p.watts = maxf(out, 0.0)
	p.amps = amps * (sqrt(3.0) if p.type == ALTERNATOR3 else 1.0)
	p.va = p.amps * absf(p.volts)
	if made < 0.0: # a faster one drives it: that warms its winding
		plant.count("wire_loss", -made * STEP)
		made = 0.0
		p.watts = 0.0
	plant.count("current_made", made * STEP)
	plant.count("wire_loss", (made - p.watts) * STEP)
	var store: float = maxf(float(p.b.get("heat", 0.0)) - made * STEP, 0.0)
	p.b["heat"] = store
	var full: float = float(p.el["w"]) * 0.3
	var share: float = minf(absf(p.omega) / (float(p.el["rpm"]) * TAU / 60.0), 1.0)
	var refill: float = minf((full - store) / 0.5, float(p.el["w"]) * 0.25 * share) # gently, so that a hand can start it
	var ask: float = clampf(made + refill, 0.0, (float(p.el["w"]) * 2.0 + 10.0) * share)
	if p.index < 0:
		plant.loads[p.cell] = ask / absf(p.omega) if absf(p.omega) > 0.5 else 0.0


func _read_contact(p: Part) -> void:
	var i: int = p.first
	p.watts = 0.0
	p.amps = 0.0
	if p.el.has("coil"):
		var v: float = _v(p.node + int(p.el["coil"][0]), p.node + int(p.el["coil"][1])).length()
		p.volts = v
		p.watts = v * _i(i).length()
		i += 1
		if p.el.has("reset"):
			p.va = _v(p.node + int(p.el["reset"][0]), p.node + int(p.el["reset"][1])).length() / float(p.el["v"])
			p.watts += p.va * float(p.el["v"]) * _i(i).length()
			i += 1
		plant.count("current_used", p.watts * STEP)
	for x: Array in (p.el.get("through", []) as Array) + (p.el.get("poles", []) as Array):
		for k in range(1, x.size()):
			if int(x[k]) >= 0:
				var a: float = _i(i).length()
				p.amps = maxf(p.amps, a)
				plant.count("wire_loss", a * a * CONTACT_OHM * STEP)
				i += 1
	p.b["volts"] = p.volts
	if p.el.has("amps"):
		_trip(p, p.el["sets"][int(p.b.get("set", 0)) % (p.el["sets"] as Array).size()] if p.el.has("sets") else p.el["amps"], p.el.get("tau", 10.0))


func _read_meter(p: Part) -> void:
	var i: int = p.first
	var v: Vector2 = Vector2.ZERO
	if p.el.has("across"):
		v = _v(p.node + int(p.el["across"][0]), p.node + int(p.el["across"][1]))
		plant.count("current_used", v.length() * _i(i).length() * STEP)
		i += 1
	var a: Vector2 = _i(i) if p.el.has("series") else Vector2.ZERO
	plant.count("wire_loss", a.length_squared() * CONTACT_OHM * 2.0 * STEP)
	p.volts = v.length()
	p.amps = a.length()
	p.watts = absf(v.dot(a))
	p.va = p.volts * p.amps
	p.lag = v.angle_to(a)
	if p.el.get("sums", false):
		p.b["sum"] = float(p.b.get("sum", 0.0)) + p.watts * STEP


## Heat follows the square of the current; `amps` for good warms to 1, and 1.3 opens it.
func _trip(p: Part, amps: float, tau: float) -> void:
	var x: float = p.amps / amps
	var hot: float = p.b.get("hot", 0.0)
	hot += (x * x - hot) * minf(STEP / tau, 1.0)
	p.b["hot"] = hot
	if hot > 1.3 and not p.b.get("tripped", false):
		p.b["tripped"] = true
		_stale = true
		plant.sim.told.emit("%s has opened: more than %.0f A passed" % [EraThree.name_of(p.kind), amps], 2)


## Too many volts or amperes for too long spoil a winding or a lamp.
func _wear(p: Part, rated: float) -> void:
	if p.el.get("tough", false) or p.b.get("tripped", false):
		return
	var hot: float = p.b.get("hot", 0.0)
	if rated > 0.0:
		var x: float = p.amps / rated
		if x > 1.0:
			x /= _blown(p.cell)
		hot += (x * x - hot) * STEP / 60.0
	else:
		hot = maxf(hot - STEP * 0.2, 0.0)
	if p.el.has("v") and p.type != METER and p.type != CHARGER and not SOURCES.has(p.type) and absf(p.volts) > float(p.el.get("from", p.el["v"])) * OVER:
		hot += 3.0 * STEP
	p.b["hot"] = hot
	if hot > BURN and not SOURCES.has(p.type):
		p.b["tripped"] = true
		_stale = true
		plant.session.dirty = true
		plant.sim.told.emit("%s has burnt out: %s" % [EraThree.name_of(p.kind), "too many volts" if absf(p.volts) > float(p.el.get("from", p.el["v"])) * OVER else "too much current for too long"], 2)


func _read_wires() -> void:
	var loss: float = 0.0
	for n in _wires.size():
		var w: Wire = _wires[n]
		var amps: float = 0.0
		for i in w.cores:
			var at: int = 1 + _nodes * 3 + (w.first + i) * 3
			var a2: float = _r[at] * _r[at] + _r[at + 1] * _r[at + 1]
			loss += a2 * w.ohm
			amps = maxf(amps, a2)
		if w.link == null:
			continue
		amps = sqrt(amps)
		w.link["amps"] = amps
		w.a.amps += amps * 0.5 if w.a.type == JOINT else 0.0
		w.b.amps += amps * 0.5 if w.b.type == JOINT else 0.0
		if n % 10 == _runs % 10:
			_warm(w, amps)
	plant.count("wire_loss", loss * STEP)
	for p: Part in parts:
		if p.type == JOINT and p.el.has("amps"):
			_trip(p, p.el["amps"], p.el.get("tau", 10.0))


## A cable once a second: it warms with the square of the current, and its cover stands so many volts.
func _warm(w: Wire, amps: float) -> void:
	var l: Dictionary = w.link
	var x: float = amps / w.rated
	if x > 1.0:
		x /= maxf(_blown(w.a.cell), _blown(w.b.cell))
	var hot: float = float(l.get("hot", 0.0)) + (x * x - float(l.get("hot", 0.0))) / 20.0
	var volts: float = 0.0
	for i in range(1, w.cores):
		volts = maxf(volts, maxf(_v(_a[w.first + i - 1], _a[w.first + i]).length(), _v(_b[w.first + i - 1], _b[w.first + i]).length()))
	if volts > w.volts * 1.1:
		hot += 1.0
	l["hot"] = hot
	if hot > BURN and not l.get("burnt", false):
		l["burnt"] = true
		_stale = true
		plant.session.dirty = true
		plant.sim.told.emit("A cable has burnt through: %s" % ("%.0f V are too many for it" % volts if volts > w.volts * 1.1 else "%.0f A are too many for it" % amps), 2)


## Joules a motor's shaft took, or a generator's received, since the last step.
func settle(c: Vector2i, work: float) -> void:
	var p: Part = by_cell.get(c)
	if p != null:
		settle_part(p, work)


func settle_part(p: Part, work: float) -> void:
	if p.type in [DYNAMO, ALTERNATOR, ALTERNATOR3]:
		plant.count("shaft_to_dynamo", work)
		p.b["heat"] = float(p.b.get("heat", 0.0)) + work
		return
	plant.count("shaft_from_current", work)
	var left: float = float(p.b.get("heat", 0.0)) - work
	p.b["heat"] = maxf(left, 0.0)
	p.debt = maxf(-left, 0.0) # it pushes again when that is paid


## Torque at rest and its fall per rad/s of a motor's shaft.
func line_of(c: Vector2i) -> Vector2:
	var p: Part = by_cell.get(c)
	return p.line if p != null else Vector2.ZERO


## {cap, wanted, given, used, volts, hz, ac, fault, source} of everything joined to this machine.
func island(cell: Vector2i) -> Dictionary:
	var out: Dictionary = {"cap": 0.0, "wanted": 0.0, "given": 0.0, "used": 0.0, "fault": "", "source": "", "hz": 0.0, "ac": false, "sources": 0, "loads": 0}
	var own: Part = by_cell.get(cell)
	if own == null or own.zone == null:
		return out
	out["fault"] = own.zone.fault if own.zone.fault != "" else own.fault
	out["ac"] = own.zone.ac
	out["hz"] = own.zone.hz
	for p: Part in parts:
		if p.zone != own.zone:
			continue
		if SOURCES.has(p.type):
			out["cap"] += p.cap
			out["given"] += maxf(-p.watts, 0.0) if p.type == BATTERY else p.va if p.type == CHARGER else p.watts
			out["source"] = p.kind if out["source"] == "" or p.type != BATTERY else out["source"]
			out["sources"] += 1
		elif p.type in [LOAD, DRAW, DC_MOTOR, MOTOR, MOTOR3]:
			out["wanted"] += p.want
			out["used"] += p.watts
			out["loads"] += 1
	return out
