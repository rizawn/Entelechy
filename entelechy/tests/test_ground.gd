extends "res://tests/era5_case.gd"
## Room for a works: charges and excavators take the ground down to a level and never below it, nothing built and no
## shore is touched, every cubic metre is counted, and all of it is there again after loading.


## The steepest piece of dry ground near the start, `side` cells wide.
func _hill(side: int) -> Vector2i:
	var best: Vector2i = Vector2i.ZERO
	var most: float = 0.0
	for z in range(-120, 121, 8):
		for x in range(-120, 121, 8):
			var low: float = INF
			var high: float = -INF
			for k in 9:
				var h: float = cm.gen.height(x + side * (k % 3) / 2, z + side * (k / 3) / 2)
				low = minf(low, h)
				high = maxf(high, h)
			if low > cm.gen.water_level() + 1.0 and high - low > most and high - low < 5.5:
				most = high - low
				best = Vector2i(x, z)
	cm.load_all_around(Vector3(best.x, 0, best.y))
	return best


func _sum(lo: Vector2i, hi: Vector2i) -> float:
	var n: float = 0.0
	for z in range(lo.y, hi.y + 2):
		for x in range(lo.x, hi.x + 2):
			n += cm.gen.height(x, z)
	return n


## Every field of ore around here, with what has been taken from each layer.
func _fields() -> Array:
	var out: Array = []
	for z in range(-6, 7):
		for x in range(-6, 7):
			out.append_array(Fields.of(cm.gen, Vector2i(x, z)))
	return out + s.depleted.keys().filter(Fields.is_id)


func test_a_charge_levels_and_a_second_one_finds_nothing() -> void:
	var lo: Vector2i = _hill(8)
	var hi: Vector2i = lo + Vector2i(7, 7)
	var y: float = INF
	for z in 9:
		for x in 9:
			y = minf(y, cm.gen.height(lo.x + x, lo.y + z))
	var w: Dictionary = Earthworks.survey(bm, lo, hi, y, Earthworks.CHARGE_DEEP)
	check(float(w["volume"]) > 20.0, "a slope: %.1f m3" % w["volume"])
	eq(LevelUse.why(w), "", "there is something to do")
	var before: float = _sum(lo, hi)
	var ore: Array = _fields()
	var got: float = Earthworks.cut(bm, w, INF)
	check(not ore.is_empty() and _fields() == ore, "the ore below stays as it was: %d fields" % ore.size())
	near(before - _sum(lo, hi), got, 0.05, "what is counted is what is gone")
	near(got, w["volume"], 0.05, "and all of what was measured")
	for z in 9:
		for x in 9:
			near(cm.gen.height(lo.x + x, lo.y + z), y, 0.006, "level at %d,%d" % [x, z])
	var again: Dictionary = Earthworks.survey(bm, lo, hi, y, Earthworks.CHARGE_DEEP)
	check(LevelUse.why(again).begins_with("Nothing here stands above"), "a second charge has nothing to do: %s" % LevelUse.why(again))
	near(Earthworks.cut(bm, again, INF), 0.0, 0.0, "and takes nothing")
	for z in 8:
		for x in 8:
			check(not cm.blocks_cell(lo + Vector2i(x, z)) or x in [0, 7] or z in [0, 7], "nothing grows at %d,%d any more" % [x, z])
	eq(bm.check_place("crate", lo + Vector2i(3, 3), 0)["reason"], "", "one can build there at once")
	var floor_: Dictionary = Concrete.outline(bm, "concrete_foundation", lo + Vector2i(1, 1), lo + Vector2i(6, 6), 0, 0)
	check(floor_["ok"], "and pour a floor: %s" % floor_["reason"])
	# the picture, the walker and the file say the same
	var c: Chunk = cm.get_chunk(WorldGen.chunk_of(Vector3(lo.x + 3, 0, lo.y + 3)))
	var o: Vector2i = lo + Vector2i(3, 3) - c.coord * WorldGen.CHUNK_SIZE
	near((c.terrain[Mesh.ARRAY_VERTEX] as PackedVector3Array)[o.y * WorldGen.VERTS + o.x].y, y, 0.006, "the mesh")
	_reload()
	near(cm.gen.height(lo.x + 3.5, lo.y + 3.5), y, 0.006, "after loading")
	cm.load_all_around(Vector3(lo.x + 2000, 0, lo.y))
	cm.load_all_around(Vector3(lo.x, 0, lo.y))
	c = cm.get_chunk(WorldGen.chunk_of(Vector3(lo.x + 3, 0, lo.y + 3)))
	near((c.terrain[Mesh.ARRAY_VERTEX] as PackedVector3Array)[o.y * WorldGen.VERTS + o.x].y, y, 0.006, "and after a long way there and back")


