extends "res://tests/plant_case.gd"
## Goes through the whole registry, not through a list: every item, part, machine, tool and hand
## recipe is looked at, made, placed, saved, taken away. Results go into docs/qa (audit_report.gd).

const PAD: int = 9 # half of the levelled field the machines are tried on
var app: Main = null


func after_each() -> void:
	super()
	if app != null:
		app.quit_to_menu()
		app.free()
		app = null
	SaveManager.delete_all("user://test_audit/world.json")


# ---------------------------------------------------------------- pages, purpose

func test_every_item_has_name_picture_text_and_a_purpose() -> void:
	var names: Dictionary = {}
	for id: String in ItemDB.ids():
		var why: PackedStringArray = []
		var name_: String = ItemDB.item_name(id)
		if name_ == "" or name_ == id or names.has(name_):
			why.append("name '%s' missing or used twice (%s)" % [name_, names.get(name_, "")])
		names[name_] = id
		if ItemDB.desc(id).length() < 12:
			why.append("no description")
		if Icons.of(id) == null:
			why.append("no picture")
		if not ItemDB.GROUPS.has(ItemDB.group(id)):
			why.append("no category")
		if ItemDB.stack_of(id) < 1:
			why.append("no stack")
		note("page", id, why.is_empty(), ", ".join(why))
		note("purpose", id, not _uses(id).is_empty(), "nothing uses it")


## What an item is good for.
func _uses(id: String) -> PackedStringArray:
	var out: PackedStringArray = []
	if BuildingDB.is_placeable(id):
		out.append("building")
	if not RecipeDB.using(id).is_empty():
		out.append("ingredient")
	if ItemDB.TOOLS.has(id):
		out.append("gathering tool")
	if RecipeDB.RECIPES.values().any(func(r: Dictionary) -> bool: return r.has("needs") and ItemDB.tool_or_better(r["needs"]).has(id)):
		out.append("tool of a recipe")
	if BuildingDB.FUELS.has(id):
		out.append("fuel")
	if BuildingDB.LINKS.has(id):
		out.append("line")
	if BuildingDB.INFO.values().any(func(i: Dictionary) -> bool: return i.get("fit") == id):
		out.append("built into a machine")
	if EraThreeParts.PARTS.has(id):
		out.append("mounted on a board")
	if ElParts.all().has(id) or Chips.has(id):
		out.append("component on a breadboard")
	if Bread.BOARDS.has(id) or id == "jumper_wire":
		out.append("holds and joins components")
	if EraFourItems.INSTRUMENTS.has(id):
		out.append("stands on the electronics workbench")
	if EraFive.STUFFS.values().any(func(k: Dictionary) -> bool: return id in [k["blank"], k["coat"]]):
		out.append("what a circuit board is made of")
	if ElComputer.SLOTS.has(id):
		out.append("in a socket of a computer")
	if id.begins_with("board_") and not Designs.of(id).is_empty():
		out.append("in an electronics housing")
	if id in ["multimeter", "logic_probe"]:
		out.append("measures")
	if RobotText.TOOLS.has(id) or CncText.TOOLS.has(id) or id == DrillUnit.CROWN:
		out.append("held by a robot or a machine tool")
	if id in ["hydraulic_oil", "cutting_fluid", "guided_vehicle", "filter_element"]:
		out.append("put into a machine")
	if PartCore.STUFF.values().any(func(x: Array) -> bool: return x.has(id)) or id == "drive_kit":
		out.append("what own parts and machines are made of")
	if id == "blasting_charge":
		out.append("levels the ground")
	if id == "misfit_part":
		out.append("waste that has to be sorted out")
	if id == "desoldering_pump":
		out.append("takes boards apart")
	if Rails.CARS.has(id):
		out.append("runs on rails")
	if BuildingDB.DRIVE_GEARS.has(id):
		out.append("gear of a drive")
	if PlantUse.BUCKETS.has(id) or id in ["priming_bulb", "assembler_upgrade_kit", "marking_stick", "blueprint_sheet"] or GroundUse.HOES.has(id) or GroundUse.SHOVELS.has(id):
		out.append("used in the hand")
	if id in ["measuring_tape", "carpenter_hammer", "crowbar", "concrete_float", "trowel", "spirit_level", "survey_marker", "construction_bucket", "wheelbarrow", "rebar_cage", "wet_concrete", "soil", "formwork_panel", "formwork_corner", "formwork_support"]:
		out.append("construction work")
	return out


# ---------------------------------------------------------------- recipes by hand

