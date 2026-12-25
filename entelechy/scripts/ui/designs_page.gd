class_name DesignsPage
extends DeskPage
## The library of drawings: the blueprints every works may use and the player's own. A blueprint is looked at with any
## of its settings and taken over as a copy; the book itself never changes. A design is paper: it holds no parts.

signal chosen_design(design: String) # open it for drawing
signal board_made(board: String)
signal boards_back # boards in the world have their design again

const VIEWS: PackedStringArray = ["All", "Yours", "Marked", "Last", "Files"]

var chosen: String = "" # id of a blueprint or design
var values: Dictionary = {} # settings of the blueprint that is shown

var _view: int = 0
var _tier: int = 0
var _family: String = "" # only this family of blueprints, "" all
var _about: Dictionary = {} # id of a blueprint -> the words it is found by
var _find: LineEdit = null
var _name: LineEdit = null
var _tag: LineEdit = null
var _words: LineEdit = null
var _canvas: SheetCanvas = SheetCanvas.new()
var _facts: Label = UiKit.label("", 13, UiKit.DIM)
var _pan: bool = false
var _against: String = "" # the other one of a comparison
var _sure: String = "" # what a second click on delete would delete


func _init(s: GameSession) -> void:
	super(s, 290.0, 330.0)
	_find = LineEdit.new()
	_find.placeholder_text = "Find by name, use, device or tag"
	_find.text_changed.connect(func(_t: String) -> void: fill())
	_find.text_submitted.connect(func(_t: String) -> void: _find.release_focus())
	_name = DeskPage.field("Name", 32, func(t: String) -> void:
		Designs.rename(session, chosen, t)
		refresh())
	_tag = DeskPage.field("Tags, with commas between them", 160, _tags)
	_words = DeskPage.field("What it is for", SheetDesigns.NOTE, func(t: String) -> void:
		d()["note"] = t.strip_edges()
		session.dirty = true
		refresh())
	_canvas.gui_input.connect(_on_canvas)
	_canvas.resized.connect(_canvas.fit)
	middle.add_child(_canvas)
	middle.add_child(BenchView._wrapped(_facts))


func official() -> bool:
	return Modules.official(chosen)


func d() -> Dictionary:
	return session.designs.get(chosen, {})


func sheet() -> Dictionary:
	return Modules.sheet_of(chosen, 0, values) if official() else d().get("sheet", {})


func open(id: String) -> void:
	chosen = id if BlueprintBook.has(id) or session.designs.get(id, {}).get("kind", "") == "sheet" else ""
	values = BlueprintBook.values(chosen, {}) if official() else {}
	_sure = ""
	if chosen != "":
		SheetDesigns.opened(session, chosen)
		_canvas.show_sheet(sheet(), true)
	refresh()


# ---------------------------------------------------------------- the list

func own() -> Array:
	return session.designs.keys().filter(func(id: String) -> bool: return session.designs[id]["kind"] == "sheet")


