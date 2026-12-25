class_name PlcCore
extends RefCounted
## Runs a program of PlcText: takes a picture of all inputs, works every rung once from top to bottom, hands the
## outputs over. What changes while it works is seen the next time. Numbers are whole and stay within 32 bits; what
## goes beyond stops at the end and raises MATH, as does a division by nothing, which gives 0.

const P: GDScript = preload("res://scripts/plc/plc_text.gd")
const DEEP: int = 64

var prog: PlcText = null
var vals: PackedInt64Array = PackedInt64Array()
var forced: Dictionary = {} # place -> value, for a test on a bench of its own
var scans: int = 0

var _stack: PackedInt64Array = PackedInt64Array()
var _clock: int = 0 # tenths


func _init(p: PlcText) -> void:
	prog = p
	_stack.resize(DEEP + 8)
	reset({})


## From the beginning. keep: name -> value of what stays.
func reset(keep: Dictionary) -> void:
	vals.resize(prog.size)
	vals.fill(0)
	scans = 0
	_clock = 0
	for name: String in prog.tags:
		var t: Dictionary = prog.tags[name]
		if t["k"] == "list":
			var from: Array = keep[name] if t["keep"] and keep.get(name) is Array else t["start"]
			for k in mini(from.size(), t["n"]):
				vals[int(t["i"]) + k] = clampi(int(from[k]), -P.BIG, P.BIG)
		elif keep.has(name) and not keep[name] is Array and (t.get("keep", false) or t["k"] in ["set", "switch"]):
			vals[t["i"]] = clampi(int(keep[name]), t.get("lo", -P.BIG), t.get("hi", P.BIG))
		elif t.has("init"):
			vals[t["i"]] = int(t["init"])


## What has to outlast a loss of current.
func kept(all: bool) -> Dictionary:
	var out: Dictionary = {}
	for name: String in prog.tags:
		var t: Dictionary = prog.tags[name]
		if t["k"] == "list":
			if all and t["keep"]:
				out[name] = Array(vals.slice(t["i"], int(t["i"]) + int(t["n"])))
		elif t["k"] in ["set", "switch"] or all and t.get("keep", false):
			out[name] = vals[t["i"]]
	return out


func get_(name: String) -> int:
	return vals[place(name)] if place(name) >= 0 else 0


## Where a name has its value: STOCK.3 is the third of a list. -1 for a name nobody knows.
func place(name: String) -> int:
	if prog.tags.has(name):
		return prog.tags[name]["i"]
	var l: Dictionary = prog.tags.get(name.get_slice(".", 0), {})
	var k: int = name.get_slice(".", 1).to_int()
	return int(l["i"]) + k - 1 if l.get("k", "") == "list" and k >= 1 and k <= int(l["n"]) else -1


func put(name: String, v: int) -> void:
	if prog.tags.has(name):
		vals[prog.tags[name]["i"]] = v


## Scan of so many tenths.
func scan(tenths: int) -> void:
	_clock += tenths
	put("FIRST", int(scans == 0))
	put("SECOND", int(_clock % 10 < 5))
	put("SCAN", tenths)
	vals[prog.tags["MATH"]["i"]] = 0
	for i: int in forced:
		vals[i] = forced[i]
	_work(tenths, prog.code)
	for i: int in forced:
		vals[i] = forced[i]
	scans += 1


func _fit(x: int) -> int:
	if x > P.BIG or x < -P.BIG:
		vals[prog.tags["MATH"]["i"]] = 1
		return clampi(x, -P.BIG, P.BIG)
	return x


func _bad() -> int:
	vals[prog.tags["MATH"]["i"]] = 1
	return 0


## Works a piece of a program and gives what is left: a yes, a no or a number.
func ask(code: PackedInt64Array) -> int:
	_stack[0] = 0
	_work(0, code)
	return _stack[0]


