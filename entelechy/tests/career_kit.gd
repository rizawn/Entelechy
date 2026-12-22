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
var f: Vector2i # away from the river, along the wheel's shaft
var d: Vector2i # beside it
var r: int = 0
var o: Vector2i # the wheel
var j: Vector2i # first junction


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
