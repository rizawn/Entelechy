class_name Inventory
extends RefCounted
## What the player carries: 9 quick slots (the hotbar) and 27 main slots, each empty or one pile
## of one item. This is the only record of ownership: the crafting grid and a pile under the
## cursor only point at it, so nothing can be lost or doubled when a panel closes.

signal changed

const QUICK: int = 9
const SIZE: int = 36

## Slot -> null or [item id, count]. Slots 0..8 are the hotbar.
var slots: Array = []


func _init() -> void:
	slots.resize(SIZE)


func id_at(slot: int) -> String:
	return slots[slot][0] if slots[slot] != null else ""


func count_at(slot: int) -> int:
	return slots[slot][1] if slots[slot] != null else 0


func count(id: String) -> int:
	var n: int = 0
	for s: Variant in slots:
		if s != null and s[0] == id:
			n += int(s[1])
	return n


## How many more of `id` can be carried.
func room(id: String) -> int:
	var n: int = 0
	for s: Variant in slots:
		if s == null:
			n += ItemDB.stack_of(id)
		elif s[0] == id:
			n += maxi(ItemDB.stack_of(id) - int(s[1]), 0)
	return n


## True when all of {item: n} can be carried at the same time.
func fits(items: Dictionary) -> bool:
	var free: int = slots.count(null)
	for id: String in items:
		var stack: int = ItemDB.stack_of(id)
		var rest: int = int(items[id])
		for s: Variant in slots:
			if s != null and s[0] == id:
				rest -= maxi(stack - int(s[1]), 0)
		if rest > 0:
			free -= ceili(float(rest) / stack)
	return free >= 0


## Tops up piles, then fills empty slots (main slots first for materials, quick slots first for
## tools and things to build). Returns how many were stored.
func add(id: String, amount: int) -> int:
	if amount <= 0 or not ItemDB.is_item(id):
		return 0
	var stack: int = ItemDB.stack_of(id)
	var left: int = amount
	for s: Variant in slots:
		if left > 0 and s != null and s[0] == id and int(s[1]) < stack:
			var n: int = mini(left, stack - int(s[1]))
			s[1] = int(s[1]) + n
			left -= n
	var order: Array = range(SIZE)
	if not ItemDB.group(id) in ["tool", "machine", "structure"]:
		order = range(QUICK, SIZE) + range(QUICK)
	for i: int in order:
		if left <= 0:
			break
		if slots[i] == null:
			slots[i] = [id, mini(left, stack)]
			left -= mini(left, stack)
	if left < amount:
		changed.emit()
	return amount - left


func remove(id: String, amount: int) -> bool:
	return amount > 0 and spend({id: amount})


func can_afford(cost: Dictionary) -> bool:
	for id: String in cost:
		if count(id) < int(cost[id]):
			return false
	return true


