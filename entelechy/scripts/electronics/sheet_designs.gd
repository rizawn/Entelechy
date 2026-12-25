class_name SheetDesigns
extends RefCounted
## Drawn circuits a player keeps: a draft that may be anything, and revisions that were tested and closed.
##
## design: {kind: "sheet", name, cat, of, v, note, tags, fav, used, sheet, tests, revs, next}
##   of, v  the official blueprint it began as, with its settings; "" for one of the player's own
##   revs   [{n, fp, sheet, tests, result}]: never changed again. fp is SheetFlat.mark of the sheet
## A board made of a revision is a design of the kind "board" with from, rev and fp: its copper is its own, so
## nothing that happens to the drawing reaches a board that was made.

const CATS: PackedStringArray = ["circuit", "logic", "module", "board", "control system"]
const REVS: int = 40
const NOTE: int = 400
const TAGS: int = 8
const FORMAT: String = "entelechy-designs"
const VERSION: int = 1
const FOLDER: String = "user://exchange"
const FILE_MAX: int = 2_000_000


static func fresh(name: String, cat: String = "circuit") -> Dictionary:
	return {"kind": "sheet", "name": Designs.clean(name), "cat": cat if CATS.has(cat) else "circuit", "of": "", "v": {}, "note": "", "tags": [], "fav": false, "used": 0.0,
		"sheet": Sheet.fresh(), "tests": [], "revs": [], "next": 1}


## An official blueprint as a design of one's own. Its id, "" when the library is full.
static func from_official(s: GameSession, id: String, v: Dictionary = {}) -> String:
	var set_to: Dictionary = BlueprintBook.values(id, v)
	var d: Dictionary = fresh(BlueprintBook.of(id)["name"], "logic" if int(BlueprintBook.of(id)["tier"]) < 4 else "control system" if int(BlueprintBook.of(id)["tier"]) > 4 else "circuit")
	d.merge({"of": id, "v": set_to, "sheet": Modules.sheet_of(id, 0, set_to).duplicate(true), "tests": BlueprintBook.tests(id, set_to)}, true)
	return Designs.add(s, d)


static func copy(s: GameSession, id: String) -> String:
	var d: Dictionary = (s.designs[id] as Dictionary).duplicate(true)
	d.merge({"name": Designs.clean(String(d["name"]).left(27) + " copy"), "revs": [], "next": 1, "fav": false}, true)
	return Designs.add(s, d)


# ---------------------------------------------------------------- draft and revisions

static func last(d: Dictionary) -> Dictionary:
	return (d["revs"] as Array).back() if not (d.get("revs", []) as Array).is_empty() else {}


## Whether the draft is something else than the newest revision.
static func changed(d: Dictionary) -> bool:
	return last(d).is_empty() or last(d).get("old", false) or last(d)["fp"] != SheetFlat.mark(d["sheet"]) or last(d)["tests"] != d["tests"]


## Rules and tests of a draft: {ok, rules, tests: [{n, ok, why, rows, got}]}.
static func examine(sheet: Dictionary, tests: Array, self_id: String = "") -> Dictionary:
	var out: Dictionary = {"rules": SheetRules.of(sheet, self_id), "tests": [], "ok": false}
	if SheetRules.hard(out["rules"]) > 0:
		return out
	var flat: Dictionary = SheetFlat.of(sheet)
	for t: Dictionary in tests:
		out["tests"].append({"n": t["n"]}.merged(SheetBench.check(sheet, t, flat)))
	out["ok"] = not tests.is_empty() and (out["tests"] as Array).all(func(t: Dictionary) -> bool: return t["ok"])
	return out


