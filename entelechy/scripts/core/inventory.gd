class_name Inventory
extends RefCounted
## Item counts by id. Never negative, never above ItemDB.MAX_STACK.

signal changed

var counts: Dictionary = {}


func count(id: String) -> int:
	return int(counts.get(id, 0))


## Returns how many were actually stored (the rest is lost to the stack cap).
func add(id: String, amount: int) -> int:
	if amount <= 0 or not ItemDB.is_item(id):
		return 0
	var room: int = ItemDB.MAX_STACK - count(id)
	var stored: int = mini(amount, room)
	if stored > 0:
		counts[id] = count(id) + stored
		changed.emit()
	return stored


func remove(id: String, amount: int) -> bool:
	if amount <= 0 or count(id) < amount:
		return false
	var left: int = count(id) - amount
	if left == 0:
		counts.erase(id)
	else:
		counts[id] = left
	changed.emit()
	return true


func can_afford(cost: Dictionary) -> bool:
	for id: String in cost:
		if count(id) < int(cost[id]):
			return false
	return true


## All-or-nothing payment.
func spend(cost: Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for id: String in cost:
		counts[id] = count(id) - int(cost[id])
		if counts[id] <= 0:
			counts.erase(id)
	changed.emit()
	return true


func total_items() -> int:
	var total: int = 0
	for id: String in counts:
		total += int(counts[id])
	return total


func to_dict() -> Dictionary:
	return counts.duplicate()


## Strict validation of untrusted data. Returns "" when valid, else a reason.
static func validate(data: Variant) -> String:
	if typeof(data) != TYPE_DICTIONARY:
		return "inventory is not an object"
	var d: Dictionary = data
	for key: Variant in d:
		if typeof(key) != TYPE_STRING or not ItemDB.is_item(key):
			return "unknown item id"
		var v: Variant = d[key]
		var n: int = 0
		if typeof(v) == TYPE_INT:
			n = v
		elif typeof(v) == TYPE_FLOAT and is_finite(v) and v == floorf(v):
			n = int(v)
		else:
			return "item count for %s is not an integer" % key
		if n < 1 or n > ItemDB.MAX_STACK:
			return "item count for %s out of range" % key
	return ""


## Build from validated data (call validate() first). Counts are coerced to int.
static func from_dict(data: Dictionary) -> Inventory:
	var inv: Inventory = Inventory.new()
	for key: String in data:
		inv.counts[key] = int(data[key])
	return inv
