class_name MechSim
extends Node
## Runs all machinery at a fixed 60 Hz. It owns NO physics: speeds, torques, stalls and
## processing progress come from SimBridge (native MechanicalBridge). This class feeds the core
## (which crank is held, how fast the river runs, which loads are on) and reads the result.
##
## Off-screen policy: every machine keeps running in real time however far away the player is.
## Nothing runs while the game is paused or closed.

signal produced(cell: Vector2i, item: String, amount: int)
signal told(text: String, level: int)
signal switched(cell: Vector2i) # a coil has moved its contacts

const TICK: float = 1.0 / 60.0
const MAX_TICKS_PER_FRAME: int = 5
const OUT: int = 7 # doubles per node from net_step
const RPM: float = 60.0 / TAU
const SEEN: float = 160.0 # m from the camera within which machines are animated
const NEAR: float = 50.0 # m; farther machines turn on in every fourth frame only
const LAMP_TICKS: int = 12 # every lamp is looked at once in so many frames
const HISTORY: int = 120 # samples kept for the inspected machine, 10 per second

var session: GameSession = null
var build: BuildManager = null
var logistics: Logistics = null
var plant: PlantSim = null
var stats: FactoryStats = FactoryStats.new(self)
var net: MechNetwork = null
var slot: int = 0 # which of the core's nets it runs in
var blind: bool = false # nobody sees it: nothing is drawn
var ticks_run: int = 0
var rebuilds: int = 0
var net_count: int = 0
## cell -> PackedFloat64Array of delivered torque, speed (rpm) pairs for the inspector graph.
var watched: Variant = null
var history: Array[Vector2] = []

var _out: PackedFloat64Array = PackedFloat64Array()
var _meta: PackedInt32Array = PackedInt32Array() # per node: network id, status
var _inputs: PackedFloat64Array = PackedFloat64Array()
var _flow: Dictionary = {} # waterwheel cell -> water speed driving it forward, m/s
var _driven: Dictionary = {} # crank cell -> true while held
var _drivers: Dictionary = {} # network id -> node indices of its sources
var _plant_driven: Array[Vector2i] = [] # steam and electric sources
var _rich: Dictionary = {} # drill -> quality of its ore
var _ground: Dictionary = {} # excavator -> what Earthworks.survey found before it
var _loaded: Dictionary = {} # machines that can resist -> where their load goes in _inputs
var _carriers: Dictionary = {} # the same for belts, which only feel what lies on them
var _shafted: Dictionary = {} # machine that works at the speed of its shaft -> where _out has it
var _lamps: Dictionary = {} # cell -> what its lamp shows
var _views: Array[Array] = [] # [cell, model, output index of the input half, of the output half, posed once?]
var _acc: float = 0.0
var _dirty: bool = true
var _moved: bool = false
var _core_ok: bool = false


func setup(game_session: GameSession, builder: BuildManager) -> void:
	session = game_session
	build = builder
	logistics = Logistics.new(session)
	plant = PlantSim.new(self)
	build.under_car = func(c: Vector2i) -> bool: return plant.trains.stands_on(c) or not FleetUnit.at(session, c).is_empty()
	logistics.arms = Arms.new(logistics, plant)
	build.buildings_changed.connect(mark_dirty)
	mark_dirty()


## Call after any change of machines, links or controls.
func mark_dirty() -> void:
	_dirty = true


func set_crank_driven(cell: Vector2i, on: bool) -> void:
	if on:
		_driven[cell] = true
	else:
		_driven.erase(cell)


func is_crank_driven(cell: Vector2i) -> bool:
	return _driven.has(cell)


func release_all() -> void:
	_driven.clear()


## These two pairs hold each other; without this a closed world would stay in memory.
func _exit_tree() -> void:
	if logistics != null:
		logistics.arms = null
	if plant != null:
		plant.current = null
		plant.trains = null
		plant.heat = null


func _physics_process(delta: float) -> void:
	_moved = _run(delta) or _moved


## Models move once per drawn frame, however many ticks it took.
func _process(_delta: float) -> void:
	if _moved:
		_moved = false
		_animate()


## Advance the simulation by `delta` seconds (fixed ticks). Public so tests can drive it.
func advance(delta: float) -> void:
	if _run(delta):
		_animate()


func _run(delta: float) -> bool:
	_acc = minf(_acc + delta, TICK * MAX_TICKS_PER_FRAME)
	var ran: bool = false
	while _acc >= TICK - 1.0e-9:
		_acc -= TICK
		_tick()
		ran = true
	return ran


