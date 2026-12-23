extends TestCase
## Native mechanics core: crusher numbers, output-full pause, save around processing,
## camera persistence, native-missing blocking, save quarantine and signed chunk edges.

const SAVE: String = "user://test_native/world.json"
const GREAT: int = 72000000

var cm: ChunkManager = null
var bm: BuildManager = null
var sim: MechSim = null
var session: GameSession = null


func before_each() -> void:
	SimBridge.provider = null
	SaveManager.delete_all(SAVE)


func after_each() -> void:
	SimBridge.provider = null
	_free_world()
	SaveManager.delete_all(SAVE)


func _free_world() -> void:
	for n: Node in [sim, bm, cm]:
		if n != null:
			n.free()
	sim = null
	bm = null
	cm = null


func _world(mode: String = GameSession.MODE_CREATIVE, seed_value: int = 42) -> void:
	_free_world()
	session = GameSession.create_new(seed_value, mode)
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(WorldGen.new(seed_value), session.depleted, 2)
	cm.load_all_around(Vector3.ZERO)
	bm = BuildManager.new()
	tree.root.add_child(bm)
	bm.setup(session, cm)
	sim = MechSim.new()
	tree.root.add_child(sim)
	sim.setup(session, bm)


func _line(kinds: Array, origin: Vector2i = Vector2i(-4, 0), rot: int = 0) -> void:
	var step: Vector2i = BuildingDB.dir_of(rot)
	for i in kinds.size():
		var r: Dictionary = bm.place(kinds[i], origin + step * i, rot)
		check(r["ok"], "place %s: %s" % [kinds[i], r["reason"]])


func _run(ticks: int) -> void:
	for _i in ticks:
		sim.advance(MechSim.TICK)


# ------------------------------------------------------------------ native API

func test_native_api_is_present_and_pinned() -> void:
	check(SimBridge.available(), "native available: " + SimBridge.problem())
	eq(SimBridge.problem(), "", "no problem text")
	eq(SimBridge.missing_methods().size(), 0, "no missing methods")
	eq(SimBridge.tick_hz(), 60, "tick rate")
	eq(SimBridge.crush_full(), GREAT, "crush_full")
	check(SimBridge.source_name().contains("native"), "source name: " + SimBridge.source_name())


func test_crusher_determinism_and_rate() -> void:
	var a: PackedInt64Array = SimBridge.crusher_initial_state()
	var b: PackedInt64Array = SimBridge.crusher_initial_state()
	for _i in 240:
		a = SimBridge.crusher_step(a, 60.0, 1)
	b = SimBridge.crusher_step(b, 60.0, 240)
	eq(a, b, "240 single ticks equal one 240-tick step")
	eq(int(a[2]), 1, "one ore after 240 ticks at 60 rpm")
	var c: PackedInt64Array = SimBridge.crusher_step(SimBridge.crusher_initial_state(), 30.0, 480)
	eq(int(c[2]), 1, "one ore after 480 ticks at 30 rpm")
	var d: PackedInt64Array = SimBridge.crusher_step(SimBridge.crusher_initial_state(), 30.0, 479)
	eq(int(d[2]), 0, "not yet at 479 ticks")
	var slow: PackedInt64Array = SimBridge.crusher_step(SimBridge.crusher_initial_state(), 4.0, 100000)
	eq(int(slow[2]), 0, "below the minimum rpm nothing is crushed")


# ------------------------------------------------------------------ output overflow

func test_output_full_pauses_without_losing_ore() -> void:
	_world()
	_line(["crank", "shaft", "crusher"])
	var cell: Vector2i = Vector2i(-2, 0)
	var e: Dictionary = session.crusher_entry(cell)
	e["in"] = {"ore": 5}
	e["out"] = {"crushed_ore": Processing.BUFFER_MAX}
	sim.set_crank_driven(Vector2i(-4, 0), true)
	_run(600)
	eq(int(session.crushers[cell]["out"].get("crushed_ore", 0)), Processing.BUFFER_MAX, "output stays capped")
	eq(int(session.crushers[cell]["in"].get("ore", 0)), 5, "no ore destroyed while paused")
	session.crushers[cell]["out"] = {"crushed_ore": Processing.BUFFER_MAX - 1}
	_run(400)
	eq(int(session.crushers[cell]["out"].get("crushed_ore", 0)), Processing.BUFFER_MAX, "resumes when room appears")
	eq(int(session.crushers[cell]["in"].get("ore", 0)), 4, "exactly one ore consumed")