func _bag(items: Dictionary) -> GameSession:
	var g: GameSession = GameSession.create_new(1, GameSession.MODE_SURVIVAL)
	g.inventory.slots.fill(null)
	for id: String in items:
		g.inventory.add(id, int(items[id]))
	return g


func _open_all(g: GameSession) -> void:
	for t in Quests.TIERS.size():
		for goal: Array in Quests.TIERS[t]["goals"]:
			g.goals[Quests.goal_key(t + 1, goal[0])] = true
	for way: String in Bench.BY_HAND:
		g.stats["by_hand:" + way] = 1


func test_every_hand_recipe_makes_what_it_says_and_nothing_else() -> void:
	var n: int = 0
	for id: String in RecipeDB.RECIPES:
		if not RecipeDB.by_hand(id):
			continue
		n += 1
		var r: Dictionary = RecipeDB.RECIPES[id]
		var why: String = ""
		var g: GameSession = _bag(r["in"])
		_open_all(g)
		if r.has("needs"):
			if Crafting.craft(g, id)["ok"]:
				why = "works without its %s" % r["needs"]
			g.inventory.add(r["needs"], 1)
		var got: Dictionary = Crafting.craft(g, id)
		var want: Dictionary = (r["out"] as Dictionary).duplicate()
		if r.has("needs"):
			want[r["needs"]] = int(want.get(r["needs"], 0)) + 1
		if not got["ok"]:
			why = got["reason"]
		elif g.inventory.to_dict() != want and not _same(g.inventory.to_dict(), want):
			why = "gives %s instead of %s" % [g.inventory.to_dict(), want]
		for part: String in r["in"]: # one piece short of each: refused, nothing taken
			var short: Dictionary = (r["in"] as Dictionary).duplicate()
			short[part] = int(short[part]) - 1
			g = _bag(short)
			_open_all(g)
			if r.has("needs"):
				g.inventory.add(r["needs"], 1)
			var before: Dictionary = g.inventory.to_dict()
			if Crafting.craft(g, id)["ok"] or g.inventory.to_dict() != before:
				why = "works with one %s too few" % part
		if RecipeDB.stage(id) > 1:
			g = _bag(r["in"])
			if r.has("needs"):
				g.inventory.add(r["needs"], 1)
			if Crafting.craft(g, id)["ok"]:
				why = "open before its stage"
		note("recipe", id, why == "", why)
	print("  AUDIT hand recipes: %d" % n)


func _same(a: Dictionary, b: Dictionary) -> bool:
	return a.size() == b.size() and a.keys().all(func(k: String) -> bool: return int(a[k]) == int(b.get(k, 0)))


## From nothing, stage by stage: when each thing can first be had.
func test_when_everything_can_be_had() -> void:
	var at: Dictionary = {}
	for res: Dictionary in ItemDB.RESOURCES.values():
		for id: String in [res["item"]] + (res.get("extra", {}) as Dictionary).keys():
			if id != "":
				at[id] = 1
	var other: Array = [["stone_furnace", "ash"], ["empty_bucket", "half_bucket"], ["empty_bucket", "filled_bucket"], ["copper_strip", "wire_offcut"], ["wooden_shovel", "soil"], ["tree_tap", "latex"], ["cnc_lathe", "misfit_part"]]
	for stage in range(1, Quests.TIERS.size() + 1):
		var grew: bool = true
		while grew:
			grew = false
			for id: String in RecipeDB.RECIPES:
				var r: Dictionary = RecipeDB.RECIPES[id]
				var needs: Array = (r["in"] as Dictionary).keys() + ([r["needs"]] if r.has("needs") else []) \
					+ ([] if r["at"] == RecipeDB.HAND else ["formwork_panel", "carpenter_hammer", "crowbar", "measuring_tape"] if r["at"] == RecipeDB.SITE else [r["at"]])
				if RecipeDB.stage(id) <= stage and at.has_all(needs):
					for item: String in r["out"]:
						if not at.has(item):
							at[item] = stage
							grew = true
			for from: Array in other:
				if at.has(from[0]) and not at.has(from[1]):
					at[from[1]] = stage
					grew = true
	for id: String in ItemDB.ids():
		note("acquisition", id, at.has(id), "cannot be had in survival")
	for id: String in RecipeDB.RECIPES: # the only way to a thing asks for nothing that comes later
		var r: Dictionary = RecipeDB.RECIPES[id]
		if RecipeDB.making(RecipeDB.product(id)).size() > 1:
			continue
		for part: String in r["in"]:
			note("recipe_order", id, int(at.get(part, 99)) <= maxi(RecipeDB.stage(id), int(at.get(RecipeDB.product(id), 99))), "%s comes only in stage %d" % [part, int(at.get(part, 99))])


