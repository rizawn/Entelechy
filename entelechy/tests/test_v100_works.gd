extends "res://tests/plant_case.gd"
## 1.0.0: the whole works of the book. What each does is tried by its own tests (tests/site_all.gd); here is what holds
## for all of them: they can be built, paid for, read back, tried without touching the world, and built in rounds.


func _sites() -> Array:
	return PlanBook.all().keys().filter(func(id: String) -> bool: return PlanBook.of(id)["sort"] == "site")


func _text(id: String) -> String:
	return PlanBook.text(id, PlanBook.values(id, {}))


func test_every_works_is_a_plan() -> void:
	eq(_sites().size(), 40, "BP-211 to BP-250")
	for id: String in _sites():
		var e: Dictionary = PlanBook.of(id)
		var t: SiteText = SiteText.read(_text(id))
		eq(t.faults, [], "%s has no faults" % id)
		var plan: Dictionary = t.plan(e["name"])
		check(not plan.is_empty() and Blueprints.read(plan) == plan, "%s is a plan that can be written and read" % id)
		check(BlueprintBook.FAMILIES.has(e["family"]), "%s: family %s" % [id, e["family"]])
		check(PlanBook.tests(id, PlanBook.values(id, {})).size() >= (2 if id != "BP-211" else 3), "%s has tests" % id)
		var need: Dictionary = Blueprints.cost(plan)
		for k: String in e["with"]:
			check(ItemDB.is_item(k) or BuildingDB.INFO.has(k), "%s: %s exists" % [id, k])
			check(need.has(k) or not BuildingDB.INFO.has(k) or id in ["BP-233"], "%s really holds a %s" % [id, k])
		for k: String in need:
			check(ItemDB.is_item(k), "%s costs %s, which is a thing" % [id, k])


## Built, drawn off again and compared: nothing the text says gets lost on the way into the world.
func test_what_stands_is_what_was_written() -> void:
	for id: String in _sites():
		var text: String = _text(id).get_slice("\ntrial\n", 0)
		var b: SiteBench = SiteBench.new(text)
		eq(b.why, "", "%s is built" % id)
		if b.why == "":
			var plan: Dictionary = b.text.plan("x")
			var back: Dictionary = Blueprints.capture(b.s, Vector2i.ZERO, Vector2i(plan["w"], plan["d"]) - Vector2i.ONE, "x")
			eq(back.get("pieces", []).size(), plan["pieces"].filter(func(p: Dictionary) -> bool: return not p.get("cast", false)).size(), "%s: all pieces stand" % id)
			var want: Dictionary = Blueprints.cost(plan)
			var has: Dictionary = Blueprints.cost(back)
			for k: String in want:
				if not Concrete.is_cast(k) and not k in ["hydraulic_oil", "cutting_fluid", "guided_vehicle", "assembly_tool"]: # what lies inside is never copied
					eq(has.get(k, 0), want[k], "%s: as many %s" % [id, k])
			eq(Blueprints.rest(b.s, plan, Vector2i.ZERO)["pieces"].filter(func(p: Dictionary) -> bool: return not p.get("stands", false) and not p.get("cast", false) or not p.get("links", []).is_empty()).size(), 0, "%s: nothing is left to do" % id)
		b.close()


func test_words_for_mistakes() -> void:
	for row: Array in [["put nothing A 0 0", "nothing"], ["put crate A 0 0\nput crate A 1 0", "A"], ["cable control_wire A \"1\" B \"2\"", "A"], ["put crate A 90 0", "put crate"], ["program A", "A"], ["site X BP-999 0 0", "another works"], ["fill crate 0 0 9999 0", "a field"], ["", "nothing"]]:
		var f: Array = SiteText.read(row[0]).faults
		check(not f.is_empty() and String(f[0][1]).contains(row[1]), "'%s' is refused in words: %s" % [row[0].replace("\n", " / "), f])


## A lake stands still: the wheel of the timber mill cannot be put there, or it does not turn.
func test_a_lake_turns_no_wheel() -> void:
	var r: Dictionary = SiteBench.check(_text("BP-213").replace("ground river", "ground lake"), "LOGS=wood*5 wait=30 SAW.rpm?>1")
	check(not r["ok"], "no plank from a lake: %s" % r["why"])


