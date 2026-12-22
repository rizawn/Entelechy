class_name MechSim
extends Node
## Orchestrates the mechanical chains at a fixed 60 Hz. It owns NO physics: every speed,
## torque, power and crusher-progress number comes from SimBridge (native MechanicalBridge).
## When the native side is missing the machines stay still and report "unavailable".
##
## Per chain, a snapshot is exposed to the UI:
##   {status, reason, driven, rpm, torque, power, available, stalled, crusher: Vector2i}

signal crushed(cell: Vector2i)

const TICK: float = 1.0 / 60.0
const MAX_TICKS_PER_FRAME: int = 5

var session: GameSession = null
var build: BuildManager = null
var chains: Array[Dictionary] = []
var by_cell: Dictionary = {}
var snapshots: Array[Dictionary] = []

var _driven: Dictionary = {} # crank cell -> bool
var _element_rpm: Array = [] # per chain: Array[float]
var _angles: Dictionary = {} # cell -> float
var _acc: float = 0.0
var _structure_dirty: bool = true
var _sig: Array[String] = [] # per chain: last (structure+driven) signature
var ticks_run: int = 0


func setup(game_session: GameSession, builder: BuildManager) -> void:
	session = game_session
	build = builder
	build.buildings_changed.connect(mark_dirty)
	mark_dirty()


func mark_dirty() -> void:
	_structure_dirty = true


func set_crank_driven(cell: Vector2i, on: bool) -> void:
	if bool(_driven.get(cell, false)) != on:
		_driven[cell] = on


func is_crank_driven(cell: Vector2i) -> bool:
	return bool(_driven.get(cell, false))


func release_all() -> void:
	_driven.clear()


func _physics_process(delta: float) -> void:
	advance(delta)


## Advance the simulation by `delta` seconds (fixed ticks). Public so tests can drive it.
func advance(delta: float) -> void:
	_acc = minf(_acc + delta, TICK * MAX_TICKS_PER_FRAME)
	while _acc >= TICK:
		_acc -= TICK
		_tick()


func _tick() -> void:
	if session == null:
		return
	if _structure_dirty:
		_rebuild()
	ticks_run += 1
	for i in chains.size():
		_refresh_chain(i)
		var chain: Dictionary = chains[i]
		var snap: Dictionary = snapshots[i]
		var rpms: Array = _element_rpm[i]
		var cells: Array = chain["cells"]
		for k in cells.size():
			var r: float = rpms[k] if k < rpms.size() else 0.0
			if r != 0.0:
				var cell: Vector2i = cells[k]
				var a: float = fposmod(float(_angles.get(cell, 0.0)) + r * TAU / 60.0 * TICK, TAU)
				_angles[cell] = a
				build.set_angle(cell, a)
		if chain["status"] == ChainSolver.STATUS_OK:
			_step_crusher(chain, float(snap["rpm"]))


func _rebuild() -> void:
	_structure_dirty = false
	var solved: Dictionary = ChainSolver.solve(session.buildings)
	chains = solved["chains"]
	by_cell = solved["by_cell"]
	snapshots.clear()
	_element_rpm.clear()
	_sig.clear()
	for chain: Dictionary in chains:
		if chain["status"] == ChainSolver.STATUS_OK and SimBridge.available():
			_validate_native(chain)
		snapshots.append(_empty_snapshot(chain))
		_element_rpm.append([])
		_sig.append("")
	for cell: Vector2i in _driven.keys():
		if not session.buildings.has(cell):
			_driven.erase(cell)
	for cell: Vector2i in _angles.keys():
		if not session.buildings.has(cell):
			_angles.erase(cell)


func _empty_snapshot(chain: Dictionary) -> Dictionary:
	return {
		"status": chain["status"], "reason": chain["reason"], "driven": false,
		"rpm": 0.0, "torque": 0.0, "power": 0.0,
		"available": SimBridge.available(), "stalled": false,
		"crusher": chain["crusher"], "load_nm": float(chain["load_nm"]),
		"shafts": int(chain["shafts"]), "gears": int(chain["gears"]),
	}


## The native core has the last word on whether a spatially valid line is a valid network
## (ADR 002). Loads are sent as resisting shafts and a gear pair as two single gears. The
## native shaft/gear counts replace the solver's own. A rejection turns the chain invalid.
func _validate_native(chain: Dictionary) -> void:
	var kinds: PackedInt32Array = PackedInt32Array()
	var element_of: PackedInt32Array = PackedInt32Array() # native node index -> chain element
	var names: Array = chain["kinds"]
	for i in names.size():
		match String(names[i]):
			"crank":
				kinds.append(0)
				element_of.append(i)
			"shaft", "load":
				kinds.append(1)
				element_of.append(i)
			"gears":
				kinds.append(2)
				kinds.append(2)
				element_of.append(i)
				element_of.append(i)
			"crusher":
				kinds.append(3)
				element_of.append(i)
	var r: Dictionary = SimBridge.validate_network(kinds)
	if r.is_empty():
		_reject(chain, "The mechanics model did not answer for this line")
		return
	if int(r["status"]) != 0:
		var reason: String = SimBridge.status_text(int(r["status"]))
		var idx: int = int(r["error_index"])
		if idx >= 0 and idx < element_of.size():
			var cell: Vector2i = chain["cells"][element_of[idx]]
			reason += " (at %d, %d)" % [cell.x, cell.y]
		AppLog.debug("sim", "native rejected line from crank %s: status %d, node %d" % [
			chain["crank"], int(r["status"]), idx])
		_reject(chain, reason)
		return
	chain["shafts"] = int(r["shafts"])
	chain["gears"] = int(r["gears"])