## Closes the draft as a revision when `found`, what examine() said of it, is good. Its number, 0 when not.
static func freeze(s: GameSession, id: String, found: Dictionary) -> int:
	var d: Dictionary = s.designs[id]
	if not found["ok"]:
		return 0
	if not changed(d):
		return last(d)["n"]
	if (d["revs"] as Array).size() >= REVS:
		var gone: int = (d["revs"] as Array).find_custom(func(r: Dictionary) -> bool: return not rev_used(s, id, r["n"]))
		if gone < 0:
			return 0
		(d["revs"] as Array).remove_at(gone)
	var n: int = d["next"]
	d["next"] = n + 1
	(d["revs"] as Array).append({"n": n, "fp": SheetFlat.mark(d["sheet"]), "sheet": (d["sheet"] as Dictionary).duplicate(true), "tests": (d["tests"] as Array).duplicate(true),
		"result": (found["tests"] as Array).map(func(t: Dictionary) -> Array: return [t["n"], int(t["rows"])])})
	s.dirty = true
	s.count_stat("verified", 1)
	for official: String in EraFiveGoals.proves(d["sheet"], String(d.get("of", "")), d.get("v", {})):
		s.count_stat("verified:" + official, 1)
	if (d["sheet"]["parts"] as Array).any(func(p: Dictionary) -> bool: return Sheet.is_module(p["k"])):
		s.count_stat("verified_modules", 1)
	Designs._register(id, d)
	return n


## Which designs use this revision, or any with n = 0: names.
static func users(s: GameSession, id: String, n: int = 0) -> PackedStringArray:
	var out: PackedStringArray = []
	var has: Callable = func(sheet: Dictionary) -> bool:
		return (sheet["parts"] as Array).any(func(p: Dictionary) -> bool: return p["k"] == "m:" + id and (n == 0 or int(p.get("rev", 0)) == n))
	for other: String in s.designs:
		var d: Dictionary = s.designs[other]
		if d["kind"] == "sheet" and other != id and (has.call(d["sheet"]) or (d["revs"] as Array).any(func(r: Dictionary) -> bool: return has.call(r["sheet"]))):
			out.append(d["name"])
	return out


static func rev_used(s: GameSession, id: String, n: int) -> bool:
	return not users(s, id, n).is_empty() or s.designs.values().any(func(d: Dictionary) -> bool: return d.get("from", "") == id and int(d.get("rev", 0)) == n)


## Boards that were made after it: [[id, revision], ...].
static func boards(s: GameSession, id: String) -> Array:
	var out: Array = []
	for other: String in s.designs:
		if s.designs[other].get("from", "") == id:
			out.append([other, int(s.designs[other]["rev"])])
	return out


# ---------------------------------------------------------------- boards

## A new board design of a revision, still without places and copper. {id} or {why}.
static func board(s: GameSession, id: String, n: int) -> Dictionary:
	var r: Dictionary = Designs.revision(id, n)
	if r.is_empty():
		return {"why": "Test the drawing first: only a revision can become a board"}
	if r.get("old", false):
		return {"why": "Parts of it are not what they were when it was tested: test the drawing again"}
	var why: String = board_fault(r["sheet"])
	if why != "":
		return {"why": why}
	var made: String = Designs.add(s, {"kind": "board", "name": Designs.clean("%s r%d" % [String(s.designs[id]["name"]).left(27), n]), "pcb": SheetFlat.to_pcb(SheetFlat.of(r["sheet"])), "ok": false, "from": id, "rev": n, "fp": r["fp"]})
	return {"id": made} if made != "" else {"why": "The library is full"}


## Why a sheet cannot become a board, "" when it can.
static func board_fault(sheet: Dictionary) -> String:
	var flat: Dictionary = SheetFlat.of(sheet)
	if flat["why"] != "":
		return flat["why"]
	if not (flat["ports"] as Array).any(func(q: Dictionary) -> bool: return int(q["s"]) > 0):
		return "Give its inputs and outputs a screw: a board is joined to the world over its edge"
	for q: Dictionary in flat["ports"]:
		if int(q["s"]) == 0:
			return "%s has no screw. A board has 12 of them; without a screw it is a module" % q["n"]
	for p: Dictionary in flat["parts"]:
		if ElParts.of(p["k"])["as"] == "three":
			return "%s stands beside a board, not on it" % ElParts.of(p["k"])["name"]
	if (flat["parts"] as Array).size() > Pcb.PART_MOST:
		return "%d parts: the largest board holds %d" % [(flat["parts"] as Array).size(), Pcb.PART_MOST]
	return ""


