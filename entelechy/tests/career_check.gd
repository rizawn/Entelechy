extends SceneTree
## A whole survival career in a window: empty hands to an automatic river workshop, through
## the same calls a player's click makes (aim ray, primary_press, craft button). Nothing is
## given: every piece is gathered, processed and crafted. Two shortcuts keep it short: the
## player is moved instead of walked, and machine time runs faster than real time.
##   godot --path <game> -s res://tests/career_check.gd -- <dir>          plays, saves, writes state
##   godot --path <game> -s res://tests/career_check.gd -- <dir> reload   a new process: loads, compares

const SAVE: String = "user://career/world.json"

var app: Main = null
var w: WorldView = null
var s: GameSession = null
var out: String = ""
var failed: int = 0
var passed: int = 0
var hits: int = 0
var machine_seconds: float = 0.0
var f: Vector2i # away from the river, along the wheel's shaft
var d: Vector2i # beside it
var r: int = 0
var o: Vector2i # the wheel
var j: Vector2i # first junction


func _initialize() -> void:
	_run.call_deferred()


func check(name_: String, ok: bool, detail: Variant = "") -> bool:
	passed += int(ok)
	failed += int(not ok)
	print("CAREER %s %s  %s" % ["PASS" if ok else "FAIL", name_, str(detail).replace("\n", " | ")])
	return ok


func frames(n: int) -> void:
	for _i in n:
		await process_frame
		if app.state == Main.State.PAUSED:
			app.resume() # the window lost focus
			w.interaction.set_process(false)


func machines(seconds: float) -> void:
	machine_seconds += seconds
	for i in int(seconds * 60.0):
		w.sim.advance(MechSim.TICK)
		if i % 60 == 59:
			w._quest_clock = 0.0
			w._process(0.0)
	await frames(2)


func shot(name_: String) -> void:
	await frames(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name_ + ".jpg"), 0.9)


func go(at: Vector3) -> void:
	w.rig.focus = at
	w.rig.fp_pos = Vector3(at.x, w.gen.height(at.x, at.z), at.z)
	for _i in 600:
		await frames(1)
		if w.chunks.is_ready_around(at, 1):
			return


## Points the camera ray straight down at a cell.
func aim(cell: Vector2i) -> void:
	w.interaction.pick(w.build.model_position(cell) + Vector3(0, 6, 0), Vector3.DOWN)


func use(cell: Vector2i, times: int = 1) -> void:
	for _i in times:
		aim(cell)
		w.interaction.primary_press()


func said() -> String:
	return app.hud.toast_log[-1]


func have(id: String) -> int:
	return s.inventory.count(id)


func gather(item: String, want: int) -> void:
	for _i in 400:
		if have(item) >= want:
			return
		var best: String = ""
		var dist: float = INF
		for c: Vector2i in w.chunks.chunks:
			var res: Dictionary = w.chunks.get_chunk(c).resources
			for id: String in res:
				var far: float = (res[id]["pos"] as Vector3).distance_to(w.rig.fp_pos)
				if ItemDB.RESOURCES[res[id]["kind"]]["item"] == item and far < dist:
					best = id
					dist = far
		if best == "":
			await go(w.rig.fp_pos + Vector3(0, 0, 60))
			continue
		var pos: Vector3 = w.chunks.get_resource(best)["pos"]
		await go(pos + Vector3(1.5, 0, 0))
		for _k in 8:
			if w.chunks.get_resource(best).is_empty() or int(w.chunks.get_resource(best).get("remaining", 1)) <= 0:
				break
			w.interaction._gather_cd = 0.0
			w.interaction.hover = {"type": "resource", "id": best, "kind": w.chunks.get_resource(best)["kind"]}
			w.interaction.primary_press()
			hits += 1


## Gathers what a list of crafts needs beyond the planks and crushed ore, then crafts it.
func craft(kinds: Array) -> void:
	var need: Dictionary = {}
	for k: String in kinds:
		for id: String in ItemDB.RECIPES[k]["cost"]:
			need[id] = int(need.get(id, 0)) + int(ItemDB.RECIPES[k]["cost"][id])
	for id: String in ["wood", "stone", "ore"]:
		await gather(id, int(need.get(id, 0)))
	var before: int = 0
	var after: int = 0
	for k: String in kinds:
		before += have(k)
	for k: String in kinds:
		app.hud.craft(k)
	for k: String in kinds:
		after += have(k)
	if after <= before:
		check("craft.%s" % ",".join(kinds), false, said())


