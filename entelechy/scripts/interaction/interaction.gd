class_name Interaction
extends Node
## Picking, hover/prompt/inspector data, gathering, build mode and machine interaction.
## It owns no rendering: the HUD reads `prompt`, `inspector`, `build_kind` and the toast signal.

signal toast(text: String, level: int) # level: 0 info, 1 good, 2 bad
signal state_changed
## An action the game accepted: tree, rock, ore, bush, place, remove, feed or collect.
signal acted(action: String, pos: Vector3)
signal felled(pos: Vector3)
## The player opened a storage crate, a machine or a workbench.
signal crate_opened(cell: Vector2i)
signal machine_opened(cell: Vector2i)

const REACH_FP: float = 4.5
const REACH_ENG: float = 30.0
const BUILD_REACH_FP: float = 8.0
const BUILD_REACH_ENG: float = 45.0

var session: GameSession = null
var rig: CameraRig = null
var chunks: ChunkManager = null
var build: BuildManager = null
var sim: MechSim = null

var enabled: bool = false
## Chosen hotbar slot. What lies in it is in the hand: a tool, a material, or a thing to build.
var selected: int = 0
var build_kind: String = ""
var build_rot: int = 0
var prompt: String = ""
var inspector: Dictionary = {} # {title: String, lines: Array[String]}
var hover: Dictionary = {} # {type: "resource"|"building"|"cell", ...}

var _target_cell: Vector2i = Vector2i.ZERO
var _has_target: bool = false
var _place_ok: bool = false
var _place_reason: String = ""
var _gather_cd: float = 0.0
var _down: bool = false # button held: keep gathering, or keep placing on every new cell
var _last_cell: Vector2i = Vector2i(1 << 30, 1 << 30)
var _holding: Vector2i = Vector2i(1 << 30, 1 << 30)
var _holding_on: bool = false
var _hl_node: MeshInstance3D = null
var _ui_hover_fn: Callable = Callable()
var use: MachineUse = MachineUse.new(self)
var hand: BuildUse = BuildUse.new(self)


func setup(s: GameSession, r: CameraRig, c: ChunkManager, b: BuildManager, m: MechSim, ui_hover: Callable) -> void:
	session = s
	rig = r
	chunks = c
	build = b
	sim = m
	_ui_hover_fn = ui_hover
	# Resolve hover BEFORE the HUD reads it in the same frame (the HUD sits earlier in the tree,
	# so with the default priority the inspector showed last frame's target).
	process_priority = -100
	session.inventory.changed.connect(_sync_hand)


func set_enabled(on: bool) -> void:
	enabled = on
	if not on:
		release_primary()
		_down = false
		build.hide_preview()
		_clear_highlights()
		hover = {}
		prompt = ""
		inspector = {}


# ------------------------------------------------------------------ build mode

## Id of the item in the hand, "" for bare hands.
func held() -> String:
	return session.quick_id(selected)


## Picks a hotbar slot. Picking the active one again puts a thing to build away or takes it back.
func select_slot(i: int) -> void:
	var again: bool = i == selected and build_kind != ""
	use.belt_from = null
	selected = i
	build_kind = held() if not again and BuildingDB.is_placeable(held()) else ""
	if build_kind == "":
		build.hide_preview()
	state_changed.emit()


## Brings something the player owns into the hand and starts building with it.
func select_build(kind: String) -> bool:
	if not BuildingDB.is_placeable(kind):
		return false
	var slot: int = range(Inventory.QUICK).map(session.quick_id).find(kind)
	if slot < 0:
		slot = range(Inventory.QUICK).map(session.quick_id).find("")
		slot = selected if slot < 0 else slot
		if session.is_creative():
			session.hotbar[slot] = kind
		else:
			var from: int = range(Inventory.SIZE).map(session.inventory.id_at).find(kind)
			if from < 0:
				_toast("You have no %s" % BuildingDB.display_name(kind).to_lower(), 2)
				return false
			session.inventory.move(from, slot, session.inventory.count_at(from))
	build_kind = ""
	select_slot(slot)
	return true


## The hand follows its slot: the last piece was placed, or the player moved something there.
func _sync_hand() -> void:
	if build_kind != "" and held() != build_kind:
		build_kind = held() if BuildingDB.is_placeable(held()) else ""
		if build_kind == "":
			build.hide_preview()
		state_changed.emit()


func cancel_build() -> bool:
	if use.belt_from != null:
		use.belt_from = null
		return true
	if build_kind == "":
		return false
	build_kind = ""
	build.hide_preview()
	state_changed.emit()
	return true


