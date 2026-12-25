class_name BuildUse
extends RefCounted
## Building by hand: where a part would go, placing it, copying, storeys and taking back.

const UNDO_MAX: int = 50

var i: Interaction = null
var copied: Dictionary = {} # settings of the machine that was taken last, see MachineSettings
var built: Array = [] # what undo takes back: [machine cell or part key, kind]


func _init(interaction: Interaction) -> void:
	i = interaction


func change_level(by: int) -> void:
	i.build.level = clampi(i.build.level + by, 0, BuildParts.LEVELS - 1)
	i._toast("Building on the ground" if i.build.level == 0 else "Building on storey %d" % (i.build.level + 1), 0)


## Takes the machine or part the player looks at into the hand, turned the same way.
func copy_hovered() -> void:
	var it: Dictionary = {}
	if i.hover.has("part"):
		it = i.session.structures[i.hover["part"]]
	elif i.session.buildings.has(i.hover.get("cell")):
		it = i.session.buildings[i.hover["cell"]]
		copied = MachineSettings.of(i.session, i.hover["cell"])
		if MachineSettings.fits(it["kind"], copied):
			i._toast("Its settings are taken as well: [H] sets another one like it", 0)
	if not it.is_empty() and i.select_build(it["kind"]):
		i.build_rot = int(it["rot"])


## Sets the machine the player looks at like the one taken last.
func paste_hovered() -> void:
	var cell: Variant = i.hover.get("machine", i.hover.get("cell"))
	if copied.is_empty():
		i._toast("Look at a machine and take it into the hand first (G)", 0)
	elif i.session.buildings.has(cell):
		var r: Dictionary = MachineSettings.give(i.build, i.sim.plant, cell, copied)
		i._toast(r["reason"], 1 if r["ok"] else 2)
		if r["ok"]:
			i.acted.emit("switch", i.build.model_position(cell))


func remember(some: Array) -> void:
	built.append_array(some)
	built = built.slice(-maxi(UNDO_MAX, some.size()))


## Takes back the last thing built, with everything it holds, as removing it by hand would.
func undo_build() -> void:
	while not built.is_empty():
		var last: Array = built.pop_back()
		var r: Dictionary = {}
		if last[0] is Vector3i:
			if i.session.structures.get(last[0], {}).get("kind") != last[1]:
				continue # already gone
			r = i.build.remove_part(last[0])
		else:
			if i.session.buildings.get(last[0], {}).get("kind") != last[1]:
				continue
			r = i.build.remove(last[0])
		if not r["ok"]:
			built.append(last)
		i._toast("Took back %s" % BuildingDB.display_name(last[1]).to_lower() if r["ok"] else String(r["reason"]), 0 if r["ok"] else 2)
		return
	i._toast("Nothing to take back", 0)


func place() -> void:
	var kind: String = i.build_kind
	var r: Dictionary = i.build.place(kind, i._target_cell, i.build_rot)
	if not r["ok"]:
		i._toast(String(r["reason"]), 2)
		return
	i._last_cell = i._target_cell
	remember([[BuildParts.key_of(kind, i._target_cell, i.build_rot, i.build.level) if BuildingDB.is_structure(kind) else i._target_cell, kind]])
	var like: String = ""
	if not BuildingDB.is_structure(kind) and copied.get("kind", "") == kind and MachineSettings.fits(kind, copied):
		i.sim.refresh()
		var given: Dictionary = MachineSettings.give(i.build, i.sim.plant, i._target_cell, copied)
		like = ". " + given["reason"]
	i._toast("Placed %s%s" % [BuildingDB.display_name(kind), like], 1)
	i.acted.emit("place", i.build.model_position(i._target_cell) if not BuildingDB.is_structure(kind) else Vector3(i._target_cell.x + 0.5, i.build.base_y(i._target_cell) + i.build.level * BuildParts.STOREY, i._target_cell.y + 0.5))
	i.state_changed.emit()


