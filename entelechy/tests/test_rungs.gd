extends TestCase
## The ladder and the block picture change a program: only the line they touch, and what comes out runs as drawn.

const SAMPLE: String = """in START 1.1
in STOP_OK 1.2
in LEVEL 2.1 analog
out RUN 3.1
out LAMP 3.2
num N
RUN = (START | RUN) & STOP_OK   // holds itself
LAMP = SECOND & !RUN
N = LEVEL / 10 + 1
"""


func _orders(text: String) -> PackedInt64Array:
	var p: PlcText = PlcText.read(text)
	eq(p.faults, [], text)
	return p.code


## Every rung of every program that comes with the game, written back from its tree, is the same program.
func test_every_program_comes_back_the_same() -> void:
	var n: int = 0
	for id: String in Starters.all():
		if Starters.of(id)["lang"] == "plc":
			n += _again(id, Starters.text(id, "plc_cpu", Starters.values(id, "plc_cpu", null)))
	for id: String in PlanBook.all():
		if PlanBook.of(id).get("sort") == "plc":
			n += _again(id, PlanBook.text(id, PlanBook.values(id, {})))
	check(n > 200, "%d rungs" % n)


func _again(id: String, text: String) -> int:
	var p: PlcText = PlcText.read(text)
	if not p.good() or StText.is_it(text): # structured text is not written from its rungs
		return 0
	var out: String = text
	for r: Dictionary in p.rungs:
		if RungEdit.line_of(r) != "":
			out = RungEdit.write(out, r)
	var q: PlcText = PlcText.read(out)
	eq(q.faults, [], "%s can still be read" % id)
	check(q.code == p.code and q.tags.keys() == p.tags.keys(), "%s is the same program" % id)
	return p.rungs.size()


func test_contacts_branches_and_the_comment() -> void:
	var t: String = RungEdit.add(SAMPLE, [7, "of", ["a", "a"]], true, RungEdit.leaf("LAMP"))
	check(t.contains("RUN = (START | LAMP | RUN) & STOP_OK   // holds itself"), t)
	t = RungEdit.add(t, [7, "of", []], false, RungEdit.join(PlcText.LT, RungEdit.leaf("LEVEL"), RungEdit.leaf("900")))
	check(t.contains("& STOP_OK & LEVEL < 900   // holds itself"), t)
	t = RungEdit.turn(t, [7, "of", ["a", "b"]])
	check(t.contains("& !STOP_OK &"), t)
	t = RungEdit.turn(t, [7, "of", ["a", "b"]])
	t = RungEdit.swap(t, [7, "of", ["b"]], {})
	t = RungEdit.swap(t, [7, "of", ["a", "a", "b"]], {})
	eq(t, SAMPLE, "taken out again, not a letter is different")
	eq(_orders(t), _orders(SAMPLE), "nor an order")
	eq(RungEdit.words(RungEdit.join(PlcText.AND, RungEdit.join(PlcText.OR, RungEdit.leaf("A"), RungEdit.leaf("B")), {"op": PlcText.NOT, "t": "b", "a": RungEdit.join(PlcText.OR, RungEdit.leaf("C"), RungEdit.leaf("D"))})), "(A | B) & !(C | D)", "brackets where they are needed")


## A rung drawn from nothing runs in the controller. Until it is whole it says what is open and cannot be loaded.
func test_a_rung_from_nothing_runs() -> void:
	var t: String = SAMPLE
	var d: Array = RungEdit.declare(t, "out HORN 3.3")
	eq(d[1], "", "a new output")
	eq(RungEdit.declare(d[0], "out BELL 3.3")[1], "HORN has that channel already", "a channel is given once")
	var f: Array = RungEdit.fresh(d[0], "coil", "HORN")
	t = f[0]
	var p: PlcText = PlcText.read(t)
	eq(p.faults.size(), 1, "one place is open")
	eq([p.faults[0][0], p.faults[0][1].contains("open")], [f[1], true], "and the line is named: %s" % [p.faults])
	eq(RungEdit.rung_at(p, f[1])["name"], "HORN", "it can be drawn all the same")
	t = RungEdit.swap(t, [f[1], "of", []], RungEdit.join(PlcText.GT, RungEdit.leaf("LEVEL"), RungEdit.leaf("80%")))
	t = RungEdit.add(t, [f[1], "of", []], true, RungEdit.leaf("START"))
	check(t.contains("HORN = LEVEL > 80% | START"), t)
	var core: PlcCore = PlcCore.new(PlcText.read(t))
	for x: Array in [[0, 0, 0], [900, 0, 1], [900, 1, 1], [100, 1, 1], [100, 0, 0]]:
		core.put("LEVEL", x[0])
		core.put("START", x[1])
		core.scan(1)
		eq(core.get_("HORN"), x[2], "level %d, start %d" % [x[0], x[1]])
	var two: Array = RungEdit.fresh(t, "coil", "HORN")
	check(PlcText.read(RungEdit.swap(two[0], [two[1], "of", []], RungEdit.leaf("START"))).faults[0][1].contains("already"), "an output has one rung")
	check(not RungEdit.free_ends(PlcText.read(t), "coil").has("HORN"), "it is not offered a second time")


