class_name GaugeUnit
extends ShopUnit
## A measuring station: takes what comes from behind, feels it for two seconds, and lets it go on to the front when it
## is what it is set to, else to the right.

const POSTS: Array = ["PASS", "REJECT"]
const LONG: float = 2.0

var _pulse: Array = [0, 0]


func step(_dt: float) -> void:
	_pulse = _pulse.map(func(n: int) -> int: return maxi(n - 1, 0))
	var feed: Dictionary = b.get("feed", {})
	if not feed.is_empty() and energy(30.0):
		b["wait"] = float(b.get("wait", 0.0)) + 0.1
		if float(b["wait"]) >= LONG:
			var id: String = feed.keys()[0]
			var good: bool = fine(id)
			if plant.sim.logistics.give(beside(0 if good else 1), id, cell):
				Processing._change(feed, id, -1)
				b["wait"] = 0.0
				_pulse[0 if good else 1] = 5
				plant.session.dirty = true
				plant.session.count_stat("measured", 1)
	shows(0, [_pulse[0] > 0, _pulse[1] > 0])


func fine(id: String) -> bool:
	return id == b["filter"] if b.has("filter") else id != "misfit_part"


func state() -> String:
	if not on():
		return "WAITING FOR POWER: it wants 230 V"
	var feed: Dictionary = b.get("feed", {})
	if feed.is_empty():
		return "READY: nothing comes from behind"
	return "NO ROOM: nothing takes %s %s" % [ItemDB.item_name(feed.keys()[0]).to_lower(), "in front" if fine(feed.keys()[0]) else "to its right"] if float(b.get("wait", 0.0)) > LONG + 0.3 else "MEASURES %s" % ItemDB.item_name(feed.keys()[0]).to_lower()


func lines(out: Array[String]) -> void:
	out.append("Lets go on: %s" % (ItemDB.item_name(b["filter"]).to_lower() if b.has("filter") else "everything but misfit parts"))