# ---------------------------------------------------------------- placing, saving, taking away

func _survival() -> void:
	var g: GameSession = GameSession.create_new(42, GameSession.MODE_SURVIVAL)
	_open_all(g)
	_world(g)


## Floor of the class a machine asks for, wide enough for every direction it can face.
func _floor(base: int) -> void:
	for x in range(-6, 7):
		for z in range(-6, 7):
			bm.add_part(["foundation", "concrete_foundation", "reinforced_foundation", "heavy_foundation"][base], Vector2i(x, z), 0, 0, 8.0)


## In five parts that can run at the same time; the last takes what wants a foundation.
func test_every_machine_is_placed_saved_and_taken_away_1() -> void:
	_placed([0], 0)


func test_every_machine_is_placed_saved_and_taken_away_2() -> void:
	_placed([0], 1)


func test_every_machine_is_placed_saved_and_taken_away_3() -> void:
	_placed([0], 2)


func test_every_machine_is_placed_saved_and_taken_away_4() -> void:
	_placed([0], 3)


func test_every_machine_is_placed_saved_and_taken_away_5() -> void:
	_placed([1, 2, 3], -1)


## Each kind in all four directions. `quarter`: only every fourth of them, -1 for all.
func _placed(bases: Array, quarter: int) -> void:
	var ground_only: PackedStringArray = ["waterwheel", "hydro_turbine", "tree_tap", "water_intake"] # tried at their own places
	var nth: int = 0
	for base: int in bases:
		_survival()
		_floor(base)
		for kind: String in BuildingDB.kinds():
			if int(BuildingDB.INFO[kind].get("base", 0)) != base or ground_only.has(kind) or BuildingDB.digs(kind):
				continue
			nth += 1
			if quarter >= 0 and nth % 4 != quarter:
				continue
			var why: String = ""
			for rot in 4:
				s.inventory.slots.fill(null)
				if bm.check_place(kind, Vector2i.ZERO, rot)["ok"]:
					why = "placed without having one"
				s.inventory.add(kind, 1)
				var r: Dictionary = bm.place(kind, Vector2i.ZERO, rot)
				if not r["ok"]:
					why = "turned %d: %s" % [rot, r["reason"]]
					break
				if s.inventory.count(kind) != 0:
					why = "not taken from the bag"
				var cells: Array[Vector2i] = BuildingDB.cells_of(Vector2i.ZERO, s.buildings[Vector2i.ZERO])
				for c: Vector2i in cells:
					if bm.where.machine("crate", c, 0, true)["ok"]:
						why = "something else fits into it at %s" % c
				if not bm.nodes.has(Vector2i.ZERO):
					why = "no model stands there"
				if rot == 1: # the state of a fresh machine survives a save
					var was: String = JSON.stringify(s.buildings[Vector2i.ZERO])
					_reload()
					if not s.buildings.has(Vector2i.ZERO) or s.buildings[Vector2i.ZERO]["kind"] != kind or int(s.buildings[Vector2i.ZERO]["rot"]) != rot:
						why = "changed by saving: %s" % was
						break
				sim.advance(MechSim.TICK * 12)
				var got: Dictionary = bm.remove(Vector2i.ZERO)
				if not got["ok"] or s.inventory.to_dict() != {kind: 1}:
					why = "gives back %s %s" % [got["reason"], s.inventory.to_dict()]
				for c: Vector2i in cells:
					if not bm.where.machine("crate", c, 0, true)["ok"]:
						why = "leaves something at %s: %s" % [c, bm.where.machine("crate", c, 0, true)["reason"]]
				sim.refresh()
				if sim.net.node_of.has(Vector2i.ZERO):
					why = "a ghost stays in the network"
			note("placement", kind, why == "", why)
			note("save_load", kind, not why.contains("saving"), why)


