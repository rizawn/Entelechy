class_name DrillUnit
extends ShopUnit
## A drill with a head of its own: smart, controlled, multi-head, the CNC rig and the extraction station. It takes current
## out of its store for the heads that work and stands still for a reason one can read. Without wires, cable or
## settings it simply works.
##
## building: set: at how much in store it rests (Drills.STORES);  want: pieces somebody still asks for, -1 for all there is;
##           held_off: told over the cable to stand, slow_on: to go slow;  bits: {"rock_crown": wear 0 to 1}

const POSTS: Array = ["ENABLE", "SLOW", "RESET", "READY", "RUN", "FAULT", "FULL", "PULSE"]
const LIMITS: Array = [0, 50, 100, 200, 400, 800]
const CROWN: String = "rock_crown"
const CROWN_LIFE: float = 20000.0 # pieces
const LOOK: int = 200 # belts it looks along

var turns: float = 0.0 # rpm its heads work with now, see MechSim.speed_of
var heads: int = 1 # that stand on the ore
var working: int = 0 # that have current as well
var code: int = 0 # 0 ready, 1 works, 2 no current, 3 full, 4 held, 5 done, 6 store ahead full, 7 fault
var stock: int = -1 # what lies in the store ahead, -1 when there is none

var _clock: int = 0
var _pulse: int = 0
var _sum: int = -1


func e() -> Dictionary:
	return plant.session.crusher_entry(cell)


## Speed at which it gives its rate, and what a run brings up.
func rpm() -> float:
	return Drills.TIERS[b["kind"]][4]


func pieces() -> int:
	return Drills.TIERS[b["kind"]][1]


func step(dt: float) -> void:
	_clock -= 1
	if _clock <= 0:
		_clock = 10
		heads = _on_ore()
		stock = _stock()
	var all: int = (BuildingDB.INFO[b["kind"]].get("heads", [Vector2i.ZERO]) as Array).size()
	var slow: bool = high(1) if wired(1) else b.get("slow_on", false)
	turns = 0.0
	working = 0
	code = _why()
	if code == 0:
		var watts: float = float(EraThree.el_of(b["kind"])["w"]) * 0.8 / all * (0.6 if slow else 1.0)
		for n in range(heads, 0, -1): # with too little current some of the heads rest
			if draw(watts * n * dt):
				working = n
				break
		code = 1 if working > 0 else 2
		turns = rpm() * working / all * (0.5 if slow else 1.0)
	_count()
	shows(3, [code == 0 or code == 1, code == 1, code == 7, code == 3 or code == 6, _pulse > 0])


## 0 when nothing keeps it from work.
func _why() -> int:
	var x: Dictionary = e()
	if not on():
		return 2
	if x.get("spent", false) or b["kind"] == "cnc_rig" and not (b.get("bits", {}) as Dictionary).has(CROWN):
		return 7
	if b.get("halt", false) or (not high(0) if wired(0) else b.get("held_off", false)):
		return 4
	if int(b.get("want", -1)) == 0:
		return 5
	if not Processing.has_room(x):
		return 3
	var most: int = LIMITS[int(b.get("set", 0)) % LIMITS.size()] if BuildingDB.digs(b["kind"]) else 0
	if most > 0 and stock >= 0:
		if stock >= most:
			b["resting"] = true
		elif stock <= most / 2:
			b.erase("resting")
	else:
		b.erase("resting")
	return 6 if b.get("resting", false) else 0


## What came up since the last step: counted off the order, worn off the crown, a pulse for each run.
func _count() -> void:
	var now: int = int(e().get("sum", 0))
	var made: int = now - _sum if _sum >= 0 else 0
	_sum = now
	_pulse -= 1
	if made <= 0:
		return
	_pulse = 2
	if int(b.get("want", -1)) > 0:
		b["want"] = maxi(int(b["want"]) - made, 0)
	if (b.get("bits", {}) as Dictionary).has(CROWN):
		b["bits"][CROWN] = float(b["bits"][CROWN]) + made / CROWN_LIFE * float(plant.session.rules["wear"])
		if float(b["bits"][CROWN]) >= 1.0:
			b["bits"].erase(CROWN)


