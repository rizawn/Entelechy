class_name PlantUse
extends RefCounted
## What a click does with water, fire, steam, cables and arms: buckets, fuel, valves, hoses.
## Every click has one meaning, and `prompt` names it from the same rules `operate` follows.

const TOGGLES: Dictionary = {"water_valve": "valve", "siphon_valve": "valve", "steam_valve": "valve", "boiler": "damper", "steam_crank": "throttle", "steam_engine": "throttle",
	"steam_exhaust": "outlet", "dc_switch": "switch", "drain_valve": "drain"}
const SHUT_AT_FIRST: PackedStringArray = ["steam_exhaust", "drain_valve"]
const BUCKETS: Dictionary = {"empty_bucket": 0, "half_bucket": 5, "filled_bucket": 10}
const POURS: PackedStringArray = ["fill_funnel", "water_tank", "boiler", "heat_exchanger"]
const DRAWS: PackedStringArray = ["water_tank", "condenser"]
const HANDFUL: int = 5 # pieces of fuel per click

var i: Interaction = null
var link_from: Variant = null # first end of the hose or cable in the hand
var way_from: int = 0 # and the posts it is tied to
var circuit: CircuitUse = null


func _init(interaction: Interaction) -> void:
	i = interaction
	circuit = CircuitUse.new(i)


## What a click on this machine means now: "" when it is not about this class.
func _means(cell: Vector2i, kind: String) -> String:
	var b: Dictionary = i.session.buildings[cell]
	var info: Dictionary = BuildingDB.INFO[kind]
	var id: String = i.held()
	if BuildingDB.LINKS.has(id):
		return "link" if info.has(BuildingDB.LINKS[id]) else ""
	if circuit.means(cell, b, id) != "":
		return "circuit"
	var coil: bool = EraThree.el_of(kind).get("opens", false) # a magnet works this valve, no hand
	kind = BuildingDB.like(kind)
	if BUCKETS.has(id) and (POURS.has(kind) or DRAWS.has(kind) or (info.has("litres") and BuildingDB.is_station(kind))):
		return "pour" if BUCKETS[id] > 0 else "draw" if DRAWS.has(kind) else "empty"
	if id == "priming_bulb" and info.has("water"):
		return "prime"
	if id != "" and info.get("fit") == id and not b.get("fit", false):
		return "fit"
	if info.has("fire") and Logistics.burns(b["kind"], id):
		return "fuel"
	if id == "assembler_upgrade_kit" and kind == "assembler":
		return "upgrade"
	if kind == "custom_drive":
		return "gear" if BuildingDB.DRIVE_GEARS.has(id) and (b.get("gears", []) as Array).size() < 2 else "ungear"
	if not (b.get("tray", {}) as Dictionary).is_empty():
		return "tray"
	if kind == "research_workbench":
		return "record"
	if kind == "steam_inserter":
		return "filter" if id != "" and b.get("filter") != id and not i.session.is_creative() else "swing"
	if kind == "fuse_module" and b.get("tripped", false):
		return "fuse"
	return "toggle" if TOGGLES.has(kind) and not coil else ""