# ------------------------------------------------------------------ save around processing

func _process_session(save_at: int, total: int) -> Dictionary:
	_world(GameSession.MODE_CREATIVE, 7)
	_line(["crank", "shaft", "crusher"])
	var cell: Vector2i = Vector2i(-2, 0)
	session.crusher_entry(cell)["in"] = {"ore": 6}
	sim.set_crank_driven(Vector2i(-4, 0), true)
	var ran: int = 0
	if save_at >= 0:
		_run(save_at)
		ran = save_at
		sim.store_spin()
		var r: Dictionary = SaveManager.save_game(session, SAVE)
		check(r["ok"], "save ok: %s" % str(r))
		var l: Dictionary = SaveManager.load_game(SAVE)
		check(l["ok"], "load ok: %s" % str(l))
		session = l["session"]
		_free_world()
		cm = ChunkManager.new()
		tree.root.add_child(cm)
		cm.setup(WorldGen.new(7), session.depleted, 2)
		cm.load_all_around(Vector3.ZERO)
		bm = BuildManager.new()
		tree.root.add_child(bm)
		bm.setup(session, cm)
		sim = MechSim.new()
		tree.root.add_child(sim)
		sim.setup(session, bm)
		sim.set_crank_driven(Vector2i(-4, 0), true)
	_run(total - ran)
	var e: Dictionary = session.crushers[cell]
	return {"hopper": int(e["in"].get("ore", 0)), "output": int(e["out"].get("crushed_ore", 0)), "state": e["state"]}


func test_save_before_during_after_processing_has_no_duplicates() -> void:
	var total: int = 1100
	var base: Dictionary = _process_session(-1, total)
	eq(base["output"], 3, "continuous run: three ores")
	for at in [0, 100, 240, 500, total]:
		var r: Dictionary = _process_session(at, total)
		eq(r["output"], base["output"], "output equal when saved at tick %d" % at)
		eq(r["hopper"], base["hopper"], "hopper equal when saved at tick %d" % at)
		eq(r["state"], base["state"], "native state equal when saved at tick %d" % at)
		eq(int(r["hopper"]) + int(r["output"]), 6, "ore conserved at tick %d" % at)


func test_paused_sim_does_not_advance() -> void:
	_world()
	_line(["crank", "shaft", "crusher"])
	session.crusher_entry(Vector2i(-2, 0))["in"] = {"ore": 3}
	sim.set_crank_driven(Vector2i(-4, 0), true)
	_run(100)
	var before: PackedInt64Array = session.crushers[Vector2i(-2, 0)]["state"].duplicate()
	sim.set_physics_process(false)
	sim.process_mode = Node.PROCESS_MODE_DISABLED
	await frames(5)
	eq(session.crushers[Vector2i(-2, 0)]["state"], before, "state frozen while the sim is paused")
	sim.process_mode = Node.PROCESS_MODE_INHERIT
	sim.set_physics_process(true)


# ------------------------------------------------------------------ camera persistence

func test_camera_pitch_zoom_round_trip() -> void:
	var s: GameSession = GameSession.create_new(5, GameSession.MODE_SURVIVAL)
	s.pitch = 1.1
	s.zoom = 40.0
	s.fp_pitch = -0.4
	SaveManager.save_game(s, SAVE)
	var l: Dictionary = SaveManager.load_game(SAVE)
	check(l["ok"], "load ok")
	near(l["session"].pitch, 1.1, 0.0001, "pitch persisted")
	near(l["session"].zoom, 40.0, 0.0001, "zoom persisted")
	near(l["session"].fp_pitch, -0.4, 0.0001, "first person pitch persisted")


