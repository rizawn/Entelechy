extends SceneTree
## Helpers of career_check.gd: aiming, gathering, crafting, placing, machine time, pictures.

const SAVE: String = "user://career/world.json"

var app: Main = null
var w: WorldView = null
var s: GameSession = null
var out: String = ""
var failed: int = 0
var passed: int = 0
var hits: int = 0
var machine_seconds: float = 0.0
var watch: Callable = Callable() # looks at the machines once a second while they run
var f: Vector2i # away from the river, along the wheel's shaft
var d: Vector2i # beside it
var r: int = 0
var o: Vector2i # the wheel
var j: Vector2i # first junction
var bench: Variant = null # cell of the workbench
var yard: Dictionary = {} # station kind -> its cell on the hand line
var kept: Dictionary = {} # items set aside for something being made
var raw: PackedStringArray = ["wood", "branch", "bark", "plant_fiber", "stone", "ore"]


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
	for i in int(seconds * 12.0): # five ticks at a time, as many as one drawn frame may run
		w.sim.advance(MechSim.TICK * 5.0)
		if i % 12 == 11:
			if watch.is_valid():
				watch.call()
			w._quest_clock = 0.0
			w._process(0.0)
	await frames(2)


func shot(name_: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if root.size != Vector2i(1280, 720): # somebody moved the window
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(1280, 720)
		await frames(10)
	await frames(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out.path_join(name_ + ".jpg"), 0.9)


func go(at: Vector3) -> void:
	w.rig.focus = at
	w.rig.fp_pos = Vector3(at.x, w.gen.height(at.x, at.z), at.z)
	var until_: int = Time.get_ticks_msec() + 60000 # what stands on ground that is not loaded cannot be clicked, and a busy PC loads slowly
	while Time.get_ticks_msec() < until_:
		await frames(1)
		if w.chunks.is_ready_around(at, 1):
			return
	print("CAREER the ground at %s did not load" % at)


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
				var def: Dictionary = ItemDB.RESOURCES[res[id]["kind"]]
				if (def["item"] == item or (def["extra"] as Dictionary).has(item)) and far < dist:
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


## Makes `n` more of an item than are set aside, from the ground up: gathers, crafts by hand or at the
## bench, and works the machines of the hand line. Uses only recipes the stage has opened.
func make(id: String, n: int) -> bool:
	for _i in 60:
		var short: int = n - have(id) + int(kept.get(id, 0))
		if short <= 0:
			return true
		if raw.has(id):
			await gather(id, have(id) + short)
			continue
		var way: String = _way(id)
		if way == "":
			break
		var rec: Dictionary = RecipeDB.RECIPES[way]
		var runs: int = mini(ceili(float(short) / int(rec["out"][id])), 15)
		if rec.has("needs") and have(rec["needs"]) == 0 and not await make(rec["needs"], 1):
			return false
		if rec.has("needs"):
			kept[rec["needs"]] = int(kept.get(rec["needs"], 0)) + 1 # not into a crate meanwhile
		var ok: bool = true
		for part: String in rec["in"]:
			ok = ok and await make(part, int(rec["in"][part]) * runs)
			kept[part] = int(kept.get(part, 0)) + int(rec["in"][part]) * runs
		for part: String in rec["in"]:
			kept[part] = int(kept[part]) - int(rec["in"][part]) * runs
		if rec.has("needs"):
			kept[rec["needs"]] = int(kept[rec["needs"]]) - 1
		if not ok:
			return false
		var before: int = have(id)
		if RecipeDB.by_hand(way):
			if rec["at"] == RecipeDB.BENCH:
				await go(w.build.model_position(bench))
			await by_hand(way, runs)
		else:
			await process(way, runs)
		if have(id) == before and not (have(id) > 0 and said().begins_with("Collected")): # what was there went into a crate meanwhile
			break
	return check("make.%s" % id, false, said())


func by_hand(way: String, runs: int) -> void:
	app.hud.craft(way, runs)


func _way(id: String) -> String:
	var ways: Array = RecipeDB.making(id).filter(func(x: String) -> bool:
		return Quests.unlocked_recipe(s, x) and (yard.has(RecipeDB.RECIPES[x]["at"]) or (RecipeDB.by_hand(x) and (bench != null or RecipeDB.RECIPES[x]["at"] == RecipeDB.HAND))))
	for x: String in ways:
		if not RecipeDB.by_hand(x):
			return x
	return ways[0] if not ways.is_empty() else ""


## Loads a machine of the hand line, turns the crank until it is done and takes the result.
func process(way: String, runs: int) -> void:
	var cell: Vector2i = yard[RecipeDB.RECIPES[way]["at"]]
	await go(w.build.model_position(cell))
	recipe(cell, way)
	use(cell, runs)
	var e: Dictionary = s.crusher_entry(cell)
	use(yard["crank"])
	for _i in 200:
		await machines(5.0)
		if not Processing.can_work(e):
			break
	w.interaction.release_primary()
	use(cell)


func recipe(cell: Vector2i, way: String) -> void:
	if not (s.crusher_entry(cell)["out"] as Dictionary).is_empty():
		use(cell)
	app.hud.close_panels() # a click without anything to do opens the machine itself
	app.hud.open_machine(cell)
	(app.hud.inventory_panel().pages["Machine"] as MachineTab).choose(way)
	app.hud.close_panels()
	w.interaction.set_process(false)


func craft(kinds: Array) -> void:
	for k: String in kinds:
		await make(k, 1)
		kept[k] = int(kept.get(k, 0)) + 1
	for k: String in kinds:
		kept[k] = int(kept[k]) - 1


## Puts items into a crate through its panel. Returns how many went in.
func stock(cell: Vector2i, id: String, n: int) -> int:
	use(cell)
	app.hud.inventory_panel().move_items(id, n)
	var put: int = int(Logistics.crate_items(s.buildings[cell]).get(id, 0)) # now: a hopper takes a piece within 0.1 s
	app.hud.close_panels()
	w.interaction.set_process(false)
	return put


func place(kind: String, cell: Vector2i, rot: int) -> void:
	if w.interaction.build_kind != kind:
		w.interaction.select_build(kind)
	w.interaction.build_rot = posmod(rot, 4)
	aim(cell)
	var note: String = w.interaction.prompt
	w.interaction.primary_press()
	w.interaction.cancel_build()
	var ok: bool = s.structures.has(Vector3i(cell.x, cell.y, BuildParts.slot_of(kind, posmod(rot, 4)))) if BuildingDB.is_structure(kind) \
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
		var inside: Dictionary = Logistics.contents(s, c)
		inside.sort()
		b[str(c)] = "%s %d on:%s gear:%s in:%s" % [e["kind"], e["rot"], e.get("on"), e.get("gear"), inside]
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