func toggle_build() -> void:
	if build_kind != "":
		cancel_build()
	else:
		for i in Inventory.QUICK:
			var slot: int = (selected + i) % Inventory.QUICK
			if BuildingDB.is_placeable(session.quick_id(slot)):
				select_slot(slot)
				return
		_toast("Nothing to build in the hotbar", 0)


func rotate_build() -> void:
	build_rot = (build_rot + 1) % 4
	state_changed.emit()


# ------------------------------------------------------------------ input

func _unhandled_input(event: InputEvent) -> void:
	if not enabled or rig.is_switching():
		return
	if event.is_action_pressed("interact"):
		if event is InputEventKey:
			use_hovered()
		else:
			_down = true
			primary_press()
	elif event.is_action_released("interact"):
		_down = false
		release_primary()
	elif event.is_action_pressed("build_toggle"):
		toggle_build()
	elif event.is_action_pressed("build_rotate"):
		rotate_build()
	elif event.is_action_pressed("remove"):
		remove_hovered()
	elif event.is_action_pressed("build_level_up"):
		hand.change_level(1)
	elif event.is_action_pressed("build_level_down"):
		hand.change_level(-1)
	elif event.is_action_pressed("build_undo"):
		hand.undo_build()
	elif event.is_action_pressed("copy") and (rig.first_person or event is InputEventKey):
		hand.copy_hovered()
	elif event.is_action_pressed("configure"):
		var cell: Variant = hover.get("cell")
		if session.buildings.has(cell) and (BuildingDB.is_station(session.buildings[cell]["kind"]) or session.buildings[cell]["kind"] == "workbench"):
			machine_opened.emit(cell)
	elif rig.first_person and event.is_action_pressed("zoom_in"):
		select_slot(posmod(selected - 1, Inventory.QUICK))
	elif rig.first_person and event.is_action_pressed("zoom_out"):
		select_slot(posmod(selected + 1, Inventory.QUICK))
	else:
		for i in Inventory.QUICK:
			if event.is_action_pressed("hotbar_%d" % (i + 1)):
				select_slot(i)
				return


## The key acts on what the player looks at, also with something to build in the hand.
func use_hovered() -> void:
	var kind: String = build_kind
	build_kind = ""
	if kind != "":
		_update_hover()
	primary_press()
	if kind != "" and held() == kind:
		build_kind = kind


func _process(delta: float) -> void:
	_gather_cd = maxf(_gather_cd - delta, 0.0)
	if not enabled:
		return
	_update_hover()
	if _down and build_kind != "" and _has_target and _place_ok and _target_cell != _last_cell:
		hand.place()
	elif _down and build_kind == "" and hover.get("type") == "resource" and _gather_cd <= 0.0:
		_gather(hover["id"])
	if _holding_on and (not build.nodes.has(_holding) or not _in_reach(build.model_position(_holding), REACH_FP + 1.5 if rig.first_person else INF)):
		release_primary()


# ------------------------------------------------------------------ actions

## Drops a hover target that no longer exists (machine removed, chunk unloaded) so an
## action can never act on a stale target.
func _drop_stale_hover() -> void:
	var t: String = String(hover.get("type", ""))
	if t == "building":
		var cell: Vector2i = hover["cell"]
		if not session.buildings.has(cell) or String(session.buildings[cell]["kind"]) != String(hover["kind"]):
			hover = {}
	elif t == "part":
		if not session.structures.has(hover["part"]):
			hover = {}
	elif t == "resource":
		var src: Dictionary = chunks.get_resource(String(hover["id"]))
		if src.is_empty():
			hover = {}


func primary_press() -> void:
	_drop_stale_hover()
	if build_kind != "":
		if not _has_target:
			return
		if _place_ok:
			hand.place()
		elif session.buildings.has(_target_cell) and not BuildingDB.is_structure(build_kind) and _place_reason != "Too far away":
			_use_building(_target_cell, session.buildings[_target_cell]["kind"])
		else:
			_toast(_place_reason, 2)
		return
	var t: String = String(hover.get("type", ""))
	if t == "resource":
		_gather(String(hover["id"]))
	elif t == "building":
		_use_building(hover["cell"], String(hover["kind"]))
	elif t == "part" and BuildingDB.STRUCTURES[hover["kind"]].has("opens"):
		var key: Vector3i = hover["part"]
		build.toggle_part(key)
		acted.emit("operate", Vector3(key.x + 0.5, float(session.structures[key]["y"]), key.y + 0.5))


func _use_building(cell: Vector2i, kind: String) -> void:
	if kind == "crank":
		_holding = cell
		_holding_on = true
		sim.set_crank_driven(cell, true)
		if rig.first_person:
			rig.work_spot = use.crank_spot(cell)
	else:
		use.operate(cell, kind)


