class_name MachineSettings
extends RefCounted
## What is set at a machine, to give it to another one: its recipe, its keys, filter, limit and program. Never what is
## in it, its progress, its boards and tools, its address or what it is wired to.

const KEYS: PackedStringArray = ["gear", "limit", "filter", "drop", "reach", "set", "watch", "mode", "stop"]


static func of(s: GameSession, cell: Vector2i) -> Dictionary:
	var b: Dictionary = s.buildings[cell]
	var out: Dictionary = {"kind": b["kind"], "props": {}}
	for k: String in KEYS:
		if b.has(k):
			out["props"][k] = b[k].duplicate(true) if b[k] is Dictionary or b[k] is Array else b[k]
	if s.crushers.has(cell) and not Processing.recipe_of(s.crushers[cell]).has("vein"):
		out["recipe"] = s.crushers[cell]["recipe"]
	if BuildingDB.INFO[b["kind"]].has("robot") or b["kind"] == "plc_cpu":
		out["text"] = b.get("text", "")
	return out


## Whether this kind of machine can take any of it.
static func fits(kind: String, from: Dictionary) -> bool:
	return not from.is_empty() and (not from["props"].is_empty() or from.has("recipe") or from.get("text", "") != "") and (kind == from["kind"] or from.has("recipe") and RecipeDB.at(kind).has(from["recipe"]))


## Sets a machine like that one. What it took over, or why not: {ok, reason}.
static func give(build: BuildManager, plant: PlantSim, cell: Vector2i, from: Dictionary) -> Dictionary:
	var s: GameSession = build.session
	var kind: String = s.buildings[cell]["kind"]
	if not fits(kind, from):
		return {"ok": false, "reason": "These settings are for %s" % BuildingDB.display_name(from.get("kind", kind)).to_lower()}
	var took: PackedStringArray = []
	if from.has("recipe"):
		var r: Dictionary = Processing.set_recipe(s, cell, from["recipe"])
		if not r["ok"]:
			return r
		took.append(RecipeDB.title(from["recipe"]).to_lower())
	if kind == from["kind"]:
		if from.get("text", "") != "" and s.buildings[cell].get("text", "") != from["text"]:
			var run: Object = plant.boards.runs.get(cell)
			var why: String = "It is not ready yet" if run == null else run.deploy(from["text"])
			if why != "":
				return {"ok": false, "reason": why}
			took.append("its program")
		for k: String in KEYS:
			if from["props"].has(k) or s.buildings[cell].has(k):
				var v: Variant = from["props"].get(k)
				build.configure(cell, k, v.duplicate(true) if v is Dictionary or v is Array else v)
		if not from["props"].is_empty():
			took.append("its settings")
	return {"ok": true, "reason": "Set like the other one: %s" % ", ".join(took)}
