extends TestCase
## What is in the chips, checked against arithmetic written here once more by other means; the assembler and the
## machine that runs its bytes; chips and boards of a player's own.


class Lone extends RefCounted:
	## The gates of one chip alone, inputs set by name.
	var s: Dictionary
	var gates: PackedFloat64Array = []
	var level: Dictionary = {}
	var out: Dictionary = {}
	var a: PackedFloat64Array = []

	func _init(kind: String) -> void:
		s = Chips.spec(kind)
		var pins: PackedFloat64Array = []
		var rows: PackedFloat64Array = []
		for g: Array in s["gates"]:
			rows.append_array([g[0], pins.size(), (g[1] as Array).size(), g[2], 10])
			for w: int in g[1]:
				pins.append(w)
		a = [s["wires"], (s["gates"] as Array).size(), pins.size()]
		a.append_array(rows)
		a.append_array(pins)

	## in: {pin: 0 or 1}. Those not named keep what they had.
	func put(to: Dictionary) -> Lone:
		level.merge(to, true)
		var net: PackedFloat64Array = []
		net.resize(s["wires"])
		net.fill(3.0)
		for x: Array in s["in"]:
			net[x[1]] = level.get(x[0], 0)
		var b: PackedFloat64Array = [100000.0, 5000.0]
		b.append_array(net)
		b.append_array(gates)
		var r: PackedFloat64Array = SimBridge.plant_step(8, a, b)
		if r.is_empty():
			out = {}
			return self
		gates = r.slice(4 + int(s["wires"]))
		for x: Array in s["out"]:
			out[x[0]] = int(r[4 + x[1]])
		return self

	func number(names: Array) -> int:
		var n: int = 0
		for i in names.size():
			n |= int(out.get(names[i], 9)) << i
		return n

	func set_number(names: Array, v: int, more: Dictionary = {}) -> Lone:
		var to: Dictionary = more.duplicate()
		for i in names.size():
			to[names[i]] = v >> i & 1
		return put(to)

	func edge(pin: String = "C") -> Lone:
		put({pin: 0})
		return put({pin: 1})


static func _names(prefix: String, n: int) -> Array:
	return range(n).map(func(i: int) -> String: return "%s%d" % [prefix, i])


func test_gate_chips() -> void:
	var laws: Dictionary = {"ic_and": func(a: int, b: int) -> int: return a * b, "ic_or": func(a: int, b: int) -> int: return maxi(a, b), "ic_nand": func(a: int, b: int) -> int: return 1 - a * b,
		"ic_nor": func(a: int, b: int) -> int: return 1 - maxi(a, b), "ic_xor": func(a: int, b: int) -> int: return absi(a - b), "ic_xnor": func(a: int, b: int) -> int: return 1 - absi(a - b)}
	for kind: String in laws:
		var t: Lone = Lone.new(kind)
		for x in 256:
			t.set_number(["1A", "1B", "2A", "2B", "3A", "3B", "4A", "4B"], x)
			for k in 4:
				eq(t.out["%dY" % (k + 1)], laws[kind].call(x >> 2 * k & 1, x >> (2 * k + 1) & 1), "%s gate %d with %d" % [kind, k + 1, x])
	for kind: String in ["ic_inverter", "ic_schmitt"]:
		var t: Lone = Lone.new(kind)
		for x in 64:
			t.set_number(["1A", "2A", "3A", "4A", "5A", "6A"], x)
			eq(t.number(["1Y", "2Y", "3Y", "4Y", "5Y", "6Y"]), 63 - x, "%s with %d" % [kind, x])
	var t: Lone = Lone.new("ic_buffer")
	for x in 4:
		t.put({"1A": x & 1, "1E": x >> 1})
		eq(t.out["1Y"], x & 1 if x > 1 else 3, "a buffer that lets go")
	t = Lone.new("ic_clock_buffer")
	eq(t.put({"IN": 1}).number(_names("Y", 5)), 31, "five the same")


