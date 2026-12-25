class_name WarehouseUnit
extends NetUnit
## A stacker crane at the head of its aisle: rails lie ahead of it, racks and stores stand on both sides of them.
## CraneCore does the work, this one knows the aisle.
##
## building: crane: state of the core.  A rack has bins: [[id, how many], ...], one for each of its three shelves.

const BIN: int = 100
const SHELVES: int = 3
const LONG: int = 24 # metres of rail it goes along

var metres: int = 0


func begin() -> void:
	core = CraneCore.new(self, b.get("crane", {}))
	b["crane"] = core.s


func setup() -> void:
	metres = 0
	var way: Vector2i = BuildingDB.dir_of(b["rot"])
	while metres < LONG and plant.session.buildings.get(cell + way * (metres + 1), {}).get("kind", "") == "crane_rail":
		metres += 1


func step(_dt: float) -> void:
	core.powered = on()
	var moved: int = core.s["sum"]
	core.step()
	if core.s["phase"] != CraneCore.REST:
		plant.session.dirty = true
	if core.s["sum"] != moved:
		plant.session.count_stat("crane_moved", int(core.s["sum"]) - moved)


func places() -> int:
	return metres * 6


## The building at a place and its shelf: [cell, shelf], or [] when nothing can be stored there.
func at(place: int) -> Array:
	if place < 1 or place > places():
		return []
	var c: Vector2i = cell + BuildingDB.dir_of(b["rot"]) * ((place - 1) / 6 + 1) + BuildingDB.dir_of(int(b["rot"]) + (3 if (place - 1) % 6 < SHELVES else 1))
	c = plant.session.covers.get(c, c)
	var kind: String = plant.session.buildings.get(c, {}).get("kind", "")
	var shelf: int = (place - 1) % SHELVES
	return [c, shelf] if kind == "storage_rack" or BuildingDB.is_crate(kind) and shelf == 0 else []


func is_rack(place: int) -> bool:
	return not at(place).is_empty() and plant.session.buildings[at(place)[0]]["kind"] == "storage_rack"


static func bins(rack: Dictionary) -> Array:
	return rack.get_or_add("bins", [["", 0], ["", 0], ["", 0]])


func look(place: int) -> Array:
	var x: Array = at(place)
	if x.is_empty():
		return []
	var s: Dictionary = plant.session.buildings[x[0]]
	if s["kind"] == "storage_rack":
		var bin: Array = bins(s)[x[1]]
		return [bin[0], bin[1], BIN - int(bin[1])]
	var ids: Array = Logistics.crate_items(s).keys()
	ids.sort()
	return [ids[0] if not ids.is_empty() else "", Logistics.crate_total(s), int(BuildingDB.CRATES[s["kind"]]) - Logistics.crate_total(s)]


func take(place: int, many: int) -> Array:
	var x: Array = at(place)
	if x.is_empty() or look(place)[0] == "":
		return []
	var s: Dictionary = plant.session.buildings[x[0]]
	if s["kind"] == "storage_rack":
		var bin: Array = bins(s)[x[1]]
		return [bin[0], -_shelve(bin, bin[0], -mini(many, bin[1]))] if bin[1] > 0 else []
	var id: String = look(place)[0]
	var got: int = mini(many, Logistics.crate_items(s)[id])
	Processing._change(Logistics.crate_items(s), id, -got)
	return [id, got]


func give(place: int, id: String, many: int) -> int:
	var x: Array = at(place)
	if x.is_empty():
		return 0
	var s: Dictionary = plant.session.buildings[x[0]]
	if s["kind"] == "storage_rack":
		return _shelve(bins(s)[x[1]], id, many)
	var went: int = clampi(Logistics.crate_room(s, id), 0, many)
	if went > 0:
		Processing._change(Logistics.crate_items(s), id, went)
	return went


## Puts so many on a shelf, or takes them with a minus. How many it were.
static func _shelve(bin: Array, id: String, n: int) -> int:
	if n > 0 and bin[1] > 0 and bin[0] != id:
		return 0
	n = clampi(n, -int(bin[1]), BIN - int(bin[1]))
	bin[1] = int(bin[1]) + n
	bin[0] = id if bin[1] > 0 else ""
	return n


## By hand: fills the shelves with a kind, those first that have it. How many went in.
static func fill(rack: Dictionary, id: String, n: int) -> int:
	var went: int = 0
	for own: bool in [true, false]:
		for bin: Array in bins(rack):
			if (bin[0] == id) == own:
				went += _shelve(bin, id, n - went) if n > went else 0
	return went


static func contents(b_: Dictionary, out: Dictionary) -> void:
	for bin: Array in b_.get("bins", []):
		if int(bin[1]) > 0:
			out[bin[0]] = int(out.get(bin[0], 0)) + int(bin[1])
	if b_.has("crane") and int(b_["crane"].get("n", 0)) > 0:
		out[b_["crane"]["id"]] = int(out.get(b_["crane"]["id"], 0)) + int(b_["crane"]["n"])


static func read(e: Dictionary, b_: Dictionary) -> String:
	if e.has("bins"):
		if b_["kind"] != "storage_rack" or not e["bins"] is Array or (e["bins"] as Array).size() != SHELVES:
			return "invalid shelves"
		b_["bins"] = []
		for x: Variant in e["bins"]:
			if not x is Array or (x as Array).size() != 2 or not x[0] is String or GameSession._int_in(x[1], 0, BIN) == null or int(x[1]) > 0 and not ItemDB.is_item(x[0]):
				return "invalid things on a shelf"
			b_["bins"].append([x[0] if int(x[1]) > 0 else "", int(x[1])])
	if e.has("crane"):
		if b_["kind"] != "stacker_crane":
			return "a crane where none is"
		b_["crane"] = CraneCore.read_state(e["crane"])
		if (b_["crane"] as Dictionary).is_empty():
			return "invalid crane"
	return ""


func energy(j: float) -> bool:
	return draw(j)


func state() -> String:
	if not on():
		return "WAITING FOR POWER: it wants 400 V"
	return "NO RAILS: lay crane rails ahead of it, racks on both sides of them" if metres == 0 else core.state()
