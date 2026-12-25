extends SceneTree
## Writes the reference pages of docs/gitbook and the catalogues of Era II to VII from the registries the game
## itself reads, so that no page can promise something the game does not have.
##   godot --headless --path <game> -s res://tests/gitbook.gd

const BOOK: String = "../docs/gitbook/"
const CATALOGUES: String = "../docs/engineering/"
const FOLDERS: Dictionary = {"resources": "Resources", "materials": "Materials and parts", "tools": "Tools", "construction": "Construction", "thermal": "Thermal", "power": "Power",
	"manufacturing": "Manufacturing", "mining": "Mining", "logistics": "Logistics", "fluids": "Fluids", "instrumentation": "Instrumentation", "electrical": "Electrical", "railway": "Railway",
	"components": "Electronic components", "chips": "Integrated circuits", "electronics": "Electronics and computers"}
const FOUR: Script = preload("res://tests/gitbook_four.gd")
const FIVE: Script = preload("res://tests/gitbook_five.gd")
const LATE: Script = preload("res://tests/gitbook_late.gd")
const DIALS: PackedStringArray = ["tachometer", "thermometer", "steam_gauge", "water_meter", "electric_meter", "current_meter", "measuring_tape", "load"]
const ERAS: PackedStringArray = ["Era I, Mechanical Age", "Era 1.5, Steambridge", "Era II, Industrial Revolution", "Era III, Electrical Revolution", "Era IV, Electronic and Digital Age", "Era V, Advanced Materials and Circuit Design", "Era VI, Automation", "Era VII, Precision Engineering"]
const SIDES: PackedStringArray = ["front", "right", "back", "left"]
## What the panel of a machine says, by what the machine is.
const STATES: Dictionary = {
	"station": ["PROCESSING", "WAITING FOR INPUT: a material is missing, it says which", "OUTPUT BLOCKED: full. Collect it or lead it away", "OUTPUT BLOCKED: what stands ahead cannot take more"],
	"shaft": ["WAITING FOR POWER: no source reaches it", "INSUFFICIENT TORQUE: too slow, under 5 rpm", "INSUFFICIENT TORQUE: the load needs more torque than the source gives", "HELD: a brake is applied"],
	"fire": ["NO FUEL", "HEATING UP", "DAMPER CLOSED"],
	"boiler": ["LOW WATER: the fire is held back", "NO FUEL", "HEATING THE WATER", "STEAM: with the pressure", "HELD BACK: full pressure"],
	"steam": ["WAITING FOR FLUID: no steam. Connect it to a steam line"],
	"water": ["NEEDS WATER: lead water to its side or pour a bucket in"],
	"digs": ["USED UP: this patch has nothing left. Move the drill"],
	"wire": ["WAITING FOR POWER: no source reaches it, or the source stands still", "LIVE", "OVERLOAD: the voltage drops for everyone. Take a load off or add a source", "LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it", "WRONG CURRENT: it needs direct or alternating current", "BURNT OUT: mend it with a click"]}

## What a part runs on, by its type, where it does not take both.
const CURRENTS: Dictionary = {"dc_motor": "direct", "dynamo": "makes direct current", "battery": "direct", "motor": "alternating, one phase", "motor3": "alternating, three phases",
	"alternator": "makes alternating current, one phase", "alternator3": "makes alternating current, three phases", "trafo": "alternating, one phase", "trafo3": "alternating, three phases", "charger": "alternating in, direct out"}

var pages: Dictionary = {} # id -> folder


func _initialize() -> void:
	for id: String in ItemDB.ids():
		pages[id] = _folder(id)
	for f: String in FOLDERS:
		DirAccess.make_dir_recursive_absolute(_path(BOOK + "items/" + f))
	for id: String in pages:
		_write(BOOK + "items/%s/%s.md" % [pages[id], id], _page(id))
	for f: String in FOLDERS:
		_write(BOOK + "items/%s/README.md" % f, _index(f))
	_blueprints()
	_summary()
	_catalogues()
	print("GITBOOK %d pages, %s; %d blueprints" % [pages.size(), ", ".join(range(ERAS.size()).map(func(era: int) -> String: return "%d of %s" % [pages.keys().filter(func(id: String) -> bool: return _era(id) == era).size(), ERAS[era].get_slice(",", 0)])), BlueprintBook.all().size()])
	quit()