## Ids that are shown now, in groups: [[title, ids], ...].
func groups() -> Array:
	var words: String = _find.text.to_lower().strip_edges()
	var fits: Callable = func(id: String) -> bool:
		if words == "":
			return true
		if Modules.official(id):
			return Array(words.split(" ", false)).all(func(w: String) -> bool: return (_about.get_or_add(id, BlueprintBook.words(id)) as String).contains(w))
		var e: Dictionary = session.designs[id]
		return ("%s %s %s %s %s" % [id, e["name"], e.get("purpose", e.get("note", "")), " ".join(e.get("use", [])), " ".join(e.get("tags", []))]).to_lower().contains(words)
	var out: Array = []
	match VIEWS[_view]:
		"Marked", "Last":
			out.append([VIEWS[_view], (session.shelf["fav" if _view == 2 else "recent"] as Array).filter(func(id: String) -> bool: return (BlueprintBook.has(id) or session.designs.has(id)) and fits.call(id))])
		_:
			var mine: Array = own().filter(fits)
			for cat: String in SheetDesigns.CATS:
				out.append([{"circuit": "Your circuits", "logic": "Your logic", "module": "Your modules", "board": "Your board drawings", "control system": "Your control systems"}[cat], mine.filter(func(id: String) -> bool: return session.designs[id]["cat"] == cat)])
			for t in range(1, BlueprintBook.TIERS.size()) if _view == 0 else []:
				if _family != "":
					if t == 1:
						out.append([BlueprintBook.FAMILIES[_family], BlueprintBook.all().keys().filter(func(id: String) -> bool: return BlueprintBook.family(id) == _family and fits.call(id))])
				elif _tier in [0, t]:
					out.append([BlueprintBook.TIERS[t], BlueprintBook.all().keys().filter(func(id: String) -> bool: return BlueprintBook.of(id)["tier"] == t and fits.call(id))])
	return out.filter(func(g: Array) -> bool: return not (g[1] as Array).is_empty())


func fill() -> void:
	DeskPage.empty(left, [_find])
	left.add_child(_find)
	DeskPage.row(left, range(VIEWS.size()).map(func(i: int) -> Array: return [VIEWS[i], func() -> void:
		_view = i
		fill(), i == _view]))
	if _view == 4:
		_files()
		return
	if _view == 0:
		DeskPage.row(left, range(BlueprintBook.TIERS.size()).map(func(i: int) -> Array: return ["All" if i == 0 else str(i), func() -> void:
			_tier = i
			_family = ""
			fill(), i == _tier and _family == "", "Every part of the works" if i == 0 else BlueprintBook.TIERS[i]]))
		var about: OptionButton = OptionButton.new()
		about.focus_mode = Control.FOCUS_NONE
		about.add_item("All families")
		for f: String in BlueprintBook.FAMILIES:
			about.add_item(BlueprintBook.FAMILIES[f])
		about.selected = BlueprintBook.FAMILIES.keys().find(_family) + 1
		about.item_selected.connect(func(i: int) -> void:
			_family = BlueprintBook.FAMILIES.keys()[i - 1] if i > 0 else ""
			_tier = 0
			fill())
		left.add_child(about)
	DeskPage.row(left, [["Begin a new drawing", begin]])
	for g: Array in groups():
		DeskPage.head(left, g[0])
		for id: String in g[1]:
			if Modules.official(id):
				var free: bool = BlueprintBook.unlocked(session, id)
				DeskPage.entry(left, "%s  %s" % [id.substr(3), BlueprintBook.of(id)["name"]], id == chosen, open.bind(id), UiKit.TEXT if free else UiKit.TEXT_OFF)
			else:
				DeskPage.entry(left, "%s%s" % [session.designs[id]["name"], "" if not SheetDesigns.changed(session.designs[id]) else "  (draft)"], id == chosen, open.bind(id))


## Files with designs: they are only read, never run, and come in as drafts.
func _files() -> void:
	DeskPage.say(left, "Designs written to files lie in the folder \"exchange\" of the game. A file that is put there can be read in; nothing in it is run, and it comes as a draft that has to pass its tests here.", 12, UiKit.DIM)
	for id: String in Designs.lost(session):
		DeskPage.say(left, "%s: boards in this world were made after it, but it is not in the library. They are kept and do nothing. Read in a file that holds this design." % session.designs[id]["name"], 13, UiKit.BAD)
	for f: String in SheetDesigns.files():
		DeskPage.entry(left, f, false, func() -> void:
			var r: Dictionary = SheetDesigns.import(session, SheetDesigns.FOLDER.path_join(f))
			note = r["why"] if r.has("why") else "%d designs were read in%s" % [r["count"], ". Boards that waited for one of them work again" if r["back"] > 0 else ""]
			if int(r.get("back", 0)) > 0:
				boards_back.emit()
			if r.has("id"):
				open(r["id"])
			else:
				refresh())
	if SheetDesigns.files().is_empty():
		DeskPage.say(left, "There is none.", 13)
	DeskPage.row(left, [["Show the folder", func() -> void:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SheetDesigns.FOLDER))
		OS.shell_open(ProjectSettings.globalize_path(SheetDesigns.FOLDER))]])


