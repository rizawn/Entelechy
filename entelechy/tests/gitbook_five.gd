extends RefCounted
## The Era V part of tests/gitbook.gd: a page for every official blueprint, the indexes of docs/engineering about them
## and the table of what was proved. Every figure is read off the drawing, the copper or a running circuit; nothing
## here is typed in by hand.

const PAGES: String = "../docs/gitbook/blueprints/core/"
const HEAD: String = "Written by `entelechy/tests/gitbook.gd` from the library of the game. Do not edit by hand."
const WAYS: Dictionary = {"in": "in", "out": "out", "io": "both"}
const CONTRACT: String = "The board assembler takes everything for one board at a time, only when all of it is there."

var facts: Dictionary = {} # id -> what was found out about it with its usual settings


static func file_of(id: String) -> String:
	return "%s-%s.md" % [id.to_lower(), String(BlueprintBook.of(id)["name"]).to_lower().replace(",", "").replace(" ", "-").replace("/", "-")]


## Opens, lays out and tests every blueprint once.
func look() -> void:
	var s: GameSession = GameSession.create_new(5, "survival")
	Designs.open(s)
	for id: String in BlueprintBook.all():
		var v: Dictionary = BlueprintBook.values(id, {})
		var sheet: Dictionary = Modules.sheet_of(id, 0, v)
		var flat: Dictionary = SheetFlat.of(sheet)
		var f: Dictionary = {"v": v, "sheet": sheet, "flat": flat, "bill": SheetFlat.bill(flat), "tests": [], "uses": BlueprintBook.uses(id, v), "rules": SheetRules.hard(SheetRules.of(sheet)), "nets": (flat["nets"] as Array).size()}
		for t: Dictionary in BlueprintBook.tests(id, v):
			f["tests"].append([t, SheetBench.check(sheet, t, flat)])
		var d: String = SheetDesigns.from_official(s, id)
		SheetDesigns.freeze(s, d, {"ok": true, "rules": [], "tests": f["tests"].map(func(x: Array) -> Dictionary: return {"n": x[0]["n"]}.merged(x[1]))})
		var b: Dictionary = SheetDesigns.board(s, d, 1) if SheetDesigns.board_fault(sheet) == "" else {"why": SheetDesigns.board_fault(sheet)}
		if b.has("id"):
			var pcb: Dictionary = s.designs[b["id"]]["pcb"]
			f["laid"] = Pcb.make_all(pcb)
			f["size"] = Vector2i(int(pcb["w"]), int(pcb["h"]))
			f["tracks"] = (pcb["tracks"] as Array).size()
			f["vias"] = (pcb["vias"] as Array).size()
			f["same"] = SheetDesigns.compare_board(s, b["id"]).size()
			f["copper"] = SheetDesigns.test_board(s, b["id"]).all(func(t: Dictionary) -> bool: return t["ok"])
			f["made"] = Designs.release(s, b["id"])
			f["recipe"] = (RecipeDB.RECIPES.get("make_" + b["id"], {}) as Dictionary).duplicate(true)
		else:
			f["module"] = b.get("why", "")
		facts[id] = f
	Designs.open(GameSession.create_new(5, "survival"))


# ---------------------------------------------------------------- a page

func _link(id: String, here: bool = true) -> String:
	return "[%s %s](%s%s)" % [id, BlueprintBook.of(id)["name"], "" if here else "../gitbook/blueprints/core/", file_of(id)]


func _setting(id: String, name: String, x: int) -> String:
	return BlueprintBook.setting(id, name, x)