func test_typed_words() -> void:
	var t: Array = RungEdit.type_in(SAMPLE, [7, "of", ["a", "a"]], "LAMP & LEVEL > 5")
	eq(t[1], "", "words are understood")
	check(t[0].contains("RUN = (LAMP & LEVEL > 5 | RUN) & STOP_OK   // holds itself"), t[0])
	t = RungEdit.type_in(SAMPLE, [7, "of", ["a", "a"]], "NOBODY")
	eq(t, [SAMPLE, "nobody knows NOBODY"], "what is wrong changes nothing")
	eq(RungEdit.type_in(SAMPLE, [7, "of", ["a", "a"]], "LEVEL")[1], "a yes or no is needed here, not a number", "nor a number for a yes")
	eq(RungEdit.type_in(SAMPLE, [7, "of", ["a", "a"]], "START // x")[0], SAMPLE, "a remark is no part of it")


func test_timers_counters_and_another_end() -> void:
	var t: String = SAMPLE + "WAIT on 5s if RUN\nLOTS up if START to 12 reset if !STOP_OK\nalarm HOT if LEVEL > 900 \"Too hot\"\n"
	var p: PlcText = PlcText.read(t)
	eq(p.faults, [], "sample")
	eq(p.rungs.map(func(r: Dictionary) -> String: return RungEdit.line_of(r)).slice(3), ["WAIT on 5s if RUN", "LOTS up if START to 12 reset if !STOP_OK", "alarm HOT if LEVEL > 900 \"Too hot\""], "as written")
	t = RungEdit.change(t, 10, "pulse", "WAIT")
	check(t.contains("WAIT pulse 5s if RUN"), t)
	t = RungEdit.swap(t, [11, "reset", []], {})
	check(t.contains("LOTS up if START to 12\n"), t)
	t = RungEdit.change(t, 8, "set", "LAMP")
	check(t.contains("LAMP set if SECOND & !RUN"), t)
	t = RungEdit.change(t, 8, "coil", "LAMP")
	eq(_orders(t.replace("pulse", "on").replace("to 12\n", "to 12 reset if !STOP_OK\n")), p.code, "and back")
	var m: Array = RungEdit.move(t, 8, -1)
	eq(m[1], 7, "one up")
	check(m[0].contains("LAMP = SECOND & !RUN\nRUN = "), m[0])
	eq(RungEdit.move(t, 7, -1), [t, 7], "the first one stays")


func test_a_place_can_be_left_open() -> void:
	var t: String = RungEdit.swap(SAMPLE, [9, "of", ["a", "a"]], {})
	check(t.contains("N = 10 + 1") or t.contains("N = ? / 10 + 1"), t)
	t = RungEdit.swap(SAMPLE, [8, "of", []], {})
	check(t.contains("LAMP = ?"), t)
	check(not PlcText.read(t).good(), "not to be loaded")


# ---------------------------------------------------------------- structured text

func _st(names: String, body: String) -> PlcCore:
	var p: PlcText = PlcText.read("PROGRAM X\nVAR\n%s\nEND_VAR\n%s\nEND_PROGRAM\n" % [names, body])
	eq(p.faults, [], body)
	return PlcCore.new(p) if p.good() else null


func test_structured_text_decides() -> void:
	var c: PlcCore = _st("A, B : BOOL;".replace("A, B : BOOL;", "A : BOOL; B : BOOL; N : INT; M : INT := 7;"), """
		IF A THEN
		  A := FALSE; N := 1;
		ELSIF B THEN
		  N := 2;
		  IF M > 5 THEN M := M - 1; ELSE N := 3; END_IF;
		ELSE
		  N := -4;
		END_IF;""")
	c.scan(1)
	eq([c.get_("N"), c.get_("M")], [-4, 7], "else")
	c.put("B", 1)
	c.put("A", 1)
	c.scan(1)
	eq([c.get_("N"), c.get_("A"), c.get_("M")], [1, 0, 7], "only the first branch, though it changes what was asked")
	for want: Array in [[2, 6], [2, 5], [3, 5]]:
		c.scan(1)
		eq([c.get_("N"), c.get_("M")], want, "one in the other")