## Where the player aims: the terrain, a raised floor in front of it, or the chosen storey.
func floor_hit(origin: Vector3, dir: Vector3) -> Variant:
	var d: Vector3 = dir.normalized()
	if i.build_kind == "tree_tap":
		var tree: Dictionary = i.chunks.raycast_resources(origin, dir, i.rig.reach())
		return tree["pos"] if tree.get("kind") == "latex_tree" else i.chunks.raycast_terrain(origin, dir, 200.0)
	if i.build.level > 0:
		var p: Vector3 = i.rig.stream_point()
		for _i in 2: # the storey's height depends on the ground below the cell that is hit
			var t: float = (i.build.base_y(BuildManager.cell_of(p)) + i.build.level * BuildParts.STOREY - origin.y) / (d.y if absf(d.y) > 0.001 else 0.001)
			p = origin + d * (t if t > 0.0 and t < 60.0 else 4.0)
		return p
	var hit: Variant = i.chunks.raycast_terrain(origin, dir, 200.0)
	var part: Dictionary = i.build.raycast_buildings(origin, dir, 60.0)
	if part.has("part") and (part["part"] as Vector3i).z == 0:
		var p: Vector3 = origin + d * float(part["t"])
		if hit == null or p.distance_squared_to(origin) < (hit as Vector3).distance_squared_to(origin):
			return p + d * 0.01
	return hit


## Shows the thing in the hand where it would stand and says what is in the way.
func pick(origin: Vector3, dir: Vector3) -> void:
	i._highlight_resource(null)
	var kind: String = i.build_kind
	var part: bool = BuildingDB.is_structure(kind)
	var hit: Variant = floor_hit(origin, dir)
	if hit == null:
		i.build.hide_preview()
		i._highlight_building(null)
		i.prompt = "Aim at the ground to place %s" % BuildingDB.display_name(kind)
		return
	var ground: Vector2i = BuildManager.cell_of(hit)
	i._target_cell = ground if part else BuildingDB.on_storey(ground, i.build.level)
	i._has_target = true
	if i.line.from != null:
		i._highlight_building(null)
		i.line.pick()
		return
	var check: Dictionary = i.build.check_place(kind, i._target_cell, i.build_rot)
	i._place_ok = bool(check["ok"])
	i._place_reason = String(check["reason"])
	if not i._in_reach(hit, Interaction.BUILD_REACH_FP if i.rig.first_person else Interaction.BUILD_REACH_ENG):
		i._place_ok = false
		i._place_reason = "Too far away"
	i.hover = {"type": "cell", "cell": i._target_cell}
	i.build.show_preview(kind, i._target_cell, i.build_rot, i._place_ok)
	var there: Variant = i.build.where.machine_on(ground, i.build.level)
	if there != null:
		i.hover["machine"] = there
	if there != null and not part:
		i.build.hide_preview() # a red ghost would cover the machine just placed
		i._highlight_building(there)
		i._describe_building(there, String(i.session.buildings[there]["kind"]))
		return
	i._highlight_building(null)
	var head: String = "[LMB] Place %s" % BuildingDB.display_name(kind) if i._place_ok else "Cannot place: %s" % i._place_reason
	if kind == "waterwheel" and i._place_ok:
		head += "   (river %.1f m/s here)" % absf(MechSim.wheel_flow(i.chunks.gen, i._target_cell, i.build_rot))
	elif BuildingDB.digs(kind) and i._place_ok:
		head += "   (%s)" % i.build.where.ore_text(i._target_cell) if i.build.where.ore_text(i._target_cell) != "" else ""
	elif BuildingDB.INFO.get(kind, {}).has("levels"):
		var sq: Array = Earthworks.square(i._target_cell, {"kind": kind, "rot": i.build_rot})
		var size: Vector2i = sq[1] - sq[0] + Vector2i.ONE
		i.ground.frame(Vector3(sq[0].x + size.x * 0.5, i.build.base_y(i._target_cell), sq[0].y + size.y * 0.5), Vector3(size.x, 0.12, size.y), i._place_ok)
		head += "   (levels the plate behind it, %d x %d cells)" % [size.x, size.y]
	if BuildingDB.MOVERS.has(kind) and i._place_ok:
		var j: Array = i.sim.logistics.joins(i._target_cell, kind, i.build_rot)
		head += "   (%s)" % j[1]
		i.build.point(i._target_cell, i.build_rot, j[0])
	i.prompt = "%s   [R] rotate (facing %s)   [B/Esc] stop%s" % [head, BuildingDB.DIR_NAMES[i.build_rot], "   storey %d" % (i.build.level + 1) if i.build.level > 0 else ""]