func test_choosing_and_counting_chips() -> void:
	var t: Lone = Lone.new("ic_mux")
	for x in 8:
		t.put({"1A": x & 1, "1B": x >> 1 & 1, "S": x >> 2, "E": 1})
		eq(t.out["1Y"], x >> (x >> 2) & 1, "selector %d" % x)
	eq(t.put({"E": 0}).out["1Y"], 0, "a selector that is off")
	t = Lone.new("ic_decoder")
	for x in 8:
		eq(t.set_number(["A", "B", "C"], x, {"E": 1}).number(_names("Y", 8)), 1 << x, "decoder %d" % x)
	eq(t.put({"E": 0}).number(_names("Y", 8)), 0, "a decoder that is off")
	t = Lone.new("ic_encoder")
	for x in 256:
		t.set_number(_names("I", 8), x)
		eq(t.out["ANY"], int(x > 0), "encoder, any of %d" % x)
		if x > 0:
			eq(t.number(["A", "B", "C"]), int(log(x + 0.5) / log(2.0)), "encoder, highest of %d" % x)
	t = Lone.new("ic_adder")
	for x in 512:
		eq(t.set_number(_names("A", 4) + _names("B", 4) + ["CI"], x).number(_names("S", 4) + ["CO"]), (x & 15) + (x >> 4 & 15) + (x >> 8), "adder %d" % x)
	t = Lone.new("ic_comparator")
	for x in 256:
		t.set_number(_names("A", 4) + _names("B", 4), x, {"E": 1})
		var a: int = x & 15
		eq(t.number(["LT", "EQ", "GT"]), 1 if a < x >> 4 else 2 if a == x >> 4 else 4, "comparator %d" % x)
	t = Lone.new("ic_display_decoder")
	for x in 16:
		t.set_number(["A", "B", "C", "D"], x, {"E": 1})
		var lit: String = ""
		for c: String in "abcdefg":
			lit += c if t.out[c] == 1 else ""
		eq(lit, ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abcdfg", "abcefg", "cdefg", "adef", "bcdeg", "adefg", "aefg"].map(func(s: String) -> String:
			var c: Array = Array(s.split(""))
			c.sort()
			return "".join(c))[x], "figure %X" % x)


func test_arithmetic_chip() -> void:
	var t: Lone = Lone.new("ic_alu")
	for x in 4096:
		if x % 3 != 0 and x > 600: # a third of the later ones is enough
			continue
		var a: int = x & 15
		var b: int = x >> 4 & 15
		var ci: int = x >> 8 & 1
		var op: int = x >> 9
		var want: int = [a + b + ci, a + (15 - b) + ci, a & b, a | b, a ^ b, 15 - a, a * 2 + ci, b][op]
		t.set_number(_names("A", 4) + _names("B", 4) + ["CI", "S0", "S1", "S2"], x)
		eq(t.number(_names("F", 4)), want & 15, "operation %d of %d and %d, carry %d" % [op, a, b, ci])
		eq(t.out["Z"], int(want & 15 == 0), "zero")
		if op in [0, 1, 6]:
			eq(t.out["CO"], want >> 4, "carry out of %d" % op)


