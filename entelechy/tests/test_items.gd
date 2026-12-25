extends TestCase
## Slots, stacks, transfers, crafting grids and the migration of older inventories.

var hud_root: Main = null


func after_each() -> void:
	if hud_root != null:
		hud_root.quit_to_menu()
		hud_root.free()
		hud_root = null
	SaveManager.delete_all("user://test_items/world.json")


func _inv(slots: Dictionary) -> Inventory:
	var inv: Inventory = Inventory.new()
	for i: int in slots:
		inv.slots[i] = (slots[i] as Array).duplicate()
	return inv


func test_moving_merging_splitting_and_swapping() -> void:
	var inv: Inventory = _inv({0: ["wood", 30], 9: ["wood", 190], 10: ["stone", 5]})
	eq(inv.move(0, 9, 30), 10, "a stack takes only what it has room for")
	eq([inv.count_at(0), inv.count_at(9)], [20, 200], "the rest stays")
	eq(inv.move(0, 11, 8), 8, "split into an empty slot")
	eq(inv.move(0, 10, 5), 0, "part of a pile cannot swap")
	eq(inv.move(0, 10, 12), 12, "a whole pile swaps")
	eq([inv.id_at(0), inv.id_at(10)], ["stone", "wood"], "places changed")
	eq(inv.count("wood"), 220, "no wood lost")
	inv.quick_move(0)
	eq(inv.id_at(0), "", "shift-click leaves the hotbar")
	eq(inv.count("stone"), 5, "and keeps the stone")
	inv.sort_main()
	eq(inv.to_dict(), {"wood": 220, "stone": 5}, "sorting only moves")


func test_random_moves_never_create_or_lose_items() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var inv: Inventory = Inventory.new()
	for id: String in ["wood", "stone", "ore", "crank", "stone_axe", "peg"]:
		inv.add(id, 150 if id != "stone_axe" else 3)
	var all: Dictionary = inv.to_dict()
	for _i in 4000:
		var from: int = rng.randi() % Inventory.SIZE
		if rng.randi() % 5 == 0:
			inv.quick_move(from)
		else:
			inv.move(from, rng.randi() % Inventory.SIZE, rng.randi_range(1, 220))
	var now: Dictionary = inv.to_dict()
	for id: String in all:
		eq(now.get(id), all[id], "%s conserved" % id)
	for s: Variant in inv.slots:
		check(s == null or (int(s[1]) > 0 and int(s[1]) <= ItemDB.stack_of(s[0])), "valid slot %s" % [s])


func test_ten_slot_worlds_become_nine_slot_worlds() -> void:
	var s: GameSession = GameSession.create_new(5, GameSession.MODE_SURVIVAL)
	var ten: Array = ["crank", "shaft", "gears", "load", "crusher", "sawmill", "crate", "hopper", "chute", "conveyor"]
	var p: Dictionary = s.to_payload()
	p.erase("slots")
	var have: Dictionary = {"wood": 950, "ore": 12}
	for id: String in ten:
		have[id] = 2
	p["inventory"] = have
	p["hotbar"] = ten
	var l: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(p)))
	if not check(l["ok"], "loads: %s" % l["error"]):
		return
	var t: GameSession = l["session"]
	eq(t.inventory.to_dict(), have, "everything is still there, the tenth item and the oversized pile too")
	for i in 9:
		eq(t.quick_id(i), ten[i], "slot %d" % (i + 1))
	check(t.inventory.slots.find(["conveyor", 2]) >= 9, "the tenth moved into the main slots")
	p["mode"] = GameSession.MODE_CREATIVE
	t = GameSession.from_payload(JSON.parse_string(JSON.stringify(p)))["session"]
	eq(Array(t.hotbar), ten.slice(0, 9), "creative keeps the first nine")


func test_every_recipe_can_be_laid_out_and_found_again() -> void:
	for id: String in RecipeDB.RECIPES:
		var r: Dictionary = RecipeDB.RECIPES[id]
		if r["at"] == RecipeDB.SITE:
			check(EraTwo.STRUCTURES[id].has("volume") or not (r["in"] as Dictionary).is_empty(), "%s takes concrete" % id)
			continue
		check(r["at"] == RecipeDB.HAND or BuildingDB.is_kind(r["at"]), "%s has a station" % id)
		if not RecipeDB.by_hand(id):
			check(float(r.get("load", r.get("heat", r.get("kn", 0.0)))) > 0.0 or r.has("job") or BuildingDB.INFO[r["at"]].get("by_robot", false), "%s takes torque, heat, the force of a press, a job or a robot" % id)
			continue
		var width: int = 2 if r["at"] == RecipeDB.HAND else 3
		check(Crafting.match_grid(Crafting.layout(id, width), width, RecipeDB.BENCHES if width == 3 else []).has(id), "%s matches its own layout" % id)
		if r.has("grid"):
			var count: Dictionary = {}
			for row: Array in Crafting.pattern(id):
				for item: String in row:
					if item != "":
						count[item] = int(count.get(item, 0)) + 1
			eq(count, r["in"], "%s: the pattern shows what it costs" % id)