## Whether the copper of a board joins what the drawing joins, and nothing else: faults in words.
static func compare_board(s: GameSession, board_id: String) -> PackedStringArray:
	var d: Dictionary = s.designs[board_id]
	var r: Dictionary = Designs.revision(d.get("from", ""), int(d.get("rev", 0)))
	if r.is_empty():
		return ["The drawing it was made after is gone"]
	var out: PackedStringArray = []
	var want: Dictionary = SheetFlat.to_pcb(SheetFlat.of(r["sheet"]))
	if (want["parts"] as Array).size() != (d["pcb"]["parts"] as Array).size():
		return ["The drawing has %d parts, the board %d" % [(want["parts"] as Array).size(), (d["pcb"]["parts"] as Array).size()]]
	for i in (want["parts"] as Array).size():
		var a: Dictionary = want["parts"][i]
		var b: Dictionary = d["pcb"]["parts"][i]
		if a["k"] != b["k"] or int(a.get("set", 0)) != int(b.get("set", 0)) or int(a.get("bits", 0)) != int(b.get("bits", 0)):
			out.append("Part %d is %s on the board and %s in the drawing" % [i + 1, ElParts.of(b["k"])["name"], ElParts.of(a["k"])["name"]])
	var of: Callable = func(p: Dictionary) -> Dictionary: # end -> its net, named after the first end of it
		var to: Dictionary = {}
		for net: Array in p["nets"]:
			var ends: Array = net.map(func(e: Array) -> String: return "%d.%d" % e)
			ends.sort()
			for e: String in ends:
				to[e] = ends[0]
		return to
	var x: Dictionary = of.call(want)
	var y: Dictionary = of.call(d["pcb"])
	for e: String in x:
		if y.get(e, "") != x[e] and out.size() < 12:
			var part: int = e.get_slice(".", 0).to_int()
			out.append("%s is joined otherwise than in the drawing" % ("%s, pin %s" % [ElParts.of(want["parts"][part]["k"])["name"], ElParts.pins(want["parts"][part]["k"])[e.get_slice(".", 1).to_int()]] if part >= 0 else "Screw %s" % e.get_slice(".", 1)))
	for e: String in y:
		if not x.has(e) and out.size() < 12:
			out.append("The board joins a pin the drawing leaves free")
	return out


## The tests of its revision on the board itself: nodes come from copper, not from the drawing. [{n, ok, why, ...}]
static func test_board(s: GameSession, board_id: String) -> Array:
	var d: Dictionary = s.designs[board_id]
	var r: Dictionary = Designs.revision(d.get("from", ""), int(d.get("rev", 0)))
	if r.is_empty():
		return []
	var flat: Dictionary = SheetFlat.of(r["sheet"])
	var n: Dictionary = Pcb.nodes(d["pcb"])
	var nets: Array = []
	nets.resize(int(n["count"]))
	nets.fill("copper")
	var made: Dictionary = {"parts": flat["parts"], "at": flat["at"], "on": n["pins"], "nets": nets, "ports": [], "gates": flat["gates"], "why": ""}
	for q: Dictionary in flat["ports"]:
		made["ports"].append({"n": q["n"], "d": q["d"], "s": q["s"], "net": n["strip"][1 + int(q["s"])]})
	made["feed"] = [n["strip"][0], n["strip"][1]]
	return (r["tests"] as Array).map(func(t: Dictionary) -> Dictionary: return {"n": t["n"]}.merged(SheetBench.check(r["sheet"], t, made)))


# ---------------------------------------------------------------- how far it has come

const STEPS: PackedStringArray = ["Drawn", "Keeps the rules", "Passes its tests", "Closed as a revision", "Laid out as a board", "Released for making", "Made", "At work"]