func _on_ore() -> int:
	var id: String = b.get("vein", "")
	var spots: Array = BuildingDB.INFO[b["kind"]].get("heads", [])
	if spots.is_empty() or not Fields.is_id(id):
		return maxi(spots.size(), 1)
	var gen: WorldGen = plant.sim.build.chunks.gen
	var f: Dictionary = plant.sim.build.chunks.field(id)
	return spots.filter(func(at: Vector2i) -> bool:
		var c: Vector2i = BuildingDB.ground(cell) + BuildingDB.turned(at, int(b["rot"]))
		return not f.is_empty() and Fields.inside(gen, f, c.x + 0.5, c.y + 0.5) > 0.0).size()


## Follows the belt in front of it to the first crate and counts what lies there of its ore. -1 when the way ends.
func _stock() -> int:
	var item: String = (Processing.recipe_of(e())["out"] as Dictionary).keys()[0]
	var s: GameSession = plant.session
	var at: Vector2i = beside(0)
	var from: Vector2i = cell
	for _n in LOOK:
		at = s.covers.get(at, at)
		if not s.buildings.has(at):
			return -1
		var there: Dictionary = s.buildings[at]
		if BuildingDB.is_crate(there["kind"]):
			return int((there.get("items", {}) as Dictionary).get(item, 0))
		if not BuildingDB.MOVERS.has(there["kind"]):
			return -1
		var next: Array = plant.sim.logistics.outs(at, there, item)
		if next.is_empty() or next[0] == from:
			return -1
		from = at
		at = next[0]
	return -1


# ---------------------------------------------------------------- by hand and over the cable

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
		"N_LEFT":
			var f: Dictionary = plant.sim.build.chunks.field(b.get("vein", ""))
			return Fields.within(f, plant.session.depleted, Drills.depth(b["kind"])) if not f.is_empty() else 0
		"N_RATE":
			return roundi(plant.sim.stats.measured(cell) * pieces())
		"N_STOCK":
			return stock
		"N_STATE":
			return code
		"N_HEADS":
			return working
		"N_MADE":
			return int(e().get("sum", 0))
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
			return int(code == 3 or code == 6)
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
	match code:
		1:
			var all: int = (BuildingDB.INFO[b["kind"]].get("heads", [Vector2i.ZERO]) as Array).size()
			return "PROCESSING%s" % ("" if working == all else ": %d of %d heads, %s" % [working, all, "the others stand beside the ore" if working == heads else "there is no current for more"])
		2:
			return "WAITING FOR POWER: it wants %d V between L and N" % int(EraThree.el_of(b["kind"])["v"])
		3:
			return "OUTPUT BLOCKED: nothing takes its ore away. It goes on by itself"
		4:
			return "HELD: %s" % ("a machine interface keeps it still" if b.get("halt", false) else "ENABLE is low" if wired(0) else "it was told to stand")
		5:
			return "DONE: it brought up all it was asked for"
		6:
			return "STORE FULL: %d pieces lie there. It goes on below %d" % [stock, LIMITS[int(b.get("set", 0)) % LIMITS.size()] / 2]
		7:
			return "FAULT, %s" % ("USED UP: this field holds nothing more that it can reach" if e().get("spent", false) else "no rock crown. Click it with one in the hand")
	return "READY"


func lines(out: Array[String]) -> void:
	if int(b.get("want", -1)) > 0:
		out.append("Still asked for: %d pieces" % int(b["want"]))
	if stock >= 0:
		out.append("In the store ahead: %d. Rests %s" % [stock, Drills.STORES[int(b.get("set", 0)) % LIMITS.size()]])
	if b["kind"] == "cnc_rig" and (b.get("bits", {}) as Dictionary).has(CROWN):
		out.append("Rock crown: %d %% worn" % roundi(float(b["bits"][CROWN]) * 100.0))


func serve(id: String) -> Variant:
	if id != CROWN or b["kind"] != "cnc_rig":
		return null
	if (b.get("bits", {}) as Dictionary).has(CROWN):
		return "it has a crown already"
	b.get_or_add("bits", {})[CROWN] = 0.0
	return ""