func place(kind: String, cell: Vector2i, rot: int) -> void:
	if w.interaction.build_kind != kind:
		w.interaction.select_build(kind)
	w.interaction.build_rot = posmod(rot, 4)
	aim(cell)
	var note: String = w.interaction.prompt
	w.interaction.primary_press()
	w.interaction.cancel_build()
	var ok: bool = s.structures.has(Vector3i(cell.x, cell.y, BuildManager.slot_of(kind, posmod(rot, 4)))) if BuildingDB.is_structure(kind) \
		else String(s.buildings.get(cell, {}).get("kind", "")) == kind
	if not ok:
		check("place.%s" % kind, false, note)


func remove(cell: Vector2i) -> void:
	aim(cell)
	w.interaction.remove_hovered()


func feed(cell: Vector2i, item: String, n: int) -> void:
	await gather(item, n)
	await go(w.build.model_position(cell))
	use(cell, n)


func hold(cell: Vector2i, seconds: float) -> void:
	use(cell)
	await machines(seconds)


func inspect(cell: Vector2i) -> String:
	aim(cell)
	return "\n".join(PackedStringArray(w.interaction.inspector.get("lines", [])))


func say(cell: Vector2i) -> String:
	return w.sim.diagnose(cell)


func view(cell: Vector2i, dist: float, yaw: float, pitch: float, name_: String) -> void:
	w.rig.focus = w.build.model_position(cell) if s.buildings.has(cell) else Vector3(cell.x, w.gen.cell_height(cell), cell.y)
	w.rig.distance = dist
	w.rig._target_distance = dist
	w.rig.yaw = deg_to_rad(yaw)
	w.rig.pitch = deg_to_rad(pitch)
	aim(cell)
	await shot(name_)


func digest() -> Dictionary:
	var b: Dictionary = {}
	for c: Vector2i in s.buildings:
		var e: Dictionary = s.buildings[c]
		b[str(c)] = "%s %d on:%s gear:%s in:%s" % [e["kind"], e["rot"], e.get("on"), e.get("gear"), Logistics.contents(s, c)]
	var inv: Dictionary = {}
	for id: String in ItemDB.ITEMS:
		inv[id] = have(id)
	return {"buildings": b, "inventory": inv, "parts": s.structures.size(), "goals": s.goals.size(), "stage": Quests.tier(s)}


func _start() -> void:
	InputSetup.register()
	app = Main.new()
	root.add_child(app)
	app.save_path = SAVE


func _ready_world() -> void:
	while app.state == Main.State.LOADING:
		await process_frame
	w = app.world
	s = app.session
	w.interaction.set_process(false) # explicit rays stand in for the pointer
	if w.rig.first_person:
		w.rig.toggle_mode()
		while w.rig.is_switching():
			await frames(1)
	await frames(5)


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	_start()
	if args.size() > 1:
		await _reload()
	else:
		SaveManager.delete_all(SAVE)
		app.show_menu()
		await process_frame
		app.new_game(42, GameSession.MODE_SURVIVAL)
		await _ready_world()
		check("start.empty_hands", s.inventory.count("wood") == 0 and Quests.tier(s) == 1 and s.world_version == 3)
		await _stage_1_2()
		if failed == 0:
			await _stage_3()
		if failed == 0:
			await _stage_4()
		if failed == 0:
			await _stage_5()
		if failed == 0:
			await _stage_6()
		if failed == 0:
			await _far_and_save()
	check("log.no_errors", AppLog.error_count() == 0, AppLog.error_count())
	print("CAREER RESULT %d passed, %d failed; %d gathering hits, %.0f s of machine time" % [passed, failed, hits, machine_seconds])
	app.quit_to_menu()
	quit(1 if failed > 0 else 0)


## The fastest water with a level, bush-free terrace beside it for the whole workshop.
func _find_site() -> void:
	await go(Vector3(150, 0, 0))
	var bushes: Dictionary = {}
	for c: Vector2i in w.chunks.chunks:
		var res: Dictionary = w.chunks.get_chunk(c).resources
		for id: String in res:
			if int(ItemDB.RESOURCES[res[id]["kind"]]["hits"]) == 0:
				bushes[BuildManager.cell_of(res[id]["pos"])] = true
	var best: float = 0.0
	for z in range(-40, 40):
		for x in range(125, 180):
			for rot: int in [0, 2]:
				var c: Vector2i = Vector2i(x, z)
				var v: float = absf(MechSim.wheel_flow(w.gen, c, rot))
				if v > best and w.build._wheel_problem(c, rot) == "" and _level_site(c, rot, bushes):
					best = v
					o = c
					r = rot
	f = BuildingDB.dir_of(r)
	d = BuildingDB.dir_of(r + 1)
	j = o + f * 4
	check("river.site_found", best > 1.0, "%s, %.2f m/s" % [o, best])


