class_name Modules
extends RefCounted
## Where a sheet finds the circuits it is made of: official blueprints by their number, "BP-005", and designs of
## the open world, "d12". A design is used in the revision that was chosen, never in its draft.

static var _drawn: Dictionary = {} # official ones that were asked for: "BP-013 n=8" -> sheet


static func official(id: String) -> bool:
	return id.begins_with("BP-")


## Whether this can be a name at all; what it means may still be missing.
static func sound(id: String) -> bool:
	return BlueprintBook.has(id) if official(id) else RegEx.create_from_string("^d[1-9]\\d{0,5}$").search(id) != null


static func name_of(id: String) -> String:
	return BlueprintBook.of(id).get("name", id) if official(id) else String(Designs.sheet_design(id).get("name", "missing " + id))


## {} when it is missing.
static func sheet_of(id: String, rev: int, v: Dictionary = {}) -> Dictionary:
	if not official(id):
		return Designs.revision(id, rev).get("sheet", {})
	var key: String = id + SheetText.values_text(values(id, v))
	if not _drawn.has(key):
		_drawn[key] = BlueprintBook.sheet(id, values(id, v))
	return _drawn[key]


## Values for its parameters: every one it has, inside its limits, and no others.
static func values(id: String, given: Variant) -> Dictionary:
	return BlueprintBook.values(id, given) if official(id) else {}


## Where a sheet leads to itself again over its modules: the names on the way, empty when it does not.
static func circle(s: Dictionary, self_id: String, way: Array = []) -> Array:
	for p: Dictionary in s.get("parts", []):
		if not Sheet.is_module(p["k"]):
			continue
		var id: String = (p["k"] as String).substr(2)
		if id == self_id or way.has(id):
			return way + [id]
		if way.size() > SheetFlat.DEEP:
			return way
		var found: Array = circle(sheet_of(id, int(p.get("rev", 0)), p.get("v", {})), self_id, way + [id])
		if not found.is_empty():
			return found
	return []
