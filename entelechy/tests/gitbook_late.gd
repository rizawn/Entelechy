extends RefCounted
## The part of tests/gitbook.gd about plans: a page for every plan that is no circuit (BP-071 to BP-250), their index,
## and the languages they are written in, taken from the readers of the game.

const PAGES: String = "../docs/gitbook/blueprints/plans/"
const HEAD: String = "Written by `entelechy/tests/gitbook.gd` from the library of the game. Do not edit by hand."
const LANGUAGES: Dictionary = {"plc": ["Programs of controllers", "res://scripts/plc/plc_text.gd"], "robot": ["Programs of robots", "res://scripts/robots/robot_text.gd"], "fluid": ["Circuits of oil and air", "res://scripts/fluid/fluid_text.gd"],
	"part": ["Parts by measure", "res://scripts/parts/part_core.gd"], "job": ["Jobs of machine tools", "res://scripts/parts/cnc_text.gd"], "cell": ["Trials of cells and machines", "res://scripts/plans/cell_bench.gd"], "site": ["Whole works", "res://scripts/plans/site_text.gd"], "trial": ["Trials of whole works", "res://scripts/plans/site_bench.gd"]}


static func file_of(id: String) -> String:
	return "%s-%s.md" % [id.to_lower(), String(PlanBook.of(id)["name"]).to_lower().replace(",", "").replace(" ", "-").replace("/", "-")]


static func page(id: String, item: Callable) -> PackedStringArray:
	var e: Dictionary = PlanBook.of(id)
	var v: Dictionary = PlanBook.values(id, {})
	var site: bool = e["sort"] == "site"
	var stage: int = (e["with"] as Array).map(Quests.tier_of).max() if site else LateEras.stage_of(e["tier"])
	var t: PackedStringArray = ["# %s %s" % [id, e["name"]], "", e["purpose"], "", "| | |", "|---|---|", "| Identifier | `%s` |" % id, "| Kind | %s: %s |" % [PlanBook.TIERS[e["tier"]], Plans.SORTS[e["sort"]]],
		"| Required research | Stage %d, %s |" % [stage, Quests.TIERS[stage - 1]["name"]], "| Works with | %s |" % ", ".join((e["with"] as Array).map(item)), "", "## What it is good for", ""]
	for u: String in e["use"]:
		t.append("- " + u)
	t.append_array(["", "## Limits", "", e["limits"]])
	if not (e.get("params", {}) as Dictionary).is_empty():
		t.append_array(["", "## Settings", "", "| Setting | Usual | Can be |", "|---|---|---|"])
		for name: String in e["params"]:
			var p: Array = e["params"][name]
			t.append("| %s | %s | %s |" % [p[3], PlanBook.setting(id, name, p[0]), ", ".join(p[4]) if p.size() > 4 else "%d to %d" % [p[1], p[2]]])
		for r: Array in e.get("rule", []):
			t.append_array(["", "%s." % r[1]])
	if site:
		var s: SiteText = SiteText.read(PlanBook.text(id, v))
		var plan: Dictionary = s.plan(e["name"])
		var cost: Dictionary = Blueprints.cost(plan)
		var cast: Dictionary = {}
		for p: Dictionary in plan["pieces"]:
			if Concrete.is_cast(p["kind"]):
				cast[p["kind"]] = int(cast.get(p["kind"], 0)) + 1
		t.append_array(["", "## Building it", "", "%d by %d cells, %d pieces, %s." % [plan["w"], plan["d"], (plan["pieces"] as Array).size(), {"flat": "on level ground", "river": "on the bank of a river", "lake": "on the shore of a lake"}[s.ground]], "",
			"1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.", "2. %s" % ("The first click marks its concrete: %s cells. Form, pour and cure it yourself." % ", ".join(cast.keys().map(func(k: String) -> String: return "%d %s" % [cast[k], ItemDB.item_name(k).to_lower()])) if not cast.is_empty() else "It needs no concrete."),
			"3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.", "4. Fill in water, fuel and goods. The plan brings none of them."])
		if not s.undone(GameSession.new()).is_empty():
			t.append_array(["", "Some machines work after designs of your own library: %s. The desk takes them over; prove and release them before you build." % ", ".join(s.undone(GameSession.new()).map(func(x: Array) -> String: return "%s %s" % [x[0], (PlanBook if PlanBook.has(x[0]) else BlueprintBook).of(x[0])["name"]]))])
		t.append_array(["", "| Piece | Number |", "|---|---|"])
		for k: String in cost:
			if not cast.has(k):
				t.append("| %s | %d |" % [item.call(k), cost[k]])
	t.append_array(["", "## The plan", "", "With its usual settings%s:" % (", as [this language](languages.md) writes it" if e["sort"] != "net" else ""), "", "```"])
	t.append_array(PlanBook.text(id, v).split("\n"))
	t.append_array(["```", "", "## Tests", "", "Anyone can run them: open the plan at the design desk and choose **Try it**.", ""])
	for x: Dictionary in PlanBook.tests(id, v):
		t.append_array(["- **%s**" % x["n"], "  `%s`" % x["x"]])
	t.append_array(["", "[All plans](README.md)"])
	return t


static func index() -> PackedStringArray:
	var t: PackedStringArray = ["# Plans: programs, cells, parts, machines and whole works", "", HEAD, "", "%d plans. The first seventy official blueprints are circuits and stand in [their own library](../core/README.md)." % PlanBook.all().size(), "", "[The languages they are written in](languages.md)"]
	for tier: int in PlanBook.TIERS:
		t.append_array(["", "## " + PlanBook.TIERS[tier], "", "| Number | Name | What for |", "|---|---|---|"])
		for id: String in PlanBook.all():
			if PlanBook.of(id)["tier"] == tier:
				t.append("| %s | [%s](%s) | %s |" % [id, PlanBook.of(id)["name"], file_of(id), PlanBook.of(id)["purpose"]])
	return t


## What stands above the reader of each language in the source is its description, so it is never out of date.
static func languages() -> PackedStringArray:
	var t: PackedStringArray = ["# The languages of plans", "", HEAD, "", "Plans are texts. The game reads them, checks them and works by them; nothing in them can reach your computer."]
	for k: String in LANGUAGES:
		t.append_array(["", "## " + LANGUAGES[k][0], "", "```"])
		for row: String in FileAccess.get_file_as_string(LANGUAGES[k][1]).split("\n"):
			if row.begins_with("##"):
				t.append(row.substr(3))
			elif not row.begins_with("class_name") and not row.begins_with("extends"):
				break
		t.append("```")
	return t


## A page for an age, from the journal of the game.
static func age(title: String, words: Array, first: int, last: int) -> PackedStringArray:
	var t: PackedStringArray = ["# " + title, "", HEAD, "", "**Status: built, not yet played by a person**, stages %d to %d." % [first, last], "", words[0], ""]
	for i in range(first, last + 1):
		var q: Dictionary = Quests.TIERS[i - 1]
		t.append_array(["## Stage %d: %s" % [i, q["name"]], "", q["why"], ""])
		for g: Array in q["goals"]:
			t.append("- %s" % g[1])
		t.append_array(["", "Opens: %s." % (", ".join((q["unlocks"] as Array).map(ItemDB.item_name)) if not (q["unlocks"] as Array).is_empty() else "nothing new, it is about what you do with it all"), ""])
	t.append("**Read:** %s." % words[1])
	return t
