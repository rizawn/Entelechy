class_name SiteBench
extends RefCounted
## Tries a whole works in a world of its own: ground as the plan wants it, every machine built by the rules of the
## game and run by the same simulation as the player's. A test is read from left to right:
##
##   IN=log*8+coal*4     puts goods where a hand could put them     BOILER.water=20   litres; heat and steam in kJ
##   C.turn=1            somebody turns the crank                   K.on=0            a switch by hand
##   LINE.GO=1  LINE.GO^ a switch or key of a controller            wait=60           a minute passes
##   OUT?plank*4  OUT?>plank*3  SAW.rpm?>20  LINE.LAMP?1             asks
##   TRACK.car=ore_wagon  a wagon is put on the rails               save              written down, forgotten, read again
## What can be asked of a machine: rpm, water, steam, heat, charge (percent), oil, watts, volts, burnt (cables),
## or a name in its program. BOOK.fuel and its like are the books of the works in kJ.

const LONGEST: float = 3600.0
const TOKENS: int = 200
const READ: PackedStringArray = ["water", "steam", "heat", "charge", "oil"]


## The ground is there at once and has nothing on it.
class Ground extends ChunkManager:
	func has_chunk(_c: Vector2i) -> bool:
		return true

	func blocks_cell(_cell: Vector2i, _on_patch: bool = false) -> bool:
		return false

	func get_resource(id: String) -> Dictionary:
		return Deposits.find(gen, id)


## Nobody sees this world, so nothing is drawn in it.
class Builder extends BuildManager:
	func _spawn(cell: Vector2i) -> void:
		var b: Dictionary = session.buildings[cell]
		if BuildingDB.like(b["kind"]) == "waterwheel":
			for i in [1, 2, 3]:
				wheel_cells[cell - BuildingDB.dir_of(b["rot"]) * i] = cell
		nodes[cell] = _nothing()

	func _spawn_part(key: Vector3i) -> void:
		parts[key] = _nothing()

	func _shape_gables(_cell: Vector2i) -> void:
		pass

	func _nothing() -> Node3D:
		var n: Node3D = Node3D.new()
		add_child(n)
		return n

	func configure(cell: Vector2i, prop: String, value: Variant) -> void:
		if value == null:
			session.buildings[cell].erase(prop)
		else:
			session.buildings[cell][prop] = value
		session.dirty = true
		buildings_changed.emit()


var text: SiteText = null
var why: String = "" # it could not be built
var s: GameSession = null
var sim: MechSim = null
var time: float = 0.0
var ok: bool = false # after run(): all it was asked was so
var said: String = "" # what was not
var rows: int = 0
var at: int = 0 # the token it is at

var _build: Builder = null
var _ground: Ground = null
var _home: GameSession = null # the world of the player: its designs may be used here, and are registered again after it
var _words: PackedStringArray = []
var _left: int = 0 # ticks of a wait


func _init(text_: String, home: GameSession = null) -> void:
	_home = home
	text = SiteText.read(text_)
	if not text.faults.is_empty():
		why = "line %d: %s" % text.faults[0]
		return
	s = GameSession.create_new(1, GameSession.MODE_CREATIVE)
	if home != null:
		s.designs = home.designs.duplicate() # what it makes for the trial is no gift to the library
		Designs.open(s)
	_world()
	for n: int in text.circuits:
		_board(text.circuits[n][0], text.circuits[n][1])
	var plan: Dictionary = text.plan("Trial", true)
	if plan.is_empty():
		why = "two pieces do not go together"
		return
	var r: Dictionary = Blueprints.build_all(_build, plan, Vector2i.ZERO)
	why = r["reason"] if not r["ok"] else ""
	sim.refresh()


## Has to be called when it is no longer needed: its machines are no part of any scene.
func close() -> void:
	_forget()
	if _home != null:
		Designs.open(_home)


func _forget() -> void:
	if sim != null:
		sim._exit_tree()
	for n: Node in [sim, _build, _ground]:
		if n != null:
			n.free()
	sim = null
	_build = null
	_ground = null


func _world() -> void:
	_forget()
	var land: SiteLand = SiteLand.new()
	land.kind = text.ground
	land.patches = text.patches
	_ground = Ground.new()
	_ground.setup(land, s.depleted, 1)
	_build = Builder.new()
	_build.setup(s, _ground)
	sim = MechSim.new()
	sim.slot = 1
	sim.blind = true
	sim.setup(s, _build)
	sim.refresh()


