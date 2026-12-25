extends TestCase
## Drawings, their revisions, the boards made after them and the files they travel in.


func _world() -> GameSession:
	var s: GameSession = GameSession.create_new(5, "survival")
	Designs.open(s)
	return s


func _sheet(text: String) -> Dictionary:
	var r: Dictionary = SheetText.read(text)
	eq(r["why"], "", "the text can be read")
	return r["sheet"]


const HALF_ADDER: String = "in A@1 B@2\nout S@3 C@4\nxor A B S\nand A B C\nr:100k A -\nr:100k B -"
const TRUTH: Array = [{"n": "Every row", "t": "table", "x": "S = A ^ B; C = A & B", "v": 10.0}]


## A tested drawing in the library. Its id.
func _kept(s: GameSession, name: String, text: String, tests: Array) -> String:
	var d: Dictionary = SheetDesigns.fresh(name, "logic")
	d["sheet"] = _sheet(text)
	d["tests"] = tests.duplicate(true)
	var id: String = Designs.add(s, d)
	var found: Dictionary = SheetDesigns.examine(d["sheet"], d["tests"], id)
	check(found["ok"], "%s is good: %s" % [name, found])
	check(SheetDesigns.freeze(s, id, found) > 0, "%s has a revision" % name)
	return id


func test_a_draft_may_be_wrong_a_revision_not() -> void:
	var s: GameSession = _world()
	var d: Dictionary = SheetDesigns.fresh("Wrong", "logic")
	d["sheet"] = _sheet(HALF_ADDER.replace("and A B C", "or A B C"))
	d["tests"] = TRUTH.duplicate(true)
	var id: String = Designs.add(s, d)
	var found: Dictionary = SheetDesigns.examine(d["sheet"], d["tests"], id)
	check(not found["ok"] and SheetRules.hard(found["rules"]) == 0, "no electrical fault, but the test fails")
	check((found["tests"][0]["why"] as String).contains("C is 1"), "it says where: %s" % found["tests"][0]["why"])
	eq(SheetDesigns.freeze(s, id, found), 0, "no revision")
	check(SheetDesigns.board(s, id, 1).has("why"), "and no board")
	d["sheet"] = _sheet(HALF_ADDER)
	found = SheetDesigns.examine(d["sheet"], d["tests"], id)
	eq(SheetDesigns.freeze(s, id, found), 1, "corrected it is revision 1")
	eq(SheetDesigns.freeze(s, id, found), 1, "the same again is no new one")
	d["tests"] = []
	check(not SheetDesigns.examine(d["sheet"], d["tests"], id)["ok"], "without a test nothing is verified")


func test_the_mark_knows_circuits_not_looks() -> void:
	var a: Dictionary = _sheet(HALF_ADDER)
	var b: Dictionary = a.duplicate(true)
	SheetLayout.arrange(b)
	b["parts"][0]["r"] = 2
	eq(SheetFlat.mark(a), SheetFlat.mark(b), "moved and turned it is the same")
	Sheet.rename_net(b, "x", "y")
	b["parts"][2]["set"] = int(b["parts"][2]["set"]) - 1
	check(SheetFlat.mark(a) != SheetFlat.mark(b), "another resistor is another circuit")
	var c: Dictionary = Sheet.read(JSON.parse_string(JSON.stringify(a)))
	eq(SheetFlat.mark(c), SheetFlat.mark(a), "a save does not change it")


func test_rules_name_what_is_wrong() -> void:
	for x: Array in [
			["in A@1\nout Y@2\nnand A . Y", "input B floats", 0],
			["in A@1 B@2\nout Y@3\nnot A Y\nnot B Y", "against each other", -1],
			["in A@1\nout Y@1\nnot A Y", "both want screw 1", -1],
			["in A@1\nout Y@2 Z@3\nnot A Y", "Nothing is joined to Z", -1],
			["in A@1\nout Y@2\nic_inverter VCC=. 1A=A 1Y=Y", "VCC is free", 0],
			["in A@1\nout Y@2\nic_inverter VCC=- GND=+ 1A=A 1Y=Y", "wrong way round", 0],
			["in A@1\nio Y@2\nr:1k A Y\nr:1k Y .", "nothing is joined to 2", 1],
			["out Y@2\nr:1k + Y\nr:1k Y -\nled + -", "takes too much", 2],
			["in A@1\nout Y@2\nBP-018(low=5,high=3) MEASUREMENT=A CONTROL=Y", "lower limit has to be below", 0],
			["", "empty", -1]]:
		var all: Array = SheetRules.of(_sheet(x[0]))
		var at: int = all.find_custom(func(f: Dictionary) -> bool: return (f["say"] as String).contains(x[1]))
		check(at >= 0 and all[at]["hard"] and all[at]["part"] == x[2], "\"%s\" at part %d: %s" % [x[1], x[2], all])
	eq(SheetRules.of(_sheet(HALF_ADDER)), [], "nothing to say about a good one")


