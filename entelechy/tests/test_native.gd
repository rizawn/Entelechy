extends TestCase
## REAL native mechanics core (no mock unless a test says so). Covers the C core numbers,
## chain authority via validate_network, output-full pause, save around processing,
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


func test_direct_drive_numbers() -> void:
	var r: Array = SimBridge.sample(2, 0, 6.0, true)
	eq(r.size(), 3, "sample size")
	near(r[0], 60.0, 0.001, "direct drive rpm")
	near(r[1], 6.0, 0.001, "torque follows load")
	near(r[2], 37.699, 0.01, "power = torque * omega")


func test_gear_reduction_reversal_and_efficiency() -> void:
	var one: Array = SimBridge.sample(3, 2, 6.0, true)
	near(one[0], -30.0, 0.001, "one pair halves and reverses")
	near(one[2], 18.85, 0.01, "power through one pair")
	var two: Array = SimBridge.sample(4, 4, 6.0, true)
	near(absf(two[0]), 15.0, 0.001, "two pairs quarter the speed")
	check(two[0] > 0.0, "two reversals restore direction")


func test_stall_and_invalid_inputs() -> void:
	check(SimBridge.is_stalled(2, 0, 46.0, true), "46 N*m stalls the crank")
	check(not SimBridge.is_stalled(2, 0, 6.0, true), "6 N*m runs")
	var s: Array = SimBridge.sample(2, 0, 46.0, true)
	near(s[0], 0.0, 0.0001, "stalled rpm")
	near(s[2], 0.0, 0.0001, "stalled power")
	var undriven: Array = SimBridge.sample(2, 0, 6.0, false)
	check(undriven.is_empty() or is_zero_approx(float(undriven[0])), "undriven gives no rpm")


func test_validate_network_codes() -> void:
	var cases: Array = [
		[[0, 1, 3], 0, 1, 0], [[0, 1, 2, 2, 1, 3], 0, 2, 2], [[0, 2, 2, 1, 3], -16, 0, 0],
		[[0, 1, 2, 3], -15, 0, 0], [[0, 1, 1], -13, 0, 0], [[1, 3], -11, 0, 0],
		[[0, 1, 3, 3], -14, 0, 0], [[0, 1, 9, 3], -10, 0, 0], [[], -11, 0, 0],
	]
	for c: Array in cases:
		var v: Dictionary = SimBridge.validate_network(PackedInt32Array(c[0]))
		eq(int(v.get("status", 999)), int(c[1]), "status of %s" % str(c[0]))
		eq(int(v.get("shafts", -1)), int(c[2]), "shafts of %s" % str(c[0]))
		eq(int(v.get("gears", -1)), int(c[3]), "gears of %s" % str(c[0]))
		if int(c[1]) != 0:
			check(SimBridge.status_text(int(c[1])) != "", "friendly text for %d" % int(c[1]))
			check(not SimBridge.status_text(int(c[1])).contains("-1"), "no raw code in text")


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


# ------------------------------------------------------------------ chain authority

func test_native_validates_chain_and_counts_are_native() -> void:
	_world()
	_line(["crank", "shaft", "gears", "shaft", "crusher"])
	sim.set_crank_driven(Vector2i(-4, 0), true)
	sim.advance(MechSim.TICK)
	var s: Dictionary = sim.snapshot_for(Vector2i(-4, 0))
	eq(s["status"], "ok", "gear chain valid")
	eq(int(s["gears"]), 2, "a gear pair counts as two single gears")
	eq(int(s["shafts"]), 2, "two shafts")
	near(s["rpm"], -30.0, 0.01, "crusher side reversed and halved")


func test_creative_mode_does_not_bypass_topology() -> void:
	_world(GameSession.MODE_CREATIVE)
	_line(["crank", "gears", "crusher"])
	sim.advance(MechSim.TICK)
	var s: Dictionary = sim.snapshot_for(Vector2i(-4, 0))
	check(s["status"] != "ok", "creative still rejects a broken chain")
	near(s["rpm"], 0.0, 0.0001, "no rotation on invalid chain")


func test_native_rejection_wins_over_spatial_ok() -> void:
	_world()
	var mock: MockBridge = MockBridge.new()
	mock.force_status = -15
	SimBridge.provider = mock
	_line(["crank", "shaft", "crusher"])
	sim.set_crank_driven(Vector2i(-4, 0), true)
	sim.advance(MechSim.TICK)
	var s: Dictionary = sim.snapshot_for(Vector2i(-4, 0))
	check(s["status"] != "ok", "native reject makes the chain invalid")
	check(str(s["reason"]).length() > 0, "reason is given in words")
	check(not str(s["reason"]).contains("-15"), "no raw code shown")
	check(mock.calls_validate > 0, "validate_network was consulted")