## A finished board of an official circuit lies ready; a job or a machine is a closed plan.
func _board(id: String, v: Dictionary) -> void:
	if PlanBook.has(id):
		if s.designs.values().any(func(x: Dictionary) -> bool: return x["name"] == PlanBook.of(id)["name"] and not (x.get("revs", []) as Array).is_empty()):
			return
		var d: Dictionary = s.designs[Plans.from_official(s, id, v)]
		Plans.freeze(s, s.designs.find_key(d), Plans.examine(d["sort"], d["text"], d["tests"]))
		return
	for d: String in s.designs:
		if s.designs[d]["name"] == BlueprintBook.of(id)["name"] and s.designs[d].get("ok", false):
			return
	var sheet: String = SheetDesigns.from_official(s, id, v)
	SheetDesigns.freeze(s, sheet, SheetDesigns.examine(s.designs[sheet]["sheet"], s.designs[sheet]["tests"], sheet))
	var b: Dictionary = SheetDesigns.board(s, sheet, 1)
	if b.has("id"):
		s.designs[b["id"]]["name"] = BlueprintBook.of(id)["name"]
		Pcb.make_all(s.designs[b["id"]]["pcb"])
		Designs.release(s, b["id"])


## What it costs to build: {item: n}.
static func cost(text_: String) -> Dictionary:
	var plan: Dictionary = SiteText.read(text_).plan("Cost")
	return Blueprints.cost(plan) if not plan.is_empty() else {}


static func faults(text_: String) -> Array:
	var t: SiteText = SiteText.read(text_)
	if not t.faults.is_empty():
		return t.faults
	var b: SiteBench = SiteBench.new(text_)
	b.close()
	return [[1, b.why]] if b.why != "" else []


## One test from its beginning to its end.
static func check(text_: String, x: String) -> Dictionary:
	var b: SiteBench = SiteBench.new(text_)
	if b.why == "":
		b.begin(x)
		while not b.work(1000000):
			pass
	b.close()
	return b.found()


func found() -> Dictionary:
	return {"ok": ok and why == "", "why": why if why != "" else said, "rows": rows, "at": at}


func begin(x: String) -> void:
	_words = x.split(" ", false)
	at = 0
	rows = 0
	ok = false
	said = "the test is too long" if _words.size() > TOKENS else ""


## Goes on for about so many microseconds. True when the test is over.
func work(usec: int) -> bool:
	var t0: int = Time.get_ticks_usec()
	while said == "" and Time.get_ticks_usec() - t0 < usec:
		if _left > 0:
			_left -= 1
			sim._tick()
			time += MechSim.TICK
			if _left % 60 == 0:
				Concrete.tick(s, 1.0)
		elif at >= _words.size():
			ok = rows > 0
			said = "" if ok else "the test asks for nothing"
			return true
		else:
			said = _token(_words[at])
			rows += int(_words[at].contains("?"))
			at += 1
	return said != ""


func cell_of(name_: String) -> Variant:
	if not text.names.has(name_):
		return null
	var p: Dictionary = text.pieces[text.names[name_]]
	return BuildingDB.on_storey(Vector2i(p["x"], p["z"]), p["level"])


func _token(w: String) -> String:
	if w.begins_with("wait="):
		var long: float = maxf(w.substr(5).to_float(), 0.0)
		if time + long > LONGEST:
			return "the test takes too long"
		_left = roundi(long / MechSim.TICK)
		return ""
	if w == "save":
		return _save()
	if w.contains("->"):
		return _carry(cell_of(w.get_slice("->", 0)), cell_of(w.get_slice("->", 1).get_slice("=", 0)), w.get_slice("=", 1))
	if w.contains("?"):
		return _ask(w.get_slice("?", 0), w.get_slice("?", 1))
	var key: bool = w.ends_with("^")
	var name_: String = w.trim_suffix("^").get_slice("=", 0)
	var v: String = "1" if key else w.get_slice("=", 1)
	var c: Variant = cell_of(name_.get_slice(".", 0))
	if c == null or not key and not w.contains("="):
		return "nothing here is called %s" % name_
	if not name_.contains("."):
		return _put(c, v)
	return _change(c, name_.get_slice(".", 1), v, key)


func _save() -> String:
	sim.store_spin()
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	if not r["ok"]:
		return "it cannot be read again: %s" % r.get("error", "")
	var turned: Array = sim._driven.keys()
	s = r["session"]
	_world()
	for c: Vector2i in turned:
		sim.set_crank_driven(c, true)
	return ""


## The item of a job or a machine of the book, "@BP-208" in a test. Anything else is an item already.
func _item(x: String) -> String:
	if not x.begins_with("@") or not PlanBook.has(x.substr(1)):
		return x
	for d: String in s.designs:
		if s.designs[d]["name"] == PlanBook.of(x.substr(1))["name"]:
			return ("machine_" if s.designs[d].get("sort", "") == "machine" else "part_") + d
	return x