func test_official_ones_keep_the_rules() -> void:
	for id: String in BlueprintBook.all():
		var all: Array = SheetRules.of(Modules.sheet_of(id, 0))
		eq(SheetRules.hard(all), 0, "%s: %s" % [id, all])


func test_modules_in_revisions() -> void:
	var s: GameSession = _world()
	var half: String = _kept(s, "Half", HALF_ADDER, TRUTH)
	var full: String = _kept(s, "Full", "in A@1 B@2 K@3\nout S@4 C@5\n%s!1 A B x c1\n%s!1 x K S c2\nor c1 c2 C" % [half, half], [{"n": "Sums", "t": "table", "x": "S = A ^ B ^ K; C = A + B + K > 1", "v": 10.0}])
	check(Designs.in_use(s, half) and not Designs.remove(s, half), "what is used inside of another stays")
	eq(SheetFlat.bill(SheetFlat.of(s.designs[full]["sheet"])), {"ic_xor": 1, "ic_and": 1, "ic_or": 1, "carbon_resistor": 4}, "gates of both halves share chips, nothing is free")
	var mark: String = s.designs[full]["revs"][0]["fp"]
	s.designs[half]["sheet"] = _sheet(HALF_ADDER.replace("xor A B S", "xnor A B S"))
	s.designs[half]["tests"] = [{"n": "Other", "t": "table", "x": "S = !(A ^ B)", "v": 10.0}]
	eq(SheetDesigns.freeze(s, half, SheetDesigns.examine(s.designs[half]["sheet"], s.designs[half]["tests"], half)), 2, "the half adder gets a second revision")
	eq(SheetFlat.mark(s.designs[full]["sheet"]), mark, "the full adder still has the first inside")
	s.designs[half]["sheet"] = _sheet("in A@1\nout Y@2\n%s!1 A A A Y ." % full)
	check(SheetRules.of(s.designs[half]["sheet"], half).any(func(f: Dictionary) -> bool: return (f["say"] as String).contains("contains itself")), "a circle is found")


func test_a_board_keeps_its_revision() -> void:
	var s: GameSession = _world()
	var id: String = _kept(s, "Half", HALF_ADDER, TRUTH)
	var made: Dictionary = SheetDesigns.board(s, id, 1)
	check(made.has("id"), "a board: %s" % made)
	var b: Dictionary = s.designs[made["id"]]
	check(Pcb.make_all(b["pcb"]), "finds room and a way")
	eq(SheetDesigns.compare_board(s, made["id"]), PackedStringArray(), "copper joins what the drawing joins")
	for t: Dictionary in SheetDesigns.test_board(s, made["id"]):
		check(t["ok"], "the board passes the test of the drawing: %s" % t)
	check(Designs.release(s, made["id"]), "it is opened for making")
	var item: String = "board_" + String(made["id"])
	check(ItemDB.ITEMS.has(item) and RecipeDB.has(item), "an item with a recipe")
	var copper: String = str(b["pcb"])
	s.designs[id]["sheet"] = _sheet(HALF_ADDER.replace("and A B C", "nor A B C"))
	s.designs[id]["tests"] = [{"n": "Other", "t": "table", "x": "C = !(A | B)", "v": 10.0}]
	eq(SheetDesigns.freeze(s, id, SheetDesigns.examine(s.designs[id]["sheet"], s.designs[id]["tests"], id)), 2, "the drawing goes on")
	eq(str(b["pcb"]), copper, "the board does not")
	var bad: Dictionary = b["pcb"]
	(bad["nets"][3] as Array).append((bad["nets"][4] as Array).pop_back())
	check(not SheetDesigns.compare_board(s, made["id"]).is_empty(), "a line that goes elsewhere is found: %s" % SheetDesigns.compare_board(s, made["id"]))


