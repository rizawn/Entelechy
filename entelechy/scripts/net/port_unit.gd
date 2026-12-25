class_name PortUnit
extends NetUnit
## A freight port beside a railway platform, see PortCore. Trains asks it whether a train may leave.
##
## building: told: [hold, go, unload] as it was told last

var station: Variant = null


func begin() -> void:
	core = PortCore.new()
	core.host = self
	var t: Array = b.get("told", [0, 0, 0])
	core.hold = t[0]
	core.go = t[1]
	core.mode = t[2]


func setup() -> void:
	station = null
	for d: Vector2i in BuildingDB.DIRS:
		var c: Vector2i = plant.session.covers.get(cell + d, cell + d)
		if plant.session.buildings.get(c, {}).get("kind", "") == "rail_station":
			station = c


func step(_dt: float) -> void:
	pass


func wagons() -> Array:
	return plant.trains.wagons_at(station) if station != null and plant.trains != null else []


func now() -> Dictionary:
	var out: Dictionary = {"train": 0, "cargo": 0, "room": 0, "stock": 0, "free": 0, "item": 0}
	if station == null:
		return out
	for car: Dictionary in wagons():
		out["train"] = 1
		out["cargo"] += Trains.load_of(car)
		out["room"] += int(Rails.CARS[car["kind"]]["holds"]) - Trains.load_of(car)
		if out["item"] == 0 and Trains.load_of(car) > 0:
			out["item"] = PlcText.code_of(car["items"].keys()[0])
	var s: Dictionary = plant.session.buildings[station]
	out["stock"] = Logistics.crate_total(s)
	out["free"] = int(BuildingDB.CRATES[s["kind"]]) - int(out["stock"])
	return out


func told(hold: int, go: int, mode: int) -> void:
	b["told"] = [hold, go, mode]
	if station != null and int(plant.session.buildings[station].get("set", 0)) != mode:
		plant.session.buildings[station]["set"] = mode


## What a train at its platform has to do: hold, go or nothing. Without current it says nothing.
func wants() -> String:
	return "" if not on() else "go" if core.go == 1 else "hold" if core.hold == 1 else ""


func state() -> String:
	if not on():
		return "NO SUPPLY: it wants 10 V between + and -"
	if station == null:
		return "NO PLATFORM: put it beside one"
	var n: Dictionary = now()
	return "%s, %d in it, %d on the platform" % ["A TRAIN IS HERE" + (" and is held" if wants() == "hold" else "") if n["train"] == 1 else "NO TRAIN", n["cargo"], n["stock"]]


static func read(e: Dictionary, b_: Dictionary) -> void:
	if e.get("told") is Array and (e["told"] as Array).size() == 3:
		b_["told"] = (e["told"] as Array).map(func(v: Variant) -> int: return int((v is float or v is int) and int(v) == 1))