func release_primary() -> void:
	if _holding_on:
		sim.set_crank_driven(_holding, false)
	_holding_on = false
	_last_cell = Vector2i(1 << 30, 1 << 30)
	rig.work_spot = null


func is_cranking() -> bool:
	return _holding_on


func crank_cell() -> Vector2i:
	return _holding


func remove_hovered() -> void:
	var cell: Variant = null
	if build_kind != "" and _has_target and session.buildings.has(_target_cell):
		cell = _target_cell
	elif String(hover.get("type", "")) == "building":
		cell = hover["cell"]
	var part: Variant = hover.get("part")
	if cell == null and part != null:
		var pr: Dictionary = build.remove_part(part)
		_toast("Removed %s" % BuildingDB.display_name(String(pr["kind"])) if pr["ok"] else String(pr["reason"]), 0 if pr["ok"] else 2)
		if pr["ok"]:
			hover = {}
			acted.emit("remove", Vector3(part.x + 0.5, build.base_y(Vector2i(part.x, part.y)), part.y + 0.5))
		return
	if cell == null:
		_toast("Nothing to remove here", 2)
		return
	if _holding_on and _holding == cell:
		release_primary()
	var r: Dictionary = build.remove(cell)
	if r["ok"]:
		_toast("Removed %s" % BuildingDB.display_name(String(r["kind"])), 0)
		hover = {}
		acted.emit("remove", build.model_position(cell))
	else:
		_toast(String(r["reason"]), 2)


func _gather(id: String) -> void:
	if _gather_cd > 0.0:
		return
	var src: Dictionary = chunks.get_resource(id)
	if src.is_empty():
		return
	var def: Dictionary = ItemDB.RESOURCES[src["kind"]]
	var tool: Dictionary = ItemDB.TOOLS.get(held(), {"for": [], "wait": 0.0})
	var fitting: bool = (tool["for"] as Array).has(src["kind"])
	var got: Dictionary = {def["item"]: int(def["per_hit"])}
	got.merge(def["extra"])
	if not session.inventory.fits(got):
		_gather_cd = ItemDB.BARE_HANDS_WAIT
		_toast("No room for %s" % ItemDB.cost_text(got), 2)
		return
	var r: Dictionary = chunks.gather(id)
	if not r["ok"]:
		_toast(String(r["reason"]), 2)
		return
	_gather_cd = tool["wait"] if fitting else (0.45 if session.is_creative() else ItemDB.BARE_HANDS_WAIT)
	acted.emit(String(src["kind"]), src["pos"])
	if src["kind"] == "tree" and int(r["remaining"]) <= 0:
		felled.emit(src["pos"])
	for item: String in got:
		session.count_stat("gathered:" + item, session.inventory.add(item, int(got[item])))
	session.dirty = true
	_toast("+%s" % ItemDB.cost_text(got), 1)


func _toast(text: String, level: int) -> void:
	toast.emit(text, level)


# ------------------------------------------------------------------ hover

func _in_reach(pos: Vector3, limit: float) -> bool:
	var p: Vector3 = rig.stream_point()
	if rig.first_person:
		p += Vector3.UP * CameraRig.EYE_HEIGHT
	return p.distance_to(pos) <= limit


func _ui_blocked() -> bool:
	return _ui_hover_fn.is_valid() and bool(_ui_hover_fn.call())


func _update_hover() -> void:
	var old_prompt: String = prompt
	hover = {}
	prompt = ""
	inspector = {}
	_has_target = false
	var vp: Viewport = get_viewport()
	if vp == null or _ui_blocked() or rig.is_switching():
		_clear_highlights()
		build.hide_preview()
		return
	var ray: Dictionary = rig.pick_ray(vp.get_mouse_position())
	pick(ray["origin"], ray["dir"])
	if prompt != old_prompt:
		state_changed.emit()