func _tick() -> void:
	if session == null:
		return
	if _dirty:
		_rebuild()
	ticks_run += 1
	if not _core_ok:
		return
	_gather_inputs()
	var out: PackedFloat64Array = SimBridge.net_step(_inputs, 1, slot)
	if out.size() != net.cell_of_node.size() * OUT:
		_core_ok = false
		AppLog.error("sim", "the mechanics core refused a step")
		return
	_out = out
	_process_machines()
	for cell: Vector2i in _plant_driven:
		var s: int = (net.node_of[cell] as Vector2i).x * OUT
		plant.drawn[cell] = float(plant.drawn.get(cell, 0.0)) + maxf(_out[s + 4] * _out[s], 0.0) * TICK
	for cell: Vector2i in plant.loads: # what a dynamo's shaft really received
		if BuildingDB.like(session.buildings[cell]["kind"]) == "small_dynamo":
			plant.drawn[cell] = float(plant.drawn.get(cell, 0.0)) + absf(float(plant.loads[cell]) * _out[(net.node_of[cell] as Vector2i).x * OUT]) * TICK
	if session.mode == GameSession.MODE_LAB and ticks_run % 6 == 0:
		Fixtures.step(self)
	if ticks_run % PlantSim.TICKS == 3:
		plant.step()
	else:
		plant.boards.tick()
	if ticks_run % Logistics.TICKS == 0:
		logistics.step(func(cell: Vector2i) -> float: return absf(rpm_of(cell)))
		_sample_history()
	if ticks_run % 600 == 0:
		stats.sample()


func _rebuild() -> void:
	_dirty = false
	rebuilds += 1
	store_spin()
	net = MechNetwork.solve(session.buildings, session.spin)
	_meta = SimBridge.net_build(net.nodes, net.edges, slot)
	_core_ok = _meta.size() == 2 + 2 * net.cell_of_node.size() and _meta[0] == 0
	if not _core_ok:
		AppLog.error("sim", "the mechanics core refused the machines (%d)" % (_meta[0] if not _meta.is_empty() else -999))
	net_count = _meta[1] if _core_ok else 0
	_out = PackedFloat64Array()
	_out.resize(net.cell_of_node.size() * OUT)
	_inputs.resize(net.cell_of_node.size() * 3)
	_flow.clear()
	_drivers.clear()
	_plant_driven.clear()
	_loaded.clear()
	_carriers.clear()
	_shafted.clear()
	_rich.clear()
	_ground.clear()
	_lamps.clear()
	for cell: Vector2i in net.node_of:
		var kind: String = BuildingDB.like(session.buildings[cell]["kind"])
		if kind in ["conveyor", "conveyor_corner", "inclined_conveyor"]:
			_carriers[cell] = net.node_of[cell].y * 3 + 1
		elif kind in ["load", "brake", "small_dynamo", "beam_water_pump"] or BuildingDB.is_station(kind):
			_loaded[cell] = net.node_of[cell].y * 3 + 1
			var info: Dictionary = BuildingDB.INFO[session.buildings[cell]["kind"]]
			if not info.has("watts") and not info.has("shop"):
				_shafted[cell] = net.node_of[cell].y * OUT
	for cell: Vector2i in session.crushers:
		if session.buildings[cell].has("vein"):
			_note_patch(cell)
		elif BuildingDB.INFO[session.buildings[cell]["kind"]].has("levels"): # it looks at its ground again
			session.crushers[cell]["spent"] = false
	for i in net.cell_of_node.size():
		_out[i * OUT] = net.nodes[i * 6 + 4]
		_out[i * OUT + 1] = net.nodes[i * 6 + 5]
		var cell: Vector2i = net.cell_of_node[i]
		if int(net.nodes[i * 6 + 3]) != BuildingDB.SOURCE_NONE and _core_ok:
			(_drivers.get_or_add(_meta[2 + 2 * i], []) as Array).append(i)
			if int(net.nodes[i * 6 + 3]) >= BuildingDB.SOURCE_STEAM_CRANK and int(net.nodes[i * 6 + 3]) != EraThree.RIVER:
				_plant_driven.append(cell)
		if BuildingDB.like(session.buildings[cell]["kind"]) == "waterwheel":
			_flow[cell] = wheel_flow(build.chunks.gen, cell, int(session.buildings[cell]["rot"]))
	for cell: Vector2i in _driven.keys():
		if not session.buildings.has(cell):
			_driven.erase(cell)
	logistics.refresh()
	plant.refresh()
	_indicate_all()


