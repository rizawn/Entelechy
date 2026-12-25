extends SceneTree
## Writes docs/refinement/PROGRAMMABLE_DEVICES.md out of the data: every device that runs a program or is led by one.
##   godot --headless --path <game> -s res://tests/starters_doc.gd

const TYPES: Dictionary = {"asm": "Assembler of the 8-bit processor", "plc": "Rungs of the modular controller", "robot": "Robot language, one line one deed", "job": "Job of a machine tool, step after step", "machine": "Plan of a machine of one's own"}


func _initialize() -> void:
	var out: PackedStringArray = ["# Programmable devices and their templates", "", "Written by `tests/starters_doc.gd` out of the data of the game. Every template is tried by `tests/test_starters.gd` on every device it is listed for, with its settings as they come and with each of them once lower and once higher.", "",
		"How to get there in the game: stand at the device, open it, press **Templates**. *Take it over* writes the text into the editor and loads nothing. *Keep as my own* puts a copy into the library; the original never changes.", ""]
	for kind: String in Starters.devices():
		var ids: Array = Starters.at(kind)
		var info: Dictionary = BuildingDB.INFO.get(kind, {})
		var langs: Dictionary = {}
		for id: String in ids:
			langs[Starters.of(id)["lang"]] = true
		out.append_array(["## %s" % ItemDB.item_name(kind), "", ItemDB.desc(kind), "", "| | |", "|---|---|", "| Stable id | `%s` |" % kind,
			"| Program | %s%s |" % [", ".join(langs.keys().map(func(l: String) -> String: return TYPES[l])), ", " + Starters.ORDERED[kind] if Starters.ORDERED.has(kind) else ""],
			"| Posts | %s |" % (", ".join(EraThree.el_of(kind).get("posts", [])) if EraThree.el_of(kind).has("posts") else "through the board it sits on" if kind == "microcontroller" else "none"),
			"| Data cable | %s |" % ("yes, by its address" if info.has("data") else "no"), "| Technology | %s |" % _stage(kind), ""])
		for id: String in ids:
			var e: Dictionary = Starters.of(id)
			out.append_array(["### %s — %s" % [id, e["name"]], "", "%s *%s.*" % [e["does"], Starters.LEVELS[e["level"]]], "", "- Needs: %s" % "; ".join(e["needs"]), "- Gives: %s" % "; ".join(e["gives"])])
			if not (e.get("params", {}) as Dictionary).is_empty():
				out.append("- Settings: %s" % "; ".join((e["params"] as Dictionary).values().map(func(p: Array) -> String: return "%s %s to %s, usually %s" % [p[3], p[1], p[2], p[0]])))
			out.append_array(["- When something is missing: %s" % e["fails"], "- Tried for: %s" % "; ".join((e["tests"] as Array).map(func(t: Array) -> String: return String(t[0]).get_slice(" ", 1) + String(t[0]).substr(String(t[0]).find(" ") + 1 + String(t[0]).get_slice(" ", 1).length()) if String(t[0]).begins_with("?") else t[0])), ""])
	out.append_array(["## Not programmable", "", "These look as if they were, and are not: the **measuring station** (it is told which part is good by a click with one in the hand), the **item reader** (its three things are chosen on it), the **operator panel** (its keys are signals), the **monitoring station** (it only listens), the **zone marker** (it has a number)."])
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://") + "../docs/refinement/PROGRAMMABLE_DEVICES.md", FileAccess.WRITE)
	f.store_string("\n".join(out) + "\n")
	print("devices ", Starters.devices().size(), " templates ", Starters.all().size())
	quit()


func _stage(kind: String) -> String:
	for t: Dictionary in Quests.TIERS:
		if (t["unlocks"] as Array).has(kind):
			return t["name"]
	return "from the beginning"
