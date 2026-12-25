extends TestCase
## Tables of signals and the gates that are made of them.


func test_every_function_of_three_inputs_becomes_gates_that_do_it() -> void:
	var tried: int = 0
	for f in range(1, 255):
		var t: LogicTable = LogicTable.blank(3)
		for x in 8:
			t.rows[x] = f >> x & 1
		var list: Array = t.terms()
		for x in 8:
			var is_: bool = list.any(func(a: Array) -> bool: return x & int(a[1]) == int(a[0]))
			if is_ != (f >> x & 1 == 1):
				check(false, "terms of %d are wrong in row %d" % [f, x])
		var back: LogicTable = LogicTable.from_text(t.text(list))
		if back.names.size() == 3 and back.rows != t.rows:
			check(false, "%s does not read back" % t.text(list))
		if f % 9 == 0 or f in [1, 128, 105, 150, 232, 23]: # on the solver, both ways
			for nand: bool in [false, true]:
				var s: Dictionary = t.sheet(nand)
				eq(t.why, "", "%d becomes a sheet" % f)
				eq(t.proven(s), "", "%s, %s" % [t.text(list), "NAND" if nand else "gates"])
				eq(SheetRules.hard(SheetRules.of(s)), 0, "%s keeps the rules: %s" % [t.text(list), str(SheetRules.of(s)).left(200)])
				if nand:
					check((s["parts"] as Array).all(func(p: Dictionary) -> bool: return p["k"] == "g:nand"), "NAND gates only")
				tried += 1
	check(tried > 50, "%d sheets tried" % tried)


func test_short_forms() -> void:
	for x: Array in [["Y = A & B | A & !B", "Y = A"], ["Y = (A & B) | (A & C) | (B & C) | (A & B & C)", 3], ["Y = A ^ B", 2], ["Q = A | !A", "Q = 1"], ["Q = A & !A", "Q = 0"],
			["Y = A & B ? !A", "Y = B"], ["Y = A == B", 2], ["Z = A & B & C & D & E & F", 1]]:
		var t: LogicTable = LogicTable.from_text(x[0])
		eq(t.why, "", x[0])
		if x[1] is String:
			eq(t.text(), x[1], x[0])
		else:
			eq(t.terms().size(), x[1], "%s: %s" % [x[0], t.text()])
	for bad: String in ["Y = A &", "Y = Y & A", "A B", "Y = A & B & C & D & E & F & G", "Y = 1"]:
		check(LogicTable.from_text(bad).why != "", "%s: no" % bad)
	check(LogicTable.from_text("Y = A | !A").sheet(true).is_empty(), "always high takes no gate")


func test_a_drawing_is_measured_and_searched_for_idle_gates() -> void:
	var s: Dictionary = SheetText.read("in A@1\nin B@2\nout Y@3\nand A A a\nand a B y\nor y y Y", {})["sheet"]
	var t: LogicTable = LogicTable.measured(s, "Y")
	eq(t.why, "", "measured")
	eq(Array(t.rows), [0, 0, 0, 1], "it is an AND")
	eq(LogicTable.idle_gates(s), [0], "the first gate does nothing")
	var sr: Dictionary = Modules.sheet_of("BP-011", 0, BlueprintBook.values("BP-011", {}))
	var outs: Array = (sr["ports"] as Array).filter(func(q: Dictionary) -> bool: return q["d"] == "out")
	check(LogicTable.measured(sr, outs[0]["n"]).why != "", "a memory is no table: %s" % LogicTable.measured(sr, outs[0]["n"]).why)


func test_the_map_has_neighbours_that_differ_in_one() -> void:
	for n: int in [2, 3, 4]:
		var m: Dictionary = LogicTable.blank(n).map()
		var seen: Array = []
		for row: Array in m["at"]:
			for i in row.size():
				seen.append(row[i])
				eq(LogicTable._bits(row[i] ^ row[(i + 1) % row.size()]), 1, "%d: %s" % [n, row])
		seen.sort()
		eq(seen, range(1 << n), "every row once")
	eq(LogicTable.blank(5).map(), {}, "five are no map")