func prompt(cell: Vector2i, kind: String) -> String:
	var b: Dictionary = i.session.buildings[cell]
	var id: String = i.held()
	var item: String = ItemDB.item_name(id).to_lower() if id != "" else ""
	match _means(cell, kind):
		"link":
			var post: String = circuit.way_text(cell, id) if CircuitUse.has_ways(id) else ""
			return "[LMB] Tie the %s here%s" % [item, post] if link_from != null else "[LMB] Start or take off a %s%s" % [item, post]
		"circuit":
			return circuit.prompt(cell, b, circuit.means(cell, b, id))
		"pour":
			return "[LMB] Pour 5 litres in   (%.0f of %.0f)" % [float(b.get("water", 0.0)), BuildingDB.INFO[kind]["litres"]]
		"draw":
			return "[LMB] Fill the bucket"
		"empty":
			return "The bucket is empty: fill it at a lake or river"
		"prime":
			return "[LMB] Fill the hose with the bulb"
		"fit":
			return "[LMB] Build in the %s" % item
		"fuel":
			return "[LMB] Add %s as fuel   (%d of %d)" % [item, Logistics.fuel_count(b), BuildingDB.FUEL_MAX]
		"upgrade":
			return "[LMB] Rebuild it into a steam assembler   (needs a steam crank in the bag)"
		"gear":
			return "[LMB] Put the %s on   (%d teeth)" % [item, BuildingDB.DRIVE_GEARS[id]]
		"ungear":
			return "[LMB] Take the last gear off" if b.has("gears") else "Hold a gear and click to build this drive"
		"tray":
			return "[LMB] Take %s" % ItemDB.cost_text(b["tray"])
		"record":
			return "[LMB] Write down what this phase proved"
		"filter":
			return "[LMB] Move only %s   [T] reach %d" % [item, int(b.get("reach", 2))]
		"swing":
			return "[LMB] Drop side: %s   [T] reach %d" % [Arms.DROP_NAMES[int(b.get("drop", 2))], int(b.get("reach", 2))]
		"fuse":
			return "[LMB] Set the fuse again"
		"toggle":
			return "[LMB] %s the %s" % ["Close" if b.get("on", not SHUT_AT_FIRST.has(kind)) else "Open", TOGGLES[BuildingDB.like(kind)]] + ("   [T] governor: %s" % CircuitText.setting(kind, b) if BuildingDB.INFO[kind].has("govern") else "")
	return ""


## True when the click was about this class, whether or not it could be done.
func operate(cell: Vector2i, kind: String) -> bool:
	var b: Dictionary = i.session.buildings[cell]
	var id: String = i.held()
	var done: String = "operate"
	var what: String = _means(cell, kind)
	match what:
		"":
			return false
		"link":
			done = "operate" if _link(cell, id) else ""
		"circuit":
			done = circuit.operate(cell, b, circuit.means(cell, b, id))
		"pour":
			if float(b.get("water", 0.0)) + 5.0 > float(BuildingDB.INFO[kind]["litres"]):
				i._toast("There is no room for 5 more litres", 2)
				return true
			if not swap_held("half_bucket" if id == "filled_bucket" else "empty_bucket"):
				return true
			b["water"] = float(b.get("water", 0.0)) + 5.0
			i.sim.plant.count("drawn_water", 5.0)
			done = "pour"
		"draw":
			if float(b.get("water", 0.0)) < 10.0:
				i._toast("Not enough water in the tank", 2)
				return true
			if not swap_held("filled_bucket"):
				return true
			b["water"] = float(b["water"]) - 10.0
			i.sim.plant.count("drawn_water", -10.0)
			done = "fill"
		"empty":
			i._toast(prompt(cell, kind), 2)
			return true
		"prime":
			var why: String = i.sim.plant.prime(cell)
			i._toast("The hose is full: the siphon can run" if why == "" else why, 1 if why == "" else 2)
			done = "pour" if why == "" else ""
		"fit":
			_spend(id, 1)
			i.build.configure(cell, "fit", true)
			i._toast("Built in: %s" % ItemDB.item_name(id).to_lower(), 1)
		"fuel":
			var n: int = Logistics.stoke(b, id, HANDFUL if i.session.is_creative() else mini(HANDFUL, i.session.inventory.count(id)))
			if n == 0:
				i._toast("The firebox is full", 2)
				return true
			_spend(id, n)
			i._toast("%d %s in the firebox" % [n, ItemDB.item_name(id).to_lower()], 0)
			done = "feed"
		"upgrade":
			var r: Dictionary = i.build.upgrade_assembler(cell)
			i._toast("A steam assembler now: connect steam to it" if r["ok"] else String(r["reason"]), 1 if r["ok"] else 2)
			done = "operate" if r["ok"] else ""
		"gear":
			_spend(id, 1)
			i.build.configure(cell, "gears", (b.get("gears", []) as Array) + [id])
			_say_drive(b)
		"ungear":
			var gears: Array = (b.get("gears", []) as Array).duplicate()
			if gears.is_empty() or not _give({gears[-1]: 1}):
				if gears.is_empty():
					i.machine_opened.emit(cell)
				return true
			gears.pop_back()
			i.build.configure(cell, "gears", gears if not gears.is_empty() else null)
			_say_drive(b)
		"tray":
			var got: Dictionary = b["tray"]
			if not _give(got):
				return true
			i._toast("Collected %s" % ItemDB.cost_text(got), 1)
			b.erase("tray")
			done = "collect"
		"record":
			var r: Dictionary = Quests.record(i.session, i.sim)
			i._toast(r["reason"], 1 if r["ok"] else 2)
			done = "operate" if r["ok"] else ""
		"filter":
			i.build.configure(cell, "filter", id)
			i._toast("The arm moves only %s" % ItemDB.item_name(id).to_lower(), 0)
		"swing":
			if int(b.get("phase", Arms.WAIT)) != Arms.WAIT:
				i._toast("The arm is swinging. Wait until it is back.", 2)
				return true
			if b.has("filter") and int(b.get("drop", 2)) == 3:
				i.build.configure(cell, "filter", null) # a full round also opens it for every item
			i.build.configure(cell, "drop", (int(b.get("drop", 2)) + 1) % Arms.DROPS.size())
			i._toast("The arm puts things %s" % Arms.DROP_NAMES[int(b["drop"])], 0)
		"fuse":
			i.build.configure(cell, "tripped", null)
			i.session.count_stat("breaker_reset", 1)
			i._toast("Fuse set. If it opens again, take a load off the line.", 0)
		"toggle":
			i.build.configure(cell, "on", not b.get("on", not SHUT_AT_FIRST.has(kind)))
			i._toast("%s: %s %s" % [BuildingDB.display_name(kind), TOGGLES[BuildingDB.like(kind)], "open" if b["on"] else "closed"], 0)
	i.session.dirty = true
	if done != "":
		i.acted.emit(done, i.build.model_position(cell))
	return true