func _reject(chain: Dictionary, reason: String) -> void:
	chain["status"] = ChainSolver.STATUS_INVALID
	chain["reason"] = reason
	chain["shafts"] = 0
	chain["gears"] = 0
	chain["load_nm"] = 0.0


## Re-query the native model only when the chain or its crank state changed.
func _refresh_chain(i: int) -> void:
	var chain: Dictionary = chains[i]
	var driven: bool = is_crank_driven(chain["crank"])
	var sig: String = "%s|%d|%d|%s|%s|%s" % [chain["status"], chain["shafts"], chain["gears"],
		chain["load_nm"], driven, SimBridge.available()]
	if sig == _sig[i]:
		return
	_sig[i] = sig
	var snap: Dictionary = _empty_snapshot(chain)
	snap["driven"] = driven
	var rpms: Array = []
	var cells: Array = chain["cells"]
	rpms.resize(cells.size())
	rpms.fill(0.0)
	if chain["status"] == ChainSolver.STATUS_OK and snap["available"]:
		var s: PackedFloat64Array = SimBridge.sample(chain["shafts"], chain["gears"], chain["load_nm"], driven)
		if s.size() == 3:
			snap["rpm"] = s[0]
			snap["torque"] = s[1]
			snap["power"] = s[2]
			snap["stalled"] = driven and SimBridge.is_stalled(chain["shafts"], chain["gears"], chain["load_nm"], driven)
			if s[0] != 0.0:
				for k in cells.size():
					var pc: Vector2i = ChainSolver.prefix_counts(chain, k)
					# Include the downstream shaft when sampling the gearbox output.
					if chain["kinds"][k] == "gears":
						pc.x += 1
					var ps: PackedFloat64Array = SimBridge.sample(pc.x, pc.y, 0.0, driven)
					rpms[k] = ps[0] if ps.size() == 3 else 0.0
		else:
			snap["status"] = ChainSolver.STATUS_INVALID
			snap["reason"] = "Simulation rejected this chain"
	elif chain["status"] == ChainSolver.STATUS_OK:
		snap["reason"] = "Simulation unavailable (native MechanicalBridge missing)"
	for k in cells.size():
		if build != null and build.nodes.has(cells[k]):
			var valid: bool = snap["status"] == ChainSolver.STATUS_OK
			var state: String = "invalid" if not valid else ("stalled" if snap["stalled"] else ("running" if rpms[k] != 0.0 else "idle"))
			MachineLoader.indicate(build.nodes[cells[k]], state, valid and k > 0, valid and k + 1 < cells.size())
	snapshots[i] = snap
	_element_rpm[i] = rpms


func _step_crusher(chain: Dictionary, rpm: float) -> void:
	var cell: Vector2i = chain["crusher"]
	if not session.crushers.has(cell):
		session.crusher_entry(cell)
	var e: Dictionary = session.crushers[cell]
	if rpm == 0.0 or int(e["hopper"]) <= 0 or not SimBridge.has_crusher_step():
		return
	# A full output buffer pauses the crusher (progress is kept) instead of destroying ore.
	if int(e["output"]) >= GameSession.HOPPER_MAX:
		return
	var state: PackedInt64Array = e["state"]
	var next: PackedInt64Array = SimBridge.crusher_step(state, rpm, 1)
	if next.size() != GameSession.CRUSHER_STATE_SIZE:
		return
	var done: int = int(next[2]) - int(state[2])
	e["state"] = next
	session.dirty = true
	if done > 0:
		var made: int = mini(done, int(e["hopper"]))
		e["hopper"] = int(e["hopper"]) - made
		e["output"] = int(e["output"]) + made
		crushed.emit(cell)


## ---------------------------------------------------------------- queries for UI / interaction

func snapshot_for(cell: Vector2i) -> Dictionary:
	if not by_cell.has(cell):
		return {}
	var idx: int = int(by_cell[cell]["chain"])
	if idx < 0 or idx >= snapshots.size():
		return {}
	var snap: Dictionary = snapshots[idx].duplicate()
	var element: int = int(by_cell[cell]["index"])
	var rpms: Array = _element_rpm[idx]
	snap["element_rpm"] = rpms[element] if element < rpms.size() else 0.0
	snap["chain"] = idx
	snap["index"] = element
	return snap


func angle_of(cell: Vector2i) -> float:
	return float(_angles.get(cell, 0.0))


## Crusher progress 0..1 of the current ore piece, or -1 when the native side does not say.
func crusher_progress(cell: Vector2i) -> float:
	var full: int = SimBridge.crush_full()
	if full <= 0 or not session.crushers.has(cell):
		return -1.0
	var st: PackedInt64Array = session.crushers[cell]["state"]
	return clampf(float(posmod(int(st[1]), full)) / float(full), 0.0, 1.0)
