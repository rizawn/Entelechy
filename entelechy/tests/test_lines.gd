extends "res://tests/plant_case.gd"
## Laying a line by dragging: its way, its bend, what it costs, and a better belt over an old one.


func _kinds(p: Dictionary) -> Array:
	return (p["pieces"] as Array).map(func(x: Dictionary) -> Array: return [x["kind"], x["x"], x["z"], x["rot"]])


func test_the_way_of_a_line() -> void:
	eq(_kinds(LineUse.plan("conveyor", Vector2i(5, 5), Vector2i(5, 5), 3, false, 0)), [["conveyor", 0, 0, 3]], "one piece keeps its turn")
	var p: Dictionary = LineUse.plan("fast_conveyor", Vector2i(2, 1), Vector2i(0, 0), 0, false, 0)
	eq(_kinds(p), [["fast_conveyor", 2, 1, 2], ["fast_conveyor", 1, 1, 2], ["fast_corner", 0, 1, 3], ["fast_conveyor", 0, 0, 3]], "west, then north")
	eq(p["at"], Vector2i.ZERO, "its corner")
	eq(_kinds(LineUse.plan("fast_conveyor", Vector2i(2, 1), Vector2i(0, 0), 0, true, 0)), [["fast_conveyor", 2, 1, 3], ["fast_corner", 2, 0, 2], ["fast_conveyor", 1, 0, 2], ["fast_conveyor", 0, 0, 2]], "north first")
	eq(_kinds(LineUse.plan("shaft", Vector2i(0, 0), Vector2i(1, 2), 0, false, 0)), [["shaft", 0, 0, 1], ["shaft", 0, 1, 1], ["shaft", 0, 2, 1]], "a shaft goes straight")
	eq((LineUse.plan("conveyor", Vector2i.ZERO, Vector2i(500, 0), 0, false, 0)["pieces"] as Array).size(), LineUse.LONGEST / 2, "no longer than that")
	for kind: String in LineUse.CORNERS:
		check(BuildingDB.INFO.has(kind) and (LineUse.CORNERS[kind] == "" or BuildingDB.INFO.has(LineUse.CORNERS[kind])), "%s is there" % kind)


## Drag from one place to another: things run around the bend, the bag pays, and what is missing is left out at the end.
func test_a_dragged_line_works_and_is_paid() -> void:
	_put("crate", 6, 4, 1)
	var p: Dictionary = LineUse.plan("conveyor", Vector2i(0, 0), Vector2i(6, 3), 0, false, 0)
	eq(Blueprints.cost(p), {"conveyor": 9, "conveyor_corner": 1}, "what it takes is told before")
	for k in Inventory.SIZE:
		s.inventory.slots[k] = null
	s.inventory.add("conveyor", 8)
	s.inventory.add("conveyor_corner", 1)
	s.mode = GameSession.MODE_SURVIVAL
	for t in Quests.TIERS.size():
		for g: Array in Quests.TIERS[t]["goals"]:
			s.goals[Quests.goal_key(t + 1, g[0])] = true
	eq(Blueprints.missing(s, p), {"conveyor": 1}, "and what the bag has not got")
	var r: Dictionary = Blueprints.build_all(bm, p, p["at"], true)
	check(r["ok"], r["reason"])
	eq([(r["built"] as Array).size(), r["waits"]], [9, 1], "nine stand")
	eq(s.inventory.count("conveyor") + s.inventory.count("conveyor_corner"), 0, "all paid")
	check(not s.buildings.has(Vector2i(6, 3)), "the end is missing")
	s.inventory.add("conveyor", 1)
	r = Blueprints.build_all(bm, p, p["at"], true)
	eq([(r["built"] as Array).size(), r["waits"]], [1, 0], "drawn again it is completed")
	sim.logistics.refresh()
	check(sim.logistics.give(Vector2i.ZERO, "stone", Vector2i(-1, 0)), "on it goes")
	for _i in 200:
		sim.logistics.step(func(_c: Vector2i) -> float: return 60.0)
	eq(int(s.buildings[Vector2i(6, 4)]["items"].get("stone", 0)), 1, "around the bend into the crate")


func test_a_better_belt_dragged_over_an_old_one() -> void:
	for x in 4:
		_put("conveyor", x, 0)
	sim.logistics.refresh()
	check(sim.logistics.give(Vector2i.ZERO, "stone", Vector2i(-1, 0)), "loaded")
	var p: Dictionary = LineUse.plan("fast_conveyor", Vector2i.ZERO, Vector2i(3, 0), 0, false, 0)
	var was: Dictionary = s.buildings.duplicate(true)
	check(Blueprints.trial(bm, p, p["at"])["ok"], "it may")
	eq(s.buildings, was, "looking changes nothing")
	check(Blueprints.build_all(bm, p, p["at"], true)["ok"], "laid")
	eq(s.buildings[Vector2i.ZERO]["kind"], "fast_conveyor", "the better one stands")
	eq(Logistics.items_of(s.buildings[Vector2i.ZERO]).size(), 1, "with its load")


func test_what_a_belt_would_be_joined_to() -> void:
	_put("crate", 2, 0)
	_put("shaft", 2, 3, 1)
	_put("conveyor", 0, 0)
	eq(sim.logistics.joins(Vector2i(1, 0), "conveyor", 0), [true, "leads into the storage crate, takes from the conveyor"], "between both")
	eq(sim.logistics.joins(Vector2i(1, 3), "conveyor", 0)[0], false, "a shaft takes nothing")
	eq(sim.logistics.joins(Vector2i(-1, 0), "conveyor", 2), [false, "nothing ahead yet"], "nor bare ground")
	eq(sim.logistics.joins(Vector2i(1, 0), "conveyor", 2)[0], false, "nor a belt that comes towards it")


## The button goes down, the pointer moves, the button goes up: in the game itself.
func test_dragging_in_the_game() -> void:
	var app: Main = Main.new()
	app.save_path = SAVE
	tree.root.add_child(app)
	app.new_game(42, GameSession.MODE_CREATIVE)
	app.finish_loading_blocking()
	var i: Interaction = app.world.interaction
	i.set_process(false)
	for c: Vector2i in app.world.chunks.chunks:
		app.world.chunks.get_chunk(c).resources.clear()
	check(i.take_in_hand("conveyor"), "in the hand")
	i._target_cell = Vector2i(2, 2)
	i._has_target = true
	i._place_ok = true
	check(i.line.begin(), "a line begins")
	i._target_cell = Vector2i(6, 4)
	i.line.pick()
	check(i.prompt.contains("Let go to place 7") and i.prompt.contains("6 conveyor") and i.prompt.contains("bend"), "told before: %s" % i.prompt)
	eq(app.session.buildings.size(), 0, "nothing stands yet")
	i.rotate_build()
	i.line.pick()
	i.line.end()
	eq(app.session.buildings.size(), 7, "seven stand")
	eq(app.session.buildings[Vector2i(2, 4)]["kind"], "conveyor_corner", "bent the other way")
	i.line.begin()
	check(i.cancel_build(), "Esc lets go of a line")
	i.line.end()
	eq(app.session.buildings.size(), 7, "and nothing is built")
	i._target_cell = Vector2i(9, 9)
	i.line.begin()
	i.line.end()
	eq(app.session.buildings.size(), 8, "a click places one")
	i.hand.undo_build()
	eq(app.session.buildings.size(), 7, "taken back")
	app.free()
