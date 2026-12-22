class_name Crafting
extends RefCounted
## Crafting rules. Recipes live in ItemDB; this only applies them to a session.


static func check(session: GameSession, kind: String) -> Dictionary:
	if not ItemDB.RECIPES.has(kind):
		return {"ok": false, "reason": "Unknown recipe"}
	if session.is_creative():
		return {"ok": false, "reason": "Creative mode: machines cost nothing, no crafting needed"}
	var cost: Dictionary = ItemDB.RECIPES[kind]["cost"]
	if not Quests.unlocked(session, kind):
		return {"ok": false, "reason": "Locked: reach stage %d, %s" % [Quests.tier_of(kind), Quests.TIERS[Quests.tier_of(kind) - 1]["name"]]}
	if not session.inventory.can_afford(cost):
		return {"ok": false, "reason": "Need %s" % ItemDB.cost_text(cost)}
	if session.inventory.count(kind) >= ItemDB.MAX_STACK:
		return {"ok": false, "reason": "Stack is full"}
	return {"ok": true, "reason": ""}


static func craft(session: GameSession, kind: String) -> Dictionary:
	var c: Dictionary = check(session, kind)
	if not c["ok"]:
		return c
	var recipe: Dictionary = ItemDB.RECIPES[kind]
	if not session.inventory.spend(recipe["cost"]):
		return {"ok": false, "reason": "Not enough materials"}
	session.inventory.add(kind, int(recipe["yield"]))
	session.count_stat("crafted:" + kind, int(recipe["yield"]))
	session.dirty = true
	return {"ok": true, "reason": ""}
