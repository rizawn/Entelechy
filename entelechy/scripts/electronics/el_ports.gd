class_name ElPorts
extends RefCounted
## What electronic machines are to the power network (Circuits): a supply that fills a small store and a steady
## voltage made from it, signal posts, relay contacts, sensors and motor drives. Boards take from the store too,
## see ElHouse. Nothing here makes a joule: what leaves was put in before.

const STEP: float = PlantSim.STEP
const LEAST_V: float = 9.0 # below that a supply gives up
const IDLE_W: float = 1.0
const CONTACT_A: float = 10.0
const RESERVE_S: float = 0.15 # of its full power
const DRIVE_EFF: float = 0.95
const RAMP: float = 0.6 # a drive goes from rest to full in 1.7 s
const MADE: Array = [CircuitNet.HOUSING, CircuitNet.DRIVE]


static func signals(p: CircuitNet.Part) -> int:
	return mini((p.el["posts"] as Array).size(), EraFour.FIRST_RELAY) - EraFour.FIRST_SIGNAL


static func lay(net: CircuitNet, p: CircuitNet.Part) -> void:
	var n: int = p.node
	match p.type:
		CircuitNet.SENSOR:
			net._branch(n, n + 1, p.el["ohm"])
			net._branch(n + 2, n + 1, ElSensors.OHM)
		CircuitNet.DRIVE:
			net._branch(n, n + 1, 1.0e4)
			net._branch(n + 2, n + 3, 0.3)
			net._branch(n + 4, n + 6, 10000.0)
			net._branch(n + 5, n + 6, 10000.0)
		CircuitNet.GADGET: # its supply, then one branch from each signal to minus
			net._branch(n, n + 1, p.el["ohm"])
			if p.el.has("relays"):
				for i in int(p.el["relays"]):
					net._branch(n + 2 + 2 * i, n + 3 + 2 * i, CircuitNet.CONTACT_OHM)
				return
			for i in range(2, (p.el["posts"] as Array).size()):
				net._branch(n + i, n + 1, ElGadgets.OHM if (p.el["gives"] as Array).has(i) else ElGadgets.TAKES)
		CircuitNet.HOUSING:
			net._branch(n, n + 1, 1.0e4)
			net._branch(n + 2, n + 3, 0.2)
			for i in signals(p):
				net._branch(n + EraFour.FIRST_SIGNAL + i, n + 3, 1.0e6)
			for i in int(p.el.get("relays", 0)):
				net._branch(n + EraFour.FIRST_RELAY + 2 * i, n + EraFour.FIRST_RELAY + 2 * i + 1, CircuitNet.CONTACT_OHM)
			while p.posts.size() < signals(p):
				p.posts.append(ElPost.new())


static func close(net: CircuitNet, p: CircuitNet.Part, on: bool) -> void:
	var n: int = 2 if p.type == CircuitNet.SENSOR else 1 if p.type == CircuitNet.GADGET and p.el.has("relays") else (p.el["posts"] as Array).size() - 1 if p.type == CircuitNet.GADGET else 4 if p.type == CircuitNet.DRIVE else 2 + signals(p)
	for i in n:
		net._close(p.first + i, on)
	for i in int(p.el.get("relays", 0)):
		net._close(p.first + n + i, on and int(p.b.get("rel", 0)) >> i & 1 == 1)


## Takes from the line what its store has room for, less when the line sags.
static func _draw(c: Circuits, p: CircuitNet.Part, least: float) -> void:
	var w: float = p.el["w"]
	var v: float = maxf(absf(p.volts), least)
	var room: float = maxf(w * RESERVE_S - float(p.b.get("heat", 0.0)), 0.0) / STEP
	room = minf(room, w) * clampf((v / least - 1.0) * 4.0, 0.05, 1.0)
	p.want = minf(room, lerpf(p.want, room, 0.3) + 2.0)
	c._source(p.first, clampf(v * v / maxf(p.want, 0.001), 0.5, 1.0e8), 0.0, 0.0, 0.0, -1.0, -1.0)