func test_every_part_is_placed_saved_and_taken_away() -> void:
	_survival()
	for x in range(-3, 4):
		for z in range(-3, 4):
			bm.add_part("concrete_foundation", Vector2i(x, z), 0, 0, 8.0)
	for kind: String in BuildingDB.STRUCTURES:
		if Concrete.is_cast(kind):
			continue # test_every_cast_part_can_be_cast
		var slot: String = BuildingDB.STRUCTURES[kind]["slot"]
		var why: String = ""
		for rot in 4:
			var c: Vector2i = Vector2i(8, 8) if slot == "floor" else Vector2i.ZERO
			bm.level = 0
			var help: Array[Vector3i] = []
			if slot in ["beam", "roof"]:
				bm.add_part("post", c, 0, 0, 8.0)
				help.append(BuildParts.key_of("post", c, 0, 0))
			elif slot == "mount":
				bm.add_part("post", c, 0, 0, 8.0)
				bm.add_part("floor", c, 0, 1, 8.0 + BuildParts.STOREY)
				help = [BuildParts.key_of("floor", c, 0, 1), BuildParts.key_of("post", c, 0, 0)]
				bm.level = 1
			s.inventory.slots.fill(null)
			if bm.check_place(kind, c, rot)["ok"]:
				why = "placed without having one"
			s.inventory.add(kind, 1)
			var r: Dictionary = bm.place(kind, c, rot)
			if not r["ok"]:
				why = "turned %d: %s" % [rot, r["reason"]]
			var key: Vector3i = BuildParts.key_of(kind, c, rot, bm.level)
			if r["ok"] and rot == 2:
				var lv: int = bm.level
				_reload()
				bm.level = lv
				if s.structures.get(key, {}).get("kind", "") != kind:
					why = "changed by saving"
			if r["ok"]:
				var got: Dictionary = bm.remove_part(key)
				if not got["ok"] or s.inventory.count(kind) != 1:
					why = "gives back %s %s" % [got.get("reason", ""), s.inventory.to_dict()]
				if s.structures.has(key):
					why = "still there"
			for k: Vector3i in help:
				bm.remove_part(k)
		note("placement", kind, why == "", why)
		note("save_load", kind, why != "changed by saving", why)


func test_every_item_is_kept_by_a_save() -> void:
	var ids: PackedStringArray = ItemDB.ids()
	for from in range(0, ids.size(), Inventory.SIZE):
		var part: PackedStringArray = ids.slice(from, from + Inventory.SIZE)
		var want: Dictionary = {}
		for id: String in part:
			want[id] = 1 if ItemDB.stack_of(id) == 1 else 37
		s = _bag(want)
		check(SaveManager.save_game(s, SAVE)["ok"], "saved")
		var back: Dictionary = SaveManager.load_game(SAVE)
		check(back["ok"], "loaded %s" % back.get("error", ""))
		for id: String in part:
			note("save_load", id, back["ok"] and back["session"].inventory.count(id) == want[id], "not kept in the bag")
	s = GameSession.create_new(42, GameSession.MODE_CREATIVE)


# ---------------------------------------------------------------- tools

func _main() -> void:
	app = Main.new()
	app.save_path = "user://test_audit/world.json"
	tree.root.add_child(app)
	app.new_game(42, GameSession.MODE_SURVIVAL)
	app.finish_loading_blocking()
	app.world.interaction.set_process(false)


## Every tool on every resource, on a machine, on a wall and on finished concrete: the right one is
## faster, the wrong one harms nothing.
func test_every_tool_on_right_and_wrong_targets() -> void:
	_main()
	var w: Node = app.world
	var g: GameSession = app.session
	var i: Interaction = w.interaction
	_open_all(g)
	var cell: Vector2i = Vector2i(2, 3)
	w.build.add_part("concrete_foundation", Vector2i(5, 3), 0, 0, w.build.base_y(Vector2i(5, 3)))
	w.build.add_part("steel_beam", Vector2i(5, 3), 0, 0, w.build.base_y(Vector2i(5, 3)))
	g.inventory.add("crusher", 1)
	check(w.build.place("crusher", cell, 0)["ok"], "a machine to try them on")
	var near_: Dictionary = {} # kind -> id of one resource
	for c: Vector2i in w.chunks.chunks:
		for id: String in w.chunks.get_chunk(c).resources:
			near_[w.chunks.get_chunk(c).resources[id]["kind"]] = id
	check(near_.size() >= 6, "several kinds near the start: %s" % [near_.keys()])
	for tool: String in ItemDB.ITEMS:
		if ItemDB.group(tool) != "tool":
			continue
		var why: String = ""
		g.inventory.slots.fill(null)
		g.inventory.slots[0] = [tool, 1]
		i.select_slot(0)
		if i.held() != tool:
			why = "does not get into the hand"
		for kind: String in near_:
			var res: Dictionary = w.chunks.get_resource(near_[kind])
			if res.is_empty() or int(res.get("remaining", 9)) < 2:
				continue
			i._gather_cd = 0.0
			i.hover = {"type": "resource", "id": near_[kind], "kind": kind}
			i.ground.gather(near_[kind])
			var fits: bool = ItemDB.TOOLS.has(tool) and (ItemDB.TOOLS[tool]["for"] as Array).has(kind)
			if fits:
				note("together", tool, g.inventory.count(ItemDB.RESOURCES[kind]["item"]) > 0, "nothing from %s in the bag" % kind)
			if (i._gather_cd < ItemDB.BARE_HANDS_WAIT) != fits:
				why = "%s with it takes %.2f s" % [kind, i._gather_cd]
			if g.inventory.count(tool) != 1:
				why = "is lost on %s" % kind
			g.depleted.erase(near_[kind])
			if not w.chunks.get_resource(near_[kind]).is_empty():
				w.chunks.get_resource(near_[kind])["remaining"] = ItemDB.RESOURCES[kind]["hits"]
		var before: Array = [JSON.stringify(g.buildings.values()), JSON.stringify(g.structures.values()), g.terrain.size()]
		for target: Dictionary in [{"type": "building", "cell": cell, "kind": "crusher"}, {"type": "part", "part": BuildParts.key_of("steel_beam", Vector2i(5, 3), 0, 0), "kind": "steel_beam"}, {"type": "part", "part": Vector3i(5, 3, 0), "kind": "concrete_foundation"}, {}]:
			i.cancel_build()
			i.hover = target
			i.primary_press()
			i.release_primary()
		app.hud.close_panels()
		i.cancel_build()
		if before != [JSON.stringify(g.buildings.values()), JSON.stringify(g.structures.values()), g.terrain.size()] and not g.sites.is_empty() == false:
			why = "changes a machine or a wall"
		if g.inventory.count(tool) != 1:
			why = "is lost"
		note("functional", tool, why == "", why)


