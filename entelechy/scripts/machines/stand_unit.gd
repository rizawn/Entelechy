class_name StandUnit
extends ShopUnit
## A machine of one's own at work: the same CellBench that tried its plan, fed with real goods from behind and real
## current, and giving what it makes to the front and what is bad to the right. What it uses is paid for before it goes on.

const POSTS: Array = ["IN1", "IN2", "IN3", "IN4", "OUT1", "OUT2", "OUT3", "OUT4"]

var bench: CellBench = null
var _sum: int = 0


func begin() -> void:
	bench = null
	if not b.has("built"):
		return
	bench = CellBench.new("machine", b["text"])
	if b.has("works") and bench.again(b["works"]) != "":
		bench = CellBench.new("machine", b["text"])
	_shafts()


func _shafts() -> void:
	for d: DriveCore in bench.drives.values():
		if d.end == "shaft":
			d.outside = 0.0


func step(_dt: float) -> void:
	if bench == null:
		shows(4, [])
		return
	var pays: float = minf(float(b.get("owe", 0.0)), float(b.get("heat", 0.0)))
	b["heat"] = float(b.get("heat", 0.0)) - pays
	b["owe"] = float(b.get("owe", 0.0)) - pays
	bench.supply = on() and float(b["owe"]) <= 0.0
	for i in 4:
		bench.stand["IN%d" % (i + 1)] = int(high(i) if wired(i) else i == 0)
	_goods_in()
	for d: DriveCore in bench.drives.values():
		if d.end == "shaft":
			d.outside = absf(plant.sim.rpm_of(cell)) * TAU / 60.0
	bench.used = 0.0
	bench.step()
	b["owe"] = float(b["owe"]) + bench.used
	_goods_out("OUT", 0)
	_goods_out("BIN", 1)
	shows(4, range(1, 5).map(func(i: int) -> bool: return bench.supply and bench.stand["OUT%d" % i] == 1))


## A piece that a machine inside can use goes there, everything else to its place IN.
func _goods_in() -> void:
	var feed: Dictionary = b.get("feed", {})
	for id: String in feed.keys():
		var to: Array = []
		for name: String in bench.machines:
			var e: Dictionary = bench.machines[name]["e"]
			if Processing.takes(e, id) and int(e["in"].get(id, 0)) < Processing.feed_limit(e, id):
				to.append(e["in"])
		if to.is_empty() and bench.stores.has("IN") and CellBench.many(bench.stores["IN"]["items"]) < int(bench.stores["IN"]["room"]):
			to.append(bench.stores["IN"]["items"])
		if not to.is_empty():
			Processing._change(to[0], id, 1)
			Processing._change(feed, id, -1)
			return


func _goods_out(place: String, side: int) -> void:
	if not bench.stores.has(place):
		return
	var box: Dictionary = bench.stores[place]["items"]
	for id: String in box.keys():
		if plant.sim.logistics.give(beside(side), id, cell):
			Processing._change(box, id, -1)
			plant.session.dirty = true
			if side == 0:
				_sum += 1
				plant.session.count_stat("own_machine_made", 1)
			return


func keep() -> void:
	if bench != null:
		b["works"] = bench.kept()


## Torque at rest and its fall, for the train of shafts it drives.
func line() -> Vector2:
	if bench != null and bench.supply:
		for d: DriveCore in bench.drives.values():
			if d.end == "shaft":
				return d.line()
	return Vector2.ZERO


func state() -> String:
	if bench == null:
		return "EMPTY: put a machine of your own on it"
	if float(b.get("heat", 0.0)) <= 20.0 and float(b.get("owe", 0.0)) > 0.0 or not on():
		return "WAITING FOR POWER: it wants 400 V, and as much as its motors take"
	for name: String in bench.cncs:
		if int(bench.cncs[name].s["alarm"]) > 1:
			return "%s: %s. Click it to clear the alarm" % [name, bench.cncs[name].state()]
	for name: String in bench.drives:
		if bench.drives[name].s["trip"] == 1:
			return "%s: its motor was overloaded and has switched itself off. Click it when it is cold" % name
	return "WORKS" if bench.stand["IN1"] == 1 else "WAITS for a signal at IN1"


func stopped() -> bool:
	return bench != null and (bench.cncs.values().any(func(c: CncCore) -> bool: return int(c.s["alarm"]) > 0) or bench.drives.values().any(func(d: DriveCore) -> bool: return d.s["trip"] == 1))


func lines(out: Array[String]) -> void:
	if bench == null:
		return
	out.append(ItemDB.item_name(b["built"]))
	for t: String in ["IN", "OUT", "BIN"]:
		if bench.stores.has(t) and not (bench.stores[t]["items"] as Dictionary).is_empty():
			out.append("%s: %s" % [t, ItemDB.cost_text(bench.stores[t]["items"])])
	for name: String in bench.drives:
		out.append("%s: %.0f rpm, %.1f N*m, %.2f kW" % [name, bench.drives[name].read_("RPM"), bench.drives[name].read_("NM"), bench.drives[name].read_("KW")])
	for name: String in bench.cncs:
		out.append("%s: %s" % [name, bench.cncs[name].state()])
	for name: String in bench.fluids:
		out.append("%s: %.0f degrees" % [name, bench.fluids[name].temp])


## Puts a machine on it. "" or why not.
func mount(id: String) -> String:
	var d: Dictionary = Designs.of(id)
	if b.has("built"):
		return "a machine stands on it already"
	if d.get("kind", "") != "plan" or d["sort"] != "machine" or Plans.last(d).is_empty():
		return "that is no machine of your own"
	b["built"] = id
	b["text"] = Plans.last(d)["text"]
	b.erase("works")
	begin()
	return ""


func serve(id: String) -> Variant:
	if id.begins_with("machine_d") and not Designs.of(id).is_empty():
		return mount(id)
	if bench == null:
		return null
	if id == "":
		var did: bool = false
		for c: CncCore in bench.cncs.values():
			if int(c.s["alarm"]) > 0:
				c.reset()
				did = true
		for d: DriveCore in bench.drives.values():
			if d.s["trip"] == 1:
				if float(d.s["hot"]) >= 0.9:
					return "it is still too hot"
				d.tell("RESET", 1.0)
				did = true
		return "" if did else null
	for c: CncCore in bench.cncs.values():
		if id == "cutting_fluid" and c.prog.on in ["lathe", "mill"] and float(c.s["cool"]) < ToolUnit.CAN:
			c.s["cool"] = float(c.s["cool"]) + ToolUnit.CAN
			return ""
		for n: int in c.prog.tools:
			if c.prog.tools[n] == id and float(c.tools.get(n, 1.0)) > 0.3 and not c.running():
				c.tools[n] = 0.0
				return ""
	if room_for(b, id):
		Processing._change(b.get_or_add("feed", {}), id, 1)
		return ""
	return null
