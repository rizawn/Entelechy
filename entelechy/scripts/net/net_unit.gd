class_name NetUnit
extends RefCounted
## A machine on a data cable that does what others tell it: a fieldbus node, a crane, the office of the vehicles, a
## railway platform. It asks nobody; it answers by its core, the same one the bench of the plans tries.

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var core: Object = null
var talk: PlcTalk = PlcTalk.new()

var _told: int = 0 # when somebody last wrote to it, in milliseconds


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]
	begin()
	setup()


func begin() -> void:
	pass


func setup() -> void:
	pass


func on() -> bool:
	return float(b.get("heat", 0.0)) > 10.0 if EraThree.el_of(b["kind"])["type"] == "housing" else ElGadgets.supplied(plant.current.by_cell.get(cell))


func fed() -> bool:
	return on()


## Takes joules out of what it has stored. False and nothing taken when there is not so much.
func draw(j: float) -> bool:
	if float(b.get("heat", 0.0)) < j:
		return false
	b["heat"] = float(b["heat"]) - j
	return true


func post() -> Array:
	return talk.post() if on() else []


func hear(_from: int, _code: int) -> void:
	pass


func hear_frame(from: int, frame: Dictionary) -> void:
	if on():
		talk.hear(from, frame, core)
		if not (frame.get("put", {}) as Dictionary).is_empty():
			_told = Time.get_ticks_msec()


## Whether nobody gives it orders at present.
func alone() -> bool:
	return _told == 0 or Time.get_ticks_msec() - _told > 3000


func keep() -> void:
	pass


## By hand, from its page.
func say(name: String, v: int) -> void:
	core.put_tag(name, v)
	plant.session.dirty = true