func _work(dt: int, code: PackedInt64Array) -> void:
	var s: PackedInt64Array = _stack
	var n: int = 0
	var at: int = 0
	var end: int = code.size()
	while at < end:
		var x: int = code[at + 1]
		match code[at]:
			P.LOAD:
				s[n] = vals[x]
				n = mini(n + 1, DEEP)
			P.PUSH:
				s[n] = x
				n = mini(n + 1, DEEP)
			P.AND:
				n -= 1
				s[n - 1] = s[n - 1] & s[n]
			P.OR:
				n -= 1
				s[n - 1] = s[n - 1] | s[n]
			P.NOT:
				s[n - 1] = 1 - s[n - 1]
			P.LT:
				n -= 1
				s[n - 1] = int(s[n - 1] < s[n])
			P.LE:
				n -= 1
				s[n - 1] = int(s[n - 1] <= s[n])
			P.GT:
				n -= 1
				s[n - 1] = int(s[n - 1] > s[n])
			P.GE:
				n -= 1
				s[n - 1] = int(s[n - 1] >= s[n])
			P.EQ:
				n -= 1
				s[n - 1] = int(s[n - 1] == s[n])
			P.NE:
				n -= 1
				s[n - 1] = int(s[n - 1] != s[n])
			P.ADD:
				n -= 1
				s[n - 1] = _fit(s[n - 1] + s[n])
			P.SUB:
				n -= 1
				s[n - 1] = _fit(s[n - 1] - s[n])
			P.MUL:
				n -= 1
				s[n - 1] = _fit(s[n - 1] * s[n])
			P.DIV, P.MOD:
				n -= 1
				if s[n] == 0:
					vals[prog.tags["MATH"]["i"]] = 1
					s[n - 1] = 0
				else:
					s[n - 1] = s[n - 1] / s[n] if code[at] == P.DIV else s[n - 1] % s[n]
			P.NEG:
				s[n - 1] = -s[n - 1]
			P.ABS:
				s[n - 1] = absi(s[n - 1])
			P.MIN:
				n -= 1
				s[n - 1] = mini(s[n - 1], s[n])
			P.MAX:
				n -= 1
				s[n - 1] = maxi(s[n - 1], s[n])
			P.RISE, P.FALL: # the place remembers the last time, 2 for never
				var now: int = s[n - 1]
				var was: int = vals[x]
				vals[x] = now
				s[n - 1] = int(now == 1 and was == 0) if code[at] == P.RISE else int(now == 0 and was == 1)
			P.STORE, P.STORE_BIT:
				n -= 1
				vals[x] = s[n]
			P.SET:
				n -= 1
				if s[n] != 0:
					vals[x] = 1
			P.RESET:
				n -= 1
				if s[n] != 0:
					vals[x] = 0
			P.SKIP:
				n -= 1
				if s[n] == 0:
					at = x
					continue
			P.TON:
				n -= 2
				vals[x + 1] = mini(vals[x + 1] + dt, s[n + 1]) if s[n] != 0 else 0
				vals[x] = int(s[n] != 0 and vals[x + 1] >= s[n + 1])
			P.TOF:
				n -= 2
				vals[x + 1] = 0 if s[n] != 0 else mini(vals[x + 1] + dt, s[n + 1])
				vals[x] = int(s[n] != 0 or vals[x] != 0 and vals[x + 1] < s[n + 1])
			P.TP: # the third place remembers the condition
				n -= 2
				if s[n] != 0 and vals[x + 2] == 0 and vals[x] == 0:
					vals[x] = 1
					vals[x + 1] = 0
				elif vals[x] != 0:
					vals[x + 1] += dt
					vals[x] = int(vals[x + 1] < s[n + 1])
				vals[x + 2] = s[n]
			P.CTU, P.CTD:
				n -= 3
				var down: bool = code[at] == P.CTD
				if s[n + 2] != 0 or scans == 0 and down:
					vals[x + 1] = s[n + 1] if down else 0
				elif s[n] != 0 and vals[x + 2] == 0:
					vals[x + 1] = maxi(vals[x + 1] - 1, 0) if down else mini(vals[x + 1] + 1, P.BIG)
				vals[x + 2] = s[n]
				vals[x] = int(vals[x + 1] <= 0) if down else int(vals[x + 1] >= s[n + 1])
			P.ALARM: # place + 1: not seen yet, + 2: the last time
				n -= 1
				if s[n] != 0 and vals[x + 2] == 0:
					vals[x + 1] = 1
				if vals[prog.tags["ACK"]["i"]] != 0:
					vals[x + 1] = 0
				vals[x + 2] = s[n]
				vals[x] = s[n]
			P.AT:
				s[n - 1] = vals[x % P.WIDE + s[n - 1] - 1] if s[n - 1] >= 1 and s[n - 1] <= x / P.WIDE else _bad()
			P.FIND, P.COUNT, P.SUM, P.MOST, P.LEAST:
				var i: int = x % P.WIDE
				var l: PackedInt64Array = vals.slice(i, i + x / P.WIDE)
				match code[at]:
					P.FIND:
						s[n - 1] = l.find(s[n - 1]) + 1
					P.COUNT:
						s[n - 1] = l.count(s[n - 1])
					_:
						var y: int = l[0]
						for k in range(1, l.size()):
							y = y + l[k] if code[at] == P.SUM else maxi(y, l[k]) if code[at] == P.MOST else mini(y, l[k])
						s[n] = _fit(y)
						n = mini(n + 1, DEEP)
			P.BOTH:
				n -= 1
				var got: int = 0
				for k in x / P.WIDE % P.WIDE:
					if vals[x % P.WIDE + k] == s[n - 1] and vals[x / P.WIDE / P.WIDE + k] == s[n]:
						got = k + 1
						break
				s[n - 1] = got
			P.INTO:
				n -= 2
				if s[n + 1] >= 1 and s[n + 1] <= x / P.WIDE:
					vals[x % P.WIDE + s[n + 1] - 1] = s[n]
				else:
					_bad()
			P.ADDS:
				n -= 1
				var free: int = vals.find(0, x % P.WIDE)
				if free >= 0 and free < x % P.WIDE + x / P.WIDE:
					vals[free] = s[n]
				else:
					_bad()
			P.SHIFT:
				n -= 1
				for k in range(x % P.WIDE + x / P.WIDE - 1, x % P.WIDE, -1):
					vals[k] = vals[k - 1]
				vals[x % P.WIDE] = s[n]
			P.DROP:
				n -= 1
				if s[n] >= 1 and s[n] <= x / P.WIDE:
					for k in range(x % P.WIDE + s[n] - 1, x % P.WIDE + x / P.WIDE - 1):
						vals[k] = vals[k + 1]
					vals[x % P.WIDE + x / P.WIDE - 1] = 0
				else:
					_bad()
			P.CLEAR:
				for k in x / P.WIDE:
					vals[x % P.WIDE + k] = 0
			P.SEQ: # state, time in it, fault
				n -= 3
				if s[n + 2] != 0:
					vals[x + 2] = 0
				if s[n + 1] != 0 or vals[x + 2] != 0:
					vals[x] = 0
					vals[x + 1] = 0
				elif vals[x] == 0 and s[n] != 0:
					vals[x] = 1
					vals[x + 1] = 0
				else:
					vals[x + 1] = mini(vals[x + 1] + dt, P.BIG)
			P.NEXT:
				n -= 3
				if s[n] != 0 and vals[x] == s[n + 1] and vals[x + 1] > 0:
					vals[x] = s[n + 2]
					vals[x + 1] = 0
			P.LATE:
				n -= 2
				if vals[x] == s[n + 1] and vals[x + 1] >= s[n]:
					vals[x + 2] = 1
					vals[x] = 0
					vals[x + 1] = 0
		at += 2