## How far a design has come: true or false for each of STEPS. A module needs no more than the first four.
static func steps(s: GameSession, id: String) -> Array:
	var d: Dictionary = s.designs[id]
	var made: Array = boards(s, id).map(func(x: Array) -> Dictionary: return s.designs[x[0]])
	var items: Array = boards(s, id).map(func(x: Array) -> String: return "board_" + String(x[0]))
	var closed: bool = not changed(d)
	return [not (d["sheet"]["parts"] as Array).is_empty(), SheetRules.hard(SheetRules.of(d["sheet"], id)) == 0, closed, closed,
		made.any(func(b: Dictionary) -> bool: return b.get("ok", false) or Pcb.check(b["pcb"]).is_empty()), made.any(func(b: Dictionary) -> bool: return b.get("ok", false)),
		items.any(func(x: String) -> bool: return int(s.stats.get("made:" + x, 0)) + int(s.stats.get("crafted:" + x, 0)) > 0),
		s.buildings.values().any(func(b: Dictionary) -> bool: return ElRack.all_in(b).any(func(x: Array) -> bool: return items.has(x[0])))]


## The marked ones and the last ones, without what is gone.
static func read_shelf(v: Variant, s: GameSession) -> void:
	for k: String in ["fav", "recent"]:
		for id: Variant in (v as Dictionary).get(k) if v is Dictionary and (v as Dictionary).get(k) is Array else []:
			if id is String and (BlueprintBook.has(id) or s.designs.has(id)) and not s.shelf[k].has(id) and s.shelf[k].size() < (100 if k == "fav" else 12):
				s.shelf[k].append(id)


static func opened(s: GameSession, id: String) -> void:
	s.shelf["recent"].erase(id)
	s.shelf["recent"].push_front(id)
	s.shelf["recent"].resize(mini((s.shelf["recent"] as Array).size(), 12))
	s.dirty = true


# ---------------------------------------------------------------- two of them side by side

## Rows [what, one, other] of what is different between two sheets.
static func compare(a: Dictionary, b: Dictionary) -> Array:
	var out: Array = []
	var x: Dictionary = SheetFlat.of(a)
	var y: Dictionary = SheetFlat.of(b)
	var p: Dictionary = SheetFlat.bill(x)
	var q: Dictionary = SheetFlat.bill(y)
	for k: String in p.merged(q):
		if p.get(k, 0) != q.get(k, 0):
			out.append([ElParts.of(k)["name"], str(p.get(k, 0)), str(q.get(k, 0))])
	var ends: Callable = func(f: Dictionary) -> String: return ", ".join((f["ports"] as Array).map(func(o: Dictionary) -> String: return "%s %s%s" % [o["d"], o["n"], "@%d" % o["s"] if o["s"] > 0 else ""]))
	if ends.call(x) != ends.call(y):
		out.append(["Inputs and outputs", ends.call(x), ends.call(y)])
	for row: Array in [["Parts", (x["parts"] as Array).size(), (y["parts"] as Array).size()], ["Nets", _lines(x), _lines(y)], ["Room its parts need, cm2", _room(x), _room(y)]]:
		if row[1] != row[2]:
			out.append([row[0], str(row[1]), str(row[2])])
	var amps: Array = [_draw(a, x), _draw(b, y)]
	if absf(amps[0] - amps[1]) > 0.0005:
		out.append(["Draws at rest", ElParts.figure(amps[0], "A"), ElParts.figure(amps[1], "A")])
	return out


static func _lines(f: Dictionary) -> int:
	return (f["nets"] as Array).filter(func(n: String) -> bool: return not n.begins_with("free ")).size()


static func _room(f: Dictionary) -> int:
	var cells: int = 0
	for p: Dictionary in f["parts"]:
		cells += Pcb.body(p["k"], [0, 0, 0]).get_area()
	return ceili(cells * 0.0645)


static func _draw(s: Dictionary, f: Dictionary) -> float:
	var b: SheetBench = SheetBench.new(s, 10.0, f)
	if b.why != "":
		return 0.0
	b.run(0.2)
	return absf(b.c.tie_seen[0]["a"])


# ---------------------------------------------------------------- files