func test_memory_chips() -> void:
	var t: Lone = Lone.new("ic_latch")
	for x: Array in [[1, 0, 1], [0, 0, 1], [0, 1, 0], [0, 0, 0], [1, 0, 1]]:
		eq(t.put({"1S": x[0], "1R": x[1]}).out["1Q"], x[2], "set, keep, reset, keep")
	for x: Array in [[1, 1, 1], [0, 0, 1], [0, 1, 0], [1, 0, 0]]:
		eq(t.put({"3D": x[0], "3E": x[1]}).out["3Q"], x[2], "follow and hold")
	t = Lone.new("ic_flipflop")
	t.put({"1R": 1, "2R": 1, "1C": 0, "2C": 0})
	t.put({"1R": 0, "2R": 0})
	var was: int = 0
	for d: int in [1, 0, 0, 1, 1, 0]:
		t.put({"1D": d, "1C": 0})
		eq(t.out["1Q"], was, "nothing before the edge")
		eq(t.put({"1C": 1}).out["1Q"], d, "D at the edge")
		eq(t.put({"1D": 1 - d}).out["1Q"], d, "nothing after it")
		eq(t.out["1N"], 1 - d, "N is the other")
		was = d
	t = Lone.new("ic_jk")
	t.put({"1R": 1, "1C": 0})
	t.put({"1R": 0})
	was = 0
	for x: int in [1, 0, 2, 3, 3, 0, 1, 3]:
		was = [was, 1, 0, 1 - was][x]
		eq(t.put({"1J": x & 1, "1K": x >> 1}).edge("1C").out["1Q"], was, "JK %d" % x)
	for bits in [4, 8]:
		t = Lone.new("ic_register" if bits == 4 else "ic_register_8")
		t.put({"R": 1, "C": 0, "OE": 1})
		t.put({"R": 0})
		var kept: int = 0
		for x: int in [5, 9, 170, 255, 1, 128]:
			var v: int = x & (1 << bits) - 1
			t.set_number(_names("D", bits), v, {"LD": 0}).edge()
			eq(t.number(_names("Q", bits)), kept, "LD low keeps")
			t.put({"LD": 1}).edge()
			kept = v
			eq(t.number(_names("Q", bits)), kept, "register of %d takes %d" % [bits, v])
		eq(t.put({"OE": 0}).out["Q0"], 3, "it lets go")
	t = Lone.new("ic_shift")
	t.put({"R": 1, "C": 0, "E": 1})
	t.put({"R": 0})
	var row: int = 0
	for d: int in [1, 0, 1, 1, 0, 0, 1, 0, 1, 1]:
		row = (row << 1 | d) & 255
		eq(t.put({"D": d}).edge().number(_names("Q", 8)), row, "shift register")
	t = Lone.new("ic_memory")
	t.put({"OE": 1, "WE": 0})
	for i in 16:
		t.set_number(_names("A", 4) + _names("D", 4), i | (i * 7 + 3 & 15) << 4)
		t.put({"WE": 1})
		t.put({"WE": 0})
	for i in 16:
		eq(t.set_number(_names("A", 4), i, {"D0": 1, "D1": 0}).number(_names("Q", 4)), i * 7 + 3 & 15, "memory place %d" % i)


func test_counters() -> void:
	var t: Lone = Lone.new("ic_counter")
	t.put({"R": 1, "C": 0, "EN": 1, "LD": 0})
	t.put({"R": 0})
	for i in range(1, 36):
		t.edge()
		eq(t.number(_names("Q", 4)), i & 15, "counts to %d" % i)
		eq(t.out["CO"], int(i & 15 == 15), "carry at 15")
	t.put({"EN": 0}).edge()
	eq(t.number(_names("Q", 4)), 3, "EN low waits")
	t.set_number(_names("D", 4), 12, {"LD": 1}).edge()
	eq(t.number(_names("Q", 4)), 12, "loads")
	t = Lone.new("ic_decade")
	t.put({"R": 1, "C": 0, "EN": 1})
	t.put({"R": 0})
	for i in range(1, 25):
		eq(t.edge().number(_names("Q", 4)), i % 10, "decade %d" % i)
	t = Lone.new("ic_bus")
	for dir in 2:
		for x: int in [0, 90, 165, 255]:
			t.set_number(_names("A" if dir == 1 else "B", 8), x, {"DIR": dir, "E": 1})
			eq(t.number(_names("B" if dir == 1 else "A", 8)), x, "bus with DIR %d" % dir)


# ---------------------------------------------------------------- the machine

func _run(text: String, clocks: int = 20000) -> Processor:
	var made: Dictionary = Assembler.build(text)
	eq(made["errors"], [], "it can be read")
	var p: Processor = Processor.new(2048, 256)
	p.burn(made["bytes"])
	p.run(clocks * 10.0, 0.1)
	return p