# ---------------------------------------------------------------- tools on a site

## Tools that only matter together with something else: what they change is measured.
func test_tools_of_the_building_site() -> void:
	_main()
	var g: GameSession = app.session
	var i: Interaction = app.world.interaction
	_open_all(g)
	g.mode = GameSession.MODE_SURVIVAL
	var take: Callable = func(ids: Dictionary) -> void:
		g.inventory.slots.fill(null)
		for id: String in ids:
			g.inventory.add(id, ids[id])
		i.select_slot(0)
		i._gather_cd = 0.0
	# pouring: hand, bucket, wheelbarrow
	var cells: Array = [4, 8, 24]
	for n in 3:
		var load_of: String = ["", "construction_bucket", "wheelbarrow"][n]
		var bag: Dictionary = {"wet_concrete": 60}
		if load_of != "":
			bag[load_of] = 1
		take.call(bag)
		eq(i.site._load(), cells[n], "one go with %s" % load_of)
		if load_of != "":
			note("together", load_of, i.site._load() == cells[n], "carries %d" % i.site._load())
	# a large slab only with survey markers
	var made: Array = []
	for bag: Dictionary in [{"measuring_tape": 1}, {"measuring_tape": 1, "survey_marker": 1}]:
		take.call(bag)
		i.site.kind = "concrete_foundation"
		i.site.corner = Vector2i(0, 0)
		i.site._at = Vector2i(5, 5)
		i.site._plan = Concrete.outline(i.build, "concrete_foundation", Vector2i(0, 0), Vector2i(5, 5), 0, 0)
		check(i.site._plan["ok"], "36 cells fit: %s" % i.site._plan["reason"])
		i.hover = {"type": "tape", "cell": Vector2i(5, 5)}
		i.site.click()
		made.append(g.sites.size())
	eq(made, [0, 1], "sites marked without and with markers")
	note("together", "survey_marker", made == [0, 1], "%s sites" % [made])
	g.sites.clear()
	# spirit level, hoe and shovel share one ground
	var gen: WorldGen = i.chunks.gen
	var at: Vector2i = Vector2i(14, 14)
	take.call({"steel_shovel": 1})
	var before: float = gen.cell_height(at)
	check(i.ground.work(at), "the shovel digs")
	note("together", "steel_shovel", absf(before - gen.cell_height(at) - GroundUse.STEP) < 0.01 and g.inventory.count("soil") == 1, "dug %.2f m" % (before - gen.cell_height(at)))
	take.call({"spirit_level": 1})
	i.ground.work(at)
	var aim: float = gen.cell_height(at)
	take.call({"steel_hoe": 1, "spirit_level": 1})
	var far: Vector2i = at + Vector2i(3, 0)
	check(i.ground.work(far), "the hoe levels")
	var flat: bool = true
	for z in range(-2, 3):
		for x in range(-2, 3):
			flat = flat and absf(gen.cell_height(far + Vector2i(x, z)) - aim) < 0.01
	note("together", "steel_hoe", flat, "not 5 x 5 level cells")
	note("together", "spirit_level", flat, "the hoe does not keep to its height")
