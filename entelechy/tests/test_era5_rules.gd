extends "res://tests/era5_case.gd"
## What the audit lists of the directive name one by one and no other test holds: renaming and doubling a drawing, a
## module changed for its newer revision, files with a part missing, parts turned on a board, copper on two sides, and an
## assembler without current, without a part or without room for what it makes.

const HALF: String = "in A@1 B@2\nout S@3 C@4\nxor A B S\nand A B C\nr:100k A -\nr:100k B -"
const HALF_OTHER: String = "in A@1 B@2\nout S@3 C@4\nnand A B q\nnand A q x\nnand B q y\nnand x y S\nnand q q C\nr:100k A -\nr:100k B -"
const HALF_TEST: Array = [{"n": "Every row", "t": "table", "x": "S = A ^ B; C = A & B", "v": 10.0}]
const FULL_TEST: Array = [{"n": "Sums", "t": "table", "x": "S = A ^ B ^ K; C = A + B + K > 1", "v": 10.0}]


func _drawn(name: String, text: String, tests: Array) -> String:
	var r: Dictionary = SheetText.read(text)
	eq(r["why"], "", "%s can be read" % name)
	var d: Dictionary = SheetDesigns.fresh(name, "logic")
	d["sheet"] = r["sheet"]
	d["tests"] = tests.duplicate(true)
	var id: String = Designs.add(s, d)
	check(_closed_as(id) == 1, "%s is revision 1" % name)
	return id


func _closed_as(id: String) -> int:
	var found: Dictionary = SheetDesigns.examine(s.designs[id]["sheet"], s.designs[id]["tests"], id)
	check(found["ok"], "%s passes: %s" % [s.designs[id]["name"], str(found).left(400)])
	return SheetDesigns.freeze(s, id, found)


func _adder(half: String) -> String:
	return _drawn("Full", "in A@1 B@2 K@3\nout S@4 C@5\n%s!1 A B x c1\n%s!1 x K S c2\nor c1 c2 C" % [half, half], FULL_TEST)


func test_a_new_name_and_a_double() -> void:
	var id: String = _drawn("Half", HALF, HALF_TEST)
	var mark: String = SheetFlat.mark(s.designs[id]["sheet"])
	Designs.rename(s, id, "Sum of two")
	eq([s.designs[id]["name"], SheetDesigns.changed(s.designs[id]), SheetFlat.mark(s.designs[id]["sheet"])], ["Sum of two", false, mark], "a new name is no new circuit")
	var other: String = SheetDesigns.copy(s, id)
	check(other != id and s.designs.has(other), "a second one")
	s.designs[other]["sheet"] = SheetText.read(HALF.replace("xor A B S", "xnor A B S"))["sheet"]
	eq(SheetFlat.mark(s.designs[id]["sheet"]), mark, "what is done to it does not touch the first")
	eq(SheetDesigns.last(s.designs[id]).get("n", 0), 1, "nor its revision")


## Twice the same module costs twice; taken over to the next revision of the module the bill is the new one, and the
## board made before keeps the old one.
func test_a_module_changed_for_its_newer_revision() -> void:
	var half: String = _drawn("Half", HALF, HALF_TEST)
	var full: String = _adder(half)
	var one: Dictionary = SheetFlat.bill(SheetFlat.of(s.designs[half]["sheet"]))
	eq([one["carbon_resistor"], SheetFlat.bill(SheetFlat.of(s.designs[full]["sheet"]))["carbon_resistor"]], [2, 4], "two of them take twice the resistors")
	var old: Dictionary = SheetDesigns.board(s, full, 1)
	var was: Dictionary = Pcb.bill(s.designs[old["id"]]["pcb"])
	s.designs[half]["sheet"] = SheetText.read(HALF_OTHER)["sheet"]
	eq(_closed_as(half), 2, "the half adder made another way")
	eq(SheetFlat.bill(SheetFlat.of(s.designs[full]["sheet"])).get("ic_nand", 0), 0, "nothing changes by itself")
	for p: Dictionary in s.designs[full]["sheet"]["parts"]:
		if p["k"] == "m:" + half:
			p["rev"] = 2
	eq(_closed_as(full), 2, "taken over it does the same and is a revision of its own")
	var bill: Dictionary = SheetFlat.bill(SheetFlat.of(s.designs[full]["sheet"]))
	eq([bill.get("ic_nand", 0), bill.get("ic_xor", 0)], [3, 0], "ten gates in three chips: %s" % bill)
	eq(Pcb.bill(s.designs[old["id"]]["pcb"]), was, "the board drawn before keeps its parts")
	check(not SheetDesigns.rev_used(s, half, 9) and SheetDesigns.rev_used(s, half, 1), "and the first revision is held for it")