## Hands take one thing out of a crate and give it to a machine, where it goes in as a click would do it.
func _carry(from: Variant, to: Variant, id: String) -> String:
	id = _item(id)
	if from == null or to == null or not BuildingDB.is_crate(s.buildings[from]["kind"]) or int(Logistics.crate_items(s.buildings[from]).get(id, 0)) < 1:
		return "there is no %s to carry" % id
	var u: Object = sim.plant.boards.runs.get(to)
	var said: Variant = u.serve(id) if u is ShopUnit else _put(to, id)
	if said != "":
		return "it does not take %s: %s" % [id, said]
	Processing._change(Logistics.crate_items(s.buildings[from]), id, -1)
	return ""


func _put(c: Vector2i, goods: String) -> String:
	var b: Dictionary = s.buildings[c]
	for x: String in goods.split("+"):
		var id: String = _item(x.get_slice("*", 0))
		var n: int = x.get_slice("*", 1).to_int() if x.contains("*") else 1
		if not ItemDB.is_item(id):
			return "there is no %s" % id
		var left: int = n
		if BuildingDB.is_crate(b["kind"]):
			var fits: int = mini(Logistics.crate_room(b, id), n)
			Processing._change(Logistics.crate_items(b), id, fits)
			left -= fits
		elif b["kind"] == "storage_rack":
			left -= WarehouseUnit.fill(b, id, n)
		else:
			if BuildingDB.INFO[b["kind"]].has("fire") and Logistics.burns(b["kind"], id):
				left -= Logistics.stoke(b, id, left)
			if left > 0 and BuildingDB.is_station(b["kind"]):
				left -= Processing.put(s.crusher_entry(c), id, left)
			if left > 0 and EraEight.FEEDS.has(b["kind"]):
				Processing._change(b.get_or_add("feed", {}), id, left)
				left = 0
		if left > 0:
			return "%d %s find no room in %s" % [left, id, b["kind"]]
	return ""


## What hands do on a building site: form, bars, smooth, strip.
func _cast(c: Vector2i, prop: String) -> String:
	var key: Variant = s.site_cells.get(Vector3i(c.x, c.y, 0))
	if key == null:
		return "nothing is to be cast there"
	match prop:
		"form":
			Concrete.set_formwork(s.sites[key])
		"bars":
			Concrete.lay(s.sites[key], 1000)
		"smooth":
			if Concrete.state(s.sites[key]) != "poured":
				return "it is not full yet: %d of %d" % [s.sites[key]["poured"], Concrete.wet_needed(s.sites[key])]
			Concrete.smooth(s.sites[key])
		"strip":
			var r: Dictionary = Concrete.strip(_build, key)
			return r.get("reason", "") if not r["ok"] else ""
		_:
			return "nobody knows what %s is on a building site" % prop
	return ""


func _change(c: Vector2i, prop: String, v: String, key: bool) -> String:
	if not s.buildings.has(c):
		return _cast(c, prop)
	var b: Dictionary = s.buildings[c]
	match prop:
		"turn":
			sim.set_crank_driven(c, v == "1")
		"on":
			_build.configure(c, "on", v == "1")
		"set", "gear":
			_build.configure(c, prop, v.to_int())
		"water":
			b["water"] = minf(v.to_float(), PlantSim.capacity(b, "water"))
		"oil":
			b["oil"] = minf(v.to_float(), float(BuildingDB.INFO[b["kind"]].get("oil_l", 0.0)))
		"heat", "steam":
			b[prop] = v.to_float() * 1000.0
			s.ledger["fuel"] = float(s.ledger.get("fuel", 0.0)) + v.to_float() * 1000.0
		"charge":
			b["charge"] = float(EraThree.el_of(b["kind"])["kj"]) * 10.0 * v.to_float()
		"car":
			var bad: String = sim.plant.trains.put_problem(v, c)
			if bad != "":
				return bad
			sim.plant.trains.put(v, c)
		"train": # cars in a row, coupled, that run by themselves
			var bad: String = _train(v.split("+"), c)
			if bad != "":
				return bad
		_:
			var u: Object = sim.plant.boards.runs.get(c)
			if u is PlcUnit and u.core.prog.tags.has(prop):
				u.core.put(prop, v.to_int())
			elif u is RobotUnit and prop == "RESET":
				u.core.reset()
			elif u is ShopUnit and prop == "RESET":
				u.serve("")
			elif u is NetUnit and not u is ShopUnit and (prop.begins_with("N_") or prop == "HOLD"):
				u.say(prop, v.to_int())
			else:
				return "%s has no %s" % [BuildingDB.display_name(b["kind"]).to_lower(), prop]
			if key: # let go again after a moment
				for _i in 12:
					sim._tick()
				u.core.put(prop, 0) if u is PlcUnit else null
	return ""


