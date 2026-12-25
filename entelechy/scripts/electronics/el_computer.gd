class_name ElComputer
extends RefCounted
## The computer a player fits out: a motherboard with sockets for one processor, program and data memory and a
## serial interface. It runs what stands in its program memory, from the first byte on, whenever it gets current.
##
## building: slots: {item: n};  on;  text: the program as written;  cpu: processor and memories, for the save

const HZ: float = 20000.0
const SLOTS: Dictionary = {"processor_chip": 1, "rom_chip": 2, "ram_chip": 4, "serial_interface": 1}
const ROM_OF: int = 1024 # bytes of one chip
const RAM_OF: int = 512
const COLUMNS: int = 40
const ROWS: int = 16
const RUNS_W: float = 85.0
const STARTS_J: float = 40.0 # its supply waits until so much is stored: power good

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var cpu: Processor = null
var screen: String = ""
var on: bool = false


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]
	cpu = Processor.from_payload(b.get("cpu"))
	screen = b.get("screen", "")
	on = b.get("up", false)
	setup()


## Memories follow the chips that are fitted.
func setup() -> void:
	var s: Dictionary = b.get("slots", {})
	cpu.fit(int(s.get("rom_chip", 0)) * ROM_OF, int(s.get("ram_chip", 0)) * RAM_OF)


## What keeps it from starting, "" when nothing does.
static func missing(building: Dictionary) -> String:
	var s: Dictionary = building.get("slots", {})
	for x: Array in [["processor_chip", "NO PROCESSOR: its socket on the motherboard is empty"], ["rom_chip", "NO PROGRAM MEMORY: the processor finds no first instruction"], ["ram_chip", "NO DATA MEMORY: nothing to keep a number or a return address in"]]:
		if int(s.get(x[0], 0)) < 1:
			return x[1]
	return ""


func fed() -> bool:
	return float(b.get("heat", 0.0)) >= (RUNS_W * ElPorts.STEP if on else STARTS_J) and b.get("on", true) and not b.get("tripped", false)


func step(dt: float) -> void:
	if not fed() or missing(b) != "":
		if on:
			on = false
			b.erase("up")
			cpu.reset() # data memory forgets
			screen = ""
		b["took"] = 0.0
		if b.get("on", true) and missing(b) != "":
			b["heat"] = maxf(float(b.get("heat", 0.0)) - 5.0 * dt, 0.0)
		return
	if not on: # power is good: pull the reset line, then the first instruction is fetched from 000
		on = true
		b["up"] = true
		cpu.reset()
		screen = ""
	b["took"] = RUNS_W
	b["heat"] = maxf(float(b["heat"]) - RUNS_W * dt, 0.0)
	if not b.get("paused", false):
		cpu.run(HZ, dt)
	show()


## Takes what was written and puts it on the screen.
func show() -> void:
	var signs: PackedByteArray = cpu.take(Processor.SCREEN)
	for code: int in signs:
		screen = ElCircuit.scroll(screen, code, COLUMNS, ROWS)
	if not signs.is_empty():
		plant.session.count_stat("signs_written", signs.size())


func load_text(text: String) -> Dictionary:
	var made: Dictionary = Assembler.build(text, int(cpu.of("rom_size")))
	b["text"] = text
	if (made["errors"] as Array).is_empty():
		cpu.burn(made["bytes"])
		restart()
	return made


func restart() -> void:
	cpu.reset()
	screen = ""


func keep() -> void:
	b["cpu"] = cpu.to_payload()
	b["screen"] = screen


func post() -> Array:
	return cpu.post() if on and int(b.get("slots", {}).get("serial_interface", 0)) > 0 else []


func hear(_from: int, code: int) -> void:
	if on and int(b.get("slots", {}).get("serial_interface", 0)) > 0:
		cpu.hear(Processor.HEARS, code)