# ---------------------------------------------------------------- doing

func begin() -> void:
	var id: String = Designs.add(session, SheetDesigns.fresh("Drawing %d" % (own().size() + 1)))
	_taken(id)


func copy() -> void:
	if official() and not BlueprintBook.unlocked(session, chosen):
		note = "This works has not got that far"
		refresh()
		return
	_taken(SheetDesigns.from_official(session, chosen, values) if official() else SheetDesigns.copy(session, chosen))


func _taken(id: String) -> void:
	if id == "":
		note = "The library has room for %d designs" % Designs.MOST
		refresh()
	else:
		worked.emit("craft")
		open(id)
		chosen_design.emit(id)


func board() -> void:
	var n: int = SheetDesigns.last(d()).get("n", 0)
	var r: Dictionary = SheetDesigns.board(session, chosen, n)
	if r.has("why"):
		note = r["why"]
		refresh()
	else:
		worked.emit("craft")
		board_made.emit(r["id"])


func remove() -> void:
	if _sure != chosen:
		_sure = chosen
		note = "Click again: the drawing and its revisions are gone then"
	elif Designs.remove(session, chosen):
		session.shelf["fav"].erase(chosen)
		session.shelf["recent"].erase(chosen)
		chosen = ""
	else:
		note = "It is used in %s: it stays" % ", ".join(SheetDesigns.users(session, chosen))
	refresh()


func mark() -> void:
	if (session.shelf["fav"] as Array).has(chosen):
		session.shelf["fav"].erase(chosen)
	else:
		session.shelf["fav"].append(chosen)
	session.dirty = true
	refresh()


func _tags(t: String) -> void:
	d()["tags"] = Array(t.split(",", false)).map(func(x: String) -> String: return Designs.clean(x).left(16)).slice(0, SheetDesigns.TAGS) if t.strip_edges() != "" else []
	session.dirty = true
	refresh()


func set_value(name: String, by: int) -> void:
	var p: Array = BlueprintBook.of(chosen)["params"][name]
	var v: Dictionary = values.duplicate()
	v[name] = wrapi(int(v[name]) + by, p[1], int(p[2]) + 1)
	v = BlueprintBook.values(chosen, v)
	var why: String = BlueprintBook.rule(chosen, v)
	if why != "":
		note = why
	else:
		values = v
		_canvas.show_sheet(sheet(), true)
	worked.emit("switch")
	refresh()


# ---------------------------------------------------------------- the right side

func refresh() -> void:
	if chosen != "" and not BlueprintBook.has(chosen) and not session.designs.has(chosen):
		chosen = ""
	fill()
	DeskPage.empty(side, [_name, _tag, _words])
	_canvas.visible = chosen != ""
	_facts.text = ""
	if chosen == "":
		DeskPage.say(side, "Blueprints are drawings that others have tried before. Choose one to look at it, take a copy to change it, or begin a drawing of your own. Drawing and testing cost nothing; parts are used up when a board is made.", 14)
	elif official():
		_official()
	else:
		_own()
	if note != "":
		DeskPage.say(side, note, 14, UiKit.WARN)
	note = ""