func _level_site(c: Vector2i, rot: int, bushes: Dictionary) -> bool:
	var ahead: Vector2i = BuildingDB.dir_of(rot)
	var side: Vector2i = BuildingDB.dir_of(rot + 1)
	for area: Array in [[0, 9, -1, 1], [2, 9, -3, 5], [6, 11, -14, -7]]:
		for a in range(area[0], area[1]):
			for b in range(area[2], area[3]):
				var q: Vector2i = c + ahead * a + side * b
				if w.gen.cell_relief(q) > BuildManager.MAX_RELIEF or w.gen.cell_height(q) < WorldGen.WATER_Y or absf(w.gen.cell_height(q) - w.gen.cell_height(c)) > 0.001:
					return false
				for dz in range(-1, 2):
					for dx in range(-1, 2):
						if bushes.has(q + Vector2i(dx, dz)):
							return false
	return true


## Fells and quarries what stands on the site, like a player would.
func _clear(from: Vector2i, to: Vector2i) -> void:
	for c: Vector2i in w.chunks.chunks.keys():
		var res: Dictionary = w.chunks.get_chunk(c).resources
		for id: String in res.keys():
			var p: Vector3 = res[id]["pos"]
			var inside: bool = p.x > mini(from.x, to.x) - 2.0 and p.x < maxi(from.x, to.x) + 3.0 and p.z > mini(from.y, to.y) - 2.0 and p.z < maxi(from.y, to.y) + 3.0
			while inside and res.has(id) and int(ItemDB.RESOURCES[res[id]["kind"]]["hits"]) > 0 and int(res[id].get("remaining", 1)) > 0:
				w.interaction._gather_cd = 0.0
				w.interaction.hover = {"type": "resource", "id": id, "kind": res[id]["kind"]}
				w.interaction.primary_press()
				hits += 1


func _stage_1_2() -> void:
	await gather("wood", 12)
	await gather("stone", 8)
	await gather("ore", 5)
	await craft(["crank", "crusher", "shaft"])
	await machines(1.0)
	check("stage.1_done", Quests.tier(s) == 2, app.hud.quest_text())
	await _find_site()
	_clear(o - d * 15, o + f * 11 + d * 6)
	var h: Vector2i = o + f * 6 - d * 8 # the hand line
	await go(w.build.model_position(h))
	place("crank", h, r)
	place("shaft", h + f, r)
	place("crusher", h + f * 2, r)
	await feed(h + f * 2, "ore", 7)
	await go(w.build.model_position(h))
	await hold(h, 4.0)
	var txt: String = inspect(h + f)
	check("inspector.rpm_torque_power", txt.contains("rpm") and txt.contains("N·m") and txt.contains(" W"), txt)
	check("crank.runs_crusher", absf(w.sim.rpm_of(h + f * 2)) > 5.0 and say(h + f * 2) == "RUNNING", say(h + f * 2))
	await view(h + f, 7.0, 25, 35, "hand_line")
	await machines(70.0)
	check("stage.2_done", Quests.tier(s) == 3, app.hud.quest_text())
	use(h + f * 2)
	check("crusher.real_output", have("crushed_ore") >= 6, have("crushed_ore"))


