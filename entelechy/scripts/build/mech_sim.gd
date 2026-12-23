class_name MechSim
extends Node
## Runs all machinery at a fixed 60 Hz. It owns NO physics: speeds, torques, stalls and
## processing progress come from SimBridge (native MechanicalBridge). This class feeds the core
## (which crank is held, how fast the river runs, which loads are on) and reads the result.
##
## Off-screen policy: every machine keeps running in real time however far away the player is.
## Nothing runs while the game is paused or closed.

signal produced(cell: Vector2i, item: String, amount: int)

const TICK: float = 1.0 / 60.0
const MAX_TICKS_PER_FRAME: int = 5
const OUT: int = 7 # doubles per node from net_step
const RPM: float = 60.0 / TAU
const LOADS: PackedStringArray = ["load", "brake", "conveyor", "crusher", "sawmill"] # see load_of()
const SEEN: float = 160.0 # m from the camera within which machines are animated
const HISTORY: int = 120 # samples kept for the inspected machine, 10 per second

var session: GameSession = null
var build: BuildManager = null
var logistics: Logistics = null
var net: MechNetwork = null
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
var _driver: Dictionary = {} # network id -> node index of its source
var _loaded: Array[Vector2i] = [] # machines that can resist
var _lamps: Dictionary = {} # cell -> what its lamp shows
var _acc: float = 0.0
var _dirty: bool = true
var _core_ok: bool = false


func setup(game_session: GameSession, builder: BuildManager) -> void:
	session = game_session
	build = builder
	logistics = Logistics.new(session)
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


func _physics_process(delta: float) -> void:
	advance(delta)


## Advance the simulation by `delta` seconds (fixed ticks). Public so tests can drive it.
func advance(delta: float) -> void:
	_acc = minf(_acc + delta, TICK * MAX_TICKS_PER_FRAME)
	var ran: bool = false
	while _acc >= TICK - 1.0e-9:
		_acc -= TICK
		_tick()
		ran = true
	if ran:
		_animate()


func _tick() -> void:
	if session == null:
		return
	if _dirty:
		_rebuild()
	ticks_run += 1
	if not _core_ok:
		return
	_gather_inputs()
	var out: PackedFloat64Array = SimBridge.net_step(_inputs, 1)
	if out.size() != net.cell_of_node.size() * OUT:
		_core_ok = false
		AppLog.error("sim", "the mechanics core refused a step")
		return
	_out = out
	_process_machines()
	if ticks_run % Logistics.TICKS == 0:
		logistics.step(func(cell: Vector2i) -> float: return absf(rpm_of(cell)))
		_sample_history()


func _rebuild() -> void:
	_dirty = false
	rebuilds += 1
	store_spin()
	net = MechNetwork.solve(session.buildings, session.spin)
	_meta = SimBridge.net_build(net.nodes, net.edges)
	_core_ok = _meta.size() == 2 + 2 * net.cell_of_node.size() and _meta[0] == 0
	if not _core_ok:
		AppLog.error("sim", "the mechanics core refused the machines (%d)" % (_meta[0] if not _meta.is_empty() else -999))
	net_count = _meta[1] if _core_ok else 0
	_out = PackedFloat64Array()
	_out.resize(net.cell_of_node.size() * OUT)
	_inputs.resize(net.cell_of_node.size() * 2)
	_flow.clear()
	_driver.clear()
	_loaded.clear()
	_lamps.clear()
	for cell: Vector2i in net.node_of:
		if LOADS.has(session.buildings[cell]["kind"]):
			_loaded.append(cell)
	for i in net.cell_of_node.size():
		_out[i * OUT] = net.nodes[i * 6 + 4]
		_out[i * OUT + 1] = net.nodes[i * 6 + 5]
		var cell: Vector2i = net.cell_of_node[i]
		if int(net.nodes[i * 6 + 3]) != BuildingDB.SOURCE_NONE and _core_ok:
			_driver[_meta[2 + 2 * i]] = i
		if session.buildings[cell]["kind"] == "waterwheel":
			_flow[cell] = wheel_flow(build.chunks.gen, cell, int(session.buildings[cell]["rot"]))
	for cell: Vector2i in _driven.keys():
		if not session.buildings.has(cell):
			_driven.erase(cell)
	logistics.refresh()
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
			_inputs[(net.node_of[cell] as Vector2i).x * 2] = 1.0
	for cell: Vector2i in _flow:
		_inputs[(net.node_of[cell] as Vector2i).x * 2] = _flow[cell]
	for cell: Vector2i in _loaded:
		_inputs[(net.node_of[cell] as Vector2i).y * 2 + 1] = load_of(cell)