## Water speed (m/s) that turns a wheel standing on `cell` forward; negative turns it backward.
static func wheel_flow(gen: WorldGen, cell: Vector2i, rot: int) -> float:
	var axis: Vector2 = Vector2(BuildingDB.dir_of(rot + 1))
	var cubes: float = 0.0 # power goes with v^3, so a wheel half in the stream gives half the power
	for side: float in [-0.4, 0.0, 0.4]:
		var p: Vector2 = Vector2(cell) + Vector2(0.5, 0.5) + Vector2(BuildingDB.dir_of(rot)) * (BuildingDB.WHEEL_X + side)
		cubes += pow(gen.flow(p.x, p.y).dot(axis), 3.0) / 3.0
	# The rim passes the water at the bottom, so it runs against the axle's right-hand rule.
	return -signf(cubes) * pow(absf(cubes), 1.0 / 3.0)


## Copies speeds and angles into the session: before every rebuild and before saving.
func store_spin() -> void:
	if net == null or _out.size() != net.cell_of_node.size() * OUT:
		return
	session.spin.clear()
	for i in net.cell_of_node.size():
		var cell: Vector2i = net.cell_of_node[i]
		if session.buildings.has(cell) and (_out[i * OUT] != 0.0 or _out[i * OUT + 1] != 0.0):
			session.spin[MechNetwork.key(cell, i - (net.node_of[cell] as Vector2i).x)] = Vector2(_out[i * OUT], _out[i * OUT + 1])


func _gather_inputs() -> void:
	_inputs.fill(0.0)
	for cell: Vector2i in _driven:
		if net.node_of.has(cell):
			_inputs[(net.node_of[cell] as Vector2i).x * 3] = 1.0
	for cell: Vector2i in _plant_driven:
		var at: int = (net.node_of[cell] as Vector2i).x * 3
		if int(BuildingDB.INFO[session.buildings[cell]["kind"]]["source"]) == EraThree.LINE:
			var line: Vector2 = plant.fluids.line_of(cell) if BuildingDB.INFO[session.buildings[cell]["kind"]].has("fluid") else plant.stand_line(cell) if BuildingDB.INFO[session.buildings[cell]["kind"]].has("stand") else plant.current.line_of(cell)
			_inputs[at] = line.x
			_inputs[at + 2] = line.y
		else:
			_inputs[at] = plant.input_of(cell)
	for cell: Vector2i in _flow:
		_inputs[(net.node_of[cell] as Vector2i).x * 3] = _flow[cell]
	var all: Dictionary = session.buildings
	for cell: Vector2i in _carriers:
		_inputs[_carriers[cell]] = 0.4 * (Logistics.items_of(all[cell])).size()
	for cell: Vector2i in _loaded:
		_inputs[_loaded[cell]] = load_of(cell)


## Resisting torque a machine asks for right now, N*m.
func load_of(cell: Vector2i) -> float:
	var b: Dictionary = session.buildings[cell]
	match BuildingDB.like(b["kind"]):
		"load":
			return BuildingDB.LOAD_BLOCK_NM
		"brake":
			return BuildingDB.BRAKE_NM if b.get("on", false) else 0.0
		"small_dynamo", "beam_water_pump":
			return plant.loads.get(cell, 0.0)
	var e: Dictionary = session.crushers.get(cell, {})
	return float(Processing.recipe_of(e)["load"]) * float(session.rules["load"]) if not e.is_empty() and Processing.can_work(e) else 0.0


func _process_machines() -> void:
	for cell: Vector2i in session.crushers:
		var e: Dictionary = session.crushers[cell]
		var b: Dictionary = session.buildings[cell]
		if BuildingDB.INFO[b["kind"]].has("fire"):
			continue # PlantSim heats those
		var turns: float = _out[_shafted[cell]] * RPM if _shafted.has(cell) else speed_of(cell)
		if turns == 0.0:
			continue
		var runs: int = Processing.step(session, e, turns * float(_rich.get(cell, 1.0)), 1, _dig.bind(cell) if b.has("vein") else _shift.bind(cell) if Processing.recipe_of(e).get("vein") == "earth" else Callable())
		if runs > 0:
			finished(cell, runs)