func _train(kinds: PackedStringArray, c: Vector2i) -> String:
	var all: Trains = sim.plant.trains
	var t: Dictionary = {}
	for kind: String in kinds:
		var at: Vector2i = c
		if not t.is_empty():
			at = all.rails.ahead((t["cars"] as Array)[-1]["at"], -4.5)["at"][0]
		var bad: String = all.put_problem(kind, at)
		if bad != "":
			return "%s: %s" % [kind, bad]
		var one: Dictionary = all.put(kind, at)
		if t.is_empty():
			t = one
			continue
		t["cars"].append(one["cars"][0])
		t["cars"][-1]["at"] = all.rails.ahead(t["cars"][-2]["at"], -2.9)["at"]
		s.trains.erase(one)
	t["auto"] = true
	sim.mark_dirty()
	return ""


## What a machine shows, or null.
func reading(name_: String, prop: String) -> Variant:
	if name_ == "BOOK":
		return float(s.ledger.get(prop, 0.0)) / 1000.0
	var c: Variant = cell_of(name_)
	if c == null:
		return null
	if not s.buildings.has(c): # a building site: what is poured, what is left of curing, whether it stands
		var key: Variant = s.site_cells.get(Vector3i(c.x, c.y, 0))
		return float(s.structures.has(Vector3i(c.x, c.y, 0))) if prop == "stands" else null if key == null else float(s.sites[key].get(prop, 0.0))
	var b: Dictionary = s.buildings[c]
	match prop:
		"rpm":
			return absf(sim.rpm_of(c))
		"charge":
			return float(b.get("charge", 0.0)) / float(EraThree.el_of(b["kind"])["kj"]) / 10.0
		"heat", "steam":
			return float(b.get(prop, 0.0)) / 1000.0
		"water", "oil":
			return float(b.get(prop, 0.0))
		"watts", "volts", "hz":
			var p: CircuitNet.Part = sim.plant.current.by_cell.get(c)
			return 0.0 if p == null else absf(p.watts) if prop == "watts" else absf(p.volts) if prop == "volts" else p.zone.hz
		"burnt":
			return (b.get("links", []) as Array).filter(func(l: Dictionary) -> bool: return l.get("burnt", false)).size()
		"out":
			return sim.plant.fluids.out_of(c)
	var u: Object = sim.plant.boards.runs.get(c)
	if u is PlcUnit or u is RobotUnit:
		return u.core.get_(prop) if u is PlcUnit and u.core.prog.tags.has(prop) else u.tag(prop)
	return u.tag(prop) if u != null and u.has_method("tag") else u.core.tag(prop) if u is NetUnit and u.core != null and u.core.has_method("tag") else null


func _ask(name_: String, want: String) -> String:
	var sign_: String = want.left(1) if want.left(1) in ["<", ">"] else ""
	var x: String = want.substr(sign_.length())
	var got: float = 0.0
	var need: float = 0.0
	var what: String = name_
	if name_.ends_with(".screen"): # what a computer has written, _ for a blank
		var at_: Variant = cell_of(name_.get_slice(".", 0))
		var run: Object = null if at_ == null else sim.plant.boards.runs.get(at_)
		var shown: String = run.screen if run is ElComputer else ""
		return "" if shown.contains(want.replace("_", " ")) else "%s shows \"%s\"%s" % [name_, shown.strip_edges(), _state(name_.get_slice(".", 0))]
	if name_.contains("."):
		var v: Variant = reading(name_.get_slice(".", 0), name_.get_slice(".", 1))
		if v == null:
			return "nothing here is called %s" % name_
		got = float(v)
		need = x.to_float()
	else:
		var c: Variant = cell_of(name_)
		if c == null:
			return "nothing here is called %s" % name_
		var id: String = _item(x.get_slice("*", 0))
		if x != "0" and id != "any" and not ItemDB.is_item(id):
			return "there is no %s" % id
		if x == "0" or id == "any":
			for n: int in Logistics.contents(s, c).values():
				got += n
			need = maxf(x.get_slice("*", 1).to_float(), 1.0) if id == "any" else 0.0
		else:
			got = float(Logistics.contents(s, c).get(id, 0))
			need = x.get_slice("*", 1).to_float() if x.contains("*") else 1.0
			what = "%s in %s" % [id, name_]
	var good: bool = got < need if sign_ == "<" else got > need if sign_ == ">" else absf(got - need) < 0.001
	return "" if good else "%s is %s, it should be %s%s%s" % [what, String.num(got, 2), sign_, String.num(need, 2), _state(name_.get_slice(".", 0))]


func _state(name_: String) -> String:
	var c: Variant = cell_of(name_)
	if c == null or not s.buildings.has(c):
		return ""
	var u: Object = sim.plant.boards.runs.get(c)
	return " (%s)" % (u.state() if u != null and u.has_method("state") else sim.logistics.diagnose(c) if BuildingDB.MOVERS.has(s.buildings[c]["kind"]) else sim.diagnose(c))