## Resisting torque a machine asks for right now, N*m.
func load_of(cell: Vector2i) -> float:
	var b: Dictionary = session.buildings[cell]
	match String(b["kind"]):
		"load":
			return BuildingDB.LOAD_BLOCK_NM
		"brake":
			return BuildingDB.BRAKE_NM if b.get("on", false) else 0.0
		"conveyor":
			return 0.4 * (b.get("items", []) as Array).size()
		"crusher", "sawmill":
			return float(BuildingDB.PROCESS[b["kind"]]["load"]) if _can_work(cell, b["kind"]) else 0.0
	return 0.0


func _can_work(cell: Vector2i, kind: String) -> bool:
	var e: Dictionary = session.crusher_entry(cell)
	return int(e["hopper"]) > 0 and int(e["output"]) + int(BuildingDB.PROCESS[kind]["yield"]) <= GameSession.HOPPER_MAX


func _process_machines() -> void:
	for cell: Vector2i in session.crushers:
		if not net.node_of.has(cell):
			continue
		var kind: String = session.buildings[cell]["kind"]
		var rpm: float = rpm_of(cell)
		if rpm == 0.0 or not _can_work(cell, kind):
			continue
		var e: Dictionary = session.crushers[cell]
		var state: PackedInt64Array = e["state"]
		var next: PackedInt64Array = SimBridge.crusher_step(state, rpm, 1)
		if next.size() != GameSession.CRUSHER_STATE_SIZE:
			continue
		var done: int = mini(int(next[2]) - int(state[2]), int(e["hopper"]))
		e["state"] = next
		session.dirty = true
		if done > 0:
			var made: int = done * int(BuildingDB.PROCESS[kind]["yield"])
			e["hopper"] = int(e["hopper"]) - done
			e["output"] = int(e["output"]) + made
			var item: String = BuildingDB.PROCESS[kind]["out"]
			session.count_stat("made:" + item, made)
			if source_kind(cell) == "waterwheel":
				session.count_stat("made_by_water", made)
			produced.emit(cell, item, made)


# ---------------------------------------------------------------- views

func _animate() -> void:
	if net == null:
		return
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	var eye: Vector3 = cam.global_position if cam != null else Vector3.ZERO
	for cell: Vector2i in net.node_of:
		if cam != null and maxf(absf(cell.x - eye.x), absf(cell.y - eye.z)) > SEEN:
			continue
		var n: Vector2i = net.node_of[cell]
		if build.nodes.has(cell) and (build.nodes[cell] as Node3D).visible:
			var turning: bool = _out[n.x * OUT] != 0.0 or _out[n.y * OUT] != 0.0
			var node: Node3D = build.nodes[cell]
			if turning or not node.has_meta("posed"):
				node.set_meta("posed", true)
				BuildManager.models.animate(node, _out[n.y * OUT + 1], _out[n.x * OUT + 1])
	if ticks_run % 12 == 0:
		_indicate_all()


func _indicate_all() -> void:
	for cell: Vector2i in net.node_of:
		if build.nodes.has(cell):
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


## Kind of the power source on this machine's line, "" when there is none.
func source_kind(cell: Vector2i) -> String:
	refresh()
	var id: int = network_of(cell)
	return String(session.buildings[net.cell_of_node[_driver[id]]]["kind"]) if _driver.has(id) else ""


## Everything the inspector shows about a turning machine. Torques are N*m, power W.
##   demand      what the loads behind this point ask for
##   torque      what is really delivered here
##   source      {} or {kind, torque, power, stall, peak, input}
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
	if _core_ok and _driver.has(r["network"]):
		var s: int = _driver[r["network"]]
		var kind: int = int(net.nodes[s * 6 + 3])
		var curve: PackedFloat64Array = SimBridge.source_curve(kind, _inputs[s * 2])
		r["source"] = {"kind": session.buildings[net.cell_of_node[s]]["kind"], "torque": absf(_out[s * OUT + 4]),
			"demand": _out[s * OUT + 3], "power": absf(_out[s * OUT + 4] * _out[s * OUT]),
			"stall": curve[0], "peak": curve[2], "input": _inputs[s * 2]}
	return r