## Trying a works makes boards, parts and machines for the trial. None of them is a gift to the player.
func test_a_trial_leaves_the_world_alone() -> void:
	var mine: String = Designs.add(s, Plans.fresh("site", "Mine", Plans.FIRST["site"]))
	var before: String = JSON.stringify(s.to_payload())
	for id: String in ["BP-234", "BP-249"]:
		var b: SiteBench = SiteBench.new(_text(id), s)
		eq(b.why, "", "%s is built" % id)
		b.begin("wait=2 save wait=2")
		while not b.work(100000):
			pass
		check(b.said.contains("asks for nothing"), "it went to its end: %s" % b.said)
		b.close()
	eq(JSON.stringify(s.to_payload()), before, "the world is what it was")
	check(is_same(Designs._open.get(mine), s.designs[mine]) and Designs._open.size() == s.designs.size() + 1, "its own designs are known again, and no others")


## 0.9.0 to 0.9.5: a wire at ON of an oil pump or a compressor was never read, and END of a press never came.
func test_pump_compressor_and_press_listen() -> void:
	for id: String in ["BP-246", "BP-247"]:
		var t: Dictionary = PlanBook.tests(id, PlanBook.values(id, {}))[0]
		var r: Dictionary = SiteBench.check(_text(id), t["x"])
		check(r["ok"], "%s, %s: %s" % [id, t["n"], r["why"]])


## 0.6.0 to 0.9.5: a switch tied the other way round wrote volts below zero, and the world could not be read again.
func test_a_switch_the_other_way_round() -> void:
	var c: Vector2i = _put("knife_switch", 0, 0)
	s.buildings[c]["volts"] = -12.0
	_reload()
	eq(s.buildings.get(c, {}).get("volts"), 12.0, "an older world with it is read")


## A works that costs more than the bag holds is built in rounds, each paid, nothing twice.
func test_built_in_rounds() -> void:
	var t: SiteText = SiteText.read(_text("BP-239"))
	var plan: Dictionary = t.plan("Workshop")
	var at: Vector2i = Vector2i(-6, -6)
	s.mode = GameSession.MODE_SURVIVAL
	for n in Quests.TIERS.size():
		for g: Array in Quests.TIERS[n]["goals"]:
			s.goals[Quests.goal_key(n + 1, g[0])] = true
	var r: Dictionary = Blueprints.build_all(bm, plan, at, true)
	check(not r["ok"] and String(r["reason"]).contains("concrete"), "first the concrete: %s" % r["reason"])
	check(s.sites.size() > 0, "it is marked")
	for key: Vector3i in s.sites.keys():
		Concrete.give_up(s, key)
	for p: Dictionary in plan["pieces"]:
		if Concrete.is_cast(p["kind"]):
			bm.add_part(p["kind"], Blueprints.cell_of(p, at), p["rot"], p["level"], bm.base_y(Blueprints.cell_of(p, at)))
	r = Blueprints.build_all(bm, plan, at, true)
	check(not r["ok"] and String(r["reason"]).begins_with("Missing"), "an empty bag builds nothing: %s" % r["reason"])
	var need: Dictionary = Blueprints.cost(plan)
	var kinds: Array = need.keys().filter(func(k: String) -> bool: return not Concrete.is_cast(k))
	kinds.reverse()
	var rounds: int = 0
	var done: bool = false
	while rounds < 40 and not done and not kinds.is_empty():
		rounds += 1
		for k: String in kinds.slice(0, 6):
			eq(s.inventory.add(k, need[k]), need[k], "room for %s" % k)
		kinds = kinds.slice(6)
		r = Blueprints.build_all(bm, plan, at, true)
		done = r["ok"] and r["waits"] == 0
	check(done and rounds > 2, "it stands after %d rounds: %s" % [rounds, r])
	for k: String in need:
		eq(s.inventory.count(k), 0, "every %s was used" % k)
	var back: Dictionary = Blueprints.cost(Blueprints.capture(s, at, at + Vector2i(plan["w"], plan["d"]) - Vector2i.ONE, "x"))
	for k: String in need:
		eq(back.get(k, 0), need[k], "%s stands once" % k)
	check(not Blueprints.build_all(bm, plan, at, true)["ok"], "there is nothing more to build")


