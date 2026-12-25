class_name TrainIo
extends RefCounted
## Saving what stands on the rails, and strict reading of it from an untrusted file.

static func write(s: GameSession) -> Array:
	var out: Array = []
	for t: Dictionary in s.trains:
		var row: Dictionary = {"v": t["v"], "rev": t["rev"], "notch": t["notch"], "brake": t["brake"], "auto": t["auto"], "cars": []}
		for car: Dictionary in t["cars"]:
			var at: Array = car["at"]
			var e: Dictionary = {"kind": car["kind"], "id": car["id"], "at": [at[0].x, at[0].y, at[1], at[2], at[3]], "items": car.get("items", {}).duplicate()}
			for prop: String in ["heat", "hot"]:
				e[prop] = car.get(prop, 0.0)
			e["tripped"] = car.get("tripped", false)
			for prop: String in ["last", "from"]:
				if car.has(prop):
					e[prop] = [car[prop].x, car[prop].y]
			row["cars"].append(e)
		out.append(row)
	return out


## Strict reading of an untrusted list. Returns "" or what is wrong.
static func read(list: Variant, s: GameSession) -> String:
	if typeof(list) != TYPE_ARRAY or (list as Array).size() > 200:
		return "trains is not a valid list"
	var ids: Dictionary = {}
	for row: Variant in list:
		if typeof(row) != TYPE_DICTIONARY or typeof(row.get("cars")) != TYPE_ARRAY or (row["cars"] as Array).is_empty() or (row["cars"] as Array).size() > 40 \
				or not GameSession._number(row.get("v"), 100.0) or GameSession._int_in(row.get("notch"), 0, Trains.NOTCHES) == null or not GameSession._int_in(row.get("rev"), -1, 1) in [-1, 1]:
			return "invalid train"
		var cars: Array = []
		for e: Variant in row["cars"]:
			if typeof(e) != TYPE_DICTIONARY or not Rails.CARS.has(e.get("kind")) or GameSession._int_in(e.get("id"), 1, 1 << 30) == null or ids.has(int(e["id"])):
				return "invalid car"
			var a: Variant = e.get("at")
			if typeof(a) != TYPE_ARRAY or (a as Array).size() != 5 or BuildingIo.cell([a[0], a[1]]) == null:
				return "a car stands nowhere"
			var c: Vector2i = BuildingIo.cell([a[0], a[1]])
			if not s.buildings.has(c) or not Rails.is_track(s.buildings[c]["kind"]):
				return "a car stands beside the track"
			var legs: Array = Rails.PIECES[s.buildings[c]["kind"]]
			if GameSession._int_in(a[2], 0, legs.size() - 1) == null or not GameSession._number(a[3], float(legs[int(a[2])][2]) + 0.001) or float(a[3]) < 0.0 \
					or GameSession._int_in(a[4], -1, 1) == null or int(a[4]) == 0:
				return "a car stands beside the track"
			ids[int(e["id"])] = true
			var car: Dictionary = {"kind": String(e["kind"]), "id": int(e["id"]), "at": [c, int(a[2]), float(a[3]), int(a[4])]}
			var items: Variant = e.get("items", {})
			if Inventory.validate(items) != "":
				return "cargo: " + Inventory.validate(items)
			if not (items as Dictionary).is_empty():
				car["items"] = {}
				for id: String in items:
					car["items"][id] = int(items[id])
				if Rails.CARS[car["kind"]].has("only") and (car["items"] as Dictionary).keys() != [Rails.CARS[car["kind"]]["only"]]:
					return "a mixer wagon holds wet concrete only"
				if Trains.load_of(car) > int(Rails.CARS[car["kind"]].get("holds", 0)):
					return "a wagon holds too much"
			for prop: String in ["heat", "hot"]:
				if not GameSession._number(e.get(prop, 0.0), 1.0e5) or float(e.get(prop, 0.0)) < 0.0:
					return "invalid car"
				car[prop] = float(e.get(prop, 0.0))
			if e.get("tripped") == true:
				car["tripped"] = true
			for prop: String in ["last", "from"]:
				if e.has(prop):
					if BuildingIo.cell(e[prop]) == null:
						return "invalid car"
					car[prop] = BuildingIo.cell(e[prop])
			cars.append(car)
		var t: Dictionary = Trains.new_train(cars)
		t["v"] = float(row["v"])
		t["rev"] = int(row["rev"])
		t["notch"] = int(row["notch"])
		t["brake"] = row.get("brake") == true
		t["auto"] = row.get("auto") == true
		s.trains.append(t)
	return ""
