class_name PumpUnit
extends ShopUnit
## A concrete pump: takes pieces out of its own store and presses them through its hoses into the booms at their ends,
## as long as there is current and room. Tells and is told over posts or the data cable, like a drill.
##
## building: want: pieces somebody still asks for, -1 for all;  held_off, slow_on: told over the cable;  pumped: pieces in all

const RATE: float = 4.0 # pieces a second
const JOULES: float = 450.0 # for one of them

var code: int = 0 # 0 ready, 1 works, 2 no current, 3 no room at the far end, 4 held, 5 done, 6 empty, 7 no hose

var _ends: Array = []
var _clock: int = 0
var _part: float = 0.0
var _pulse: int = 0


func step(dt: float) -> void:
	_clock -= 1
	if _clock <= 0:
		_clock = 10
		_ends = ends()
	_pulse -= 1
	code = _why()
	if code == 0:
		_part += dt * RATE * (0.5 if (high(1) if wired(1) else b.get("slow_on", false)) else 1.0)
		while _part >= 1.0 and code < 2:
			_part -= 1.0
			var to: Array = _ends.filter(func(c: Vector2i) -> bool: return Logistics.crate_room(plant.session.buildings[c], Pouring.CONCRETE) > 0)
			if to.is_empty() or int(Logistics.crate_items(b).get(Pouring.CONCRETE, 0)) < 1:
				break
			if not draw(JOULES):
				code = 2
				break
			var c: Vector2i = to[int(b.get("pumped", 0)) % to.size()]
			Processing._change(Logistics.crate_items(b), Pouring.CONCRETE, -1)
			Processing._change(Logistics.crate_items(plant.session.buildings[c]), Pouring.CONCRETE, 1)
			b["pumped"] = int(b.get("pumped", 0)) + 1
			_pulse = 2
			if int(b.get("want", -1)) > 0:
				b["want"] = int(b["want"]) - 1
			plant.session.dirty = true
		code = maxi(code, 1)
	shows(3, [code < 2, code == 1, code == 7, code == 3, _pulse > 0])


func _why() -> int:
	if not on():
		return 2
	if b.get("halt", false) or (not high(0) if wired(0) else b.get("held_off", false)):
		return 4
	if _ends.is_empty():
		return 7
	if int(b.get("want", -1)) == 0:
		return 5
	if int(Logistics.crate_items(b).get(Pouring.CONCRETE, 0)) < 1:
		return 6
	return 0 if _ends.any(func(c: Vector2i) -> bool: return Logistics.crate_room(plant.session.buildings[c], Pouring.CONCRETE) > 0) else 3


## Booms its hoses lead to.
func ends() -> Array:
	var s: GameSession = plant.session
	var out: Array = []
	for c: Vector2i in s.buildings:
		for l: Dictionary in s.buildings[c].get("links", []):
			if l["item"] == "concrete_hose" and (c == cell or l["to"] == cell):
				var other: Vector2i = l["to"] if c == cell else c
				if s.buildings.has(other) and s.buildings[other]["kind"] == "pouring_boom":
					out.append(other)
	return out


func hear_frame(from: int, frame: Dictionary) -> void:
	if on():
		talk.hear(from, frame, self)
		if not (frame.get("put", {}) as Dictionary).is_empty():
			_told = Time.get_ticks_msec()


func say(name: String, v: int) -> void:
	put_tag(name, v)
	plant.session.dirty = true


func tag(name: String) -> Variant:
	match name:
		"N_WANT":
			return int(b.get("want", -1))
		"N_STOCK":
			return int(Logistics.crate_items(b).get(Pouring.CONCRETE, 0))
		"N_MADE":
			return int(b.get("pumped", 0))
		"N_STATE":
			return code
		"ENABLE":
			return int(not b.get("held_off", false))
		"SLOW":
			return int(b.get("slow_on", false))
		"READY":
			return int(code < 2)
		"RUN":
			return int(code == 1)
		"FAULT":
			return int(code == 7)
		"FULL":
			return int(code == 3)
	return null


func put_tag(name: String, v: int) -> bool:
	match name:
		"N_WANT":
			b["want"] = clampi(v, -1, 1_000_000)
		"ENABLE":
			b["held_off"] = v == 0
		"SLOW":
			b["slow_on"] = v != 0
		_:
			return false
	return true


func state() -> String:
	return ["READY", "PROCESSING: %d pieces a second through its hose" % roundi(RATE), "WAITING FOR POWER: it wants 400 V between L and N", "OUTPUT BLOCKED: the boom is full, no formwork takes any more",
		"HELD: ENABLE is low" if wired(0) else "HELD: it was told to stand", "DONE: it pumped all it was asked for", "WAITING FOR INPUT: it holds no wet concrete", "NOT CONNECTED: lead a concrete hose to a pouring boom"][code]
