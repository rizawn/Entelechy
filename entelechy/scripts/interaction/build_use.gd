class_name BuildUse
extends RefCounted
## Building by hand: where a part would go, placing it, copying, storeys and taking back.

const UNDO_MAX: int = 50

var i: Interaction = null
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
	if not it.is_empty() and i.select_build(it["kind"]):
		i.build_rot = int(it["rot"])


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
	built.append([BuildParts.key_of(kind, i._target_cell, i.build_rot, i.build.level) if BuildingDB.is_structure(kind) else i._target_cell, kind])
	if built.size() > UNDO_MAX:
		built.pop_front()
	i._toast("Placed %s" % BuildingDB.display_name(kind), 1)
	i.acted.emit("place", i.build.model_position(i._target_cell))
	i.state_changed.emit()


## Where the player aims: the terrain, a raised floor in front of it, or the chosen storey.
func floor_hit(origin: Vector3, dir: Vector3) -> Variant:
	var d: Vector3 = dir.normalized()
	if i.build.level > 0 and BuildingDB.is_structure(i.build_kind):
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