## Progress 0..1 of the current piece, or -1 when the native side does not say.
func crusher_progress(cell: Vector2i) -> float:
	var full: int = SimBridge.crush_full()
	if full <= 0 or not session.crushers.has(cell):
		return -1.0
	return clampf(float(int(session.crushers[cell]["state"][1])) / float(full), 0.0, 1.0)


## Follows the shafts from a standing machine: an open clutch or a closed brake on the way, or "".
func _held_by(cell: Vector2i) -> String:
	var seen: Dictionary = {cell: true}
	var todo: Array[Vector2i] = [cell]
	var clutch: bool = false
	var brake: bool = false
	var source: bool = false
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		var b: Dictionary = session.buildings[c]
		source = source or int(BuildingDB.INFO[b["kind"]].get("source", 0)) != 0
		brake = brake or (b["kind"] == "brake" and b.get("on", false))
		if b["kind"] == "clutch" and not b.get("on", true):
			clutch = true
			continue
		for n: Vector2i in net.joined[c]:
			if not seen.has(n):
				seen[n] = true
				todo.append(n)
	if not source and clutch:
		return "NO POWER: a clutch on this line is open"
	return "HELD: a brake on this line is applied" if brake else ""


## One line saying what a machine is doing and, when it is not working, exactly why.
func diagnose(cell: Vector2i) -> String:
	refresh()
	var b: Dictionary = session.buildings[cell]
	var kind: String = b["kind"]
	if not net.node_of.has(cell):
		return logistics.diagnose(cell) if BuildingDB.group(kind) == "Logistics" else ""
	if fault_of(cell) != "":
		return "BLOCKED: " + fault_of(cell)
	var r: Dictionary = readings(cell)
	var src: Dictionary = r["source"]
	if BuildingDB.PROCESS.has(kind):
		var e: Dictionary = session.crusher_entry(cell)
		if int(e["output"]) + int(BuildingDB.PROCESS[kind]["yield"]) > GameSession.HOPPER_MAX:
			return "STOPPED: output is full. Collect it or lead it away."
		if int(e["hopper"]) <= 0:
			return "WAITING: no %s to work on" % ItemDB.item_name(BuildingDB.PROCESS[kind]["in"]).to_lower()
	if kind == "brake" and b.get("on", false):
		return "BRAKE ON: holding the shaft"
	if bool(r["stalled"]):
		if not src.is_empty() and float(src["demand"]) > float(src["stall"]):
			return "STALLED: the load needs %.0f N·m at the %s, which gives at most %.0f N·m" % [
				src["demand"], BuildingDB.display_name(src["kind"]).to_lower(), src["stall"]]
		return "STALLED: too much load behind this point"
	if bool(r["slipping"]):
		return "SLIPPING: more torque asked than this coupling can hold"
	if kind == "clutch" and not b.get("on", true):
		return "CLUTCH OPEN: the far side gets no power"
	if absf(float(r["rpm"])) < 0.5 and absf(float(r["rpm_in"])) < 0.5:
		if net.hints.has(cell):
			return "NOT CONNECTED: " + String(net.hints[cell])
		if src.is_empty():
			return "NO POWER: no source reaches this machine" if not (net.joined[cell] as Array).is_empty() else "NOT CONNECTED"
		var held: String = _held_by(cell)
		if held != "":
			return held
		if src["kind"] == "crank" and float(src["input"]) == 0.0:
			return "IDLE: nobody is turning the crank"
		if src["kind"] == "waterwheel" and absf(float(src["input"])) < BuildingDB.WHEEL_MIN_FLOW:
			return "IDLE: the water here does not flow"
		return "IDLE"
	if BuildingDB.PROCESS.has(kind) and absf(float(r["rpm"])) < 5.0:
		return "TOO SLOW: needs at least 5 rpm"
	return "RUNNING"