func test_what_is_built_and_the_shore_stay() -> void:
	var y: float = cm.gen.height(0, 0)
	_put("crate", 0, 0)
	var w: Dictionary = Earthworks.survey(bm, Vector2i(-3, -3), Vector2i(3, 3), y - 2.0, 6.0)
	for v: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		check(not w["cut"].has(v), "the ground below the crate is not touched: %s" % v)
	eq(w["kept"], 4, "and that is told")
	Earthworks.cut(bm, w, INF)
	near(bm.base_y(Vector2i(0, 0)), y, 0.13, "it stands where it stood")
	var deep: Dictionary = Earthworks.survey(bm, Vector2i(-6, 3), Vector2i(-4, 5), cm.gen.water_level() - 3.0, 60.0)
	check(deep["cut"].is_empty() and int(deep["wet"]) > 0, "nobody digs below the water")
	check(LevelUse.why(deep).contains("water"), LevelUse.why(deep))
	var far: Dictionary = Earthworks.survey(bm, Vector2i(-6, 3), Vector2i(-4, 5), y - 20.0, 6.0)
	check(int(far["deep"]) + int(far["wet"]) > 0, "nor deeper than the charge can")
	for v: Vector2i in far["cut"]:
		check(float(far["cut"][v]) >= cm.gen.raw(v.x, v.y) - 6.001, "six metres and no more")


## Every excavator on the same slope: level afterwards, stopped, and the soil is as much as the ground lost.
func test_excavators_level_and_stop() -> void:
	for kind: String in ["steam_excavator", "electric_excavator", "grading_rig", "earthmover"]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		var side: int = BuildingDB.INFO[kind]["levels"][0]
		var lo: Vector2i = _hill(mini(side, 15))
		var at: Vector2i = lo + Vector2i(side + 1, side / 2)
		_flat(at)
		eq(bm.place(kind, at, 0)["reason"], "", "%s stands" % kind)
		sim.refresh()
		var sq: Array = Earthworks.square(at, s.buildings[at])
		eq(sq[1] - sq[0] + Vector2i.ONE, Vector2i(side, side), "%s: %d cells a side" % [kind, side])
		check(not Rect2i(sq[0], sq[1] - sq[0] + Vector2i.ONE).has_point(at), "not below itself")
		var w: Dictionary = sim.ground_of(at)
		var todo: float = w["volume"]
		check(todo > 5.0, "%s has work: %.0f m3" % [kind, todo])
		var before: float = _sum(sq[0], sq[1])
		var soil: int = 0
		var out: Dictionary = s.crusher_entry(at)["out"]
		var spins: int = 0
		while not s.crusher_entry(at).get("spent", false) and spins < 6000:
			_drive(at)
			_run(0.1)
			spins += 1
			var keep: int = 100 if BuildingDB.INFO[kind].has("fills") else 0
			if int(out.get("soil", 0)) > keep:
				soil += int(out["soil"]) - keep
				out["soil"] = keep
		soil += int(out.get("soil", 0))
		check(s.crusher_entry(at).get("spent", false), "%s is done after %.0f s: %s" % [kind, spins * 0.1, sim.diagnose(at)])
		check(sim.diagnose(at).begins_with("LEVEL") or sim.diagnose(at).begins_with("WAITING"), sim.diagnose(at))
		check((w["cut"] as Dictionary).is_empty(), "%s left nothing standing" % kind)
		var lost: float = before - _sum(sq[0], sq[1])
		check(absf(lost - soil) <= (1.01 if not BuildingDB.INFO[kind].has("fills") else 25.0), "%s: %.1f m3 less ground, %d soil" % [kind, lost, soil])
		near(cm.gen.height(sq[0].x + 4, sq[0].y + 4), w["y"], 0.3 if BuildingDB.INFO[kind].has("fills") and soil == 0 else 60.0 if cm.gen.raw(sq[0].x + 4, sq[0].y + 4) < w["y"] else 0.01, "%s: at the level" % kind)
		var still: float = _sum(sq[0], sq[1])
		for _i in 50:
			_drive(at)
			_run(0.1)
		near(_sum(sq[0], sq[1]), still, 0.001, "%s goes no deeper" % kind)
		note("recipe", "shift_" + kind, soil > 0, "no soil")
		note("functional", kind, (w["cut"] as Dictionary).is_empty(), "not level")
		check(SiteWork.rate(kind) * spins * 0.1 / 60.0 > todo * 0.8, "%s is not faster than it says" % kind)