func _official() -> void:
	var e: Dictionary = BlueprintBook.of(chosen)
	DeskPage.say(side, "%s  %s" % [chosen, e["name"]], 16, UiKit.ACCENT)
	DeskPage.say(side, e["purpose"], 14)
	if not BlueprintBook.unlocked(session, chosen):
		var t: int = EraFive.STAGE_OF[e["stage"]]
		DeskPage.say(side, "It belongs to a later stage of the works: %s" % Quests.place_name(t), 13, UiKit.WARN)
	DeskPage.say(side, "Good for: %s." % "; ".join(e["use"]), 12, UiKit.DIM)
	DeskPage.say(side, "Limits: %s" % e["limits"], 12, UiKit.DIM)
	var around: Array = BlueprintBook.around(chosen)
	if not around.is_empty():
		DeskPage.say(side, "Works with: %s." % ", ".join(around.map(ItemDB.item_name)), 12, UiKit.DIM)
	for name: String in e.get("params", {}):
		DeskPage.row(side, [["<", set_value.bind(name, -1)], ["%s: %s" % [e["params"][name][3], BlueprintBook.setting(chosen, name, values[name])], set_value.bind(name, 1)], [">", set_value.bind(name, 1)]])
	DeskPage.row(side, [["Take a copy to work on", copy], ["Unmark" if (session.shelf["fav"] as Array).has(chosen) else "Mark", mark]])
	_common()
	DeskPage.head(side, "Its tests")
	DeskPage.say(side, "\n".join(BlueprintBook.tests(chosen, values).map(func(t: Dictionary) -> String: return "- " + String(t["n"]))), 12, UiKit.DIM)


func _own() -> void:
	_name.text = d()["name"]
	side.add_child(_name)
	_words.text = d()["note"]
	side.add_child(_words)
	_tag.text = ", ".join(d()["tags"])
	side.add_child(_tag)
	DeskPage.row(side, [["Kind: %s" % d()["cat"], func() -> void:
		d()["cat"] = SheetDesigns.CATS[(SheetDesigns.CATS.find(d()["cat"]) + 1) % SheetDesigns.CATS.size()]
		session.dirty = true
		refresh()], ["Unmark" if (session.shelf["fav"] as Array).has(chosen) else "Mark", mark]])
	if d()["of"] != "":
		DeskPage.say(side, "Began as %s, %s" % [d()["of"], BlueprintBook.of(d()["of"])["name"]], 12, UiKit.DIM)
	DeskPage.head(side, "How far it has come")
	var steps: Array = SheetDesigns.steps(session, chosen)
	for i in steps.size():
		DeskPage.say(side, "%s  %s" % ["+" if steps[i] else "-", SheetDesigns.STEPS[i]], 12, UiKit.GOOD if steps[i] else UiKit.TEXT_OFF)
	var last: Dictionary = SheetDesigns.last(d())
	DeskPage.row(side, [["Draw", func() -> void: chosen_design.emit(chosen)], ["Copy", copy], ["Write to a file", func() -> void:
		var r: Dictionary = SheetDesigns.export(session, chosen)
		note = r["why"] if r.has("why") else "Written to %s" % r["path"]
		refresh()], ["Delete", remove]])
	if not last.is_empty():
		DeskPage.row(side, [["Make a board of revision %d" % last["n"], board]])
	_common()
	var users: PackedStringArray = SheetDesigns.users(session, chosen)
	if not users.is_empty():
		DeskPage.say(side, "Used in: %s" % ", ".join(users), 12, UiKit.DIM)
	_installed()
	_compare()


