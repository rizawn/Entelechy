class_name StarterCheck
extends RefCounted
## What a text wants that the device it is meant for does not have yet: modules, addresses, tools, things around it.


static func lacks(plant: PlantSim, cell: Vector2i, lang: String, text: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var run: Object = plant.boards.runs.get(cell)
	if lang == "plc" and run is PlcUnit:
		var p: PlcText = PlcText.read(text)
		var bad: Dictionary = {}
		for name: String in p.tags:
			if p.tags[name]["k"] in ["in", "out"] and run.fits(p.tags[name]) != "":
				bad.get_or_add(run.fits(p.tags[name]), []).append(name)
		for why: String in bad:
			out.append("%s: %s" % [", ".join(bad[why]), why])
		_nodes(plant, cell, p, out)
		if text.contains("keep ") and not plant.session.buildings[cell].get("memory", false):
			out.append("Without a memory module what is marked \"keep\" begins anew after a loss of current")
	elif lang == "robot" and run is RobotUnit:
		var r: RobotText = RobotText.read_robot(text)
		if r.tool_ != "" and run.core.s["tool"] != r.tool_:
			out.append("It begins with %s at its flange" % ItemDB.item_name(r.tool_).to_lower())
		for name: String in r.places:
			var at: Vector2i = cell + BuildingDB.turned(r.places[name][1], plant.session.buildings[cell]["rot"])
			at = plant.session.covers.get(at, at)
			if not plant.session.buildings.has(at):
				out.append("Nothing stands at %s, %d ahead and %d to the right" % [name, r.places[name][1].x, r.places[name][1].y])
			elif not RobotUnit.is_a(plant.session.buildings[at]["kind"], r.places[name][0]):
				out.append("At %s stands %s" % [name, BuildingDB.display_name(plant.session.buildings[at]["kind"]).to_lower()])
		_nodes(plant, cell, r, out)
	return out


static func _nodes(plant: PlantSim, cell: Vector2i, p: PlcText, out: PackedStringArray) -> void:
	for name: String in p.nodes:
		if not plant.boards.data.finds(cell, p.nodes[name]):
			out.append("%s: nobody has the address %d on this data cable" % [name, p.nodes[name]])