## A file that names a module it does not bring must not find another one under the same number here.
func test_a_file_without_its_module() -> void:
	var half: String = _drawn("Half", HALF, HALF_TEST)
	var full: String = _adder(half)
	var file: Dictionary = SheetDesigns.export(s, full)
	var text: String = FileAccess.get_file_as_string(file["path"])
	var whole: Dictionary = JSON.parse_string(text)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file["path"]))
	whole["designs"].erase(half)
	var other: GameSession = GameSession.create_new(5, "survival")
	Designs.open(other)
	SheetDesigns.from_official(other, "BP-006") # takes the number the file means
	check(other.designs.has(half), "the number is taken here")
	var n: int = other.designs.size()
	var got: Dictionary = SheetDesigns.take(other, JSON.stringify(whole))
	check(got.has("why") and other.designs.size() == n, "refused: %s" % str(got))
	eq(SheetDesigns.take(other, JSON.stringify(JSON.parse_string(text))).get("count", 0), 2, "with its module it is taken")
	Designs.open(s)


func test_parts_turned_and_copper_on_two_sides() -> void:
	var id: String = SheetDesigns.from_official(s, "BP-007")
	_closed_as(id)
	var b: Dictionary = SheetDesigns.board(s, id, 1)
	var d: Dictionary = s.designs[b["id"]]["pcb"]
	check(Pcb.make_all(d) and Pcb.check(d).is_empty(), "laid by itself")
	# one of the parts is turned: its copper is wrong, laid again it is right
	var turned: bool = false
	for i in (d["parts"] as Array).size():
		var was: Array = (d["place"][i] as Array).duplicate()
		d["place"][i] = [was[0], was[1], (int(was[2]) + 2) % 4]
		var off: Vector2i = Pcb.body(d["parts"][i]["k"], was).position - Pcb.body(d["parts"][i]["k"], d["place"][i]).position
		d["place"][i] = [int(was[0]) + off.x, int(was[1]) + off.y, (int(was[2]) + 2) % 4]
		if not Array(Pcb.check(d)).any(func(x: String) -> bool: return x.contains("place") or x.contains("edge")):
			check(not Pcb.check(d).is_empty(), "turned round, the copper no longer fits: %s" % Pcb.check(d)[0])
			turned = true
			break
		d["place"][i] = was
	check(turned, "a part has room to be turned")
	d["tracks"] = []
	d["vias"] = []
	check(not Pcb.check(d).is_empty() and Pcb.check(d)[0].contains("not joined"), "without copper nothing is joined")
	eq(Pcb.route(d), 0, "laid again")
	eq([Pcb.check(d), SheetDesigns.compare_board(s, b["id"])], [PackedStringArray(), PackedStringArray()], "it is the circuit of the drawing")
	for t: Dictionary in SheetDesigns.test_board(s, b["id"]):
		check(t["ok"], "and passes '%s'" % t["n"])
	# copper across copper: a fault on the same side, none on the other
	var across: Array = _across(d)
	if check(not across.is_empty(), "there is a track with room to cross it"):
		for side in 2:
			var cut: Dictionary = d.duplicate(true)
			cut["tracks"].append([side] + across.slice(1))
			var said: PackedStringArray = Pcb.check(cut)
			eq(said.is_empty(), side != across[0], "side %d: %s" % [side, str(said).left(120)])
	# a place where copper changes the side joins both sides
	check((d["tracks"] as Array).any(func(t: Array) -> bool: return t[0] == 1), "copper on the second side")
	# larger than the board, larger than is made
	var small: Dictionary = d.duplicate(true)
	small["w"] = Pcb.SIZES[0][0]
	small["h"] = Pcb.SIZES[0][1]
	check(" ".join(Pcb.check(small)).contains("edge"), "on a board too small parts hang over: %s" % str(Pcb.check(small)).left(100))
	small["w"] = 41
	check(" ".join(Pcb.check(small)).contains("not made"), "a size nobody makes")