func test_shaped_recipes_need_their_shape() -> void:
	var g: PackedStringArray = ["", "", "", "", "stone", "", "", "branch", ""]
	check(Crafting.match_grid(g, 3, RecipeDB.BENCHES).has("sickle"), "a sickle anywhere in the grid")
	g = ["", "", "", "", "branch", "", "", "stone", ""]
	check(not Crafting.match_grid(g, 3, RecipeDB.BENCHES).has("sickle"), "not upside down")
	check(not Crafting.match_grid(["planks", "", "", ""], 2, []).has("gear_blank"), "bench recipes need the bench")


## Starts with nothing, uses only recipes, and reaches everything.
func test_everything_can_be_made_from_the_wild() -> void:
	var known: Dictionary = {}
	for res: String in ItemDB.RESOURCES:
		known[ItemDB.RESOURCES[res]["item"]] = true
		for id: String in ItemDB.RESOURCES[res].get("extra", {}):
			known[id] = true
	known.erase("")
	for stage in range(1, Quests.TIERS.size() + 1):
		var grew: bool = true
		while grew:
			grew = false
			for id: String in RecipeDB.RECIPES:
				var r: Dictionary = RecipeDB.RECIPES[id]
				if RecipeDB.stage(id) > stage or (not known.has(r["at"]) and not r["at"] in [RecipeDB.HAND, RecipeDB.SITE]) or (r["at"] == RecipeDB.SITE and not known.has_all(["formwork_panel", "carpenter_hammer", "wet_concrete"])) or (r.has("needs") and not known.has(r["needs"])):
					continue
				if known.has_all((r["in"] as Dictionary).keys()):
					for item: String in r["out"]:
						grew = grew or not known.has(item)
						known[item] = true
			if known.has_all(["tree_tap", "collection_cup"]) and not known.has("latex"):
				known["latex"] = true # drips from a tapped tree
				grew = true
			for from: Array in [["stone_furnace", "ash"], ["empty_bucket", "half_bucket"], ["empty_bucket", "filled_bucket"], ["copper_strip", "wire_offcut"], ["wooden_shovel", "soil"], ["cnc_lathe", "misfit_part"]]:
				if known.has(from[0]): # left over, filled at the water, cut off at the bench
					known[from[1]] = true
		for kind: String in Quests.TIERS[stage - 1]["unlocks"]:
			check(known.has(kind), "%s can be built in stage %d" % [kind, stage])
	for id: String in ItemDB.ids():
		check(known.has(id), "%s can be made" % id)


## Everything has a least price in things that were gathered, each recipe charged in full to every single thing it
## makes. If some way round gave more than it took, prices would fall for ever.
func test_no_way_round_the_recipes_makes_goods() -> void:
	var price: Dictionary = {}
	for id: String in RecipeDB.RECIPES:
		if (RecipeDB.RECIPES[id]["in"] as Dictionary).is_empty(): # drills: they take time and tools
			for o: String in RecipeDB.RECIPES[id]["out"]:
				price[o] = 1.0
	for res: String in ItemDB.RESOURCES:
		for o: String in [ItemDB.RESOURCES[res]["item"]] + (ItemDB.RESOURCES[res].get("extra", {}) as Dictionary).keys():
			price[o] = 1.0
	for o: String in ["latex", "ash", "half_bucket", "filled_bucket", "wire_offcut", "soil"]:
		price[o] = 1.0
	var rounds: int = 0
	var fell: bool = true
	while fell and rounds < 100:
		fell = false
		rounds += 1
		for id: String in RecipeDB.RECIPES:
			var r: Dictionary = RecipeDB.RECIPES[id]
			if (r["in"] as Dictionary).is_empty() or not price.has_all((r["in"] as Dictionary).keys()):
				continue
			var cost: float = 0.0
			for i: String in r["in"]:
				cost += float(price[i]) * int(r["in"][i])
			for o: String in r["out"]:
				if cost / int(r["out"][o]) < float(price.get(o, INF)) * 0.999999 and int(r["in"].get(o, 0)) < int(r["out"][o]):
					price[o] = cost / int(r["out"][o])
					fell = true
	check(rounds < 100, "prices come to rest, after %d rounds" % rounds)
	check(price.values().all(func(x: float) -> bool: return x > 0.0), "and nothing is free")


func test_crafting_is_all_or_nothing() -> void:
	var s: GameSession = GameSession.create_new(1, GameSession.MODE_SURVIVAL)
	Quests.grant_legacy(s)
	s.inventory.add("planks", 1)
	check(String(Crafting.craft(s, "gear_blank", [])["reason"]).contains("workbench"), "bench needed")
	check(String(Crafting.craft(s, "gear_blank")["reason"]).contains("Missing"), "one plank is not enough")
	eq(s.inventory.count("planks"), 1, "nothing taken")
	check(String(Crafting.craft(s, "planks_by_hand")["reason"]).contains("saw"), "a tool is needed")
	for i in Inventory.SIZE:
		s.inventory.slots[i] = ["stone_axe", 1]
	s.inventory.slots[3] = ["branch", 5]
	var before: Array = s.inventory.slots.duplicate(true)
	check(String(Crafting.craft(s, "peg")["reason"]).contains("room"), "no room for pegs")
	eq(s.inventory.slots, before, "and the branches are still there")