## A drill takes what it brings up out of the open patch below it, and stops when that is used up.
func _dig(cell: Vector2i) -> bool:
	var id: String = session.buildings[cell]["vein"]
	var ok: bool = false
	if Fields.is_id(id):
		var e: Dictionary = session.crusher_entry(cell)
		var out: Dictionary = Processing.recipe_of(e)["out"]
		var item: String = out.keys()[0]
		var got: int = build.chunks.dig(id, int(out[item]), depth_of(cell))
		ok = got == int(out[item])
		if not ok and got > 0: # the last pieces are less than a run
			Processing._change(e["out"], item, got)
			e["sum"] = int(e.get("sum", 0)) + got
	else:
		ok = build.chunks.draw(id)
	_note_patch(cell)
	return ok


## What an excavator has before it, see Earthworks.survey.
func ground_of(cell: Vector2i) -> Dictionary:
	if not _ground.has(cell):
		var b: Dictionary = session.buildings[cell]
		var at: Array = Earthworks.square(cell, b)
		_ground[cell] = Earthworks.survey(build, at[0], at[1], Earthworks.level_of(build, cell), BuildingDB.INFO[b["kind"]]["levels"][1])
	return _ground[cell]


## A run of an excavator: earth off the high places, into the low ones when it can fill. False when nothing is left.
func _shift(cell: Vector2i) -> bool:
	var e: Dictionary = session.crusher_entry(cell)
	var many: int = Processing.recipe_of(e)["out"]["soil"]
	var work: Dictionary = ground_of(cell)
	var fills: bool = BuildingDB.INFO[session.buildings[cell]["kind"]].has("fills")
	var got: float = Earthworks.cut(build, work, many)
	var full: bool = got >= many - 0.001
	var out: Dictionary = e["out"]
	var had: int = int(out.get("soil", 0)) + (many if full else floori(got + 0.001)) # a part of a cubic metre at the very end is nobody's
	if fills:
		had -= ceili(Earthworks.fill(build, work, mini(many, had)) - 0.001)
	if full:
		out["soil"] = had - many # Processing.finish puts them on top
		session.count_stat("levelled_m3", many)
		return true
	session.count_stat("levelled_m3", floori(got + 0.001))
	out["soil"] = clampi(had, 0, Processing.limit(e))
	if had <= 0:
		out.erase("soil")
	e["spent"] = work["cut"].is_empty() and (not fills or had <= 0 or work["low"].is_empty())
	if not e["spent"]: # it goes on filling with what it holds
		e["done"] = maxi(int(e["done"]) - RecipeDB.work(e["recipe"]), 0)
	return false


## How many layers of the ground a drill reaches.
func depth_of(cell: Vector2i) -> int:
	return Drills.depth(session.buildings[cell]["kind"])


func _note_patch(cell: Vector2i) -> void:
	var id: String = session.buildings[cell]["vein"]
	if Fields.is_id(id):
		var f: Dictionary = build.chunks.field(id)
		_rich[cell] = f.get("quality", 1.0)
		session.crusher_entry(cell)["spent"] = f.is_empty() or Fields.within(f, session.depleted, depth_of(cell)) <= 0
		return
	session.crusher_entry(cell)["spent"] = build.chunks.left(id, RecipeDB.RECIPES[session.crusher_entry(cell)["recipe"]]["vein"]) <= 0


## Turns a machine works with, rpm. Steam moves an assembler without a shaft.
func speed_of(cell: Vector2i) -> float:
	var info: Dictionary = BuildingDB.INFO[session.buildings[cell]["kind"]]
	if info.has("shop") and (info.has("digs") or info.has("levels")):
		return (plant.boards.runs[cell] as DrillUnit).turns if plant.boards.runs.get(cell) is DrillUnit else 0.0
	if not info.has("watts"):
		return rpm_of(cell)
	var b: Dictionary = session.buildings[cell]
	if speed_of_steam(cell) > 0.0:
		plant.use_steam(b, float(info["watts"]) * TICK)
	return speed_of_steam(cell)


## The same for a machine that steam works directly, without using any.
func speed_of_steam(cell: Vector2i) -> float:
	var b: Dictionary = session.buildings[cell]
	return 60.0 if float(b.get("steam", 0.0)) >= float(BuildingDB.INFO[b["kind"]]["watts"]) and Processing.can_work(session.crusher_entry(cell)) else 0.0


