class_name SiteText
extends RefCounted
## A whole works as text: what stands where, how it is set and what joins it. Read, it is a plan of Blueprints, so it
## costs the same things and is built by the same rules as one drawn from the world.
##
##   ground river                        what the place needs: flat, river or lake (water along the north edge, z = 0)
##   patch iron_ore 3 4                  a deposit has to lie under this cell
##   put crate IN 0 3 east [up 1] [set=2] [recipe=saw_planks]    kind, name or "-", x to the east, z to the south
##   fill heavy_foundation 0 0 5 3       one on every cell between two corners
##   form concrete_foundation SLAB 9 0 12 3      marked to be cast: what this works makes, not what it stands on
##   belt A B                            a belt over two pulleys
##   cable insulated_cable A "+ and -" B     cables and hoses; the ends by their names, the first when none is said
##   chain insulated_cable A B C D       from one to the next, each at its first end
##   program LINE BP-075 wait=5          a program of the book, "BP-083:ARM" one of several in it
##   program LINE ... done               or one written here, line by line
##   fit ARM electric_gripper            a tool, oil, a vehicle: put in when it is built
##   circuit PUMPS BP-033 low=2          a finished board of this circuit
##   make PRINTER BP-033 low=2           a board machine is set to the board of this circuit
##   make LATHE BP-191 d=40              a machine tool is set to this job, a machine bench to this machine
##   order LINE 5 BP-033 low=2           five of them for a machine that works by the order
##   site POWER BP-224 0 12 boilers=2    another works of the book inside this one; its parts are called POWER:NAME
##   trial                               what follows stands only while the plan is tried: the power house, tank or
##                                       mine that is there already where the works is really built

const WAYS: Dictionary = {"east": 0, "south": 1, "west": 2, "north": 3}
const TRIAL_SIDE: int = 96
const GROUNDS: PackedStringArray = ["flat", "river", "lake"]

var faults: Array = [] # [[line, words], ...]
var pieces: Array = []
var names: Dictionary = {} # name -> number of its piece
var ground: String = "flat"
var patches: Array = [] # [[kind, x, z], ...]
var circuits: Dictionary = {} # number of a housing -> [blueprint, values]
var needs: PackedStringArray = [] # other works inside it
var own: int = -1 # so many pieces belong to it, the others only to its trial. -1: all

var _line: int = 0
var _depth: int = 0
var _program: String = "" # name of the machine whose program is being read
var _rows: PackedStringArray = []


static func read(text: String, depth: int = 0) -> SiteText:
	var t: SiteText = SiteText.new()
	t._depth = depth
	var rows: PackedStringArray = text.split("\n")
	for n in rows.size():
		t._line = n + 1
		if t._program != "":
			if rows[n].strip_edges() == "done":
				t._give_program("\n".join(t._rows))
			else:
				t._rows.append(rows[n])
			continue
		var w: PackedStringArray = _words(rows[n].get_slice("//", 0))
		if not w.is_empty():
			t._row(w)
		if t.pieces.size() > Blueprints.PIECES_MAX:
			t._bad("at most %d pieces" % Blueprints.PIECES_MAX)
			break
	if t._program != "":
		t._bad("the program of %s has no end: write done" % t._program)
	if t.pieces.is_empty() and t.faults.is_empty():
		t._bad("nothing stands here yet")
	return t


## The plan for Blueprints, {} while something is wrong. `whole`: with what stands only in the trial.
func plan(name_: String, whole: bool = false) -> Dictionary:
	if not faults.is_empty():
		return {}
	var far: Vector2i = Vector2i.ONE
	var all: Array = pieces if whole or own < 0 else pieces.slice(0, own).map(func(p: Dictionary) -> Dictionary:
		return p if not p.has("links") else p.merged({"links": (p["links"] as Array).filter(func(l: Array) -> bool: return l[0] < own)}, true))
	for p: Dictionary in all:
		for c: Vector2i in [Vector2i(p["x"], p["z"])] if BuildingDB.is_structure(p["kind"]) else BuildingDB.cells_of(Vector2i(p["x"], p["z"]), p):
			far = far.max(c + Vector2i.ONE)
	return Blueprints.read({"name": name_, "w": far.x, "d": far.y, "pieces": all}, TRIAL_SIDE if whole else Blueprints.SIDE_MAX)


