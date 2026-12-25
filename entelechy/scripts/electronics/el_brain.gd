class_name ElBrain
extends RefCounted
## The controllers that come with a board built in: sensor, pump and industrial controller. Their circuit is always
## the same (ControllerBook.OWN), so only the processor is worked out and its pins stand at the posts directly.
##
## building: text: the program;  cpu: the processor, for the save

const OUT_OHM: float = 100.0
const IN_OHM: float = 1.0e5
const BUSY_W: float = 0.4

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var own: Dictionary
var cpu: Processor = null
var said: String = ""

var _was: int = 0 # levels a step ago
var _on: bool = false


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]
	own = ControllerBook.OWN[BuildingDB.INFO[b["kind"]]["own"]]
	if not b.has("text"):
		b["text"] = ProgramBook.ALL[own["program"]]["text"]
	if not b.has("cpu"):
		b["cpu"] = ElExamples.compiled(b["text"])
	cpu = Processor.from_payload(b["cpu"])
	cpu.fit(1024, 128)
	_on = float(cpu.of("cycles")) > 0.0


func setup() -> void:
	pass


func fed() -> bool:
	return float(b.get("heat", 0.0)) > 0.02 and not b.get("tripped", false)


func step(dt: float) -> void:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	if not fed():
		if _on:
			_on = false
			cpu.reset()
			said = ""
			plant.boards.contacts(cell, b, 0, true)
		b["took"] = 0.0
		if p != null:
			for x: ElPost in p.posts:
				x.let_go()
		return
	_on = true
	if p != null:
		var now: int = 0
		for i in p.posts.size():
			var pin: String = own["posts"][i]
			if pin.begins_with("A"):
				cpu.put_in(2 + pin.substr(1).to_int(), roundi(255.0 * clampf(p.posts[i].volts / EraFour.GIVES, 0.0, 1.0)))
			elif pin != "":
				now |= int(p.posts[i].volts > EraFour.GIVES * 0.5) << pin.substr(1).to_int()
		for k in (own["relays"] as Array).size():
			now |= (int(b.get("rel", 0)) >> k & 1) << String(own["relays"][k]).substr(1).to_int()
		cpu.put_in(0, now)
		var rose: int = now & ~_was
		_was = now
		if not b.get("paused", false):
			cpu.run(ControllerBook.HZ, dt, rose & cpu.out(8) != 0)
		for i in p.posts.size():
			_show(p.posts[i], own["posts"][i])
	var closed: int = 0
	for k in (own["relays"] as Array).size():
		closed |= int(_drives(String(own["relays"][k]).substr(1).to_int()) and _level(String(own["relays"][k]).substr(1).to_int()) > 0.5) << k
	plant.boards.contacts(cell, b, closed, true)
	b["took"] = BUSY_W + 0.4 * _ones(closed)
	b["heat"] = maxf(float(b["heat"]) - float(b["took"]) * dt, 0.0)
	for code: int in cpu.take(Processor.SCREEN):
		said = ElCircuit.scroll(said, code, 32, 12)


static func _ones(v: int) -> int:
	return (v & 1) + (v >> 1 & 1) + (v >> 2 & 1) + (v >> 3 & 1)


func _drives(k: int) -> bool:
	return cpu.stopped() == 0 and cpu.out(1) >> k & 1 == 1


## Share of the time a pin is high.
func _level(k: int) -> float:
	return cpu.out(k) / 255.0 if k >= 6 and cpu.out(k) > 0 else float(cpu.out(0) >> k & 1)


func _show(x: ElPost, pin: String) -> void:
	var k: int = pin.substr(1).to_int()
	var out: bool = pin.begins_with("P") and _drives(k)
	x.net_e = EraFour.GIVES * _level(k) if out else 0.0
	x.net_r = OUT_OHM if out else IN_OHM


func keep() -> void:
	b["cpu"] = cpu.to_payload()


## Another program: the controller starts from its beginning.
func load_text(text: String) -> Dictionary:
	var made: Dictionary = Assembler.build(text, 1024)
	b["text"] = text
	if (made["errors"] as Array).is_empty():
		cpu.burn(made["bytes"])
		cpu.reset()
		said = ""
	return made


func post() -> Array:
	return cpu.post()


func hear(_from: int, code: int) -> void:
	cpu.hear(Processor.HEARS, code)