func test_old_version1_payload_without_camera_fields_loads() -> void:
	var p: Dictionary = GameSession.create_new(5, GameSession.MODE_SURVIVAL).to_payload()
	for k: String in ["pitch", "zoom", "fp_pitch"]:
		p.erase(k)
	var r: Dictionary = GameSession.from_payload(p)
	check(r["ok"], "old payload accepted: %s" % str(r))
	near(r["session"].zoom, 22.0, 0.0001, "default zoom")
	p["zoom"] = "wide"
	check(not GameSession.from_payload(p)["ok"], "bad zoom rejected")
	p["zoom"] = 1e9
	var clamped: Dictionary = GameSession.from_payload(p)
	check(not clamped["ok"] or clamped["session"].zoom <= CameraRig.DIST_MAX, "huge zoom clamped or rejected")


# ------------------------------------------------------------------ save corruption

func test_corrupt_main_is_quarantined_and_backup_recovers() -> void:
	var s: GameSession = GameSession.create_new(9, GameSession.MODE_SURVIVAL)
	s.inventory.add("wood", 5)
	SaveManager.save_game(s, SAVE)
	s.inventory.add("wood", 5)
	SaveManager.save_game(s, SAVE)
	var f: FileAccess = FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string("{ broken")
	f = null
	var r: Dictionary = SaveManager.save_game(s, SAVE)
	check(r["ok"], "saving over a corrupt file works")
	eq(SaveManager.quarantined(SAVE).size(), 1, "damaged file kept as .corrupt copy")
	var l: Dictionary = SaveManager.load_game(SAVE)
	check(l["ok"], "reload ok")
	eq(l["session"].inventory.count("wood"), 10, "current state saved")


func test_interrupted_tmp_save_is_recovered() -> void:
	var s: GameSession = GameSession.create_new(9, GameSession.MODE_SURVIVAL)
	s.inventory.add("stone", 4)
	SaveManager.save_game(s, SAVE)
	DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE), ProjectSettings.globalize_path(SAVE + ".tmp"))
	check(SaveManager.has_any_file(SAVE), "tmp counts as a save file")
	var l: Dictionary = SaveManager.load_game(SAVE)
	check(l["ok"], "tmp recovered: %s" % str(l))
	eq(l["session"].inventory.count("stone"), 4, "content intact")


func test_unsupported_version_is_named() -> void:
	var p: Dictionary = GameSession.create_new(9, GameSession.MODE_SURVIVAL).to_payload()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://test_native"))
	var text: String = JSON.stringify(p, "", true, true)
	var f: FileAccess = FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"format": SaveManager.FORMAT, "version": 99,
		"checksum": text.sha256_text(), "payload": text}))
	f = null
	var l: Dictionary = SaveManager.load_game(SAVE)
	check(not l["ok"], "future version refused")
	check(str(l["error"]).contains("unsupported save version"), "message: %s" % str(l["error"]))
	check(FileAccess.file_exists(SAVE), "file is not deleted")


# ------------------------------------------------------------------ native missing

class _Broken:
	extends RefCounted


func test_missing_native_blocks_new_game_and_logs() -> void:
	SimBridge.provider = _Broken.new()
	check(not SimBridge.available(), "broken provider is unavailable")
	check(SimBridge.problem() != "", "problem text present")
	var app: Main = Main.new()
	app.save_path = SAVE
	tree.root.add_child(app)
	var before: int = AppLog.error_count()
	app.new_game(1, GameSession.MODE_CREATIVE)
	check(app.world == null, "no world created without the native module")
	check(app.native_error.visible, "error panel is shown")
	check(AppLog.error_count() > before, "error recorded in the log")
	check(not app.continue_game(), "continue is blocked too")
	SimBridge.provider = null
	app.free()


# ------------------------------------------------------------------ signed chunk edges

func test_save_near_signed_boundary_and_reload() -> void:
	_world(GameSession.MODE_SURVIVAL, 11)
	session.inventory.add("crank", 1)
	session.buildings[Vector2i(-33, -33)] = {"kind": "crank", "rot": 0}
	session.buildings[Vector2i(-32, -32)] = {"kind": "shaft", "rot": 0}
	session.buildings[Vector2i(31, 32)] = {"kind": "shaft", "rot": 1}
	session.depleted["-1:-1:0"] = 1
	session.depleted["0:-1:2"] = 2
	var r: Dictionary = SaveManager.save_game(session, SAVE)
	check(r["ok"], "save ok")
	var l: Dictionary = SaveManager.load_game(SAVE)
	check(l["ok"], "load ok: %s" % str(l))
	var t: GameSession = l["session"]
	eq(t.buildings.size(), 3, "three buildings, none duplicated")
	check(t.buildings.has(Vector2i(-33, -33)), "negative cell kept")
	eq(t.depleted.size(), 2, "depleted ids kept")
	eq(int(t.depleted["-1:-1:0"]), 1, "negative chunk id value")