## Boards, jobs and machines it is made with that the works of this world has not finished: [[blueprint, values], ...].
func undone(s: GameSession) -> Array:
	var out: Array = []
	for n: int in circuits:
		var id: String = circuits[n][0]
		if (own < 0 or n < own) and not out.any(func(x: Array) -> bool: return x[0] == id):
			var name_: String = (PlanBook if PlanBook.has(id) else BlueprintBook).of(id)["name"]
			if not s.designs.values().any(func(d: Dictionary) -> bool: return d["name"] == name_ and (d.get("ok", false) or not (d.get("revs", []) as Array).is_empty())):
				out.append(circuits[n])
	return out


func _bad(why: String) -> void:
	faults.append([_line, why])


## Words of a line; what stands between two " is one word.
static func _words(row: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var parts: PackedStringArray = row.split("\"")
	for i in parts.size():
		if i % 2 == 1:
			out.append(parts[i])
		else:
			out.append_array(parts[i].replace("\t", " ").split(" ", false))
	return out


func _row(w: PackedStringArray) -> void:
	match w[0]:
		"ground":
			if w.size() != 2 or not GROUNDS.has(w[1]):
				_bad("ground is one of: %s" % ", ".join(GROUNDS))
			else:
				ground = w[1]
		"patch":
			if w.size() != 4 or not Deposits.is_patch(w[1]) or not _cell(w[2], w[3]):
				_bad("a patch is written: patch iron_ore 3 4")
			else:
				patches.append([w[1], w[2].to_int(), w[3].to_int()])
		"put":
			if w.size() < 5 or not _cell(w[3], w[4]):
				_bad("a machine is written: put crate IN 0 3 east")
			else:
				_put(w[1], w[2], w[3].to_int(), w[4].to_int(), w.slice(5))
		"fill":
			if w.size() < 6 or not _cell(w[2], w[3]) or not _cell(w[4], w[5]):
				_bad("a field is written: fill floor 0 0 5 3")
				return
			for z in range(w[3].to_int(), w[5].to_int() + 1):
				for x in range(w[2].to_int(), w[4].to_int() + 1):
					if pieces.size() <= Blueprints.PIECES_MAX:
						_put(w[1], "-", x, z, w.slice(6))
		"form":
			if w.size() != 7 or not Concrete.is_cast(w[1]) or names.has(w[2]) or not _cell(w[3], w[4]) or not _cell(w[5], w[6]):
				_bad("what is to be cast is written: form concrete_foundation SLAB 0 0 5 3")
				return
			names[w[2]] = pieces.size()
			_row(PackedStringArray(["fill", w[1]]) + w.slice(3))
			for i in range(names[w[2]], pieces.size()):
				pieces[i]["cast"] = true
		"belt":
			var a: int = _named(w, 1)
			var b: int = _named(w, 2)
			if a >= 0 and b >= 0:
				if BuildingDB.like(pieces[a]["kind"]) != "pulley" or BuildingDB.like(pieces[b]["kind"]) != "pulley":
					_bad("a belt runs over two pulleys")
				else:
					pieces[a]["belt"] = b
		"cable":
			_cable(w)
		"chain":
			for i in range(2, w.size() - 1):
				_cable(PackedStringArray(["cable", w[1], w[i], w[i + 1]]))
		"fit":
			var a: int = _named(w, 1)
			for id: String in w.slice(2) if a >= 0 else PackedStringArray():
				if not Blueprints.fits(pieces[a]["kind"], id):
					_bad("%s does not go into the %s" % [id, BuildingDB.display_name(pieces[a]["kind"]).to_lower()])
				else:
					(pieces[a].get_or_add("fit", []) as Array).append(id)
		"circuit":
			var a: int = _named(w, 1)
			if a < 0:
				return
			if w.size() < 3 or not BlueprintBook.has(w[2]) or pieces[a]["kind"] != "electronics_housing":
				_bad("a circuit goes into a housing: circuit PUMPS BP-033")
				return
			circuits[a] = [w[2], BlueprintBook.values(w[2], _given(w.slice(3)))]
			pieces[a]["holds"] = BlueprintBook.of(w[2])["name"]
		"make", "order":
			var a: int = _named(w, 1)
			var i: int = 3 if w[0] == "order" else 2
			if a < 0:
				return
			if i == 2 and w.size() > i and PlanBook.has(w[i]):
				var job: String = PlanBook.of(w[i])["sort"]
				if Blueprints.step_for(pieces[a]["kind"]) != "" or not Blueprints.by_design(pieces[a]["kind"]) or job != ("machine" if pieces[a]["kind"] == "machine_bench" else "job"):
					_bad("the %s does not make %s" % [BuildingDB.display_name(pieces[a]["kind"]).to_lower(), w[i]])
					return
				circuits[a] = [w[i], PlanBook.values(w[i], _given(w.slice(3)))]
				pieces[a]["makes"] = [PlanBook.of(w[i])["name"], 1]
				return
			if w.size() <= i or not BlueprintBook.has(w[i]) or Blueprints.step_for(pieces[a]["kind"]) == "" or i == 3 and (w[2].to_int() < 1 or w[2].to_int() > Orders.MOST):
				_bad("a board is asked for: make PRINTER BP-033, or: order LINE 5 BP-033")
				return
			circuits[a] = [w[i], BlueprintBook.values(w[i], _given(w.slice(i + 1)))]
			pieces[a]["makes"] = [BlueprintBook.of(w[i])["name"], w[2].to_int() if i == 3 else 1]
		"site":
			if w.size() < 5 or not PlanBook.has(w[2]) or PlanBook.of(w[2])["sort"] != "site" or names.has(w[1]) or not _cell(w[3], w[4]) or _depth > 2:
				_bad("another works is written: site POWER BP-224 0 12")
				return
			_inside(w[1], w[2], Vector2i(w[3].to_int(), w[4].to_int()), PlanBook.values(w[2], _given(w.slice(5))))
		"trial":
			own = pieces.size() if own < 0 else own
		"program":
			if _named(w, 1) < 0:
				return
			_program = w[1]
			_rows = []
			if w.size() > 2:
				_official(w[2], w.slice(3))
		_:
			_bad("nobody knows \"%s\"" % w[0])


func _inside(name_: String, id: String, at: Vector2i, v: Dictionary) -> void:
	var t: SiteText = read(PlanBook.text(id, v), _depth + 1)
	if not t.faults.is_empty():
		_bad("%s, line %d: %s" % [id, t.faults[0][0], t.faults[0][1]])
		return
	if t.ground != "flat":
		ground = t.ground
	needs.append(id)
	var first: int = pieces.size()
	names[name_] = first
	for n: String in t.names:
		if t.own < 0 or t.names[n] < t.own:
			names["%s:%s" % [name_, n]] = first + int(t.names[n])
	for n: int in t.circuits:
		circuits[first + n] = t.circuits[n]
	for p: Array in t.patches:
		patches.append([p[0], p[1] + at.x, p[2] + at.y])
	for p: Dictionary in t.plan(id, true)["pieces"].slice(0, t.own if t.own >= 0 else t.pieces.size()):
		p["x"] += at.x
		p["z"] += at.y
		if p.has("belt"):
			p["belt"] += first
		if p.has("links"):
			p["links"] = (p["links"] as Array).filter(func(l: Array) -> bool: return t.own < 0 or l[0] < t.own).map(func(l: Array) -> Array: return [l[0] + first] + l.slice(1))
		pieces.append(p)


func _cell(x: String, z: String) -> bool:
	return x.is_valid_int() and z.is_valid_int() and x.to_int() >= 0 and z.to_int() >= 0 and maxi(x.to_int(), z.to_int()) < (Blueprints.SIDE_MAX if own < 0 else TRIAL_SIDE)


func _named(w: PackedStringArray, i: int) -> int:
	if w.size() <= i or not names.has(w[i]):
		_bad("nothing here is called %s" % (w[i] if w.size() > i else "so"))
		return -1
	return names[w[i]]


static func _given(w: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	for x: String in w:
		if x.contains("="):
			out[x.get_slice("=", 0)] = x.get_slice("=", 1).to_int()
	return out


func _put(kind: String, name_: String, x: int, z: int, more: PackedStringArray) -> void:
	if not BuildingDB.is_placeable(kind) or kind == "tree_tap":
		_bad("there is no %s to put down" % kind)
		return
	if name_ != "-":
		if names.has(name_):
			_bad("there is a %s already" % name_)
			return
		names[name_] = pieces.size()
	var p: Dictionary = {"kind": kind, "x": x, "z": z, "level": 0, "rot": 0}
	var plain: Dictionary = {}
	var i: int = 0
	while i < more.size():
		var m: String = more[i]
		if WAYS.has(m):
			p["rot"] = WAYS[m]
		elif m == "up" and i + 1 < more.size():
			i += 1
			p["level"] = clampi(more[i].to_int(), 0, BuildParts.LEVELS - 1)
		elif m.contains("="):
			var v: String = m.get_slice("=", 1)
			plain[m.get_slice("=", 0)] = true if v == "on" else false if v == "off" else v.to_int() if v.is_valid_int() else v
		else:
			_bad("nobody knows \"%s\"" % m)
		i += 1
	if plain.has("recipe"):
		if not BuildingDB.is_station(kind) or not RecipeDB.at(kind).has(plain["recipe"]):
			_bad("the %s does not make %s" % [BuildingDB.display_name(kind).to_lower(), plain["recipe"]])
		else:
			p["recipe"] = plain["recipe"]
		plain.erase("recipe")
	for k: String in plain:
		if not Blueprints.KEEP.has(k) or BuildingDB.is_structure(kind):
			_bad("a %s has no setting %s" % [BuildingDB.display_name(kind).to_lower(), k])
			return
	if not plain.is_empty():
		var probe: Dictionary = {"kind": kind}
		var why: String = BuildingIo.read(plain, probe)
		if why != "":
			_bad(why)
		p.merge(probe)
	pieces.append(p)


## cable ITEM A [end] B [end]
func _cable(w: PackedStringArray) -> void:
	if w.size() < 4 or not BuildingDB.LINKS.has(w[1]):
		_bad("a cable is written: cable insulated_cable A \"+ and -\" B")
		return
	var ends: Array = [] # [piece, way]
	var i: int = 2
	while i < w.size() and ends.size() < 2:
		var n: int = _named(w, i)
		if n < 0:
			return
		var way: int = 0
		if i + 1 < w.size() and not (names.has(w[i + 1]) and ends.is_empty() and i + 2 >= w.size()):
			var all: Array = ways(pieces[n]["kind"], w[1])
			way = all.find(w[i + 1])
			if way < 0 and ends.is_empty() and names.has(w[i + 1]):
				way = 0
			elif way < 0:
				_bad("the %s has no end \"%s\" for it, only: %s" % [BuildingDB.display_name(pieces[n]["kind"]).to_lower(), w[i + 1], ", ".join(all.slice(0, 12))])
				return
			else:
				i += 1
		ends.append([n, way])
		i += 1
	if ends.size() < 2 or i < w.size():
		_bad("a cable has two ends")
		return
	if not BuildingDB.INFO.has(pieces[ends[0][0]]["kind"]) or not BuildingDB.INFO.has(pieces[ends[1][0]]["kind"]):
		_bad("a cable ends at machines")
		return
	(pieces[ends[0][0]].get_or_add("links", []) as Array).append([ends[1][0], w[1], ends[0][1], ends[1][1]])


## Names of the places where a cable or hose can end on a machine.
static func ways(kind: String, item: String) -> Array:
	if FluidNet.HOSES.has(item):
		return FluidNet.ways(kind).map(func(x: Array) -> String: return x[0]) if BuildingDB.INFO.get(kind, {}).has("fluid") else []
	if not EraThree.CABLES.has(item) or not EraThree.el_of(kind).has("posts"):
		return []
	return EraThree.ways_of(kind, EraThree.CABLES[item]["cores"]).map(func(x: Array) -> String: return x[0])


## A program of the book. In one with several units ":NAME" says which.
func _official(what: String, given: PackedStringArray) -> void:
	if ProgramBook.ALL.has(what):
		_give_program(ProgramBook.ALL[what]["text"])
		return
	var kind: String = pieces[names[_program]]["kind"]
	if Starters.all().has(what) and Starters.at(kind).has(what):
		_give_program(Starters.text(what, kind, Starters.values(what, kind, _given(given))))
		return
	var id: String = what.get_slice(":", 0)
	if not PlanBook.has(id):
		_program = ""
		_bad("there is no plan %s" % id)
		return
	var text: String = PlanBook.text(id, PlanBook.values(id, _given(given)))
	if what.contains(":"):
		var own: PackedStringArray = []
		var mine: bool = false
		for row: String in text.split("\n"):
			if row.begins_with("unit "):
				mine = row.get_slice(" ", 1) == what.get_slice(":", 1)
			elif mine and not row.begins_with("wire "):
				own.append(row)
		text = "\n".join(own)
	_give_program(text)


func _give_program(text: String) -> void:
	var p: Dictionary = pieces[names[_program]]
	_program = ""
	var wrong: Array = []
	if BuildingDB.INFO[p["kind"]].has("robot"):
		wrong = RobotText.read_robot(text).faults
	elif p["kind"] in ["plc_cpu", "control_station"]:
		wrong = PlcText.read(text).faults
	elif p["kind"] == "computer" or BuildingDB.INFO[p["kind"]].has("own"):
		wrong = Assembler.build(text, 1024)["errors"]
	else:
		_bad("the %s takes no program" % BuildingDB.display_name(p["kind"]).to_lower())
		return
	if not wrong.is_empty():
		_bad("its line %d: %s" % [wrong[0][0], wrong[0][1]])
	p["text"] = text