## The second key: the posts a cable goes to, a setting, how far an inserter reaches.
func configure(cell: Vector2i) -> void:
	var b: Dictionary = i.session.buildings[cell]
	if holds_cable(cell):
		circuit.next_way(cell, i.held())
	elif circuit.next_setting(cell) or i.rail.configure(cell) or i.store.configure(cell):
		pass
	elif BuildingDB.like(b["kind"]) == "steam_inserter" and int(b.get("phase", Arms.WAIT)) == Arms.WAIT:
		i.build.configure(cell, "reach", 1 if int(b.get("reach", 2)) == 2 else 2)
		i._toast("The arm takes from %d cell%s ahead" % [b["reach"], "s" if b["reach"] == 2 else ""], 0)
	elif not Starters.at(b["kind"]).is_empty(): # a signal, a gate, a stand: nothing to set, but programs that lead it
		i.board_opened.emit(cell)


func holds_cable(cell: Vector2i) -> bool:
	return CircuitUse.has_ways(i.held()) and BuildingDB.INFO[i.session.buildings[cell]["kind"]].has(BuildingDB.LINKS[i.held()])


func _say_drive(b: Dictionary) -> void:
	var g: Array = b.get("gears", [])
	i._toast("Drive %d-%d: %.2f times the speed, turning the other way" % [BuildingDB.DRIVE_GEARS[g[0]], BuildingDB.DRIVE_GEARS[g[1]], absf(BuildingDB.drive_ratio(b))] if g.size() == 2 else "The drive needs %d more gear%s" % [2 - g.size(), "" if g.size() == 1 else "s"], 0)


func _spend(id: String, n: int) -> void:
	if not i.session.is_creative():
		i.session.inventory.remove(id, n)


func _give(items: Dictionary) -> bool:
	if i.session.is_creative():
		return true
	if not i.session.inventory.fits(items):
		i._toast("No room for %s" % ItemDB.cost_text(items), 2)
		return false
	for id: String in items:
		i.session.inventory.add(id, int(items[id]))
	return true


