class_name ChainSolver
extends RefCounted
## Finds oriented straight chains in the placed buildings. Pure and deterministic.
##
## A chain starts at a hand crank and follows the crank's orientation cell by cell. Every
## following machine must exist in the next cell and have the SAME orientation. The chain
## ends at a crusher. Gameplay only validates contiguity/orientation and supplies counts;
## ratio, speed, torque and stall are owned by the native model (ADR 002).
##
## Result per chain:
##   {id, crank: Vector2i, rot, cells: Array[Vector2i], kinds: Array[String],
##    status: "ok" | "incomplete" | "invalid", reason: String,
##    shafts, gears, load_nm, crusher: Vector2i (valid only when status == "ok")}

const STATUS_OK: String = "ok"
const STATUS_INCOMPLETE: String = "incomplete"
const STATUS_INVALID: String = "invalid"


## buildings: Dictionary Vector2i -> {kind: String, rot: int}
## Returns {chains: Array[Dictionary], by_cell: Dictionary Vector2i -> {chain, index}}.
static func solve(buildings: Dictionary) -> Dictionary:
	var chains: Array[Dictionary] = []
	var by_cell: Dictionary = {}
	var cranks: Array[Vector2i] = []
	for cell: Vector2i in buildings:
		if buildings[cell]["kind"] == "crank":
			cranks.append(cell)
	# Deterministic order independent of dictionary insertion order.
	cranks.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x < b.x or (a.x == b.x and a.y < b.y))
	for crank_cell: Vector2i in cranks:
		var chain: Dictionary = _walk(buildings, crank_cell, chains.size())
		chains.append(chain)
		var cells: Array = chain["cells"]
		for i in cells.size():
			by_cell[cells[i]] = {"chain": chain["id"], "index": i}
	return {"chains": chains, "by_cell": by_cell}


static func _walk(buildings: Dictionary, crank_cell: Vector2i, id: int) -> Dictionary:
	var crank: Dictionary = buildings[crank_cell]
	var rot: int = posmod(int(crank["rot"]), 4)
	var step: Vector2i = BuildingDB.dir_of(rot)
	var chain: Dictionary = {
		"id": id, "crank": crank_cell, "rot": rot,
		"cells": [crank_cell] as Array[Vector2i], "kinds": ["crank"] as Array[String],
		"status": STATUS_INCOMPLETE, "reason": "", "shafts": 0, "gears": 0,
		"load_nm": 0.0, "crusher": Vector2i.ZERO,
	}
	var cells: Array[Vector2i] = chain["cells"]
	var kinds: Array[String] = chain["kinds"]
	var cur: Vector2i = crank_cell + step
	var shafts: int = 0
	var gears: int = 0
	var load_nm: float = 0.0
	while true:
		if cells.size() >= BuildingDB.MAX_CHAIN_LENGTH:
			return _fail(chain, STATUS_INVALID, "Chain longer than %d machines" % BuildingDB.MAX_CHAIN_LENGTH)
		if not buildings.has(cur):
			return _fail(chain, STATUS_INCOMPLETE, "Open end: nothing at the next cell, need a crusher")
		var b: Dictionary = buildings[cur]
		var kind: String = b["kind"]
		if posmod(int(b["rot"]), 4) != rot:
			cells.append(cur)
			kinds.append(kind)
			return _fail(chain, STATUS_INVALID, "%s faces %s, the line runs %s" % [
				BuildingDB.display_name(kind), BuildingDB.DIR_NAMES[posmod(int(b["rot"]), 4)],
				BuildingDB.DIR_NAMES[rot]])
		cells.append(cur)
		kinds.append(kind)
		if kind == "crank":
			return _fail(chain, STATUS_INVALID, "A second crank sits in the line")
		if kind == "crusher":
			chain["crusher"] = cur
			break
		shafts += BuildingDB.shaft_count(kind)
		gears += BuildingDB.gear_count(kind)
		if kind == "load":
			load_nm += BuildingDB.LOAD_BLOCK_NM
		cur += step
	# kinds: crank, ..., crusher. Validate gear placement and shaft presence.
	if shafts < 1:
		return _fail(chain, STATUS_INVALID, "Needs at least one shaft between crank and crusher")
	for i in range(1, kinds.size() - 1):
		if kinds[i] != "gears":
			continue
		var before: String = kinds[i - 1]
		var after: String = kinds[i + 1]
		if not _is_shaft_like(before) or not _is_shaft_like(after):
			return _fail(chain, STATUS_INVALID, "Gear pair needs a shaft on both sides")
	chain["shafts"] = shafts
	chain["gears"] = gears
	chain["load_nm"] = load_nm + BuildingDB.CRUSHER_LOAD_NM
	chain["status"] = STATUS_OK
	chain["reason"] = ""
	return chain


static func _is_shaft_like(kind: String) -> bool:
	return kind == "shaft" or kind == "load"


static func _fail(chain: Dictionary, status: String, reason: String) -> Dictionary:
	chain["status"] = status
	chain["reason"] = reason
	chain["shafts"] = 0
	chain["gears"] = 0
	chain["load_nm"] = 0.0
	return chain


## Counts of shafts / single gears up to and including element `index` of a chain,
## used to ask the native model for the speed at that point of the line. Gears are
## rounded down to whole pairs because a gear pair is the smallest valid unit.
static func prefix_counts(chain: Dictionary, index: int) -> Vector2i:
	var kinds: Array = chain["kinds"]
	var shafts: int = 0
	var gears: int = 0
	for i in range(0, mini(index, kinds.size() - 1) + 1):
		var kind: String = kinds[i]
		shafts += BuildingDB.shaft_count(kind)
		gears += BuildingDB.gear_count(kind)
	# The crank itself is the first shaft-like element: every prefix has at least one.
	return Vector2i(maxi(shafts, 1), gears - (gears % 2))
