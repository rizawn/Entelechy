class_name EraSixGoals
extends RefCounted
## Goals of Era VI that are read from the world as it stands.

const IDS: PackedStringArray = ["plc_acts", "motion_built", "robot_kinds"]


static func have(id: String, s: GameSession, _sim: MechSim) -> int:
	var seen: Dictionary = {}
	for c: Vector2i in s.buildings:
		var kind: String = s.buildings[c]["kind"]
		var info: Dictionary = BuildingDB.INFO[kind]
		if id == "plc_acts" and kind in ["plc_outputs", "plc_relays"] or id == "motion_built" and info.has("motion") or id == "robot_kinds" and info.has("robot"):
			seen[kind if id == "robot_kinds" else c] = true
	return seen.size()