func test_structured_text_goes_round() -> void:
	var c: PlcCore = _st("I : INT; S : INT; HITS : INT; WHAT : INT; NAME : INT; L : ARRAY [1..5] OF INT;", """
		S := 0; HITS := 0;
		FOR I := 1 TO 5 DO L[I] := I * I; S := S + L[I]; IF L[I] MOD 2 = 1 THEN HITS := HITS + 1; END_IF; END_FOR;
		FOR I := 3 TO 1 BY -1 DO S := S - I; END_FOR;
		CASE WHAT OF
		  1: NAME := 10;
		  2, 3: NAME := 20; HITS := 0;
		  -1: NAME := 5;
		ELSE NAME := 99;
		END_CASE;""")
	c.scan(1)
	eq([c.get_("S"), c.get_("HITS"), c.get_("L.4"), c.get_("NAME")], [49, 3, 16, 99], "sum of squares less six")
	for x: Array in [[1, 10], [2, 20], [3, 20], [-1, 5], [7, 99]]:
		c.put("WHAT", x[0])
		c.scan(1)
		eq(c.get_("NAME"), x[1], "case %d" % x[0])


func test_structured_text_times_and_counts() -> void:
	var c: PlcCore = _st("GO : BOOL; OUT1 : BOOL; T1 : TON; C1 : CTU; N : INT;", "T1(IN := GO, PT := T#2s); C1(CU := T1.Q, R := NOT GO, PV := 1); OUT1 := T1.Q AND C1.Q; N := T1.ET + C1.CV;")
	c.put("GO", 1)
	c.scan(10)
	eq([c.get_("OUT1"), c.get_("N")], [0, 10], "one second")
	c.scan(10)
	eq([c.get_("OUT1"), c.get_("N")], [1, 21], "two")


func test_structured_text_is_the_same_program() -> void:
	var st: PlcText = PlcText.read("PROGRAM X\nVAR\n A AT %IX1.1 : BOOL; B AT %IW2.1 : INT; Q1 AT %QX3.1 : BOOL;\nEND_VAR\nQ1 := (A OR Q1) AND B < 900;\nEND_PROGRAM")
	var own: PlcText = PlcText.read("in A 1.1\nin B 2.1 analog\nout Q1 3.1\nQ1 = (A | Q1) & B < 900")
	eq(st.faults, [], "read")
	eq([st.code, st.modules()], [own.code, own.modules()], "the same orders and the same modules")


func test_structured_text_says_what_is_wrong() -> void:
	for x: Array in [["Q := A;", 5, "nobody knows Q"], ["A := 5;", 5, "A is a yes or no"], ["IF A THEN\nN := 1;\nEND_PROGRAM", 7, "not expected"], ["FOR N := 1 TO 1000 DO A := TRUE; END_FOR;", 5, "at most 256"], ["FOR N := 1 TO N DO A := TRUE; END_FOR;", 5, "fixed number"],
			["IF A THEN T(IN := A, PT := T#1s); END_IF;", 5, "outside of IF"], ["WHILE A DO N := 1; END_WHILE;", 5, "goes round by itself"], ["N := 1", 6, "; is missing"], ["T(IN := A);", 5, "needs IN and PT"], ["N := T.CV;", 5, "has .Q"], ["N := M.X;", 5, "nobody knows"]]:
		var p: PlcText = PlcText.read("PROGRAM X\nVAR\nA : BOOL; N : INT; T : TON;\nEND_VAR\n%s\nEND_PROGRAM" % x[0])
		check(not p.good() and p.faults[0][0] == x[1] and String(p.faults[0][1]).contains(x[2]), "%s -> %s" % [x[0], p.faults])
	var deep: String = "FOR N := 1 TO 200 DO FOR M := 1 TO 200 DO A := TRUE; END_FOR; END_FOR;"
	check(not PlcText.read("PROGRAM X\nVAR\nA : BOOL; N : INT; M : INT;\nEND_VAR\n%s\nEND_PROGRAM" % deep).good(), "too much work is refused")