func test_every_instruction_there_and_back() -> void:
	var text: String = ""
	var n: int = 0
	for w: String in Assembler.PLAIN:
		text += w + "\n"
		n += 1
	for w: String in Assembler.WITH:
		for how: String in Assembler.WITH[w]:
			text += "%s %s\n" % [w, {"#": "#%d" % (n % 256), "a": "0x%03X" % (n * 7), "x": "0x%03X,X" % (n * 5), "b": "B", "p": str(n % 16)}[how]]
			n += 1
		check(Assembler.MEANS.has(w), "%s is explained" % w)
	var made: Dictionary = Assembler.build(text)
	eq(made["errors"], [], "all can be written")
	var at: int = 0
	var back: String = ""
	while at < made["bytes"].size():
		var r: Array = Assembler.read(made["bytes"], at)
		back += r[0] + "\n"
		at += r[1]
	eq(back, text, "%d instructions there and back" % n)
	for i in 256: # what the assembler can write the machine knows, and nothing else
		var known: bool = not String(Assembler.read(PackedByteArray([i, 0, 8]), 0)[0]).begins_with(".byte")
		var p: Processor = Processor.new(2048, 256)
		p.burn(PackedByteArray([i, 0, 8, 1, 1, 1, 1]))
		p.step()
		eq(p.stopped() != 2, known, "code %02X" % i)


func test_programs() -> void:
	var p: Processor = _run("        LDA #200\n        ADD #100\n        STA low\n        LDA #0\n        ADC #0\n        STA high\n        HLT\nlow = 0x800\nhigh = 0x801")
	eq([p.byte_at(0x800), p.byte_at(0x801), p.stopped()], [44, 1, 1], "300 in two bytes")
	p = _run("; the sum of a table\n        LDX #0\n        LDA #0\nnext:   ADD table,X\n        INX\n        CPX #5\n        JNZ next\n        OUT 0\n        HLT\ntable:  .byte 1, 2, 3, 0x10, 'A'")
	eq(p.out(0), 87, "a table")
	p = _run("        LDX #0\nmore:   LDA text,X\n        JZ done\n        OUT 15\n        INX\n        JMP more\ndone:   HLT\ntext:   .byte \"Hi; there, you\", 0")
	var said: String = ""
	for c: int in p.take(Processor.SCREEN):
		said += String.chr(c)
	eq(said, "Hi; there, you", "a text on the screen")
	p = _run("        LDA #7\n        JSR twice\n        JSR twice\n        OUT 1\n        HLT\ntwice:  TAB\n        ADD B\n        RET")
	eq(p.out(1), 28, "calls and comes back")
	p = _run("        LDA #13\n        STA n\n        LDX #0\n        LDA #1\n        STA two\nstep:   LDA one\n        ADD two\n        TAB\n        LDA two\n        STA one\n        STB two\n        LDA n\n        DEC\n        STA n\n        JNZ step\n        LDA one\n        HLT\none = 0x800\ntwo = 0x801\nn = 0x802")
	eq(p.of("a"), 233.0, "the thirteenth of Fibonacci")
	p = _run("loop: JMP loop", 5000)
	eq(p.stopped(), 0, "a circle runs, and the game goes on")
	check(p.of("cycles") <= 5010.0, "it took only its clocks")
	p = _run("again:  PSH\n        JMP again")
	eq(p.stopped(), 5, "a full stack stops it")


func test_what_the_assembler_refuses() -> void:
	for x: Array in [["LDA #300", "does not fit"], ["FOO 1", "no instruction"], ["LDA", "needs something"], ["LDA nowhere", "not known"], ["OUT 16", "ports 0 to 15"], ["a: NOP\na: NOP", "word of the machine"],
			["here: NOP\nhere: NOP", "already used"], ["LDB B", "cannot be used"], ["RET 5", "stands alone"], [".org 5\n.org 2", "cannot go back"], ["JMP 0x1000", "no address"], [".space 3000", "longer than"], ["x = ", "missing"]]:
		var r: Dictionary = Assembler.build(x[0])
		var all: String = "; ".join((r["errors"] as Array).map(func(e: Array) -> String: return e[1]))
		check(all.contains(x[1]), "\"%s\": \"%s\" says \"%s\"" % [x[0], all, x[1]])
		eq(r["bytes"].size(), 0, "nothing is made of it")
	seed(5)
	for _i in 300: # whatever is typed, it answers
		var s: String = ""
		for _k in randi() % 60:
			s += "LDA#,:;'\"=.0x-+<> \n\tBX1AZ"[randi() % 25]
		Assembler.build(s)
	check(Assembler.build("LDA #1 ; é ü 漢")["errors"].is_empty(), "comments in any language")