## The ground where a world begins, and a river of it, take every works of the book.
func test_real_ground_takes_them() -> void:
	for id: String in _sites():
		var t: SiteText = SiteText.read(_text(id))
		if t.ground == "flat":
			var plan: Dictionary = t.plan("x")
			var r: Dictionary = Blueprints.trial(bm, plan, -Vector2i(plan["w"], plan["d"]) / 2)
			check(r["ok"] or not t.patches.is_empty() and String(r["reason"]).contains("Nothing to drill"), "%s stands on the plain: %s" % [id, r["reason"]])
	var x: int = 0
	while cm.gen.river_distance(x, 0) > 0.0:
		x += 1
	cm.load_all_around(Vector3(x, 0, 0))
	for c: Vector2i in cm.chunks:
		cm.get_chunk(c).resources.clear()
	for id: String in ["BP-213", "BP-216", "BP-227", "BP-236", "BP-245"]:
		var plan: Dictionary = SiteText.read(_text(id)).plan("x")
		var found: bool = false
		for turn in 4:
			for at_z in range(-12, 21, 4):
				for at_x in range(x - 14, x + 24):
					found = found or Blueprints.trial(bm, plan, Vector2i(at_x, at_z))["ok"]
			plan = Blueprints.turned(plan)
		check(found, "%s stands at the river" % id)


## The page of the book: a trial goes on frame by frame, then a revision can be closed and the works be built.
func test_the_page_tries_and_builds() -> void:
	var page: PlansPage = PlansPage.new(s)
	tree.root.add_child(page)
	page.open("BP-212")
	page.examine()
	check(page._bench != null, "the trial began")
	for _i in 4000:
		if page._bench == null:
			break
		page._process(0.016)
	check(page._found.get("ok", false), "all its tests passed: %s" % page._found)
	page.copy()
	check(not page.official() and s.designs.has(page.chosen), "a copy of one's own")
	page.freeze()
	for _i in 4000:
		if page._bench == null:
			break
		page._process(0.016)
	eq((s.designs[page.chosen]["revs"] as Array).size(), 1, "a revision is closed once it passed")
	eq(s.stats.get("verified:BP-212", 0), 1, "and proves the works it came from")
	page.open("BP-249")
	var lack: Array = SiteText.read(page.text()).undone(s)
	check(not lack.is_empty(), "the machine it builds is not in the library yet")
	page.take_designs(lack)
	page.free()
	var plan: Dictionary = {}
	page = PlansPage.new(s)
	tree.root.add_child(page)
	page.placed.connect(func(p: Dictionary) -> void: plan.merge(p))
	page.open("BP-211")
	for b: Node in page.find_children("*", "Button", true, false):
		if (b as Button).text == "Build it":
			(b as Button).pressed.emit()
	eq(plan.get("name", ""), "Primitive workshop module", "it goes into the hand")
	page.free()


## Early works are there early, later ones when their machines are.
func test_unlocked_with_its_machines() -> void:
	var young: GameSession = GameSession.create_new(5, GameSession.MODE_SURVIVAL)
	check(not PlanBook.unlocked(young, "BP-250"), "no campus on the first day")
	check(not PlanBook.unlocked(young, "BP-224"), "no power station either")
	check(PlanBook.unlocked(s, "BP-250"), "a creative world has them all")
	Designs.open(s)


## Many wires between few parts need room between the parts, and the largest board there is can be laid too.
func test_crowded_boards_find_a_way() -> void:
	var pcb: Dictionary = SheetFlat.to_pcb(SheetFlat.of(Modules.sheet_of("BP-064", 0, BlueprintBook.values("BP-064", {}))))
	check(Pcb.make_all(pcb), "BP-064 finds a board")
	eq(Pcb.check(pcb).size(), 0, "and the board is right")
	pcb["stuff"] = "strong"
	pcb["w"] = 200
	pcb["h"] = 140
	pcb["place"] = (pcb["parts"] as Array).map(func(_p: Dictionary) -> Array: return [])
	pcb["tracks"] = []
	pcb["vias"] = []
	check(Pcb.arrange(pcb, 4) and Pcb.route(pcb) == 0, "the largest reinforced board can be laid")