func _path(rel: String) -> String:
	return ProjectSettings.globalize_path("res://").path_join(rel)


func _write(rel: String, lines: PackedStringArray) -> void:
	DirAccess.make_dir_recursive_absolute(_path(rel).get_base_dir())
	var f: FileAccess = FileAccess.open(_path(rel), FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()


func _folder(id: String) -> String:
	if _new_four(id) and FOUR.folder(id) != "":
		return FOUR.folder(id)
	if EraThree.owns(id) and (not EraThree.el_of(id).is_empty() or BuildingDB.group(id) == "Railway" if BuildingDB.INFO.has(id) or Rails.CARS.has(id) else EraThreeParts.PARTS.has(id)):
		return "railway" if Rails.CARS.has(id) or BuildingDB.group(id) == "Railway" else "manufacturing" if EraThree.ELECTRIFIED.has(id) and id != "electric_conveyor" else "electrical"
	if id in DIALS:
		return "instrumentation"
	if BuildingDB.is_structure(id):
		return "construction"
	if BuildingDB.INFO.has(id):
		if BuildingDB.digs(id):
			return "mining"
		if BuildingDB.INFO[id].has("fire"):
			return "thermal"
		return {"Processing": "manufacturing", "Logistics": "logistics", "Water": "fluids", "Steam": "thermal", "Concrete": "construction"}.get(BuildingDB.group(id), "power")
	return {"raw": "resources", "tool": "tools"}.get(ItemDB.group(id), "materials")


## Stage that opens it: 1 when it is simply found.
func _stage(id: String) -> int:
	var ways: Array = RecipeDB.making(id)
	if ItemDB.group(id) == "raw" or ways.is_empty():
		return maxi(1, Quests.tier_of(id))
	return ways.map(RecipeDB.stage).min()


## Breadboards are structures of the bench, so EraFour.owns does not know them.
func _new_four(id: String) -> bool:
	return EraFour.owns(id) or _stage(id) > Quests.ERA_THREE


func _era(id: String) -> int:
	if EraSeven.MACHINES.has(id) or EraSix.MACHINES.has(id) or _stage(id) > Quests.ERA_FIVE and _stage(id) <= Quests.ERA_SIX:
		return 6
	if EraEight.MACHINES.has(id) or _stage(id) > Quests.ERA_SIX:
		return 7
	if EraFive.owns(id) or _stage(id) > Quests.ERA_FOUR:
		return 5
	if _new_four(id):
		return 4
	if EraThree.owns(id):
		return 3
	var new: bool = EraTwoItems.ITEMS.has(id) or EraTwoItems.TOOLS.has(id) or EraTwo.MACHINES.has(id) or EraTwo.STRUCTURES.has(id)
	return 2 if new else 0 if _stage(id) <= 7 else 1


func _link(id: String, up: String = "../") -> String:
	return "[%s](%s%s/%s.md)" % [ItemDB.item_name(id), up, pages[id], id]


func _links(ids: Array, most: int = 99) -> String:
	var seen: Dictionary = {}
	for id: String in ids:
		if pages.has(id):
			seen[id] = true
	var all: Array = seen.keys()
	return ", ".join(all.slice(0, most).map(_link)) + (" and %d more" % (all.size() - most) if all.size() > most else "") if not all.is_empty() else "none"


func _cost(cost: Dictionary) -> String:
	return ", ".join(cost.keys().map(func(id: String) -> String: return "%d %s" % [int(cost[id]), _link(id)]))


func _way(id: String) -> String:
	var r: Dictionary = RecipeDB.RECIPES[id]
	var from: String = "from the patch" if r.has("vein") else _cost(r["in"])
	var more: PackedStringArray = []
	if r.has("needs"):
		more.append("needs a %s in the bag" % _link(r["needs"]))
	if r.has("litres"):
		more.append("%d litres of water a run" % int(r["litres"]))
	if r.has("heat"):
		more.append("%d kJ of fire, %.1f runs a minute in a hot fire" % [int(r["heat"] / 1000.0), RecipeDB.rate(id, 0.0)])
	elif r.has("load"):
		var watts: float = float(BuildingDB.INFO[r["at"]].get("watts", 0.0))
		more.append("%d turns a run, steam %d W" % [int(RecipeDB.REVS) * RecipeDB.work(id), int(watts)] if watts > 0.0 else "%s N·m, %.1f runs a minute at 60 rpm" % [r["load"], RecipeDB.rate(id, 60.0)])
	return "%s → %s%s" % [from, _cost(r["out"]), " (%s)" % ", ".join(more) if not more.is_empty() else ""]


func _found(id: String) -> Array:
	return ItemDB.RESOURCES.values().filter(func(r: Dictionary) -> bool: return r["item"] == id or (r["extra"] as Dictionary).has(id)).map(func(r: Dictionary) -> String: return r["name"])


func _page(id: String) -> PackedStringArray:
	var ways: Array = RecipeDB.making(id)
	var found: Array = _found(id)
	var uses: Array = RecipeDB.using(id)
	var stage: int = _stage(id)
	var stations: Dictionary = {}
	for w: String in ways:
		stations[RecipeDB.station_name(w)] = true
	var t: PackedStringArray = ["# " + ItemDB.item_name(id), "", ItemDB.desc(id), "", "| | |", "|---|---|",
		"| Identifier | `%s` |" % id, "| Era | %s |" % ERAS[_era(id)],
		"| Category | %s |" % (BuildingDB.group(id) if BuildingDB.is_placeable(id) else ItemDB.GROUP_NAMES[ItemDB.GROUPS.find(ItemDB.group(id))]),
		"| Required research | Stage %d, %s |" % [stage, Quests.TIERS[stage - 1]["name"]],
		"| Workstation | %s |" % (", ".join(stations.keys()) if not stations.is_empty() else "none, it is found"),
		"| Stack in a bag slot | %d |" % ItemDB.stack_of(id), "| Status | Available in current release |", "", "## Acquisition", ""]
	if not found.is_empty():
		t.append("- Found in the world: %s" % ", ".join(found))
	for w: String in ways:
		t.append("- %s: %s" % [RecipeDB.station_name(w), _way(w)])
	if ways.is_empty() and found.is_empty():
		t.append("- Left over by work, or picked up with a tool. See the description.")
	if BuildingDB.INFO.has(id):
		_machine(t, id)
	elif BuildingDB.is_structure(id):
		_part(t, id)
	elif EraThreeParts.PARTS.has(id):
		_electric(t, id)
	if _era(id) >= 4:
		FOUR.page(t, id)
	elif ItemDB.TOOLS.has(id):
		var tool: Dictionary = ItemDB.TOOLS[id]
		t.append_array(["", "## Properties", ""])
		for k: String in tool:
			if not k in ["name", "desc", "group"]:
				t.append("- %s: %s" % [k, tool[k]])
	t.append_array(["", "## Main uses", ""])
	if not uses.is_empty():
		t.append("- Goes into: %s" % _links(uses.map(RecipeDB.product), 14))
	var needing: Array = RecipeDB.RECIPES.keys().filter(func(w: String) -> bool: return RecipeDB.RECIPES[w].get("needs", "") == id).map(RecipeDB.product)
	if not needing.is_empty():
		t.append("- Tool for making: %s" % _links(needing, 14))
	if BuildingDB.FUELS.has(id):
		t.append("- Fuel: %d kJ a piece" % int(BuildingDB.FUELS[id] / 1000.0))
	if uses.is_empty() and needing.is_empty() and not BuildingDB.FUELS.has(id):
		t.append("- " + ("Placed in the world." if BuildingDB.is_placeable(id) else "Used by hand, as described above."))
	var family: Array = []
	for w: String in ways:
		family.append_array((RecipeDB.RECIPES[w]["in"] as Dictionary).keys())
	t.append_array(["", "## Related", "", _links(family + uses.map(RecipeDB.product), 10), "", "[All %s](README.md)" % FOLDERS[pages[id]].to_lower()])
	return t


func _machine(t: PackedStringArray, id: String) -> void:
	var info: Dictionary = BuildingDB.INFO[id]
	var b: Dictionary = {"kind": id, "rot": 0}
	var cells: Array = BuildingDB.cells_of(Vector2i.ZERO, b)
	var lo: Vector2i = cells.reduce(func(a: Vector2i, c: Vector2i) -> Vector2i: return a.min(c), Vector2i.ZERO)
	var hi: Vector2i = cells.reduce(func(a: Vector2i, c: Vector2i) -> Vector2i: return a.max(c), Vector2i.ZERO)
	var base: int = int(info.get("base", 0))
	var ins: PackedStringArray = []
	var out: PackedStringArray = []
	var station: bool = BuildingDB.is_station(id)
	if not (info["ports"] as Array).is_empty():
		ins.append("shaft at the %s" % ", ".join((info["ports"] as Array).map(func(d: int) -> String: return SIDES[d])))
	for medium: String in ["water", "steam"]:
		var sides: Dictionary = {}
		for s: Array in BuildingDB.pipe_sides(Vector2i.ZERO, b, medium):
			sides[SIDES[s[1]]] = true
		if not sides.is_empty():
			ins.append("%s at the %s" % [medium, ", ".join(sides.keys())])
	if info.has("wire"):
		ins.append("cable terminal")
	if station and not BuildingDB.digs(id):
		ins.append("goods from belts and arms at every side but the front")
	if BuildingDB.is_crate(id):
		ins.append("goods from belts and arms at every side")
	if station or BuildingDB.MOVERS.has(id):
		out.append("goods at the front")
	if BuildingDB.is_crate(id):
		out.append("goods, taken by hoppers and arms")
	var energy: String = "none"
	if EraThree.owns(id) and info.has("el"):
		energy = "current, see below"
	elif info.has("watts"):
		energy = "steam, %d W while it works" % int(info["watts"])
	elif info.has("fire"):
		energy = "fire: %s. Up to %d W of heat, %d pieces of fuel inside" % [_links(info.get("burns", BuildingDB.FUELS.keys())), int(2400.0 * info.get("scale", 1.0)), BuildingDB.FUEL_MAX]
	elif station:
		energy = "shaft: every recipe below says its torque; friction %s N·m on top" % info.get("friction", 0.0)
	elif info.has("source"):
		energy = "it is a power source, see the description"
	elif not (info["ports"] as Array).is_empty():
		energy = "passes the shaft on, friction %s N·m" % info.get("friction", 0.0)
	var store: PackedStringArray = []
	if BuildingDB.CRATES.has(id):
		store.append("%d items" % BuildingDB.CRATES[id])
	if station:
		store.append("%d pieces of each material from belts and arms" % BuildingDB.FEED_MAX)
	for medium: String in ["water", "steam"]:
		var cap: float = PlantSim.capacity(b, medium)
		if cap > 0.0:
			store.append("%d litres of water" % int(cap) if medium == "water" else "%.0f kJ of steam" % (cap / 1000.0))
	var newer: Array = BuildingDB.INFO.keys().filter(func(k: String) -> bool: return k != id and BuildingDB.like(k) == id)
	t.append_array(["", "## Machine", "", "| | |", "|---|---|", "| Dimensions | %d by %d cells (one cell is a metre) |" % [hi.x - lo.x + 1, hi.y - lo.y + 1],
		"| Foundation | %s |" % ("none needed on level ground" if base == 0 else "class %d: %s" % [base, _links(EraTwo.STRUCTURES.keys().filter(func(k: String) -> bool: return int(EraTwo.STRUCTURES[k].get("bears", 0)) >= base))]),
		"| Input ports | %s |" % ("; ".join(ins) if not ins.is_empty() else "none"), "| Output ports | %s |" % ("; ".join(out) if not out.is_empty() else "as input, both ways" if not ins.is_empty() else "none"),
		"| Energy | %s |" % energy, "| Buffer | %s |" % ("; ".join(store) if not store.is_empty() else "none"),
		"| Replaced in place by | %s |" % _links(newer),
		"| Automation | %s |" % ("belts dock to it by themselves, arms reach it" if station or BuildingDB.is_crate(id) else "part of a line")])
	_electric(t, id)
	if station:
		t.append_array(["", "### Recipes", ""])
		for w: String in RecipeDB.at(id):
			t.append("- " + _way(w))
	t.append_array(["", "### What its panel says, and what to do", ""])
	var kinds: Array = ["boiler"] if BuildingDB.like(id) == "boiler" else ["fire", "station"] if info.has("fire") else []
	if station and not info.has("fire"):
		kinds.append("station")
	if not (info["ports"] as Array).is_empty() and not info.has("source"):
		kinds.append("shaft")
	for key: String in ["steam", "water", "digs", "wire"]:
		if info.has(key) and not kinds.has("boiler"):
			kinds.append(key)
	for k: String in kinds:
		for line: String in STATES[k]:
			t.append("- " + line)
	if kinds.is_empty():
		t.append("- It has no states of its own. The panel shows what is in it and what it is connected to.")


## Posts, current and limits of anything between cables.
func _electric(t: PackedStringArray, id: String) -> void:
	var el: Dictionary = EraThree.el_of(id)
	if el.is_empty():
		return
	t.append_array(["", "### Electrical", "", "| | |", "|---|---|", "| Posts | %s |" % ", ".join(el["posts"]), "| Current | %s |" % CURRENTS.get(el["type"], "direct and alternating")])
	for row: Array in [["v", "Rated voltage", "V"], ["from", "Takes in", "V"], ["w", "Rated power", "W"], ["va", "Rated power", "VA"], ["amps", "Carries for good", "A"], ["rpm", "Rated speed", "rpm"], ["kj", "Stores", "kJ"], ["ohm", "Resistance", "ohm"]]:
		if el.has(row[0]) and (el[row[0]] is float or el[row[0]] is int):
			t.append("| %s | %s %s |" % [row[1], String.num(el[row[0]], 2), row[2]])
	if el.has("eff"):
		t.append("| Efficiency | %d %% |" % roundi(float(el["eff"]) * 100.0))
	if el.has("sets"):
		t.append("| Can be set to | %s A |" % ", ".join((el["sets"] as Array).map(str)))


func _part(t: PackedStringArray, id: String) -> void:
	var p: Dictionary = BuildingDB.STRUCTURES[id]
	t.append_array(["", "## Building with it", "", "| | |", "|---|---|", "| Place | %s |" % p["slot"]])
	if p.has("bears"):
		t.append("| Load class | carries machines of class %d |" % int(p["bears"]))
	if p.has("reach"):
		t.append("| Support | holds a floor up to %d cells away |" % int(p["reach"]))
	if p.has("pace"):
		t.append("| Walking | %d %% of the speed on bare ground |" % int(float(p["pace"]) * 100.0))
	if p.get("levels", false):
		t.append("| Ground | evens out rough ground |")
	if Concrete.is_cast(id):
		t.append_array(["| Pour | %s, %.2f m deep |" % [p["cast"]["over"], p["cast"]["deep"]], "| Wet concrete | %d for each cell or piece |" % Concrete.wet_of(id),
			"| Rebar cages | %d for each cell or piece |" % Concrete.bars_of(id), "| Curing | %s |" % ", ".join([1, 4, 9, 25, 100, 400].map(func(n: int) -> String: return "%d cells %d s" % [n, int(Concrete.cure_time(id, n))]))])


## The official blueprints: a page each, their index, and what docs/engineering says about all of them.
func _blueprints() -> void:
	var five: RefCounted = FIVE.new()
	five.look()
	var item: Callable = func(id: String) -> String: return "[%s](../../items/%s/%s.md)" % [ItemDB.item_name(id), pages[id], id] if pages.has(id) else ItemDB.item_name(id)
	for id: String in five.facts:
		_write(FIVE.PAGES + FIVE.file_of(id), five.page(id, item))
	_write(FIVE.PAGES + "README.md", five.index())
	five.engineering(func(file: String, t: PackedStringArray) -> void: _write(CATALOGUES + file, t))
	for id: String in PlanBook.all():
		_write(LATE.PAGES + LATE.file_of(id), LATE.page(id, item))
	_write(LATE.PAGES + "README.md", LATE.index())
	_write(LATE.PAGES + "languages.md", LATE.languages())
	_write(BOOK + "eras/7-automation-age.md", LATE.age("Era VI: the Automation Age", ["One controller learns whatever is written into it, arms and vehicles do the carrying, and one cable tells everybody what everybody knows.",
		"[Controllers](../guides/72-modular-controllers.md), [Robots](../guides/73-robots.md), [Networks](../guides/74-networks-and-control-rooms.md), [Warehouse and vehicles](../guides/75-warehouse-and-vehicles.md)"], Quests.ERA_FIVE + 1, Quests.ERA_SIX))
	_write(BOOK + "eras/8-precision-engineering.md", LATE.age("Era VII: Precision Engineering", ["Oil and air, parts made to measure, tools that follow a drawing, machines nobody else has, and in the end whole works set down as one.",
		"[Oil and air](../guides/76-oil-and-air.md), [Parts and machine tools](../guides/77-parts-and-machine-tools.md), [Machines of your own](../guides/78-machines-of-your-own.md), [Whole works](../guides/79-whole-works.md)"], Quests.ERA_SIX + 1, Quests.TIERS.size()))
	for id: String in five.audit():
		print("BLUEPRINT %s %s" % [id, five.audit()[id]])


func _index(folder: String) -> PackedStringArray:
	var t: PackedStringArray = ["# " + FOLDERS[folder], ""]
	for era in ERAS.size():
		var ids: Array = pages.keys().filter(func(id: String) -> bool: return pages[id] == folder and _era(id) == era)
		if ids.is_empty():
			continue
		t.append_array(["## " + ERAS[era], "", "| Item | Stage | What for |", "|---|---|---|"])
		for id: String in ids:
			t.append("| [%s](%s.md) | %d | %s |" % [ItemDB.item_name(id), id, _stage(id), ItemDB.desc(id)])
		t.append("")
	return t


## The navigation: hand-written chapters first, then every reference page.
func _summary() -> void:
	var t: PackedStringArray = ["# Summary", "", "* [Entelechy](README.md)"]
	for part: String in ["", "eras", "guides", "tutorials", "blueprints/core", "blueprints/plans"]:
		var dir: String = _path(BOOK + part)
		if part != "":
			t.append_array(["", "## " + {"eras": "Technology eras", "guides": "Engineering guides", "tutorials": "Tutorials", "blueprints/core": "Blueprint library", "blueprints/plans": "Plans"}[part], ""])
		var files: Array = Array(DirAccess.get_files_at(dir)) if DirAccess.dir_exists_absolute(dir) else []
		files.sort()
		for f: String in files:
			if f.ends_with(".md") and not f in ["README.md", "SUMMARY.md"]:
				t.append("* [%s](%s)" % [FileAccess.get_file_as_string(dir.path_join(f)).get_slice("\n", 0).trim_prefix("# "), f if part == "" else part + "/" + f])
	t.append_array(["", "## Reference", ""])
	for f: String in FOLDERS:
		t.append("* [%s](items/%s/README.md)" % [FOLDERS[f], f])
		for id: String in pages:
			if pages[id] == f:
				t.append("  * [%s](items/%s/%s.md)" % [ItemDB.item_name(id), f, id])
	_write(BOOK + "SUMMARY.md", t)


# ---------------------------------------------------------------- catalogues of Era II

func _table(file: String, title: String, head: String, ids: Array, row: Callable) -> void:
	var t: PackedStringArray = ["# " + title, "", "Written by `entelechy/tests/gitbook.gd` from the game's registries. Do not edit by hand. %d entries." % ids.size(), "", head, "|" + "---|".repeat(head.count("|") - 1)]
	for id: String in ids:
		t.append(row.call(id))
	if not ids.is_empty():
		_write(CATALOGUES + file, t)


func _catalogue(era: int) -> void:
	var no: String = ["", "I", "II", "III", "IV", "V", "VI", "VII"][era]
	var new: Array = pages.keys().filter(func(id: String) -> bool: return _era(id) == era)
	var ref: Callable = func(id: String) -> String: return "[%s](../gitbook/items/%s/%s.md) | `%s`" % [ItemDB.item_name(id), pages[id], id, id]
	var ways: Callable = func(id: String) -> String: return "; ".join(RecipeDB.making(id).map(func(w: String) -> String: return "%s: %s" % [RecipeDB.station_name(w), ItemDB.cost_text(RecipeDB.RECIPES[w]["in"])]))
	var general: Callable = func(id: String) -> String: return "| %s | %d | %s | %s |" % [ref.call(id), _stage(id), ItemDB.desc(id), ways.call(id) if not RecipeDB.making(id).is_empty() else "found"]
	var head: String = "| Name | Id | Stage | What for | Made from |"
	_table("ERA_%s_ITEM_INDEX.md" % no, "Era %s: every new definition" % no, head, new, general)
	_table("ERA_%s_TOOL_CATALOG.md" % no, "Era %s: tools" % no, head, new.filter(func(id: String) -> bool: return ItemDB.TOOLS.has(id)), general)
	_table("ERA_%s_MATERIAL_CATALOG.md" % no, "Era %s: raw goods, materials and parts" % no, head, new.filter(func(id: String) -> bool: return EraTwoItems.ITEMS.has(id) or EraThreeItems.all().has(id) and not EraThreeParts.PARTS.has(id) or EraFourItems.ITEMS.has(id) and not ItemDB.TOOLS.has(id) or EraFiveItems.ITEMS.has(id)), general)
	_table("ERA_%s_CONSTRUCTION_CATALOG.md" % no, "Era %s: construction" % no, "| Name | Id | Stage | Slot | Load class | Cast | Curing of 4 cells | Made from |", new.filter(BuildingDB.is_structure), func(id: String) -> String:
		var p: Dictionary = BuildingDB.STRUCTURES[id]
		return "| %s | %d | %s | %s | %s | %s | %s |" % [ref.call(id), _stage(id), p["slot"], p.get("bears", "-"), p["cast"]["over"] if p.has("cast") else "no", "%d s" % int(Concrete.cure_time(id, 4)) if p.has("cast") else "-", ways.call(id)])
	_table("ERA_%s_MACHINE_CATALOG.md" % no, "Era %s: machines and network parts" % no, "| Name | Id | Stage | Group | Base class | Inertia kg·m² | Friction N·m | Steam W | Recipes | What for |", new.filter(func(id: String) -> bool: return BuildingDB.INFO.has(id)), func(id: String) -> String:
		var i: Dictionary = BuildingDB.INFO[id]
		return "| %s | %d | %s | %d | %s | %s | %s | %d | %s |" % [ref.call(id), _stage(id), i["group"], int(i.get("base", 0)), i.get("inertia", "-"), i.get("friction", "-"), i.get("watts", "-"), RecipeDB.at(id).size(), i["role"]])
	var recipes: Array = RecipeDB.RECIPES.keys().filter(func(id: String) -> bool: return RecipeDB.stage(id) > [Quests.BRIDGE, Quests.ERA_TWO, Quests.ERA_THREE, Quests.ERA_FOUR, Quests.ERA_FIVE, Quests.ERA_SIX][era - 2] and RecipeDB.stage(id) <= [Quests.ERA_TWO, Quests.ERA_THREE, Quests.ERA_FOUR, Quests.ERA_FIVE, Quests.ERA_SIX, Quests.TIERS.size()][era - 2] and not RecipeDB.RECIPES[id].get("own", false))
	_table("ERA_%s_RECIPE_INDEX.md" % no, "Era %s: recipes" % no, "| Id | Stage | Where | In | Out | Work |", recipes, func(id: String) -> String:
		var r: Dictionary = RecipeDB.RECIPES[id]
		return "| `%s` | %d | %s | %s | %s | %s |" % [id, RecipeDB.stage(id), RecipeDB.station_name(id), ItemDB.cost_text(r["in"]) if not (r["in"] as Dictionary).is_empty() else "the patch", ItemDB.cost_text(r["out"]),
			"%d kJ" % int(r["heat"] / 1000.0) if r.has("heat") else "%s N·m, %d turns" % [r["load"], RecipeDB.work(id) * int(RecipeDB.REVS)] if r.has("load") else "-"])


func _catalogues() -> void:
	_catalogue(2)
	_catalogue(3)
	_catalogue(4)
	_catalogue(5)
	_catalogue(6)
	_catalogue(7)
	var refer: Callable = func(id: String) -> String: return "[%s](../gitbook/items/%s/%s.md) | `%s`" % [ItemDB.item_name(id), pages[id], id, id]
	FOUR.catalogues(func(file: String, t: PackedStringArray) -> void: _write(CATALOGUES + file, t), _table, pages.keys().filter(func(id: String) -> bool: return _era(id) >= 4), refer, _stage)
	_table("ERA_III_COMPONENT_CATALOG.md", "Era III: components of a board", "| Name | Id | Stage | What for | Posts | Fields |", EraThreeParts.PARTS.keys(), func(id: String) -> String:
		return "| [%s](../gitbook/items/%s/%s.md) | `%s` | %d | %s | %s | %d by %d |" % ([ItemDB.item_name(id), pages[id], id, id, _stage(id), ItemDB.desc(id), ", ".join(EraThree.el_of(id)["posts"])] + EraThreeParts.PARTS[id]["size"]))
	var t: PackedStringArray = ["# Technology tree", "", "Written by `entelechy/tests/gitbook.gd`. Stages open one after another in a survival world; every goal is measured in the world, nothing is bought with points.", ""]
	for i in Quests.TIERS.size():
		var q: Dictionary = Quests.TIERS[i]
		t.append_array(["## Stage %d: %s (%s)" % [i + 1, q["name"], ERAS[0 if i < 7 else 1 if i < Quests.BRIDGE else 2 if i < Quests.ERA_TWO else 3 if i < Quests.ERA_THREE else 4 if i < Quests.ERA_FOUR else 5 if i < Quests.ERA_FIVE else 6 if i < Quests.ERA_SIX else 7]], "", String(q.get("why", "")), ""])
		for g: Array in q["goals"]:
			t.append("- Goal: %s" % g[1])
		t.append_array(["", "Opens: %s" % ", ".join((q["unlocks"] as Array).map(ItemDB.item_name)), ""])
	_write(CATALOGUES + "ERA_II_TECHNOLOGY_TREE.md", t)
	_write(CATALOGUES + "ERA_III_TECHNOLOGY_TREE.md", t)
	_write(CATALOGUES + "ERA_IV_TECHNOLOGY_TREE.md", t)
	_write(CATALOGUES + "ERA_V_TECHNOLOGY_TREE.md", t)
	_write(CATALOGUES + "ERA_VII_TECHNOLOGY_TREE.md", t)
	t[2] = "Copy of the tree in the game: the journal shows the same goals."
	_write(BOOK + "eras/9-all-stages.md", t)