func page(id: String, item: Callable) -> PackedStringArray:
	var e: Dictionary = BlueprintBook.of(id)
	var f: Dictionary = facts[id]
	var stage: int = EraFive.STAGE_OF.get(e["stage"], 37)
	var t: PackedStringArray = ["# %s %s" % [id, e["name"]], "", e["purpose"], "", "| | |", "|---|---|", "| Identifier | `%s` |" % id, "| Kind | %s |" % BlueprintBook.TIERS[e["tier"]],
		"| Required research | Stage %d, %s |" % [stage, Quests.TIERS[stage - 1]["name"]], "| Status | Available in current release |", "", "## Signals", "", "| Signal | Way | Screw of the housing |", "|---|---|---|"]
	for q: Dictionary in f["sheet"]["ports"]:
		t.append("| %s | %s | %s |" % [q["n"], WAYS[q["d"]], str(q["s"]) if int(q["s"]) > 0 else "none, inside another drawing only"])
	if not (e.get("params", {}) as Dictionary).is_empty():
		t.append_array(["", "## Settings", "", "| Setting | Usual | Can be |", "|---|---|---|"])
		for name: String in e["params"]:
			var p: Array = e["params"][name]
			t.append("| %s (`%s`) | %s | %s |" % [p[3], name, _setting(id, name, p[0]), ", ".join(range(p[1], p[2] + 1).map(func(x: int) -> String: return _setting(id, name, x))) if p.size() > 4 else "%d to %d" % [p[1], p[2]]])
		for r: Array in e.get("rule", []):
			t.append_array(["", "%s." % r[1]])
	t.append_array(["", "## Schematic", "", "![Drawing of %s](img/%s.png)" % [id, id.to_lower()] if FileAccess.file_exists(PAGES + "img/%s.png" % id.to_lower()) else "No picture of it was taken yet.", "", "Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):", "", "```"])
	t.append_array(SheetText.write(f["sheet"]).strip_edges().split("\n"))
	t.append_array(["```", "", "## Dependencies", "", "Built with: %s." % ", ".join(Array(f["uses"]).map(_link)) if not (f["uses"] as Array).is_empty() else "Built of components alone, no other blueprint is inside.",
		"", "## Component list", "", "%s, %d nets, with the usual settings and everything inside counted." % ["1 component" if (f["flat"]["parts"] as Array).size() == 1 else "%d components" % (f["flat"]["parts"] as Array).size(), f["nets"]], "", "| Component | Pieces |", "|---|---|"])
	for k: String in f["bill"]:
		t.append("| %s | %d |" % [item.call(k), f["bill"][k]])
	t.append_array(["", "## How it behaves", "", String(e.get("limits", "")) if String(e.get("limits", "")) != "" else "As its table says."])
	t.append_array(_truth(id))
	t.append_array(["", "## Test cases", "", "These run when the drawing is tested at the desk, and again on the copper before a board is released.", ""])
	for x: Array in f["tests"]:
		t.append_array(["- **%s**, %.0f V, %d %s, %s:" % [x[0]["n"], x[0]["v"], x[1]["rows"], "rows" if x[0]["t"] == "table" else "look" if x[1]["rows"] == 1 else "looks", "passed" if x[1]["ok"] else "FAILED"], "  `%s`" % x[0]["x"]])
	t.append_array(["", "## Making the board", ""])
	if f.has("module"):
		t.append("It is a module: %s. Use it inside another drawing." % String(f["module"]).trim_suffix("."))
	else:
		t.append_array(["Laid out by itself it takes %s, with %d pieces of copper track and %d vias." % ["a board of %d by %d steps" % [f["size"].x, f["size"].y], f["tracks"], f["vias"]],
			"", "One board from the industrial electronics assembler: %s. %s By hand it takes the workbench, a hand drill and a fine soldering iron." % [", ".join((f["recipe"]["in"] as Dictionary).keys().map(func(k: String) -> String: return "%d %s" % [f["recipe"]["in"][k], item.call(k)])), CONTRACT],
			"", "## Installing it", "", _install(id, f)])
	t.append_array(["", "## What it is good for", ""])
	for u: String in e.get("use", []):
		t.append("- " + u)
	var above: Array = BlueprintBook.all().keys().filter(func(o: String) -> bool: return facts[o]["uses"].has(id))
	t.append_array(["", "## Used in", "", ", ".join(above.map(_link)) if not above.is_empty() else "No other official blueprint uses it.", "", "[All blueprints](README.md)"])
	return t


func _install(_id: String, f: Dictionary) -> String:
	var ins: PackedStringArray = []
	var out: PackedStringArray = []
	for q: Dictionary in f["sheet"]["ports"]:
		(out if q["d"] == "out" else ins).append("%s to screw %d" % [q["n"], q["s"]])
	var relays: int = int(f["bill"].get("relay_board", 0))
	return "Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead %s%s.%s Boards and devices that share a signal need their minus joined as well." % [", ".join(ins), "; %s can be read there" % ", ".join(out) if not out.is_empty() else "",
		" Its relay module%s: the current of a machine goes in and out there." % (" switches K1" if relays == 1 else "s switch K1 to K%d" % relays) if relays > 0 else ""]