func _app(mode: String) -> InventoryPanel:
	hud_root = Main.new()
	hud_root.save_path = "user://test_items/world.json"
	tree.root.add_child(hud_root)
	hud_root.new_game(3, mode)
	hud_root.finish_loading_blocking()
	hud_root.hud.toggle_crafting()
	return hud_root.hud.inventory_panel()


func test_panel_transfers_keep_every_item() -> void:
	var p: InventoryPanel = _app(GameSession.MODE_SURVIVAL)
	var s: GameSession = hud_root.session
	s.inventory.slots[9] = ["ore", 120]
	s.inventory.slots[10] = ["wood", 70]
	s.buildings[Vector2i(0, 0)] = {"kind": "crate_small", "rot": 0}
	s.buildings[Vector2i(1, 0)] = {"kind": "crusher", "rot": 0}
	p.crate = Vector2i(0, 0)
	p.machine = Vector2i(1, 0)
	eq(p.transfer(["inv", 9], ["box", ""], 120), 60, "a small crate takes 60")
	eq(p.transfer(["inv", 10], ["box", ""], 5), 0, "then nothing more")
	eq(p.transfer(["box", "ore"], ["inv", 10], 5), 0, "not onto another item")
	eq(p.transfer(["box", "ore"], ["inv", 12], 25), 25, "out again")
	eq(p.transfer(["inv", 10], ["in", "wood"], 5), 0, "a crusher takes no wood")
	eq(p.transfer(["inv", 12], ["in", "ore"], 25), 25, "but ore")
	s.crusher_entry(Vector2i(1, 0))["out"] = {"crushed_ore": 7}
	eq(p.transfer(["out", "crushed_ore"], ["inv", 0], 99), 7, "take the output")
	eq(s.inventory.count("ore") + int(Logistics.contents(s, Vector2i(0, 0))["ore"]) + int(Logistics.contents(s, Vector2i(1, 0))["ore"]), 120, "120 ore in three places")
	# A pile under the cursor is never taken out, so closing the panel cannot lose it.
	p.carry = {"from": ["inv", 9], "id": "ore", "n": 60}
	hud_root.hud.close_panels()
	eq(p.carry, {}, "closing drops the pile")
	eq(s.inventory.count_at(9), 60, "which is still in its slot")


func test_grid_lays_out_and_crafts() -> void:
	var p: InventoryPanel = _app(GameSession.MODE_SURVIVAL)
	var s: GameSession = hud_root.session
	s.inventory.add("stone", 3)
	s.inventory.add("branch", 2)
	var page: InventoryTab = p.pages["Inventory"]
	page.lay_out("sickle")
	check(page.matches().has("sickle"), "the book lays it out")
	eq(s.inventory.count("stone"), 3, "laying out takes nothing")
	p.craft_requested.emit("sickle", 1)
	eq([s.inventory.count("sickle"), s.inventory.count("stone"), s.inventory.count("branch")], [1, 2, 1], "crafted once")


func test_recipe_pictures_scroll_without_the_description() -> void:
	var p: InventoryPanel = _app(GameSession.MODE_SURVIVAL)
	p.show_recipes_of("copper_plate")
	await frames(4)
	var book: RecipesTab = p.pages["Recipes"]
	var pictures: ScrollContainer = book._list.get_parent()
	var name_at: float = book._page.global_position.y
	pictures.scroll_vertical = 200
	await frames(2)
	eq(pictures.scroll_vertical, 200, "the pictures scroll")
	eq(book._page.global_position.y, name_at, "the description stays")
	eq(p._scroll.scroll_vertical, 0, "and so does the panel")
	check(not p._scroll.get_v_scroll_bar().visible, "no third scroll bar")
	pictures.scroll_vertical = 99999
	await frames(2)
	var last: Control = book._list.get_child(-1)
	check(pictures.get_global_rect().encloses(last.get_global_rect()), "the last picture can be reached")


func test_every_item_shows_all_its_recipes() -> void:
	var p: InventoryPanel = _app(GameSession.MODE_SURVIVAL)
	var book: RecipesTab = p.pages["Recipes"]
	for id: String in ItemDB.ids():
		p.show_recipes_of(id)
		eq(book._page.find_children("*", "PanelContainer", false, false).size(), RecipeDB.making(id).size(), "recipes on the page of %s" % id)
	for id: String in (p.pages["Planner"] as PlannerTab)._ids:
		check(not FactoryStats.plan(id, 6.0, 60.0).is_empty(), "%s can be planned" % id)
