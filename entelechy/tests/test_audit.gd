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
	var other: Array = [["stone_furnace", "ash"], ["empty_bucket", "half_bucket"], ["empty_bucket", "filled_bucket"], ["copper_strip", "wire_offcut"], ["wooden_shovel", "soil"], ["tree_tap", "latex"]]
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
	for x in range(-4, 5):
		for z in range(-4, 5):
			bm.add_part(["foundation", "concrete_foundation", "reinforced_foundation", "heavy_foundation"][base], Vector2i(x, z), 0, 0, 8.0)


func test_every_machine_is_placed_saved_and_taken_away_in_four_directions() -> void:
	var ground_only: PackedStringArray = ["waterwheel", "tree_tap", "water_intake"] # tried at their own places
	for base in 4:
		_survival()
		_floor(base)
		for kind: String in BuildingDB.kinds():
			if int(BuildingDB.INFO[kind].get("base", 0)) != base or ground_only.has(kind) or BuildingDB.digs(kind):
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


# ---------------------------------------------------------------- drills

## Each drill on each deposit it can dig: the right goods come up.
func test_every_drill_on_every_deposit() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE), false)
	var places: Dictionary = {} # vein -> [position, id]
	for z in range(-5, 6):
		for x in range(-5, 6):
			for r: Dictionary in cm.gen.chunk_resources(Vector2i(x, z)):
				(places.get_or_add(r["kind"], []) as Array).append([r["pos"], r["id"]])
	for id: String in RecipeDB.RECIPES:
		var r: Dictionary = RecipeDB.RECIPES[id]
		if not r.has("vein"):
			continue
		var c: Variant = null
		for p: Array in places.get(r["vein"], []):
			cm.load_all_around(p[0])
			if r["vein"] in ["rock", "ore"]: # stands where one was cleared
				s.depleted[p[1]] = 0
				cm.get_chunk(WorldGen.chunk_of(p[0])).resources.erase(p[1])
			for rot in 4:
				if c == null and bm.check_place(r["at"], Vector2i(floori(p[0].x), floori(p[0].z)), rot)["ok"]:
					c = _put(r["at"], floori(p[0].x), floori(p[0].z), rot)
			if c != null:
				break
		if c == null:
			note("recipe", id, false, "no place for a %s on %s" % [r["at"], r["vein"]])
			continue
		var e: Dictionary = s.crusher_entry(c)
		for _i in 6000:
			if BuildingDB.INFO[r["at"]].has("watts"):
				s.buildings[c]["steam"] = PlantSim.capacity(s.buildings[c], "steam")
				sim.advance(MechSim.TICK)
			else:
				Processing.step(s, e, 90.0, 1, sim._dig.bind(c) if s.buildings[c].has("vein") else Callable())
			if int(e["out"].get(RecipeDB.product(id), 0)) >= 2 * int(r["out"][RecipeDB.product(id)]):
				break
		var made: int = int(e["out"].get(RecipeDB.product(id), 0))
		note("recipe", id, e["recipe"] == id and made > 0 and made % int(r["out"][RecipeDB.product(id)]) == 0, "%s gave %s" % [e["recipe"], e["out"]])
		note("functional", r["at"], made > 0, "digs nothing on %s" % r["vein"])
		s.crushers.erase(c)
		bm.remove(c)
