class_name Processor
extends RefCounted
## One E8 as the native core keeps it. Runs, stops and shows it; every number here is the machine's own.

const HEAD: PackedStringArray = ["rom_size", "ram_size", "a", "b", "x", "flags", "ir", "pc", "sp", "mar", "ie", "waits", "stop", "owed", "tick", "since", "cycles", "count"]
const IN: int = 18
const OUT: int = 34
const KEYS: int = 50 # each queue: its length, then 64 places
const SCREEN: int = 115
const HEARS: int = 180
const SAYS: int = 245
const TO: int = 310
const ROM: int = 374
const MOST: float = 20000.0 # clocks in one call, so that no program can hold up the game
const STOPS: PackedStringArray = ["Runs", "Halted", "Stopped: no such instruction", "Stopped: no memory at this address", "Stopped: tried to write to the program memory", "Stopped: the stack is full or empty"]

var m: PackedFloat64Array = []


func _init(rom_size: int = 0, ram_size: int = 0) -> void:
	m.resize(ROM)
	fit(rom_size, ram_size)
	reset()


func _call(b: PackedFloat64Array) -> float:
	b.resize(5)
	var r: PackedFloat64Array = SimBridge.plant_step(9, m, b)
	if r.size() != m.size() + 1:
		push_error("Processor: the native core refused the machine")
		return 0.0
	m = r.slice(1)
	return r[0]


func reset() -> void:
	_call([1])


## Runs for some seconds at a clock rate. Returns the clocks used.
func run(hz: float, seconds: float, line: bool = false) -> float:
	return _call([0, hz, seconds, MOST, float(line)])


func step() -> float:
	return _call([2])


func of(name: String) -> float:
	return m[HEAD.find(name)]


func stopped() -> int:
	return int(m[12])


func put_in(port: int, v: int) -> void:
	m[IN + port] = v & 255


func out(port: int) -> int:
	return int(m[OUT + port])


## Fits other memories. What was in them stays as far as there is room.
func fit(rom_size: int, ram_size: int) -> void:
	if int(m[0]) == rom_size and int(m[1]) == ram_size:
		return
	var rom: PackedFloat64Array = m.slice(ROM, ROM + int(m[0])) if m.size() > ROM else PackedFloat64Array()
	var ram: PackedFloat64Array = m.slice(ROM + int(m[0])) if m.size() > ROM else PackedFloat64Array()
	m.resize(ROM)
	m[0] = clampi(rom_size, 0, 2048)
	m[1] = clampi(ram_size, 0, 2048)
	rom.resize(int(m[0]))
	ram.resize(int(m[1]))
	m.append_array(rom)
	m.append_array(ram)
	m[8] = mini(int(m[8]), 2048 + int(m[1]))


## Writes a program into the program memory. False when it does not fit.
func burn(code: PackedByteArray) -> bool:
	if code.size() > int(m[0]):
		return false
	for i in int(m[0]):
		m[ROM + i] = code[i] if i < code.size() else 0
	return true


func program() -> PackedByteArray:
	return _raw(ROM, int(m[0]))


func memory() -> PackedByteArray:
	return _raw(ROM + int(m[0]), int(m[1]))


func byte_at(address: int) -> int:
	var i: int = address & 0xFFF
	if i < 2048:
		return int(m[ROM + i]) if i < int(m[0]) else 0
	return int(m[ROM + int(m[0]) + i - 2048]) if i - 2048 < int(m[1]) else 0


func press(code: int) -> void:
	hear(KEYS, code)


## Lays a byte into one of the queues; a full one loses it.
func hear(queue: int, code: int) -> bool:
	var n: int = int(m[queue])
	if n >= 64:
		return false
	m[queue + 1 + n] = code & 255
	m[queue] = n + 1
	return true


## Takes everything out of one of the queues.
func take(queue: int) -> PackedByteArray:
	var got: PackedByteArray = _raw(queue + 1, int(m[queue]))
	m[queue] = 0
	return got


## [[to, byte]] of what it wants to send.
func post() -> Array:
	var got: Array = []
	for i in int(m[SAYS]):
		got.append([int(m[TO + i]), int(m[SAYS + 1 + i])])
	m[SAYS] = 0
	return got


func _raw(at: int, n: int) -> PackedByteArray:
	var got: PackedByteArray = []
	got.resize(n)
	for i in n:
		got[i] = int(m[at + i])
	return got


## For the save: registers and queues as numbers, both memories packed.
func to_payload() -> Dictionary:
	var head: Array = []
	for i in ROM:
		head.append(m[i])
	while head.size() > IN and head[-1] == 0.0:
		head.pop_back()
	return {"head": head, "rom": _pack(program()), "ram": _pack(memory())}


static func from_payload(d: Variant) -> Processor:
	var p: Processor = Processor.new()
	if not d is Dictionary or not d.get("head") is Array or not d.get("rom") is String or not d.get("ram") is String:
		return p
	var head: Array = d["head"]
	if head.size() < IN or head.size() > ROM or head.any(func(v: Variant) -> bool: return not (v is float or v is int) or not is_finite(float(v))):
		return p
	var next: PackedFloat64Array = []
	next.resize(ROM)
	for i in head.size():
		next[i] = head[i]
	next[0] = clampi(int(next[0]), 0, 2048)
	next[1] = clampi(int(next[1]), 0, 2048)
	next.append_array(PackedFloat64Array(Array(_unpack(d["rom"], int(next[0])))))
	next.append_array(PackedFloat64Array(Array(_unpack(d["ram"], int(next[1])))))
	if SimBridge.plant_step(9, next, [0, 1.0, 0.0, 0.0, 0.0]).size() == next.size() + 1: # the core checks every number
		p.m = next
	return p


static func _pack(raw: PackedByteArray) -> String:
	var n: int = raw.size()
	while n > 0 and raw[n - 1] == 0:
		n -= 1
	return Marshalls.raw_to_base64(raw.slice(0, n)) if n > 0 else ""


static func _unpack(text: String, size: int) -> PackedByteArray:
	var raw: PackedByteArray = Marshalls.base64_to_raw(text) if text != "" and text.length() < 3000 else PackedByteArray()
	raw.resize(size)
	return raw