## A short piece of copper that belongs to one line and crosses another one: [side of the crossed one, x, y, x, y].
func _across(d: Dictionary) -> Array:
	var used: Dictionary = {}
	for at: Vector2i in Pcb.pad_nets(d):
		used[at] = 3
	for v: Array in d["vias"]:
		used[Vector2i(v[0], v[1])] = 3
	for t: Array in d["tracks"]:
		var at: Vector2i = Vector2i(t[1], t[2])
		var to: Vector2i = Vector2i(t[3], t[4])
		while true:
			used[at] = int(used.get(at, 0)) | 1 << int(t[0])
			if at == to:
				break
			at += (to - at).sign()
	for pad: Vector2i in Pcb.pad_nets(d): # out of a pad, over a foreign track, to the free place behind it
		if Pcb.pad_nets(d)[pad] < 0:
			continue
		for way: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var met: int = 0
			for n in range(1, 8):
				var c: Vector2i = pad + way * n
				var here: int = used.get(c, 0)
				if not Rect2i(1, 1, int(d["w"]) - 2, int(d["h"]) - 2).has_point(c) or here == 3:
					break
				if here > 0 and met == 0 and n > 1:
					met = here
				elif here > 0:
					break
				elif met > 0:
					var probe: Dictionary = d.duplicate(true)
					probe["tracks"].append([met - 1, pad.x, pad.y, c.x, c.y])
					if not Pcb.check(probe).is_empty(): # it is a foreign one
						return [met - 1, pad.x, pad.y, c.x, c.y]
					break
	return []


## The same two resistors on each kind of board: 0.45 and 0.30 W where a quarter is allowed. What the board is made of
## decides which of them lasts.
func test_what_a_board_is_made_of_decides_what_burns() -> void:
	var bat: Vector2i = _full(_put("battery_bank", 0, 0), 0.9)
	var places: Array = [Vector2i(3, 0), Vector2i(6, 0), Vector2i(0, 4), Vector2i(3, 4), Vector2i(-4, 0)]
	var at: Dictionary = {}
	for stuff: String in EraFive.STUFFS:
		var d: Dictionary = Pcb.from_bread(ElExamples.build([["carbon_resistor", 4, "+ -"], ["carbon_resistor", 5, "+ -"]], "breadboard"))
		if stuff != "":
			d["stuff"] = stuff
		d["layers"] = EraFive.STUFFS[stuff]["layers"]
		check(Pcb.make_all(d), "%s: laid out" % stuff)
		eq(Pcb.check(d), PackedStringArray(), "%s: by the rules" % stuff)
		var id: String = Designs.add(s, {"kind": "board", "name": "Heat " + stuff, "pcb": d, "ok": true})
		at[stuff] = _house(places[at.size()].x, places[at.size()].y, bat)
		_on_board(at[stuff], "board_" + id)
	_go(0.6)
	var plain: float = (sim.plant.boards.runs[at[""]] as ElHouse).c.strain(0)
	check(plain > 1.6 and plain < 2.1, "on fibreglass the first bears %.2f times what it may" % plain)
	for stuff: String in at:
		near((sim.plant.boards.runs[at[stuff]] as ElHouse).c.strain(0) * float(EraFive.STUFFS[stuff]["cool"]), plain, 0.1, "%s: %.1f times the heat" % [stuff, EraFive.STUFFS[stuff]["cool"]])
	_go(40.0)
	var burnt: Dictionary = {}
	for stuff: String in at:
		burnt[stuff] = (s.buildings[at[stuff]]["live"] as Array).map(func(p: Dictionary) -> bool: return p.get("burnt", false))
	eq(burnt[""], [true, true], "fibreglass: both gone")
	eq(burnt["paper"], [true, true], "resin paper: both gone")
	eq(burnt["heat"], [true, false], "heat-proof: the smaller one lasts")
	eq(burnt["metal"], [false, false], "metal core: both last")