func test_a_processor_in_a_save() -> void:
	var p: Processor = _run(ProgramBook.ALL["blink"]["text"], 3000)
	p.press(65)
	var q: Processor = Processor.from_payload(JSON.parse_string(JSON.stringify(p.to_payload())))
	eq(q.m, p.m, "the same machine")
	p.run(20000.0, 0.1)
	q.run(20000.0, 0.1)
	eq(q.m, p.m, "and it goes on the same way")
	for bad: Variant in [null, 5, {}, {"head": [], "rom": "", "ram": ""}, {"head": "x", "rom": 5, "ram": []}, {"head": range(374), "rom": "!!", "ram": "!!"}]:
		eq(Processor.from_payload(bad).stopped(), 0, "nonsense gives an empty machine")
	for id: String in ProgramBook.ALL:
		eq(Assembler.build(ProgramBook.ALL[id]["text"], 1024)["errors"], [], "program %s can be read" % id)


# ---------------------------------------------------------------- of one's own

func test_a_chip_of_ones_own() -> void:
	var s: GameSession = GameSession.create_new(5, "survival")
	var d: Dictionary = Designs.chip_from(ElExamples.lay("full_adder"), "Full adder [b]")
	check(not d.has("why"), "a full adder becomes a chip: %s" % d.get("why", ""))
	if d.has("why"):
		return
	eq(d["gates"], 5, "five gates are used, the others left out")
	eq(d["name"], "Full adder  b", "no tricks in a name")
	var id: String = Designs.add(s, d)
	Designs.open(s)
	var item: String = "chip_" + id
	check(ItemDB.ITEMS.has(item) and RecipeDB.has(item) and ElParts.has(item), "it is an item, a recipe and a part")
	eq(ElParts.pins(item).size(), 8, "five signals, one spare pin and the supply")
	var t: Lone = Lone.new(item)
	for x in 8:
		eq(t.set_number(["P1", "P2", "P3"], x).number(["P4", "P5"]), (x & 1) + (x >> 1 & 1) + (x >> 2), "it adds %d" % x)
	for x: Array in [["led", "no gate"], ["timer", "cannot go into a chip"]]:
		var why: String = Designs.chip_from(ElExamples.lay(x[0]), "x").get("why", "")
		check(why.to_lower().contains(x[1]), "%s: \"%s\"" % [x[0], why])
	var copy: GameSession = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))["session"]
	eq(copy.designs.keys(), [id], "it is in the save")
	check(ElParts.has(item), "and still a part")
	Designs.open(GameSession.create_new(6, "survival"))
	check(not ItemDB.ITEMS.has(item) and not ElParts.has(item) and not RecipeDB.has(item), "another world does not know it")


## The save reads back what it wrote and what it replaces: the older file does not know the newest design.
func test_saving_keeps_the_open_world() -> void:
	var s: GameSession = GameSession.create_new(5, "survival")
	var path: String = "user://test_designs/world.json"
	SaveManager.delete_all(path)
	check(SaveManager.save_game(s, path)["ok"], "saved without a design")
	var d: Dictionary = Pcb.from_bread(ElExamples.lay("led"))
	Pcb.make_all(d)
	var id: String = Designs.add(s, {"kind": "board", "name": "Lamp", "pcb": d, "ok": true})
	for n in 2:
		check(SaveManager.save_game(s, path)["ok"], "saved with one")
		var item: String = "board_" + id
		check(ItemDB.ITEMS.has(item) and RecipeDB.has(item) and is_same(Designs.of(item), s.designs[id]), "after save %d it is still an item, a recipe and the design of this world" % (n + 2))
	SaveManager.delete_all(path)