static func drive(c: Circuits, p: CircuitNet.Part) -> void:
	match p.type:
		CircuitNet.SENSOR:
			c._source(p.first + 1, ElSensors.OHM, 0.0, ElSensors.volts(c.plant, p.cell, p.b, absf(p.volts)), 0.0, -1.0, -1.0)
		CircuitNet.GADGET:
			for i in mini(p.gives.size(), (p.el["gives"] as Array).size()):
				c._source(p.first + int(p.el["gives"][i]) - 1, ElGadgets.OHM, 0.0, p.gives[i], 0.0, -1.0, -1.0)
		CircuitNet.HOUSING:
			var bench: bool = BuildingDB.INFO[p.kind].has("bench") and float(p.el["v"]) > 100.0
			_draw(c, p, 140.0 if bench else float(p.el["v"]) * 0.6 if float(p.el["v"]) > 100.0 else LEAST_V)
			var has: float = float(p.b.get("heat", 0.0)) / STEP
			var e: float = (float(p.b.get("lab", {}).get("volts", 0.0)) if p.b.get("lab", {}).get("on", false) else 0.0) if bench else EraFour.GIVES
			p.cap = minf(float(p.el["w"]), has)
			c._source(p.first + 1, 0.2, 0.0, e if has > 0.5 else 0.0, 0.0, p.cap / maxf(e, 1.0), 0.0)
			for i in p.posts.size():
				c._source(p.first + 2 + i, p.posts[i].net_r, 0.0, p.posts[i].net_e, 0.0, -1.0, -1.0)
		CircuitNet.DRIVE:
			_draw(c, p, float(p.el["from"]) * 0.6)
			var goal: float = p.ask if float(p.b.get("heat", 0.0)) > 1.0 else 0.0
			p.b["duty"] = move_toward(float(p.b.get("duty", 0.0)), goal, RAMP * STEP)
			var back: bool = float(p.b["duty"]) < 0.0
			c._a[p.first + 1] = p.node + (3 if back else 2)
			c._b[p.first + 1] = p.node + (2 if back else 3)
			c._close(p.first + 1, not p.left_out and not p.b.get("tripped", false))
			var e: float = absf(float(p.b["duty"])) * float(p.el["v"])
			p.cap = minf(float(p.el["w"]), float(p.b.get("heat", 0.0)) / STEP)
			c._source(p.first + 1, 0.3, 0.0, e, 0.0, minf(p.cap / maxf(e, 1.0), 1.5 * float(p.el["w"]) / float(p.el["v"])), 0.0)


## Books what passed. Returns the amperes that wear a contact or winding, and how many it stands.
static func read(c: Circuits, p: CircuitNet.Part) -> float:
	var plant: PlantSim = c.plant
	plant.count("current_used", p.watts * STEP)
	if p.type == CircuitNet.SENSOR:
		var i: Vector2 = c._i(p.first + 1)
		var v: Vector2 = c._v(p.node + 2, p.node + 1)
		_book(plant, v.x * i.x, i.x * i.x * ElSensors.OHM)
		p.va = v.x
		return 0.0
	if p.type == CircuitNet.GADGET and p.el.has("relays"):
		p.amps = 0.0
		for k in int(p.el["relays"]):
			var a: float = c._i(p.first + 1 + k).length()
			plant.count("wire_loss", a * a * CircuitNet.CONTACT_OHM * STEP)
			p.amps = maxf(p.amps, a)
		return CONTACT_A
	if p.type == CircuitNet.GADGET:
		p.told.resize((p.el["posts"] as Array).size())
		for i in range(2, p.told.size()):
			p.told[i] = c._v(p.node + i, p.node + 1).x
			var a: float = c._i(p.first + i - 1).x
			_book(plant, p.told[i] * a, a * a * ElGadgets.OHM if (p.el["gives"] as Array).has(i) else 0.0)
		return 0.0
	var out: Vector2 = c._i(p.first + 1)
	var r: float = c._w[1 + (p.first + 1) * 8 + 2]
	var given: float = -out.x * c._v(c._a[p.first + 1], c._b[p.first + 1]).x
	var lost: float = out.length_squared() * r
	plant.count("current_made", (given + lost) * STEP)
	plant.count("wire_loss", lost * STEP)
	p.va = given
	if p.type == CircuitNet.DRIVE:
		for k in 2:
			plant.count("current_used", c._v(p.node + 4 + k, p.node + 6).length() * c._i(p.first + 2 + k).length() * STEP)
		var told: float = clampf(c._v(p.node + 4, p.node + 6).x / EraFour.GIVES, 0.0, 1.0)
		p.ask = (0.0 if told < 0.04 else told) * (-1.0 if c._v(p.node + 5, p.node + 6).x > EraFour.GIVES * 0.5 else 1.0)
		p.b["heat"] = maxf(float(p.b.get("heat", 0.0)) + (p.watts * DRIVE_EFF - given - lost - 2.0) * STEP, 0.0)
		p.amps = out.length()
		return float(p.el["w"]) / float(p.el["v"])
	p.b["heat"] = maxf(float(p.b.get("heat", 0.0)) + (p.watts - given - lost - IDLE_W) * STEP, 0.0)
	for k in p.posts.size():
		var i: float = c._i(p.first + 2 + k).x
		var v: float = c._v(p.node + EraFour.FIRST_SIGNAL + k, p.node + 3).x
		_book(plant, v * i, i * i * p.posts[k].net_r)
		p.posts[k].after_net(v, i)
	var most: float = 0.0
	for k in int(p.el.get("relays", 0)):
		var a: float = c._i(p.first + 2 + p.posts.size() + k).length()
		plant.count("wire_loss", a * a * CircuitNet.CONTACT_OHM * STEP)
		most = maxf(most, a)
	p.amps = most if p.el.has("relays") else p.amps
	return CONTACT_A if p.el.has("relays") else 0.0


## Watts into a source with a resistance inside: the resistance warms, the source gives or takes the rest.
static func _book(plant: PlantSim, watts: float, lost: float) -> void:
	plant.count("wire_loss", lost * STEP)
	if watts - lost < 0.0:
		plant.count("current_made", (lost - watts) * STEP)
	else:
		plant.count("current_used", (watts - lost) * STEP)
