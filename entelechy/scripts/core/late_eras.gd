class_name LateEras
extends RefCounted
## The Automation Age has several books: EraSix began it, EraSeven and those after it go on. Here they are one, for
## BuildingDB, ItemDB, RecipeDB, Quests and MachineMotion.


static func machines(older: Dictionary) -> Dictionary:
	var all: Dictionary = EraSix.merged(EraSix.merged(EraSix.with_machines(older), EraSeven.MACHINES), EraEight.MACHINES)
	for kind: String in EraEight.MACHINES: # which hoses fit, see BuildingDB.LINKS
		if EraEight.MACHINES[kind].has("fluid"):
			all[kind] = (all[kind] as Dictionary).duplicate()
			for medium: String in ["oil", "air"]:
				if EraEight.MACHINES[kind]["fluid"]["of"] in ["", medium]:
					all[kind][medium] = true
	return all


static func own() -> Dictionary:
	return EraSix.MACHINES.merged(EraSeven.MACHINES).merged(EraEight.MACHINES)


static func items() -> Dictionary:
	return EraSixItems.ITEMS.merged(EraSevenItems.ITEMS).merged(EraEightItems.ITEMS).merged(Drills.ITEMS).merged(SiteWork.ITEMS)


static func recipes() -> Dictionary:
	return EraSixRecipes.all().merged(EraSixRecipes.share(EraSevenRecipes.RECIPES)).merged(EraSixRecipes.share(EraEightRecipes.RECIPES))


static func stages() -> Array[Dictionary]:
	return EraSix.STAGES + EraSeven.STAGES + EraEight.STAGES


## Phase that brings the plans of a part of the PlanBook.
static func stage_of(tier: int) -> int:
	return EraSix.STAGE_OF.merged(EraSeven.STAGE_OF).merged(EraEight.STAGE_OF).get(tier, 1)


static func el_of(kind: String) -> Dictionary:
	var e: Dictionary = own().get(kind, {})
	return EraFour.SENSOR if e.has("reads") else e.get("el", {})


## Everything with parts that move or light up: LIGHTS, and the lamp nearly every electronic machine has.
static func glowing() -> Dictionary:
	var out: Dictionary = {}
	var lights: Dictionary = EraSix.LIGHTS.merged(EraSeven.LIGHTS).merged(EraEight.LIGHTS)
	var all: Dictionary = own()
	for k: String in all:
		if lights.has(k):
			out[k] = (lights[k] as Dictionary).duplicate()
			if all[k]["group"] == "Electronics" and not lights[k].has("Screen"):
				out[k]["Glow"] = Vector3.ZERO
		elif all[k]["group"] == "Electronics" and not all[k].has("reads"):
			out[k] = {"Glow": Vector3.ZERO}
	return out