func finished(cell: Vector2i, runs: int) -> void:
	var kind: String = session.buildings[cell]["kind"]
	var out: Dictionary = Processing.recipe_of(session.crushers[cell])["out"]
	var by: Array = source_kinds(cell).map(func(k: String) -> String: return "small_motor" if int(BuildingDB.INFO[k]["source"]) == EraThree.LINE else BuildingDB.like(k))
	session.count_stat("worked:" + kind, runs)
	if kind == "quarry_machine" or Drills.tier(kind) >= 5:
		session.count_stat("worked:big_drill", runs)
	if EraThree.ELECTRIFIED.has(kind):
		session.count_stat("worked:electric", runs)
	elif kind in ["resistance_furnace", "electric_arc_furnace"]:
		session.count_stat("worked:electric_furnace", runs)
	stats.finished(cell, runs)
	if session.crushers[cell].has("left"):
		Orders.finished(session, session.crushers[cell], runs)
	for id: String in out:
		var made: int = runs * int(out[id])
		session.count_stat("made:" + id, made)
		Designs.counted(session, id, made)
		if kind in ["assembler", "steam_assembler", "industrial_assembler", "electric_assembler"]:
			session.count_stat("assembled:" + id, made)
		for how: Array in [["waterwheel", "made_by_water"], ["steam_crank", "made_by_steam"], ["steam_engine", "made_by_steam"], ["small_motor", "made_by_current"]]:
			if by.has(how[0]):
				session.count_stat(how[1], made)
		produced.emit(cell, id, made)


# ---------------------------------------------------------------- views

func _animate() -> void:
	if net == null or _dirty:
		return
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	var eye: Vector3 = cam.global_position if cam != null else Vector3.ZERO
	var ahead: Vector3 = -cam.global_basis.z if cam != null else Vector3.ZERO
	var frame: int = Engine.get_process_frames()
	var i: int = 0
	for v: Array in _views:
		i += 1
		if i % LAMP_TICKS == ticks_run % LAMP_TICKS:
			_indicate(v[0])
		var node: Node3D = v[1]
		if cam != null:
			var to: Vector3 = node.position - eye
			if absf(to.x) > SEEN or absf(to.z) > SEEN or to.dot(ahead) < -4.0: # far away, or behind the viewer
				continue
			if v[4] and (i + frame) % 4 != 0 and to.length_squared() > NEAR * NEAR:
				continue
		if not v[4] or _out[v[2]] != 0.0 or _out[v[3]] != 0.0:
			v[4] = true
			BuildManager.models.animate(node, _out[v[3] + 1], _out[v[2] + 1])


func _indicate_all() -> void:
	if blind:
		return
	_views.clear()
	for cell: Vector2i in net.node_of:
		if build.nodes.has(cell):
			var n: Vector2i = net.node_of[cell]
			_views.append([cell, build.nodes[cell], n.x * OUT, n.y * OUT, false])
			_indicate(cell)


func _indicate(cell: Vector2i) -> void:
	var shows: String = lamp_state(cell)
	if _lamps.get(cell) != shows:
		_lamps[cell] = shows
		var linked: bool = not (net.joined[cell] as Array).is_empty()
		BuildManager.models.set_state(build.nodes[cell], shows)
		BuildManager.models.set_connections(build.nodes[cell], linked, linked)


func lamp_state(cell: Vector2i) -> String:
	if not _core_ok or fault_of(cell) != "":
		return "invalid"
	var n: Vector2i = net.node_of[cell]
	if _out[n.x * OUT + 5] != 0.0 or _out[n.y * OUT + 5] != 0.0:
		return "stalled"
	return "running" if _out[n.x * OUT] != 0.0 or _out[n.y * OUT] != 0.0 else "idle"


func _sample_history() -> void:
	if watched is Vector2i and net.node_of.has(watched):
		history.append(Vector2(absf(rpm_of(watched)), absf(_out[(net.node_of[watched] as Vector2i).y * OUT + 2])))
		if history.size() > HISTORY:
			history.remove_at(0)


## The machine whose speed and torque history is recorded (null for none).
func watch(cell: Variant) -> void:
	if cell != watched:
		watched = cell
		history.clear()


# ---------------------------------------------------------------- queries

func has_native() -> bool:
	return _core_ok


## Signed speed of the output half, rpm.
func rpm_of(cell: Vector2i) -> float:
	if net == null or not net.node_of.has(cell):
		return 0.0
	return _out[(net.node_of[cell] as Vector2i).y * OUT] * RPM


func angle_of(cell: Vector2i) -> float:
	if net == null or not net.node_of.has(cell):
		return 0.0
	return _out[(net.node_of[cell] as Vector2i).y * OUT + 1]


## Questions asked between a change and the next tick must see the machines as they are now.
func refresh() -> void:
	if _dirty and session != null:
		_rebuild()