# ---------------------------------------------------------------- hoses and cables

func _link(cell: Vector2i, item: String) -> bool:
	var here: int = circuit.way_on(cell, item) if CircuitUse.has_ways(item) else 0
	if link_from == null or not i.session.buildings.has(link_from):
		link_from = cell
		way_from = here
		i._toast("%s in hand: click the other end (Esc cancels). Click the same two again to take one off." % ItemDB.item_name(item), 0)
		return true
	var from: Vector2i = link_from
	link_from = null
	circuit.forget()
	var at: Array = Ports.link_between(i.session.buildings, from, cell, item, way_from, here)
	if not at.is_empty():
		var l: Dictionary = i.session.buildings[at[0]]["links"][at[1]]
		if EraThree.CABLES.has(item):
			return circuit.take_off([at[0], l])
		if not _give({item: int(l["n"])}):
			return false
		i.sim.plant.count("spilled", float(l["fill"]))
		var rest: Array = (i.session.buildings[at[0]]["links"] as Array).duplicate()
		rest.remove_at(at[1])
		i.build.configure(at[0], "links", rest if not rest.is_empty() else null)
		i._toast("Taken off", 0)
		return true
	var why: String = Ports.link_problem(i.session.buildings, from, cell, item)
	var n: int = Ports.link_length(from, cell)
	if why == "" and not i.session.is_creative() and i.session.inventory.count(item) < n:
		why = "it takes %d %s, you have %d" % [n, ItemDB.item_name(item).to_lower(), i.session.inventory.count(item)]
	if why != "":
		i._toast("Does not work: %s" % why, 2)
		return false
	_spend(item, n)
	i.build.configure(from, "links", (i.session.buildings[from].get("links", []) as Array) + [_new_link(cell, item, n, way_from, here)])
	i._toast("%d m of %s" % [n, ItemDB.item_name(item).to_lower()], 1)
	return true


static func _new_link(to: Vector2i, item: String, n: int, a: int, b: int) -> Dictionary:
	var l: Dictionary = {"to": to, "item": item, "n": n, "fill": 0.0}
	if a > 0: # the first posts are what a cable without a word about it means
		l["a"] = a
	if b > 0:
		l["b"] = b
	return l


# ---------------------------------------------------------------- the bucket at open water

## Puts another bucket in place of the one in the hand.
func swap_held(to: String) -> bool:
	var inv: Inventory = i.session.inventory
	if i.session.is_creative():
		i.session.hotbar[i.selected] = to
	elif inv.count_at(i.selected) == 1:
		inv.slots[i.selected] = [to, 1]
		inv.changed.emit()
	else:
		if not inv.fits({to: 1}):
			i._toast("No room for another bucket", 2)
			return false
		inv.take(i.selected, 1)
		inv.add(to, 1)
	i.state_changed.emit()
	return true


## Distance along the ray to a lake or river, INF when there is none before the ground.
func water_hit(origin: Vector3, dir: Vector3) -> float:
	var d: Vector3 = dir.normalized()
	var top: float = i.chunks.gen.water_level()
	if origin.y <= top:
		return 0.0 if i.chunks.terrain_height(origin.x, origin.z) < top - 0.3 else INF
	if d.y >= -0.001:
		return INF
	var t: float = (top - origin.y) / d.y
	var p: Vector3 = origin + d * t
	if t > i.rig.reach() or i.chunks.gen.height(p.x, p.z) > top - 0.05:
		return INF
	var ground: Variant = i.chunks.raycast_terrain(origin, d, t)
	return t if ground == null or (ground as Vector3).distance_to(origin) > t - 0.1 else INF


func fill_bucket() -> void:
	if swap_held("filled_bucket"):
		i.session.count_stat("bucket_filled", 1)
		i.session.dirty = true
		i._toast("Bucket filled: 10 litres", 1)
		i.acted.emit("fill", i.rig.stream_point())