func _stage_3() -> void:
	var h: Vector2i = o + f * 6 - d * 8
	w.interaction.release_primary()
	await craft(["gears", "junction", "sawmill"])
	await go(w.build.model_position(h))
	remove(h + f)
	remove(h + f * 2)
	place("gears", h + f, r)
	place("junction", h + f * 2, r)
	place("crusher", h + f * 3, r)
	place("sawmill", h + f * 2 + d, r + 1)
	await feed(h + f * 2 + d, "wood", 10)
	await feed(h + f * 3, "ore", 10)
	await go(w.build.model_position(h))
	await hold(h, 5.0)
	check("junction.two_loads", absf(w.sim.rpm_of(h + f * 3)) > 5.0 and is_equal_approx(absf(w.sim.rpm_of(h + f * 2 + d)), absf(w.sim.rpm_of(h + f * 3))), inspect(h + f * 2))
	# The classic mistake: the gear pair the wrong way round asks four times the torque.
	remove(h + f)
	place("gears", h + f, r + 2)
	await machines(5.0)
	check("overload.diagnosed", say(h).begins_with("STALLED") and absf(w.sim.rpm_of(h)) < 0.5, say(h))
	await view(h + f, 6.0, 20, 30, "overloaded")
	aim(h)
	await shot("overloaded_crank")
	remove(h + f)
	place("gears", h + f, r)
	await machines(5.0)
	check("overload.restored", say(h + f * 3) == "RUNNING", say(h + f * 3))
	await machines(130.0)
	check("stage.3_done", Quests.tier(s) == 4, app.hud.quest_text())
	# A stock for the control parts and the wheel: the same hand line, turned for longer.
	for _i in 5:
		use(h + f * 2 + d)
		use(h + f * 3)
		await feed(h + f * 2 + d, "wood", 10)
		await feed(h + f * 3, "ore", 10)
		await go(w.build.model_position(h))
		await hold(h, 150.0)
	use(h + f * 2 + d)
	use(h + f * 3)
	w.interaction.release_primary()
	check("stock.by_hand", have("planks") >= 60 and have("crushed_ore") >= 40, "%d planks, %d crushed ore" % [have("planks"), have("crushed_ore")])


func _stage_4() -> void:
	var k: Vector2i = o + f * 6 - d * 11
	await craft(["crank", "flywheel", "clutch", "shaft", "brake"])
	await go(w.build.model_position(k))
	for i in 5:
		place(["crank", "flywheel", "clutch", "shaft", "brake"][i], k + f * i, r)
	await hold(k, 2.0)
	var early: float = absf(w.sim.rpm_of(k + f))
	await machines(28.0)
	var full: float = absf(w.sim.rpm_of(k + f))
	check("flywheel.spins_up_slowly", early < full * 0.6 and full > 40.0, "%.1f rpm after 2 s, %.1f after 30 s" % [early, full])
	await view(k + f * 2, 6.0, 20, 30, "control_parts")
	check("flywheel.stores_energy", inspect(k + f).contains("Stored energy"), inspect(k + f))
	use(k + f * 2)
	await machines(90.0) # nothing but bearing friction stops the far half
	check("clutch.open_separates", absf(w.sim.rpm_of(k + f * 3)) < 1.0 and absf(w.sim.rpm_of(k + f)) > 40.0 and say(k + f * 4).begins_with("NO POWER"), say(k + f * 4))
	use(k + f * 2)
	await machines(5.0)
	check("clutch.closed_joins", absf(w.sim.rpm_of(k + f * 3) - w.sim.rpm_of(k + f)) < 1.0, w.sim.rpm_of(k + f * 3))
	w.interaction.release_primary()
	await machines(2.0)
	var coasting: float = absf(w.sim.rpm_of(k + f * 4))
	use(k + f * 4)
	await machines(3.0)
	check("brake.decelerates", coasting > 25.0 and absf(w.sim.rpm_of(k + f * 4)) < 1.0, "%.1f rpm coasting 2 s after release, %.1f after 3 s of braking" % [coasting, absf(w.sim.rpm_of(k + f * 4))])
	check("stage.4_done", Quests.tier(s) == 5, app.hud.quest_text())
	for i in 5: # the parts go to the river line
		remove(k + f * i)