func test_an_assembler_without_current_part_or_room() -> void:
	_pad(-8, -3, 10, 5)
	var item: String = _made("BP-002")
	var id: String = Designs.id_of(item)
	var g: Vector2i = _mains("three_phase_alternator")
	var k: Vector2i = _put("isolator", 0, 0)
	var m: Vector2i = _put("industrial_electronics_assembler", 3, 0)
	_cable(g, k, "three_core_cable")
	_cable(k, m, "three_core_cable", 1, 0)
	var e: Dictionary = s.crusher_entry(m)
	eq(Orders.add(s, m, "make_" + id, 4), "", "four boards")
	var need: Dictionary = RecipeDB.RECIPES["make_" + id]["in"]
	var first: String = need.keys()[0]
	for x: String in need:
		Processing.put(e, x, int(need[x]) * 2)
	_go(20.0)
	eq([int(e["left"]), int(e["in"][first])], [4, int(need[first]) * 2], "without current nothing is made and nothing used up: %s" % sim.diagnose(m))
	check(absf(sim.rpm_of(m)) < 1.0, "it stands")
	bm.configure(k, "on", true)
	_until(240.0, func() -> bool: return int(e["left"]) <= 2)
	eq(int(e["out"].get(item, 0)), 2, "with current it makes the two it has parts for: %s" % sim.diagnose(m))
	_go(5.0)
	eq([int(e["left"]), e["in"]], [2, {}], "then it waits")
	check(sim.diagnose(m).contains("WAITING"), "and says for what: %s" % sim.diagnose(m))
	for x: String in need:
		if x != first:
			Processing.put(e, x, int(need[x]))
	_go(20.0)
	eq(int(e["left"]), 2, "one part missing is enough to wait: %s" % sim.diagnose(m))
	Processing.put(e, first, int(need[first]))
	e["out"][item] = Processing.BUFFER_MAX
	_go(20.0)
	eq([int(e["left"]), int(e["out"][item]), int(e["in"].get(first, 0))], [2, Processing.BUFFER_MAX, int(need[first])], "no room, no board, nothing used up")
	check(sim.diagnose(m).contains("full"), "it says so: %s" % sim.diagnose(m))
	eq(Processing.take_out(e, item, 50), 50, "emptied")
	_until(240.0, func() -> bool: return int(e["left"]) <= 1)
	eq(int(e["out"][item]), Processing.BUFFER_MAX - 49, "it goes on by itself")
	_balanced("an assembler that waits")


## Every thing of this era can be made and is good for something; what for is written down for the report on materials.
func test_nothing_of_this_era_is_an_orphan() -> void:
	var makers: Dictionary = {}
	var users: Dictionary = {}
	for r: String in RecipeDB.RECIPES:
		var x: Dictionary = RecipeDB.RECIPES[r]
		if x.get("own", false):
			continue
		for k: String in x["out"]:
			(makers.get_or_add(k, []) as Array).append(r)
		for k: String in x["in"]:
			(users.get_or_add(k, []) as Array).append(r)
		if String(x.get("needs", "")) != "":
			(users.get_or_add(x["needs"], []) as Array).append(r)
	var told: Dictionary = {}
	for id: String in ItemDB.ids():
		if not EraFive.owns(id):
			continue
		var uses: Array = []
		if ItemDB.placeables().has(id):
			uses.append("placed")
		if EraThree.CABLES.has(id):
			uses.append("cable")
		if ElParts.PARTS.has(id) or not ElParts.of(id).is_empty():
			uses.append("on a board")
		for x: String in EraFive.STUFFS:
			if id in [EraFive.STUFFS[x]["blank"], EraFive.STUFFS[x]["coat"]]:
				uses.append("%s boards" % String(EraFive.STUFFS[x]["name"]).to_lower())
		var into: int = (users.get(id, []) as Array).size()
		check(makers.has(id), "%s can be made" % id)
		check(not uses.is_empty() or into > 0, "%s is good for something" % id)
		told[id] = {"name": ItemDB.item_name(id), "makers": makers.get(id, []), "into": into, "uses": uses}
	check(told.size() > 50, "%d things of this era" % told.size())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://book"))
	var f: FileAccess = FileAccess.open("user://book/materials.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(told))
