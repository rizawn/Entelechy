class_name NetPort
extends RefCounted
## A network port in the row of a controller: a second address of the same processor, on another cable. What a
## program carries from one cable to the other goes through it, nothing else does.

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var out: Array = [] # frames its processor sends by this way


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]


func setup() -> void:
	pass


func on() -> bool:
	return ElGadgets.supplied(plant.current.by_cell.get(cell))


func head() -> PlcUnit:
	for r: Object in plant.boards.runs.values():
		if r is PlcUnit and (r.row["all"] as Array).has(cell):
			return r
	return null


func step(_dt: float) -> void:
	pass


func post() -> Array:
	var now: Array = out
	out = []
	return now if on() else []


func hear(_from: int, _code: int) -> void:
	pass


func hear_frame(from: int, frame: Dictionary) -> void:
	var u: PlcUnit = head() if on() else null
	if u != null:
		u.hear_frame(from, frame)


func keep() -> void:
	pass


func state() -> String:
	if not on():
		return "NO SUPPLY: it belongs into the row of a controller"
	return "IN NO ROW: put it to the right of a controller processor" if head() == null else "A SECOND ADDRESS of its controller, %d others on this cable" % plant.boards.data.others(cell)