func _stage_5() -> void:
	await craft(["waterwheel", "gearbox", "junction", "junction", "shaft", "shaft", "shaft", "shaft", "shaft", "load", "load", "load"])
	await go(w.build.model_position(o))
	place("waterwheel", o, r)
	place("shaft", o + f, r)
	place("clutch", o + f * 2, r)
	place("gearbox", o + f * 3, r)
	place("junction", j, r)
	await machines(20.0)
	check("wheel.sustained", absf(w.sim.rpm_of(o)) > 4.0 and s.buildings.has(o), inspect(o))
	await view(o, 9.0, 40, 22, "waterwheel_close")
	var slow: float = absf(w.sim.rpm_of(j) / w.sim.rpm_of(o))
	use(o + f * 3)
	check("gearbox.refuses_while_turning", said().contains("turning"), said())
	use(o + f * 2) # clutch open: gearbox and machines run down, the wheel turns on
	for _i in 60:
		await machines(1.0)
		if absf(w.sim.rpm_of(j)) < 0.1:
			break
	while int(s.buildings[o + f * 3].get("gear", 0)) != 3:
		var gear: int = int(s.buildings[o + f * 3].get("gear", 0))
		use(o + f * 3)
		if int(s.buildings[o + f * 3].get("gear", 0)) == gear:
			check("gearbox.shifts_unloaded", false, said())
			break
	use(o + f * 2)
	await machines(20.0)
	var fast: float = absf(w.sim.rpm_of(j) / w.sim.rpm_of(o))
	check("gearbox.ratio_changed", fast > slow * 1.9 and absf(fast - 4.0) < 0.1, "%.2f then %.2f; %s" % [slow, fast, inspect(o + f * 3)])
	place("junction", j + f, r)
	var h: Vector2i = o + f * 6 - d * 8
	remove(h + f * 2 + d)
	remove(h + f * 3) # both machines come from the hand line
	place("sawmill", j + f * 2, r)
	place("shaft", j + d, r + 1)
	place("crusher", j + d * 2, r + 1)
	await feed(j + f * 2, "wood", 15)
	await feed(j + d * 2, "ore", 15)
	await go(w.build.model_position(o))
	await machines(40.0)
	check("wheel.drives_two", say(j + f * 2) == "RUNNING" and say(j + d * 2) == "RUNNING", inspect(o))
	for i in 3:
		place("load", j - d * (i + 1), r + 3)
	await machines(40.0)
	var crawl: float = absf(w.sim.rpm_of(o))
	check("wheel.slows_under_load", crawl < 7.9 and crawl > 3.0, inspect(o))
	remove(j - d * 3)
	remove(j - d * 2)
	await machines(30.0)
	check("wheel.recovers", absf(w.sim.rpm_of(o)) > crawl, "%s, wheel %.1f rpm" % [say(j + f * 2), w.sim.rpm_of(o)])
	await machines(100.0)
	use(j + f * 2)
	use(j + d * 2)
	await feed(j + f * 2, "wood", 15)
	await feed(j + d * 2, "ore", 15)
	await machines(130.0)
	use(j + f * 2)
	use(j + d * 2)
	check("stage.5_done", Quests.tier(s) == 6, app.hud.quest_text())
	remove(j - d)


func _stage_6() -> void:
	await craft(["hopper", "hopper", "chute", "conveyor", "crate", "crate", "crate", "crate", "junction"])
	await go(w.build.model_position(o))
	var saw: Vector2i = j + f * 2
	var mill: Vector2i = j + d * 2
	place("hopper", mill - f, r)
	place("crate", mill - f * 2, r)
	place("shaft", j + f + d, r + 1)
	place("shaft", j + f + d * 2, r + 1)
	place("junction", j + f + d * 3, r)
	place("conveyor", mill + d, r + 1)
	place("crate", mill + d * 2, r + 1)
	place("hopper", saw - d, r + 1)
	place("crate", saw - d * 2, r + 1)
	place("chute", saw + f, r)
	place("crate", saw + f * 2, r)
	await gather("wood", 60)
	await gather("ore", 40)
	await go(w.build.model_position(o))
	for pair: Array in [[mill - f * 2, "ore", 40], [saw - d * 2, "wood", 40]]:
		use(pair[0])
		app.hud.inventory_panel().move_items(pair[1], pair[2])
		await frames(2)
		if pair[1] == "wood":
			await shot("crate_panel")
		app.hud.close_panels()
		w.interaction.set_process(false)
		check("crate.filled_%s" % pair[1], int(Logistics.crate_items(s.buildings[pair[0]]).get(pair[1], 0)) == pair[2])
	await machines(60.0)
	check("auto.both_run", say(mill) == "RUNNING" and say(saw) == "RUNNING" and say(mill + d) == "RUNNING", "%s / %s / %s" % [say(mill), say(saw), say(mill + d)])
	await view(j + d, 13.0, 200, 32, "industry_running")
	await view(mill, 6.0, 230, 30, "logistics")
	await _shed()
	await machines(420.0)
	var ore: int = int(Logistics.crate_items(s.buildings[mill + d * 2]).get("crushed_ore", 0))
	var planks: int = int(Logistics.crate_items(s.buildings[saw + f * 2]).get("planks", 0))
	check("auto.crates_filled", ore == 40 and planks == 80, "%d crushed ore, %d planks" % [ore, planks])
	check("auto.waits_when_empty", say(mill).begins_with("WAITING") and say(saw).begins_with("WAITING"), say(mill))
	check("stage.6_done", Quests.tier(s) == 7, app.hud.quest_text())
	app.hud.open_tab("Journal")
	await shot("journal_done")
	app.hud.close_panels()
	w.interaction.set_process(false)