func test_saves_and_files() -> void:
	var s: GameSession = _world()
	var half: String = _kept(s, "Half", HALF_ADDER, TRUTH)
	var full: String = _kept(s, "Full", "in A@1 B@2 K@3\nout S@4 C@5\n%s!1 A B x c1\n%s!1 x K S c2\nor c1 c2 C" % [half, half], [{"n": "Sums", "t": "table", "x": "S = A ^ B ^ K", "v": 10.0}])
	var own: String = SheetDesigns.from_official(s, "BP-018", {"low": 2})
	eq(s.designs[own]["v"]["low"], 2, "a copy of a blueprint with its settings")
	var back: GameSession = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))["session"]
	eq(JSON.stringify(back.designs), JSON.stringify(s.designs), "a save gives back what went in")
	check(not SheetDesigns.changed(back.designs[full]), "and the revision still stands")
	Designs.open(s)
	var file: Dictionary = SheetDesigns.export(s, full)
	check(file.has("path"), "written: %s" % file)
	var other: GameSession = _world()
	SheetDesigns.from_official(other, "BP-001") # so that numbers are taken
	var got: Dictionary = SheetDesigns.import(other, file["path"])
	eq(got.get("count", 0), 2, "with what it needs: %s" % got)
	var d: Dictionary = other.designs[got["id"]]
	eq(d["name"], "Full", "the right one")
	check(SheetDesigns.examine(d["sheet"], d["tests"], got["id"])["ok"], "it works here too")
	eq(other.inventory.count("ic_xor"), 0, "and brings no parts")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file["path"]))
	var text: String = JSON.stringify({"format": SheetDesigns.FORMAT, "version": 1, "main": "d1", "designs": {"d1": {"kind": "sheet", "name": "x", "sheet": {"parts": [], "ports": []}}}})
	for x: Array in [["nonsense", "no file"], [text.replace("\"version\":1", "\"version\":9"), "newer"], [text.replace("\"main\":\"d1\"", "\"main\":\"d7\""), "not complete"], [text.replace("\"d1\":{", "\"../x\":{"), "not complete"],
			[text.replace("\"parts\":[]", "\"parts\":7"), "Not taken in"], [text.replace("\"kind\":\"sheet\"", "\"kind\":\"script\""), "Not taken in"]]:
		var n: int = other.designs.size()
		var why: String = SheetDesigns.take(other, x[0]).get("why", "")
		check(why.contains(x[1]) and other.designs.size() == n, "refused: \"%s\" (%s)" % [why, x[1]])


func test_comparing() -> void:
	var rows: Array = SheetDesigns.compare(Modules.sheet_of("BP-001", 0, {"make": 0}), Modules.sheet_of("BP-001", 0, {"make": 2}))
	check(rows.size() >= 3 and rows.any(func(r: Array) -> bool: return r[0] == "Parts"), "two ways to a NAND: %s" % str(rows))
	eq(SheetDesigns.compare(_sheet(HALF_ADDER), _sheet(HALF_ADDER)), [], "the same is the same")


func test_a_proved_drawing_counts_for_what_it_does() -> void:
	var s: GameSession = GameSession.new()
	for x: Array in [["BP-001", {"make": 1}], ["BP-006", {}], ["BP-014", {"n": 8}], ["BP-020", {}], ["BP-020", {"kind": 1}]]: # with other settings it has other signals
		var had: int = int(s.stats.get("verified:" + x[0], 0))
		var d: String = SheetDesigns.from_official(s, x[0], x[1])
		eq(SheetDesigns.freeze(s, d, SheetDesigns.examine(s.designs[d]["sheet"], s.designs[d]["tests"], d)), 1, "%s %s is closed" % x)
		eq(int(s.stats.get("verified:" + x[0], 0)), had + 1, "%s %s counts as proved" % x)
	var own: Dictionary = SheetDesigns.fresh("Two of them")
	own["sheet"] = SheetText.read("in A@1 B@2\nout Y@3\nand A B x\nnot x Y")["sheet"]
	own["tests"] = [{"n": "Table", "t": "table", "x": "Y = !(A & B)", "v": 10.0}]
	var id: String = Designs.add(s, own)
	var was: int = int(s.stats.get("verified:BP-001", 0))
	SheetDesigns.freeze(s, id, SheetDesigns.examine(own["sheet"], own["tests"], id))
	eq(int(s.stats.get("verified:BP-001", 0)), was + 1, "a NAND of one's own is a NAND")
	eq(int(s.stats.get("verified:BP-003", 0)), 0, "and no AND")
