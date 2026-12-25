class_name Fixtures
extends RefCounted
## Test fixtures of the laboratory: an ordinary machine that is held in a state, so that what is behind it can be tried.
## They exist in worlds of that kind only: GameSession drops them from every other file, and no plan or copied setting
## carries one.
##   source: a crate that is always full of one good      sink: a crate that swallows and counts what comes
##   drive: a hand crank that turns by itself              level: a tank, boiler or battery kept at so many percent
##   supply: a controller, robot or machine tool that has its current without a cable
##   reading: a sensor that says a share of its scale

const NAMES: Dictionary = {"source": "Endless source", "sink": "Sink that counts", "drive": "Turns by itself", "level": "Kept at a level", "supply": "Current without a cable", "reading": "Simulated reading"}
const STEPS: PackedInt32Array = [0, 10, 25, 50, 75, 90, 100]


static func kinds(kind: String) -> Array:
	var i: Dictionary = BuildingDB.INFO[kind]
	var el: Dictionary = EraThree.el_of(kind)
	if BuildingDB.is_crate(kind):
		return ["source", "sink"]
	if kind == "crank":
		return ["drive"]
	if i.has("reads"):
		return ["reading"]
	if BuildingDB.like(kind) in ["boiler", "water_tank"] or el.has("kj"):
		return ["level"]
	return ["supply"] if el.get("type", "") == "housing" else []


## Out of a file or a page: {k, item or p}, null when it does not fit this machine.
static func read(v: Variant, kind: String) -> Variant:
	if not v is Dictionary or not (v as Dictionary).get("k") is String or not kinds(kind).has(v["k"]):
		return null
	var out: Dictionary = {"k": v["k"]}
	if out["k"] == "source":
		if not v.get("item") is String or not ItemDB.is_item(v["item"]):
			return null
		out["item"] = v["item"]
	if out["k"] in ["level", "reading"]:
		out["p"] = GameSession._int_in(v.get("p"), 0, 100)
		if out["p"] == null:
			return null
	if out["k"] == "sink":
		out["n"] = GameSession._int_in(v.get("n", 0), 0, 1_000_000_000)
		if out["n"] == null:
			return null
	return out


## Ten times a second, before anything else of the plant.
static func step(sim: MechSim) -> void:
	for c: Vector2i in sim.session.buildings:
		var b: Dictionary = sim.session.buildings[c]
		if not b.has("fixture"):
			continue
		var f: Dictionary = b["fixture"]
		match String(f["k"]):
			"source":
				b["items"] = {f["item"]: int(BuildingDB.CRATES[b["kind"]])}
			"sink":
				f["n"] = int(f["n"]) + Logistics.crate_total(b)
				b["items"] = {}
			"drive":
				sim.set_crank_driven(c, true)
			"supply":
				b["heat"] = 300.0
			"level":
				var el: Dictionary = EraThree.el_of(b["kind"])
				if el.has("kj"):
					b["charge"] = float(el["kj"]) * 10.0 * int(f["p"])
				elif BuildingDB.like(b["kind"]) == "boiler":
					b["water"] = PlantSim.capacity(b, "water") * 0.7
					b["steam"] = PlantSim.capacity(b, "steam") * int(f["p"]) / 100.0
				else:
					b["water"] = PlantSim.capacity(b, "water") * int(f["p"]) / 100.0


static func say(b: Dictionary) -> String:
	var f: Dictionary = b["fixture"]
	return "TEST FIXTURE: %s" % {"source": "always full of %s" % ItemDB.item_name(f.get("item", "")).to_lower(), "sink": "swallowed %d pieces" % int(f.get("n", 0)), "drive": "turns by itself",
		"level": "kept at %d %%" % int(f.get("p", 0)), "supply": "has its current without a cable", "reading": "says %d %% of its scale, whatever is behind it" % int(f.get("p", 0))}[f["k"]]