func _common() -> void:
	var s: Dictionary = sheet()
	var flat: Dictionary = SheetFlat.of(s)
	if flat["why"] != "":
		DeskPage.say(side, flat["why"], 13, UiKit.WARN)
		return
	DeskPage.head(side, "Signals")
	for way: Array in [["in", "In"], ["out", "Out"], ["io", "Contacts"]]:
		var all: Array = (s["ports"] as Array).filter(func(q: Dictionary) -> bool: return q["d"] == way[0]).map(func(q: Dictionary) -> String: return "%s%s" % [q["n"], " (%d)" % q["s"] if q["s"] > 0 else ""])
		if not all.is_empty():
			DeskPage.say(side, "%s: %s" % [way[1], ", ".join(all)], 12)
	var bill: Dictionary = SheetFlat.bill(flat)
	DeskPage.head(side, "Parts")
	DeskPage.say(side, ItemDB.cost_text(bill) if not bill.is_empty() else "None yet", 12)
	var lacks: Dictionary = {}
	for id: String in bill:
		if session.inventory.count(id) < int(bill[id]):
			lacks[id] = int(bill[id]) - session.inventory.count(id)
	if not lacks.is_empty():
		DeskPage.say(side, "Not in your bag: %s" % ItemDB.cost_text(lacks), 12, UiKit.DIM)
	var inside: PackedStringArray = []
	BlueprintBook._uses(s, inside)
	if not inside.is_empty():
		DeskPage.say(side, "Blueprints inside: %s" % ", ".join(inside), 12, UiKit.DIM)
	var why: String = SheetDesigns.board_fault(s) if not bill.is_empty() else ""
	_facts.text = "%d part%s, %d nets, about %d cm2 of board, %s at rest. %s" % [(flat["parts"] as Array).size(), "" if (flat["parts"] as Array).size() == 1 else "s", SheetDesigns._lines(flat), SheetDesigns._room(flat) * 2, ElParts.figure(SheetDesigns._draw(s, flat), "A") if not bill.is_empty() else "0 A", "It can become a board." if why == "" else "A module: %s" % why]


## Where boards of this drawing stand in the works, and of which revision. A new revision changes none of them.
func _installed() -> void:
	var said: PackedStringArray = []
	for c: Vector2i in session.buildings:
		var b: Dictionary = session.buildings[c]
		if not BuildingDB.INFO[b["kind"]].has("bench"):
			continue
		for made: Array in ElRack.all_in(b):
			var of: Dictionary = Designs.of(made[0])
			if of.get("from", "") == chosen:
				said.append("revision %d in the %s at %d, %d" % [int(of.get("rev", 0)), BuildingDB.display_name(b["kind"]).to_lower(), c.x, c.y])
	if not said.is_empty():
		DeskPage.head(side, "Built in")
		DeskPage.say(side, "\n".join(said.slice(0, 12)) + ("\nand %d more" % (said.size() - 12) if said.size() > 12 else ""), 12)


## Two drawings side by side: parts, room, current. Older revisions of the same drawing are named rev 1, rev 2 ...
func _compare() -> void:
	DeskPage.head(side, "Compare with")
	var others: Array = (d()["revs"] as Array).map(func(r: Dictionary) -> String: return "rev %d" % int(r["n"]))
	others.append_array(own().filter(func(id: String) -> bool: return id != chosen))
	if others.is_empty():
		DeskPage.say(side, "There is no other drawing yet.", 12, UiKit.DIM)
		return
	var pick: OptionButton = OptionButton.new()
	pick.focus_mode = Control.FOCUS_NONE
	pick.add_item("Nothing")
	for id: String in others:
		pick.add_item("Revision %s of this" % id.substr(4) if id.begins_with("rev ") else String(session.designs[id]["name"]))
	pick.selected = others.find(_against) + 1
	pick.item_selected.connect(func(i: int) -> void:
		_against = others[i - 1] if i > 0 else ""
		refresh())
	side.add_child(pick)
	if others.has(_against):
		var rows: Array = SheetDesigns.compare(d()["sheet"], Designs.revision(chosen, int(_against.substr(4)))["sheet"] if _against.begins_with("rev ") else session.designs[_against]["sheet"])
		for r: Array in rows:
			DeskPage.say(side, "%s: %s here, %s there" % r, 12)
		if rows.is_empty():
			DeskPage.say(side, "The same parts, signals and current.", 12)


func _on_canvas(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if _pan:
			_canvas.move(event.relative)
		_canvas.point(event.position)
		_canvas.queue_redraw()
	elif event is InputEventMouseButton:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if event.pressed:
				_canvas.zoom(event.position, 1.12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12)
		else:
			_pan = event.pressed