func test_load_block_adds_resistance_and_can_stall() -> void:
	_world()
	_line(["crank", "load", "shaft", "crusher"])
	sim.set_crank_driven(Vector2i(-4, 0), true)
	sim.advance(MechSim.TICK)
	var s: Dictionary = sim.snapshot_for(Vector2i(-4, 0))
	eq(s["status"], "ok", "chain with a load block is valid")
	near(float(s["load_nm"]), 10.0, 0.001, "crusher 6 + one load 4")
	near(s["rpm"], 60.0, 0.01, "runs below stall")


# ------------------------------------------------------------------ output overflow

func test_output_full_pauses_without_losing_ore() -> void:
	_world()
	_line(["crank", "shaft", "crusher"])
	var cell: Vector2i = Vector2i(-2, 0)
	var e: Dictionary = session.crusher_entry(cell)
	e["hopper"] = 5
	e["output"] = GameSession.HOPPER_MAX
	sim.set_crank_driven(Vector2i(-4, 0), true)
	_run(600)
	eq(int(session.crushers[cell]["output"]), GameSession.HOPPER_MAX, "output stays capped")
	eq(int(session.crushers[cell]["hopper"]), 5, "no ore destroyed while paused")
	session.crushers[cell]["output"] = GameSession.HOPPER_MAX - 1
	_run(250)
	eq(int(session.crushers[cell]["output"]), GameSession.HOPPER_MAX, "resumes when room appears")
	eq(int(session.crushers[cell]["hopper"]), 4, "exactly one ore consumed")


# ------------------------------------------------------------------ save around processing

func _process_session(save_at: int, total: int) -> Dictionary:
	_world(GameSession.MODE_CREATIVE, 7)
	_line(["crank", "shaft", "crusher"])
	var cell: Vector2i = Vector2i(-2, 0)
	session.crusher_entry(cell)["hopper"] = 6
	sim.set_crank_driven(Vector2i(-4, 0), true)
	var ran: int = 0
	if save_at >= 0:
		_run(save_at)
		ran = save_at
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
	return {"hopper": int(e["hopper"]), "output": int(e["output"]), "state": e["state"]}


func test_save_before_during_after_processing_has_no_duplicates() -> void:
	var total: int = 240 * 3 + 100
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
	session.crusher_entry(Vector2i(-2, 0))["hopper"] = 3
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

func test_chain_across_negative_chunk_boundary() -> void:
	_world()
	var kinds: Array = ["crank", "shaft", "gears", "shaft", "crusher"]
	for i in kinds.size():
		session.buildings[Vector2i(-35 + i, -3)] = {"kind": kinds[i], "rot": 0}
	sim.mark_dirty()
	sim.set_crank_driven(Vector2i(-35, -3), true)
	sim.advance(MechSim.TICK)
	var s: Dictionary = sim.snapshot_for(Vector2i(-35, -3))
	eq(s["status"], "ok", "chain crossing x=-32 is valid")
	near(s["rpm"], -30.0, 0.01, "rpm identical across the boundary")
	var s0: Dictionary = {}
	_world()
	for i in kinds.size():
		session.buildings[Vector2i(4 + i, 4)] = {"kind": kinds[i], "rot": 0}
	sim.mark_dirty()
	sim.set_crank_driven(Vector2i(4, 4), true)
	sim.advance(MechSim.TICK)
	s0 = sim.snapshot_for(Vector2i(4, 4))
	near(s0["rpm"], s["rpm"], 0.0001, "same result inside one chunk")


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
	e["hopper"] = 10
	e["output"] = 10
	session.inventory.add("crushed_ore", ItemDB.MAX_STACK - 5)
	var r: Dictionary = bm.remove(Vector2i(-2, 0))
	check(not r["ok"], "removal refused")
	check(session.buildings.has(Vector2i(-2, 0)), "crusher still there")
	eq(session.inventory.count("crushed_ore"), ItemDB.MAX_STACK - 5, "inventory untouched")
	eq(int(session.crushers[Vector2i(-2, 0)]["output"]), 10, "buffer untouched")
	session.inventory.remove("crushed_ore", 100)
	var ok: Dictionary = bm.remove(Vector2i(-2, 0))
	check(ok["ok"], "removal works once there is room")
	eq(session.inventory.count("crushed_ore"), ItemDB.MAX_STACK - 105 + 10, "crushed ore refunded exactly")
	eq(session.inventory.count("ore"), 10, "hopper ore refunded")
