extends "res://tests/era5_case.gd"
## 0.7.5: a governor that takes a signal, an arm that a board can hold, families and search of the book.


func test_a_governor_drive_sets_the_speed_of_an_engine() -> void:
	_pad(-8, -3, 8, 3)
	var g: Vector2i = _mains("alternator")
	var eng: Vector2i = engines[0]
	var d: Vector2i = Vector2i.ZERO
	for turn in 4: # any free place beside it
		var n: Vector2i = eng + BuildingDB.dir_of(turn)
		if not s.buildings.has(n) and not s.covers.has(n) and d == Vector2i.ZERO:
			d = _put("governor_drive", n.x, n.y)
			_turn_to(d, eng)
	check(d != Vector2i.ZERO, "there is room at the engine")
	eq(ElGadgets.target(s, d, s.buildings[d]), eng, "it feels the engine")
	_go(20.0)
	near(sim.rpm_of(g), 0.0, 12.0, "without a signal it closes the steam: %s" % sim.diagnose(d))
	# what a board would say, straight at its posts
	var gad: ElGadgets = sim.plant.boards.gadgets
	var p: CircuitNet.Part = CircuitNet.Part.new()
	p.told = PackedFloat64Array([10.0, 0.0, 5.0, 0.0])
	near(ElGadgets.asks(p, true, "industrial_engine"), 90.0, 0.01, "5 V is half of 180 rpm")
	p.told[2] = 0.2
	eq(ElGadgets.asks(p, true, "industrial_engine"), 0.0, "a cut wire is no speed")
	p.told[2] = 9.0
	eq(ElGadgets.asks(p, false, "industrial_engine"), 0.0, "nor is anything without a supply")
	bm.remove(d)
	gad.refresh(s.buildings.keys())
	_go(1.0)
	check(not s.buildings[eng].has("asked"), "taken away, the hand setting counts again")


func test_an_interface_holds_an_arm() -> void:
	var from: Vector2i = _put("crate", 0, 0)
	var arm: Vector2i = _put("electric_inserter", 2, 0, 2)
	var over: Vector2i = Arms.target(arm, s.buildings[arm])
	var to: Vector2i = _put("crate", over.x, over.y)
	s.buildings[from]["items"] = {"gravel": 20}
	var i: Vector2i = Vector2i.ZERO
	for n: Vector2i in [Vector2i(2, 1), Vector2i(2, -1)]:
		if i == Vector2i.ZERO and Arms.target(arm, s.buildings[arm]) != n:
			i = _put("machine_interface", n.x, n.y)
			_turn_to(i, arm)
	eq(ElGadgets.target(s, i, s.buildings[i]), arm, "it feels the arm")
	s.buildings[arm]["heat"] = 5000.0
	_go(1.0)
	check(s.buildings[arm].get("halt", false), "held: %s" % sim.diagnose(arm))
	eq(int(s.buildings[from]["items"].get("gravel", 0)), 20, "it takes nothing")
	bm.configure(i, "mode", ElGadgets.HAND)
	for _k in 20:
		s.buildings[arm]["heat"] = 5000.0
		_go(0.5)
	check(not s.buildings[arm].get("halt", false), "by hand nothing holds it")
	check(int((s.buildings[to]["items"] as Dictionary).get("gravel", 0)) > 3, "and it carries")


func test_the_book_is_sorted_and_found() -> void:
	eq(BlueprintBook.all().size(), 70, "blueprints in the book")
	for id: String in BlueprintBook.all():
		check(BlueprintBook.FAMILIES.has(BlueprintBook.family(id)), "%s has a family" % id)
		for item: String in BlueprintBook.around(id):
			check(ItemDB.is_item(item), "%s names %s, which there is" % [id, item])
	check(BlueprintBook.words("BP-024").contains("level sensor"), "found by its sensor")
	check(BlueprintBook.words("BP-058").contains("governor drive"), "found by its device")


## The instruction decoder tells the same groups as the assembler of the game has them.
func test_the_decoder_knows_the_real_instructions() -> void:
	var real: Dictionary = {} # code -> bytes
	for name: String in Assembler.PLAIN:
		real[Assembler.PLAIN[name]] = 1
	for name: String in Assembler.WITH:
		for way: String in Assembler.WITH[name]:
			real[Assembler.WITH[name][way]] = {"b": 1, "#": 2, "p": 2, "a": 3, "x": 3}[way]
	eq(real.size(), 78, "instructions")
	var sheet: Dictionary = Modules.sheet_of("BP-040", 0, {})
	var flat: Dictionary = SheetFlat.of(sheet)
	for code: int in [0x00, 0x06, 0x07, 0x10, 0x12, 0x17, 0x1B, 0x1C, 0x2B, 0x2C, 0x32, 0x33, 0x4F, 0x55, 0x56, 0x67, 0x68, 0x70, 0x71, 0x72, 0xFF]:
		var r: Dictionary = SheetBench.check(sheet, {"n": "one", "t": "steps", "x": "OPCODE=%d VALID?%d LENGTH?%d" % [code, int(real.has(code)), real.get(code, 0)], "v": 10.0}, flat)
		check(r["ok"], "code %02X: %s" % [code, r.get("why", "")])