func test_boards_of_ones_own() -> void:
	var s: GameSession = GameSession.create_new(5, "survival")
	for name: String in ["led", "timer", "counter", "alu", "thermometer", "motor_control", "controller", "rectifier"]:
		var bread: Dictionary = ElExamples.lay(name)
		eq(Pcb.why_not(bread), "", "%s can become a board" % name)
		var d: Dictionary = Pcb.from_bread(bread)
		check(Pcb.make_all(d), "%s finds room and a way" % name)
		eq(Pcb.check(d), PackedStringArray(), "%s keeps the rules" % name)
		eq(_groups(Pcb.nodes(d)), _groups(Bread.nets(bread, ElExamples.HOUSING)), "%s: copper joins what the wires joined" % name)
		var again: Dictionary = Pcb.read(JSON.parse_string(JSON.stringify(d)))
		eq(again["tracks"], d["tracks"], "%s: copper survives a save" % name)
		eq(Pcb.check(again), PackedStringArray(), "%s: and is still right" % name)
	var d: Dictionary = Pcb.from_bread(ElExamples.lay("timer"))
	Pcb.make_all(d)
	var id: String = Designs.add(s, {"kind": "board", "name": "Clock", "pcb": d, "ok": true})
	Designs.open(s)
	for prefix: String in Designs.STEPS:
		check(ItemDB.ITEMS.has(prefix + id) and RecipeDB.has(prefix + id), "%s is an item with a recipe" % prefix)
	eq(RecipeDB.RECIPES["placed_" + id]["in"]["carbon_resistor"], 3, "what is on it goes into it")
	var cut: Dictionary = d.duplicate(true)
	(cut["tracks"] as Array).pop_back()
	check(not Pcb.check(cut).is_empty(), "a missing track is found: %s" % str(Pcb.check(cut)))
	var short: Dictionary = d.duplicate(true)
	short["tracks"].append([0, Pcb.edge_pad(0).x, 2, Pcb.edge_pad(1).x, 2])
	check(" ".join(Pcb.check(short)).contains("keeps apart"), "a short is found: %s" % str(Pcb.check(short)))
	var over: Dictionary = d.duplicate(true)
	over["place"][0] = over["place"][1]
	check(" ".join(Pcb.check(over)).contains("same place"), "two parts on one place are found")
	eq(Pcb.route(cut), 0, "the router mends a cut")
	eq(Pcb.check(cut), PackedStringArray(), "and it is right again")


## Which pins and screws hang together, as a comparable list; screws of a workbench only are left out.
func _groups(n: Dictionary) -> Array:
	var of: Dictionary = {}
	for i in ElExamples.HOUSING:
		of.get_or_add(n["strip"][i], []).append("s%d" % i)
	for i in (n["pins"] as Array).size():
		for k in n["pins"][i].size():
			of.get_or_add(n["pins"][i][k], []).append("%d.%d" % [i, k])
	var out: Array = of.values().filter(func(g: Array) -> bool: return g.size() > 1).map(func(g: Array) -> String:
		g.sort()
		return " ".join(g))
	out.sort()
	return out


func test_saves_with_bad_designs() -> void:
	var s: GameSession = GameSession.create_new(5, "survival")
	var good: Dictionary = JSON.parse_string(JSON.stringify(s.to_payload()))
	check(not good.has("designs") or good["designs"] == {}, "an empty library")
	good.erase("designs")
	check(GameSession.from_payload(good)["ok"], "a world from before Era IV opens")
	for bad: Variant in [5, {"d1": 5}, {"x": {"kind": "program", "name": "a", "text": ""}}, {"d1": {"kind": "virus", "name": "a"}}, {"d1": {"kind": "chip", "name": "a", "pins": "A VCC GND", "logic": "A=SHELL(x)"}},
			{"d1": {"kind": "board", "name": "a", "pcb": {"parts": [{"k": "nothing"}], "nets": [], "place": [[]], "tracks": [], "vias": []}}}, {"d1": {"kind": "circuit", "name": "a", "bread": {"board": "wood"}}}]:
		var p: Dictionary = good.duplicate(true)
		p["designs"] = bad
		check(not GameSession.from_payload(p)["ok"], "refused: %s" % str(bad).left(60))