func _shed() -> void:
	var c: Vector2i = o + f * 6 - d * 14
	var parts: Array = []
	for x in 3:
		for z in 2:
			parts.append(["foundation", c + f * x + d * z, 0])
	for x in 3:
		parts.append(["wall", c + f * x, r + 3])
	parts.append(["wall", c, r + 2])
	parts.append(["doorway", c + d, r + 2])
	parts.append(["railing", c + f * 2 + d, r])
	parts.append(["post", c + f * 2 + d, 0])
	parts.append(["beam", c + f * 2 + d, r])
	for x in 3:
		for z in 2:
			parts.append(["roof", c + f * x + d * z, r])
	await craft(parts.map(func(p: Array) -> String: return p[0]))
	await go(Vector3(c.x, 0, c.y))
	for p: Array in parts:
		place(p[0], p[1], p[2])
	check("workshop.built", s.structures.size() == parts.size(), s.structures.size())
	w.rig.focus = Vector3(c.x + 1, w.gen.cell_height(c) + 1, c.y + 1)
	await shot("shed")


func _far_and_save() -> void:
	# Fill the input again so that work goes on while nobody is near.
	var wood_in: Vector2i = j + f * 2 - d * 2
	await gather("wood", 40)
	await go(w.build.model_position(o))
	use(wood_in)
	app.hud.inventory_panel().move_items("wood", 40)
	app.hud.close_panels()
	w.interaction.set_process(false)
	var before: Dictionary = digest()
	await go(Vector3(o.x, 0, o.y + 2500))
	check("far.workshop_unloaded", not w.chunks.has_chunk(WorldGen.chunk_of(Vector3(o.x, 0, o.y))) and not w.build.nodes[o].visible)
	await machines(60.0)
	await go(w.build.model_position(o))
	var made: int = int(Logistics.crate_items(s.buildings[j + f * 4]).get("planks", 0))
	check("far.kept_working", made > 80 and digest()["buildings"].size() == before["buildings"].size() and w.build.nodes[o].visible, "%d planks in the crate" % made)
	w.sim.set_physics_process(false)
	app.save_game()
	var file: FileAccess = FileAccess.open(out.path_join("state.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"state": digest(), "rpm": w.sim.rpm_of(o)}, "  "))
	file.close()
	check("save.written", SaveManager.has_valid_save(SAVE))


func _reload() -> void:
	var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("state.json")))
	app.show_menu()
	await process_frame
	check("reload.continue", app.continue_game())
	while app.state == Main.State.LOADING:
		await process_frame
	w = app.world
	s = app.session
	w.sim.set_physics_process(false)
	var got: Dictionary = JSON.parse_string(JSON.stringify(digest()))
	var same: bool = true
	for k: String in want["state"]:
		if got[k] != want["state"][k]:
			same = false
			for c: Variant in want["state"][k] if want["state"][k] is Dictionary else []:
				if got[k].get(c) != want["state"][k][c]:
					print("CAREER   %s %s: %s, was %s" % [k, c, got[k].get(c), want["state"][k][c]])
	check("reload.same_state", same, "%d machines, %d parts" % [s.buildings.size(), s.structures.size()])
	w.interaction.set_process(false)
	await _ready_world()
	for c: Vector2i in s.buildings:
		if s.buildings[c]["kind"] == "waterwheel":
			o = c
			r = s.buildings[c]["rot"]
	f = BuildingDB.dir_of(r)
	d = BuildingDB.dir_of(r + 1)
	j = o + f * 4
	check("reload.wheel_turning", absf(w.sim.rpm_of(o)) > 4.0, "%.2f rpm, saved at %.2f" % [w.sim.rpm_of(o), want["rpm"]])
	var made: int = int(Logistics.crate_items(s.buildings[j + f * 4]).get("planks", 0))
	await machines(30.0)
	check("reload.goes_on", int(Logistics.crate_items(s.buildings[j + f * 4]).get("planks", 0)) > made)
	await view(j + d, 14.0, 200, 32, "reloaded")