## Every row of a circuit without a memory, measured.
func _truth(id: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var f: Dictionary = facts[id]
	var ins: Array = (f["sheet"]["ports"] as Array).filter(func(q: Dictionary) -> bool: return q["d"] == "in").map(func(q: Dictionary) -> String: return q["n"])
	var outs: Array = (f["sheet"]["ports"] as Array).filter(func(q: Dictionary) -> bool: return q["d"] == "out").map(func(q: Dictionary) -> String: return q["n"])
	if ins.size() > 4 or outs.size() > 4 or not (f["tests"] as Array).any(func(x: Array) -> bool: return x[0]["t"] == "table") or int(BlueprintBook.of(id)["tier"]) > 2:
		return out
	var b: SheetBench = SheetBench.new(f["sheet"], 10.0, f["flat"])
	out.append_array(["", "Measured at 10 V:", "", "| %s | %s |" % [" | ".join(ins), " | ".join(outs)], "|" + "---|".repeat(ins.size() + outs.size())])
	for x in 1 << ins.size():
		var row: Array = []
		for i in ins.size():
			var bit: int = x >> (ins.size() - 1 - i) & 1
			b.put(ins[i], 10.0 * bit)
			row.append(str(bit))
		b.run(b.settle)
		for o: String in outs:
			row.append("%d (%.1f V)" % [b.level(o), b.at(o)])
		out.append("| %s |" % " | ".join(row))
	return out


func index() -> PackedStringArray:
	var t: PackedStringArray = ["# Blueprint library", "", "%d circuits that come with the game. Each is an ordinary drawing: open it at the design desk, change a copy, use it inside your own." % facts.size(), ""]
	for tier in range(1, BlueprintBook.TIERS.size()):
		t.append_array(["## " + BlueprintBook.TIERS[tier], "", "| Blueprint | What it does | Components |", "|---|---|---|"])
		for id: String in facts:
			if int(BlueprintBook.of(id)["tier"]) == tier:
				t.append("| %s | %s | %d |" % [_link(id), BlueprintBook.of(id)["purpose"], (facts[id]["flat"]["parts"] as Array).size()])
		t.append("")
	return t


# ---------------------------------------------------------------- docs/engineering

func engineering(write: Callable) -> void:
	var start: Callable = func(title: String, more: String) -> PackedStringArray: return PackedStringArray(["# " + title, "", HEAD, "", more, ""])
	var t: PackedStringArray = start.call("Blueprints: master index", "Usual settings. Rows: what the tests looked at.")
	t.append_array(["| Id | Name | Kind | Stage | Signals | Components | Nets | Tests | Rows | Board |", "|---|---|---|---|---|---|---|---|---|---|"])
	for id: String in facts:
		var f: Dictionary = facts[id]
		t.append("| %s | %s | %s | %d | %d | %d | %d | %d of %d | %d | %s |" % [id, _link(id, false), BlueprintBook.TIERS[BlueprintBook.of(id)["tier"]], EraFive.STAGE_OF.get(BlueprintBook.of(id)["stage"], 37), (f["sheet"]["ports"] as Array).size(),
			(f["flat"]["parts"] as Array).size(), f["nets"], (f["tests"] as Array).filter(func(x: Array) -> bool: return x[1]["ok"]).size(), (f["tests"] as Array).size(), (f["tests"] as Array).reduce(func(n: int, x: Array) -> int: return n + int(x[1]["rows"]), 0),
			"module" if f.has("module") else "%d by %d" % [f["size"].x, f["size"].y]])
	write.call("BLUEPRINT_MASTER_INDEX.md", t)
	t = start.call("Blueprints: what is built of what", "An arrow leads from a blueprint to the ones its drawing uses, at any depth and with the usual settings. No arrow leads back: the rules of the desk refuse circles.")
	t.append_array(["```mermaid", "graph LR"])
	for id: String in facts:
		for u: String in _direct(facts[id]["sheet"]):
			t.append("  %s --> %s" % [id.replace("-", ""), u.replace("-", "")])
	t.append_array(["```", "", "| Blueprint | Directly | At any depth |", "|---|---|---|"])
	for id: String in facts:
		t.append("| %s | %s | %s |" % [id, ", ".join(_direct(facts[id]["sheet"])) if not _direct(facts[id]["sheet"]).is_empty() else "components only", ", ".join(facts[id]["uses"]) if not (facts[id]["uses"] as Array).is_empty() else "-"])
	write.call("BLUEPRINT_DEPENDENCY_GRAPH.md", t)
	t = start.call("Blueprints: every component", "What one board or module holds, everything inside counted. The bill of the drawing, the bill of the copper and what the machine takes were compared for each: %s." % ("all equal" if facts.values().all(_bills) else "NOT ALL EQUAL"))
	t.append_array(["| Id | Components | Blanks and solder of one board |", "|---|---|---|"])
	for id: String in facts:
		var f: Dictionary = facts[id]
		var rest: Dictionary = {}
		for k: String in f.get("recipe", {}).get("in", {}):
			if not f["bill"].has(k):
				rest[k] = f["recipe"]["in"][k]
		t.append("| %s | %s | %s |" % [id, ItemDB.cost_text(f["bill"]), ItemDB.cost_text(rest) if not rest.is_empty() else "module, no board of its own"])
	write.call("BLUEPRINT_COMPONENT_ACCOUNTING.md", t)
	t = start.call("Blueprints: settings", "Every setting, its limits, and how many drawings come out when each is turned through by itself. `entelechy/tests/sheet_test.gd -- all` tests them all.")
	t.append_array(["| Id | Setting | Usual | Least | Most | What it is |", "|---|---|---|---|---|---|"])
	var many: int = 0
	for id: String in facts:
		var e: Dictionary = BlueprintBook.of(id)
		for name: String in e.get("params", {}):
			var p: Array = e["params"][name]
			t.append("| %s | `%s` | %s | %s | %s | %s |" % [id, name, _setting(id, name, p[0]), _setting(id, name, p[1]), _setting(id, name, p[2]), p[3]])
		many += _variants(id)
	t.append_array(["", "%d drawings in all." % many])
	write.call("BLUEPRINT_VARIANT_REGISTRY.md", t)
	t = start.call("Blueprints: what goes together", "Which works where, with the usual settings. Low is under 3.3 V, high over 6.7 V, at 10 V of supply; every official output reaches both with what hangs on it. A module has more signals than a housing has screws and goes inside another drawing.")
	t.append_array(["| Id | Housing and rack | As a module | Relay modules | Sensors | Remembers | Forgets without current |", "|---|---|---|---|---|---|---|"])
	for id: String in facts:
		var f: Dictionary = facts[id]
		var senses: bool = (f["tests"] as Array).any(func(x: Array) -> bool: return String(x[0]["x"]).contains("%") and x[0]["t"] == "steps" and RegEx.create_from_string("=[0-9]+%").search(x[0]["x"]) != null)
		var keeps: bool = String(BlueprintBook.of(id).get("limits", "")).to_lower().contains("without current") or (f["uses"] as Array).any(func(u: String) -> bool: return u in ["BP-011", "BP-012"]) or id in ["BP-011", "BP-012"]
		t.append("| %s | %s | yes | %s | %s | %s | %s |" % [id, "no, %s" % f["module"] if f.has("module") else "yes", int(f["bill"].get("relay_board", 0)) if f["bill"].has("relay_board") else "-", "1 to 9 V, as the sensors give" if senses else "-", "yes" if keeps else "no", "yes" if keeps else "-"])
	write.call("BLUEPRINT_COMPATIBILITY_MATRIX.md", t)


func _direct(sheet: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	for p: Dictionary in sheet["parts"]:
		if Sheet.is_module(p["k"]) and not out.has(String(p["k"]).substr(2)):
			out.append(String(p["k"]).substr(2))
	return out


func _bills(f: Dictionary) -> bool:
	return f.has("module") or (f["bill"] as Dictionary).keys().all(func(k: String) -> bool: return int(f["recipe"]["in"].get(k, 0)) == int(f["bill"][k]))


func _variants(id: String) -> int:
	var tried: Dictionary = {str(BlueprintBook.values(id, {})): true}
	for name: String in BlueprintBook.of(id).get("params", {}):
		var p: Array = BlueprintBook.of(id)["params"][name]
		for x in range(p[1], p[2] + 1):
			var v: Dictionary = BlueprintBook.values(id, {name: x})
			if BlueprintBook.rule(id, v) == "":
				tried[str(v)] = true
	return tried.size()


## One line for each blueprint, for the audit: what the drawing, the electrics, the tests and the copper say.
func audit() -> Dictionary:
	var out: Dictionary = {}
	for id: String in facts:
		var f: Dictionary = facts[id]
		var ok: Callable = func(x: bool) -> String: return "PASS" if x else "FAIL"
		out[id] = {"structure": ok.call(f["rules"] == 0), "electrical": ok.call((f["tests"] as Array).all(func(x: Array) -> bool: return x[1]["ok"])), "rows": (f["tests"] as Array).reduce(func(n: int, x: Array) -> int: return n + int(x[1]["rows"]), 0),
			"board": "NOT APPLICABLE" if f.has("module") else ok.call(f["laid"] and f["same"] == 0 and f["copper"] and f["made"] and _bills(f))}
	return out