## Writes a design with all it needs. {path} or {why}.
static func export(s: GameSession, id: String) -> Dictionary:
	var need: Dictionary = {}
	_need(s, id, need)
	var out: Dictionary = {}
	for k: String in need:
		out[k] = s.designs[k]
	var text: String = JSON.stringify({"format": FORMAT, "version": VERSION, "main": id, "designs": out}, "\t")
	if text.length() > FILE_MAX:
		return {"why": "It is too large for one file"}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FOLDER))
	var name: String = String(s.designs[id]["name"]).validate_filename().replace(" ", "_").to_lower()
	var path: String = "%s/%s.json" % [FOLDER, name if name != "" else id]
	var k: int = 2
	while FileAccess.file_exists(path):
		path = "%s/%s_%d.json" % [FOLDER, name, k]
		k += 1
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"why": "The file cannot be written: %s" % error_string(FileAccess.get_open_error())}
	f.store_string(text)
	return {"path": path}


static func _need(s: GameSession, id: String, out: Dictionary) -> void:
	if out.has(id) or not s.designs.has(id):
		return
	out[id] = true
	var d: Dictionary = s.designs[id]
	for sheet: Dictionary in ([d["sheet"]] + (d["revs"] as Array).map(func(r: Dictionary) -> Dictionary: return r["sheet"])) if d["kind"] == "sheet" else []:
		for p: Dictionary in sheet["parts"]:
			var k: String = p["k"]
			if k.begins_with("m:d") or k.begins_with("chip_d"):
				_need(s, k.substr(2) if k.begins_with("m:") else Designs.id_of(k), out)
	for p: Dictionary in d["pcb"]["parts"] if d["kind"] == "board" else []:
		if String(p["k"]).begins_with("chip_d"):
			_need(s, Designs.id_of(p["k"]), out)
	if d.get("from", "") != "":
		_need(s, d["from"], out)


static func files() -> PackedStringArray:
	return Array(DirAccess.get_files_at(FOLDER) if DirAccess.dir_exists_absolute(FOLDER) else PackedStringArray()).filter(func(f: String) -> bool: return f.ends_with(".json"))


## Takes the designs of a file into the library under new ids. Drawings come as drafts: they are tested here again.
## Nothing in a file is run by reading it. {id, count} or {why}.
static func import(s: GameSession, path: String) -> Dictionary:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"why": "The file cannot be read"}
	if f.get_length() > FILE_MAX:
		return {"why": "The file is too large"}
	return take(s, f.get_as_text())


static func take(s: GameSession, text: String) -> Dictionary:
	var json: JSON = JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary or json.data.get("format") != FORMAT:
		return {"why": "This is no file with designs of this game"}
	if not json.data.get("version") is float or int(json.data["version"]) > VERSION:
		return {"why": "It was written by a newer version of the game"}
	if not json.data.get("designs") is Dictionary or json.data["designs"].is_empty() or not json.data["designs"].has(json.data.get("main")):
		return {"why": "The file is not complete"}
	var given: Dictionary = json.data["designs"]
	if s.designs.size() + given.size() > Designs.MOST:
		return {"why": "The library has room for %d designs" % Designs.MOST}
	var known: RegEx = RegEx.create_from_string("^d[1-9]\\d{0,5}$")
	var to: Dictionary = {}
	var next: int = 1
	for id: String in s.designs:
		next = maxi(next, id.substr(1).to_int() + 1)
	var back: Array = [] # boards that wait for this very design
	for id: String in given:
		if known.search(id) == null or not given[id] is Dictionary:
			return {"why": "A design in it has no proper number"}
		if given[id].get("from") is String and known.search(given[id]["from"]) != null and not given.has(given[id]["from"]):
			return {"why": "The file is not complete: the drawing of a board is missing"}
		if given[id].get("kind") == "board" and s.designs.get(id, {}).get("lost", false):
			back.append(id)
			to[id] = id
			continue
		to[id] = "d%d" % next
		next += 1
	var words: RegEx = RegEx.create_from_string("\"(m:|chip_|)(d[1-9]\\d{0,5})\"")
	var renamed: String = "" # every place that names a design of the file names its new number
	var raw: String = JSON.stringify(given)
	var from: int = 0
	for m: RegExMatch in words.search_all(raw):
		if m.get_string(1) != "" and not to.has(m.get_string(2)): # else it would find another design under this number here
			return {"why": "The file is not complete: a module of it is missing"}
		renamed += raw.substr(from, m.get_start() - from) + "\"%s%s\"" % [m.get_string(1), to.get(m.get_string(2), m.get_string(2))]
		from = m.get_end()
	renamed += raw.substr(from)
	var trial: GameSession = GameSession.new()
	var why: String = Designs.read(JSON.parse_string(renamed), trial)
	if why == "" and trial.designs.size() < given.size():
		why = "A design in it is damaged"
	Designs.open(s)
	if why != "":
		return {"why": "Not taken in: %s" % why}
	for id: String in to.values():
		var d: Dictionary = trial.designs[id]
		if d["kind"] == "board":
			d["ok"] = back.has(id) # else looked over and opened for making by whoever wants to make it
		s.designs[id] = d
	Designs.open(s)
	for b: Dictionary in s.buildings.values() if not back.is_empty() else []:
		for x: Dictionary in ([b] if b.has("made") else []) + (b.get("rack", []) as Array).filter(func(k: Variant) -> bool: return k is Dictionary):
			if back.has(Designs.id_of(x["made"])):
				x["live"] = ElIo.live_parts(x["made"])
				b.erase("core")
	s.dirty = true
	return {"id": to[json.data["main"]], "count": to.size(), "back": back.size()}