## All-or-nothing payment, from the last slot backwards so that the hotbar empties last.
func spend(cost: Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for id: String in cost:
		var left: int = int(cost[id])
		for i in range(SIZE - 1, -1, -1):
			if left > 0 and id_at(i) == id:
				left -= take(i, left)
	changed.emit()
	return true


## Takes up to `amount` out of one slot without telling anyone; callers emit `changed`.
func take(slot: int, amount: int) -> int:
	var n: int = mini(amount, count_at(slot))
	if n > 0:
		slots[slot][1] = count_at(slot) - n
		if count_at(slot) == 0:
			slots[slot] = null
	return n


## Moves `amount` from one slot to another: into an empty slot, onto the same item up to a full
## stack, or, with the whole pile on a different item, as a swap. Returns how many moved.
func move(from: int, to: int, amount: int) -> int:
	if from == to or slots[from] == null or amount <= 0:
		return 0
	var id: String = id_at(from)
	var n: int = mini(amount, count_at(from))
	if n == count_at(from) and (slots[to] == null or slots[to][0] != id):
		var other: Variant = slots[to]
		slots[to] = slots[from]
		slots[from] = other
	else:
		if slots[to] != null and slots[to][0] != id:
			return 0
		n = mini(n, ItemDB.stack_of(id) - count_at(to))
		if n <= 0:
			return 0
		take(from, n)
		slots[to] = [id, count_at(to) + n]
	changed.emit()
	return n


## Shift-click: between the hotbar and the main slots.
func quick_move(from: int) -> void:
	var targets: Array = range(QUICK, SIZE) if from < QUICK else range(QUICK)
	for same: bool in [true, false]:
		for to: int in targets:
			if slots[from] != null and ((same and id_at(to) == id_at(from)) or (not same and slots[to] == null)):
				move(from, to, count_at(from))


## Merges piles and orders the main slots by group and name. The hotbar stays.
func sort_main() -> void:
	var all: Dictionary = {}
	for i in range(QUICK, SIZE):
		if slots[i] != null:
			all[id_at(i)] = int(all.get(id_at(i), 0)) + count_at(i)
	var ids: Array = all.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		return [ItemDB.GROUPS.find(ItemDB.group(a)), ItemDB.item_name(a)] < [ItemDB.GROUPS.find(ItemDB.group(b)), ItemDB.item_name(b)])
	var out: Array = []
	for id: String in ids:
		var left: int = all[id]
		while left > 0:
			out.append([id, mini(left, ItemDB.stack_of(id))])
			left -= ItemDB.stack_of(id)
	if out.size() > SIZE - QUICK:
		return # piles from old worlds can be larger than a stack: leave them as they are
	out.resize(SIZE - QUICK)
	slots = slots.slice(0, QUICK) + out
	changed.emit()


func total_items() -> int:
	var n: int = 0
	for s: Variant in slots:
		n += int(s[1]) if s != null else 0
	return n


## Item id -> count over all slots.
func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for s: Variant in slots:
		if s != null:
			out[s[0]] = int(out.get(s[0], 0)) + int(s[1])
	return out


## Strict check of an untrusted {item: count}. Returns "" when valid, else a reason.
static func validate(data: Variant) -> String:
	if typeof(data) != TYPE_DICTIONARY:
		return "inventory is not an object"
	for key: Variant in data:
		if typeof(key) != TYPE_STRING or not ItemDB.is_item(key):
			return "unknown item id"
		if GameSession._int_in(data[key], 1, ItemDB.MAX_STACK) == null:
			return "item count for %s is not a whole number in range" % key
	return ""


## Strict check of an untrusted slot list as `slots` is saved.
static func validate_slots(data: Variant) -> String:
	if typeof(data) != TYPE_ARRAY or (data as Array).size() != SIZE:
		return "inventory has the wrong number of slots"
	for s: Variant in data:
		if s != null and (typeof(s) != TYPE_ARRAY or (s as Array).size() != 2 or validate({s[0]: s[1]}) != ""):
			return "invalid inventory slot"
	return ""


static func from_slots(data: Array) -> Inventory:
	var inv: Inventory = Inventory.new()
	for i in SIZE:
		inv.slots[i] = [String(data[i][0]), int(data[i][1])] if data[i] != null else null
	return inv


## Worlds from before v0.3.5: one count per item and a hotbar that only named items. The first
## nine names become the quick slots; every pile is kept whole, whatever its size.
static func from_dict(data: Dictionary, quick: PackedStringArray = []) -> Inventory:
	var inv: Inventory = Inventory.new()
	for i in mini(quick.size(), QUICK):
		if data.has(quick[i]) and inv.count(quick[i]) == 0:
			inv.slots[i] = [quick[i], int(data[quick[i]])]
	for id: String in data:
		if inv.count(id) == 0:
			var at: int = inv.slots.find(null, QUICK)
			inv.slots[at if at >= 0 else inv.slots.find(null)] = [id, int(data[id])]
	return inv