func test_without_energy_nothing_moves() -> void:
	var lo: Vector2i = _hill(9)
	var at: Vector2i = lo + Vector2i(10, 4)
	_flat(at)
	bm.place("steam_excavator", at, 0)
	sim.refresh()
	var sq: Array = Earthworks.square(at, s.buildings[at])
	var before: float = _sum(sq[0], sq[1])
	_run(5.0)
	near(_sum(sq[0], sq[1]), before, 0.0, "no steam, no work")


## A level piece for the machine itself.
func _flat(at: Vector2i) -> void:
	cm.load_all_around(Vector3(at.x, 0, at.y))
	var to: Dictionary = {}
	var y: float = snappedf(cm.gen.height(at.x, at.y), 0.25)
	for z in range(-1, 3):
		for x in range(-2, 2):
			to[at + Vector2i(x, z)] = y
	cm.reshape(to)
	for c: Vector2i in cm.chunks:
		for id: String in cm.get_chunk(c).resources.keys():
			var p: Vector3 = cm.get_chunk(c).resources[id]["pos"]
			if Vector2(p.x - at.x, p.z - at.y).length() < 5.0:
				cm.clear(id)


func _drive(c: Vector2i) -> void:
	var b: Dictionary = s.buildings[c]
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	if info.has("joules"):
		b["steam"] = info["joules"]
	elif info.has("shop"):
		b["heat"] = 9000.0
	else: # as fast as its motor would turn it
		Processing.step(s, s.crusher_entry(c), info["shift"][3], 6, sim._shift.bind(c))


## With the bag of a normal game: two corners, the charges it takes, the soil it gives, and a refusal that costs nothing.
func test_a_charge_by_hand() -> void:
	var app: Main = Main.new()
	app.save_path = SAVE
	tree.root.add_child(app)
	app.new_game(42, GameSession.MODE_SURVIVAL)
	app.finish_loading_blocking()
	var i: Interaction = app.world.interaction
	var bag: Inventory = app.session.inventory
	i.set_process(false)
	bag.slots.fill(null)
	bag.add("blasting_charge", 30)
	i.take_in_hand("blasting_charge")
	check(i.level.works(i.held()), "in the hand: %s" % i.held())
	var gen: WorldGen = app.world.gen
	var here: Vector3 = app.world.rig.position
	var a: Vector2i = Vector2i(roundi(here.x) + 2, roundi(here.z) + 2)
	var up: Dictionary = {}
	for z in 6:
		for x in 6:
			up[a + Vector2i(x, z)] = gen.height(a.x, a.y) + (2.0 if x in [2, 3] else 0.0)
	app.world.chunks.reshape(up)
	var y: float = gen.cell_height(a)
	for c: Vector2i in [a, a + Vector2i(4, 4)]:
		i.pick(Vector3(c.x + 0.5, 60.0, c.y + 0.5), Vector3.DOWN)
		eq(i.hover.get("type"), "level", i.prompt)
		i.primary_press()
	near(gen.height(a.x + 2, a.y + 2), y, 0.01, "level")
	eq([bag.count("blasting_charge"), bag.count("soil") > 15], [28, true], "20 m3 take two: %d soil" % bag.count("soil"))
	for c: Vector2i in [a, a + Vector2i(4, 4)]:
		i.pick(Vector3(c.x + 0.5, 60.0, c.y + 0.5), Vector3.DOWN)
		i.primary_press()
	check(i.prompt.begins_with("Nothing here stands above"), i.prompt)
	eq(bag.count("blasting_charge"), 28, "a refusal costs nothing")
	check(i.cancel_build(), "the corner is forgotten")
	bag.add("laser_level", 1)
	i.take_in_hand("laser_level")
	i.pick(Vector3(a.x + 0.5, 60.0, a.y + 0.5), Vector3.DOWN)
	i.primary_press()
	near(i.ground.level_y, y, 0.01, "the laser sets the height")
	app.free()