# ---------------------------------------------------------------- save

## {} for a drawing that makes no sense.
static func read(raw: Dictionary) -> Dictionary:
	var sheet: Dictionary = Sheet.read(raw.get("sheet"))
	if sheet.is_empty():
		return {}
	var d: Dictionary = fresh(str(raw.get("name", "")), str(raw.get("cat", "")))
	d["sheet"] = sheet
	d["tests"] = SheetBench.read(raw.get("tests"))
	d["note"] = str(raw.get("note", "")).left(NOTE) if raw.get("note") is String else ""
	d["fav"] = raw.get("fav") == true
	d["used"] = maxf(float(raw["used"]), 0.0) if raw.get("used") is float or raw.get("used") is int else 0.0
	if raw.get("of") is String and BlueprintBook.has(raw["of"]):
		d["of"] = raw["of"]
		d["v"] = BlueprintBook.values(raw["of"], raw.get("v"))
	for t: Variant in raw.get("tags") if raw.get("tags") is Array else []:
		if t is String and (d["tags"] as Array).size() < TAGS and t.strip_edges() != "":
			d["tags"].append(Designs.clean(t).left(16))
	for r: Variant in raw.get("revs") if raw.get("revs") is Array else []:
		if not r is Dictionary or (d["revs"] as Array).size() >= REVS:
			return {}
		var own: Dictionary = Sheet.read(r.get("sheet"))
		var n: int = Sheet._int(r.get("n"))
		if own.is_empty() or n < 1 or n > 9999 or not r.get("fp") is String or (d["revs"] as Array).any(func(x: Dictionary) -> bool: return x["n"] == n):
			return {}
		var result: Array = []
		for x: Variant in r.get("result") if r.get("result") is Array else []:
			if x is Array and x.size() == 2 and x[0] is String:
				result.append([Designs.clean(x[0]), Sheet._int(x[1])])
		d["revs"].append({"n": n, "fp": String(r["fp"]).left(64), "sheet": own, "tests": SheetBench.read(r.get("tests")), "result": result})
		d["next"] = maxi(d["next"], n + 1)
	d["next"] = maxi(d["next"], clampi(Sheet._int(raw.get("next")), 1, 9999))
	return d


## After all designs are there: a revision that is no longer what was tested, because a part or a module of it
## has changed or is missing, stays to be looked at, but nothing new is made of it until it is tested again.
static func settle(designs: Dictionary) -> void:
	for id: String in designs:
		for r: Dictionary in designs[id]["revs"] if designs[id]["kind"] == "sheet" else []:
			if r["fp"] != SheetFlat.mark(r["sheet"]):
				r["old"] = true