## Resolve what a ray points at and fill hover/prompt/inspector. Public so tests can drive it.
func pick(origin: Vector3, dir: Vector3) -> void:
	hover = {}
	prompt = ""
	inspector = {}
	_has_target = false
	var fp: bool = rig.first_person
	if build_kind != "":
		_pick_build(origin, dir, fp)
		return
	build.hide_preview()
	var res: Dictionary = chunks.raycast_resources(origin, dir, rig.reach())
	var bld: Dictionary = build.raycast_buildings(origin, dir, rig.reach())
	var use_building: bool = not bld.is_empty() and (res.is_empty() or float(bld["t"]) <= float(res["t"]))
	if use_building:
		var bp: Vector3 = origin + dir.normalized() * float(bld["t"])
		if _in_reach(bp, REACH_FP + 1.0 if fp else REACH_ENG):
			if bld.has("part"):
				hover = {"type": "part", "part": bld["part"], "kind": bld["kind"]}
				var opens: bool = BuildingDB.STRUCTURES[bld["kind"]].has("opens")
				prompt = "%s%s   [X] remove" % ["[LMB] Open or close: " if opens else "", BuildingDB.display_name(bld["kind"])]
			else:
				hover = {"type": "building", "cell": bld["cell"], "kind": bld["kind"]}
				_describe_building(bld["cell"], String(bld["kind"]))
		else:
			prompt = "Too far away"
		_highlight_building(null if _holding_on else hover.get("part", hover.get("cell", null)))
		_highlight_resource(null)
		return
	_highlight_building(null)
	if not res.is_empty():
		var def: Dictionary = ItemDB.RESOURCES[res["kind"]]
		var in_reach: bool = _in_reach(res["pos"], REACH_FP if fp else REACH_ENG)
		var node_src: Dictionary = chunks.get_resource(String(res["id"]))
		_highlight_resource(node_src.get("node", null) if in_reach else null)
		hover = {"type": "resource", "id": res["id"], "kind": res["kind"]}
		var title: String = String(def["name"])
		if int(def["hits"]) <= 0:
			hover = {"type": "decor", "kind": res["kind"]}
			prompt = title
		elif in_reach:
			var left: int = int(node_src.get("remaining", def["hits"]))
			prompt = "[Hold LMB] %s %s  (%d of %d left, %d %s each)" % [
				def["verb"], title, left, int(def["hits"]), int(def["per_hit"]), ItemDB.item_name(String(def["item"])).to_lower()]
		else:
			hover = {}
			prompt = "%s (too far away)" % title
		return
	_highlight_resource(null)


func _pick_build(origin: Vector3, dir: Vector3, fp: bool) -> void:
	_highlight_resource(null)
	var hit: Variant = hand.floor_hit(origin, dir)
	if hit == null:
		build.hide_preview()
		_highlight_building(null)
		prompt = "Aim at the ground to place %s" % BuildingDB.display_name(build_kind)
		return
	var p: Vector3 = hit
	_target_cell = BuildManager.cell_of(p)
	_has_target = true
	var limit: float = BUILD_REACH_FP if fp else BUILD_REACH_ENG
	var check: Dictionary = build.check_place(build_kind, _target_cell, build_rot)
	_place_ok = bool(check["ok"])
	_place_reason = String(check["reason"])
	if not _in_reach(p, limit):
		_place_ok = false
		_place_reason = "Too far away"
	hover = {"type": "cell", "cell": _target_cell}
	build.show_preview(build_kind, _target_cell, build_rot, _place_ok)
	if session.buildings.has(_target_cell) and not BuildingDB.is_structure(build_kind):
		build.hide_preview() # a red ghost would cover the machine just placed
		_highlight_building(_target_cell)
		var kind: String = String(session.buildings[_target_cell]["kind"])
		_describe_building(_target_cell, kind)
	else:
		_highlight_building(null)
		var head: String = "[LMB] Place %s" % BuildingDB.display_name(build_kind) if _place_ok else "Cannot place: %s" % _place_reason
		if build_kind == "waterwheel" and _place_ok:
			head += "   (river %.1f m/s here)" % absf(MechSim.wheel_flow(chunks.gen, _target_cell, build_rot))
		prompt = "%s   [R] rotate (facing %s)   [B/Esc] stop%s" % [head, BuildingDB.DIR_NAMES[build_rot],
			"   storey %d" % (build.level + 1) if BuildingDB.is_structure(build_kind) and build.level > 0 else ""]


func _describe_building(cell: Vector2i, kind: String) -> void:
	inspector = Inspector.describe(session, sim, cell)
	sim.watch(cell if BuildingDB.turns(kind) else null)
	prompt = "%s   [X] remove" % use.prompt(cell, kind)


## A workbench stands within reach.
func at_bench() -> bool:
	for cell: Vector2i in session.buildings:
		if session.buildings[cell]["kind"] == "workbench" and _in_reach(build.model_position(cell), REACH_FP + 1.0 if rig.first_person else REACH_ENG):
			return true
	return false


# ------------------------------------------------------------------ highlight

func _highlight_building(cell: Variant) -> void:
	build.highlight_cell(cell)


func _highlight_resource(node: Variant) -> void:
	var target: MeshInstance3D = node as MeshInstance3D if (node is MeshInstance3D and is_instance_valid(node)) else null
	if target == _hl_node:
		return
	if _hl_node != null and is_instance_valid(_hl_node):
		WorldAssets.set_highlight(_hl_node, false)
	_hl_node = target
	if target != null:
		WorldAssets.set_highlight(target, true)


func _clear_highlights() -> void:
	_highlight_building(null)
	_highlight_resource(null)