## Why the line of this machine cannot run at all, or "".
func fault_of(cell: Vector2i) -> String:
	refresh()
	if not _core_ok:
		return "The mechanics core is not running"
	var n: Vector2i = net.node_of[cell]
	return MechNetwork.status_text(_meta[3 + 2 * n.x])


func network_of(cell: Vector2i) -> int:
	refresh()
	return _meta[2 + 2 * (net.node_of[cell] as Vector2i).x] if _core_ok and net.node_of.has(cell) else -1


## Kinds of the power sources on this machine's line.
func source_kinds(cell: Vector2i) -> Array:
	refresh()
	return (_drivers.get(network_of(cell), []) as Array).map(func(s: int) -> String: return session.buildings[net.cell_of_node[s]]["kind"])


## Everything the inspector shows about a turning machine. Torques are N*m, power W.
##   demand      what the loads behind this point ask for
##   torque      what is really delivered here
##   source      {} or {kind, torque, demand, power, stall, peak, input, count}: this machine when it is a
##               source, else the strongest one; power and peak are those of all sources together
func readings(cell: Vector2i) -> Dictionary:
	refresh()
	if net == null or not net.node_of.has(cell):
		return {}
	var n: Vector2i = net.node_of[cell]
	var a: int = n.x * OUT
	var b: int = n.y * OUT
	var r: Dictionary = {
		"rpm_in": _out[a] * RPM, "rpm": _out[b] * RPM,
		"torque": absf(_out[b + 2]), "torque_in": absf(_out[a + 2]), "demand": _out[b + 3],
		"power": absf(_out[b] * _out[b + 2]), "power_in": absf(_out[a] * _out[a + 2]),
		"stalled": _out[a + 5] != 0.0 or _out[b + 5] != 0.0,
		"slipping": _out[a + 6] != 0.0 or _out[b + 6] != 0.0,
		"energy": 0.5 * float(BuildingDB.INFO[session.buildings[cell]["kind"]]["inertia"]) * _out[b] * _out[b],
		"network": network_of(cell), "source": {},
	}
	var best: float = -1.0
	for s: int in (_drivers.get(r["network"], []) if _core_ok else []):
		var curve: PackedFloat64Array = _curve(s)
		var power: float = absf(_out[s * OUT + 4] * _out[s * OUT])
		var all: Dictionary = r["source"]
		var rank: float = INF if net.cell_of_node[s] == cell else curve[2]
		if rank > best:
			best = rank
			r["source"] = {"kind": session.buildings[net.cell_of_node[s]]["kind"], "torque": absf(_out[s * OUT + 4]),
				"demand": _out[s * OUT + 3], "own": power, "stall": curve[0], "peak": all.get("peak", 0.0), "power": all.get("power", 0.0),
				"input": _inputs[s * 3], "count": all.get("count", 0)}
		r["source"]["peak"] += curve[2]
		r["source"]["power"] += power
		r["source"]["count"] += 1
	return r


## Greatest torque, speed without load and greatest power of the source at a node now.
func _curve(s: int) -> PackedFloat64Array:
	if int(net.nodes[s * 6 + 3]) != EraThree.LINE:
		return SimBridge.source_curve(int(net.nodes[s * 6 + 3]), _inputs[s * 3])
	var most: float = absf(_inputs[s * 3])
	var free: float = most / maxf(_inputs[s * 3 + 2], 1.0e-9) if most > 0.0 else 0.0
	return PackedFloat64Array([most, free, most * free * 0.25])


## One line saying what a machine is doing and, when it is not working, exactly why.
func diagnose(cell: Vector2i) -> String:
	refresh()
	if session.buildings[cell].has("fixture"):
		return Fixtures.say(session.buildings[cell])
	var text: String = ShaftText.diagnose(self, cell) if net.node_of.has(cell) else PlantText.diagnose(self, cell)
	if text.begins_with("OUTPUT BLOCKED") and session.crushers.has(cell): # and where it is stuck
		var to: Vector2i = BuildingDB.ahead_of(cell, session.buildings[cell])
		to = session.covers.get(to, to)
		if session.buildings.has(to) and to != cell:
			var name_: String = BuildingDB.display_name(session.buildings[to]["kind"]).to_lower()
			text += " In front of it is the %s%s." % [name_, ": " + logistics.diagnose(to) if BuildingDB.MOVERS.has(session.buildings[to]["kind"]) or BuildingDB.is_crate(session.buildings[to]["kind"]) else ""]
		else:
			text += " Nothing stands in front of it to take it."
	return text
