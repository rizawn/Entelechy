class_name ElProgram
extends RefCounted
## One way to write, load, stop and step a program, whatever runs it: a computer, a controller with a board built in,
## or a microcontroller on a board. Holds nothing of its own.

var plant: PlantSim = null
var cell: Vector2i
var part: int = -1 # microcontroller on a board, else -1


func _init(p: PlantSim, at: Vector2i, i: int = -1) -> void:
	plant = p
	cell = at
	part = i


func b() -> Dictionary:
	return plant.session.buildings.get(cell, {})


func run() -> Object:
	return plant.boards.runs.get(cell)


## Where text and the hand brake are kept: the part, or the building.
func home() -> Dictionary:
	if part < 0:
		return b()
	var all: Array = b()["bread"]["parts"] if b().has("bread") else b().get("live", [])
	return all[part] if part < all.size() else {}


func valid() -> bool:
	return run() != null and (part < 0 or (run() is ElHouse and home().get("k", "") == "microcontroller"))


func kind() -> String:
	return "computer" if b().get("kind", "") == "computer" else "controller"


func room() -> int:
	return int(cpu().of("rom_size")) if kind() == "computer" else 1024


func cpu() -> Processor:
	if part < 0:
		return run().cpu
	var c: ElCircuit = (run() as ElHouse).c
	if not c.processors.has(part): # nothing has run yet: what is burnt into it
		var fresh: Processor = Processor.from_payload(home().get("cpu"))
		fresh.fit(1024, 128)
		c.processors[part] = fresh
	return c.processors[part]


func alive() -> bool:
	if part >= 0:
		return (run() as ElHouse).fed() and (run() as ElHouse).c.supply(part) >= Chips.LEAST
	return run().on if run() is ElComputer else run().fed()


func text() -> String:
	return home().get("text", "")


func screen() -> String:
	return (run() as ElHouse).said.get(part, "") if part >= 0 else run().screen if run() is ElComputer else run().said


## Assembles and loads: {bytes, errors, line_of, names}. With errors the old program stays.
func write(source: String) -> Dictionary:
	plant.session.dirty = true
	var made: Dictionary = {}
	if part < 0:
		made = run().load_text(source.left(Assembler.TEXT_MAX))
	else:
		made = Assembler.build(source, room())
		home()["text"] = source.left(Assembler.TEXT_MAX)
		if (made["errors"] as Array).is_empty():
			cpu().burn(made["bytes"])
			restart()
			home()["cpu"] = cpu().to_payload()
	if (made["errors"] as Array).is_empty() and not (made["bytes"] as PackedByteArray).is_empty():
		plant.session.count_stat("programs_loaded", 1)
	return made


func restart() -> void:
	if part < 0 and run() is ElComputer:
		run().restart()
		return
	cpu().reset()
	if part >= 0:
		(run() as ElHouse).said.erase(part)
		(run() as ElHouse).wake()
	else:
		run().said = ""


func held() -> bool:
	return home().get("held" if part >= 0 else "paused", false)


func hold(on: bool) -> void:
	home()["held" if part >= 0 else "paused"] = on
	plant.session.dirty = true


## One instruction, only while it is held and has current.
func step() -> bool:
	if not held() or not alive() or cpu().stopped() != 0:
		return false
	cpu().step()
	if run() is ElComputer:
		run().show()
	return true


func press(code: int) -> void:
	cpu().press(code)


func ports() -> Dictionary:
	if kind() == "controller":
		return ControllerBook.PORTS
	return {12: ControllerBook.PORTS[12], 13: ControllerBook.PORTS[13], 14: ControllerBook.PORTS[14], 15: "OUT: write a sign on the screen. IN: the next key, 0 when none"}