func test_repeated_chunk_load_unload_has_no_duplicates() -> void:
	_world(GameSession.MODE_SURVIVAL, 13)
	var ids_first: Array = []
	for round in 4:
		cm.update_focus(Vector3(-40.0, 0, -40.0), 64)
		cm.update_focus(Vector3(400.0, 0, 400.0), 64)
		cm.update_focus(Vector3(-40.0, 0, -40.0), 64)
		cm.load_all_around(Vector3(-40.0, 0, -40.0))
		var ids: Array = []
		for c: Vector2i in cm.chunks.keys():
			var ch: Chunk = cm.get_chunk(c)
			for id: String in ch.resources.keys():
				ids.append(id)
		var seen: Dictionary = {}
		for id: String in ids:
			check(not seen.has(id), "resource id %s appears once" % id)
			seen[id] = true
		ids.sort()
		if round == 0:
			ids_first = ids
		else:
			eq(ids, ids_first, "round %d reproduces the same resources" % round)
	check(ids_first.size() > 0, "boundary area has resources")


func test_depleted_resource_stays_gone_after_reload_in_negative_chunk() -> void:
	_world(GameSession.MODE_SURVIVAL, 21)
	cm.load_all_around(Vector3(-40.0, 0, -40.0))
	var target: String = ""
	for c: Vector2i in cm.chunks.keys():
		if c.x < 0 and c.y < 0:
			var ch: Chunk = cm.get_chunk(c)
			if ch.resources.size() > 0:
				target = ch.resources.keys()[0]
				break
	check(target != "", "found a resource in a negative chunk")
	if target == "":
		return
	var hits: int = 0
	while not cm.gather(target).is_empty() and cm.get_resource(target).size() > 0 and hits < 50:
		hits += 1
	SaveManager.save_game(session, SAVE)
	var l: Dictionary = SaveManager.load_game(SAVE)
	check(l["ok"], "load ok")
	var t: GameSession = l["session"]
	_free_world()
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(WorldGen.new(21), t.depleted, 2)
	cm.load_all_around(Vector3(-40.0, 0, -40.0))
	check(cm.get_resource(target).is_empty(), "depleted resource did not respawn")


# ------------------------------------------------------------------ removal refund

func test_survival_removal_refuses_when_refund_would_overflow() -> void:
	_world(GameSession.MODE_SURVIVAL, 31)
	session.buildings[Vector2i(-2, 0)] = {"kind": "crusher", "rot": 0}
	var e: Dictionary = session.crusher_entry(Vector2i(-2, 0))
	e["in"] = {"ore": 10}
	e["out"] = {"crushed_ore": 10}
	for i in Inventory.SIZE: # one gap of five left
		session.inventory.slots[i] = ["crushed_ore", ItemDB.stack_of("crushed_ore")]
	session.inventory.slots[7] = ["crushed_ore", ItemDB.stack_of("crushed_ore") - 5]
	var full: int = session.inventory.count("crushed_ore")
	var r: Dictionary = bm.remove(Vector2i(-2, 0))
	check(not r["ok"], "removal refused")
	check(session.buildings.has(Vector2i(-2, 0)), "crusher still there")
	eq(session.inventory.count("crushed_ore"), full, "inventory untouched")
	eq(int(session.crushers[Vector2i(-2, 0)]["out"].get("crushed_ore", 0)), 10, "buffer untouched")
	session.inventory.remove("crushed_ore", 3 * ItemDB.stack_of("crushed_ore"))
	var ok: Dictionary = bm.remove(Vector2i(-2, 0))
	check(ok["ok"], "removal works once there is room")
	eq(session.inventory.count("crushed_ore"), full - 3 * ItemDB.stack_of("crushed_ore") + 10, "crushed ore refunded exactly")
	eq(session.inventory.count("ore"), 10, "hopper ore refunded")
