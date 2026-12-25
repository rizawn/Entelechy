class_name EquipPage
extends DeskPage
## Standing at a machine that hangs on a data cable and works for others: what it is told, what it has, and a job by
## hand as long as no controller speaks to it.

var world: WorldView = null
var plant: PlantSim = null
var cell: Vector2i = Vector2i.ZERO

var _live: Label = UiKit.label("", 14)
var _posts: Label = UiKit.label("", 13, UiKit.DIM)
var _told: Label = UiKit.label("", 13)
var _table: VBoxContainer = VBoxContainer.new()
var _cells: Array = [] # [Label, what gives its text]
var _asks: Dictionary = {"from": 1, "to": 1, "many": 40, "stop": 1, "vehicle": 0}


func _init(w: WorldView, s: GameSession) -> void:
	super(s, 300.0, 300.0)
	world = w
	plant = w.sim.plant
	var frame: PanelContainer = PanelContainer.new()
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(frame)
	var scroll: ScrollContainer = ScrollContainer.new()
	frame.add_child(scroll)
	_table.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_table)


func b() -> Dictionary:
	return session.buildings.get(cell, {})


func run() -> NetUnit:
	return plant.boards.runs.get(cell) as NetUnit


func open(at: Vector2i) -> void:
	cell = at
	_asks["vehicle"] = 0
	refresh()


func refresh() -> void:
	DeskPage.empty(left)
	DeskPage.empty(side, [_live, _posts, _told])
	InventoryPanel.clear(_table)
	_cells = []
	if run() == null:
		DeskPage.say(left, "Lead a cable to it first.", 14, UiKit.WARN)
		return
	DeskPage.head(side, "Now")
	for l: Label in [_live, _posts, _told]:
		side.add_child(BenchView._wrapped(l))
	DeskPage.say(left, ItemDB.desc(b()["kind"]), 13, UiKit.DIM)
	if run() is WarehouseUnit:
		_crane(run())
	elif run() is FleetUnit:
		_fleet(run())
	elif run() is PortUnit:
		_port(run())
	elif run() is EarthUnit:
		_earth(run())
	elif run() is DrillUnit:
		_drill(run())
	elif run() is PumpUnit:
		_pump(run())
	else:
		_node(run())
	if note != "":
		DeskPage.say(side, note, 14, UiKit.WARN)
	note = ""
	show_now()


func show_now() -> void:
	if run() == null:
		return
	_live.text = run().state()
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	_posts.text = "\n".join(ElGadgets.posts(p)) if BuildingDB.INFO[b()["kind"]].has("gadget") and p != null else ""
	_told.text = "" if run().alone() else "A controller speaks to it. By hand only when none does."
	for x: Array in _cells:
		(x[0] as Label).text = x[1].call()


func _by_hand(orders: Array) -> void:
	if not run().alone():
		note = "A controller gives it orders. Stop the controller first"
	else:
		for o: Array in orders:
			run().say(o[0], o[1])
		worked.emit("switch")
	refresh()


## A number with keys to change it.
func _number(words: String, what: String, most: int, step_: int = 1) -> void:
	var set_: Callable = func(by: int) -> void:
		_asks[what] = clampi(int(_asks[what]) + by, 1, maxi(most, 1))
		refresh()
	DeskPage.row(left, [["-%d" % (step_ * 10), set_.bind(-step_ * 10)], ["-", set_.bind(-step_)], ["%s %d" % [words, _asks[what]], refresh], ["+", set_.bind(step_)], ["+%d" % (step_ * 10), set_.bind(step_ * 10)]])


func _cell(grid: GridContainer, text: Callable) -> void:
	var l: Label = UiKit.label(text.call(), 12)
	l.custom_minimum_size.x = 104.0
	l.clip_text = true
	grid.add_child(l)
	_cells.append([l, text])


func _drill(u: DrillUnit) -> void:
	DeskPage.head(left, "Told by hand")
	DeskPage.row(left, [["Let it work", func() -> void: _by_hand([["ENABLE", 1]])], ["Let it stand", func() -> void: _by_hand([["ENABLE", 0]])]])
	DeskPage.row(left, [["Full speed", func() -> void: _by_hand([["SLOW", 0]])], ["Half speed", func() -> void: _by_hand([["SLOW", 1]])]])
	_number("Pieces", "many", 1_000_000, 10)
	DeskPage.row(left, [["Bring up so many", func() -> void: _by_hand([["N_WANT", _asks["many"]]])], ["As many as there are", func() -> void: _by_hand([["N_WANT", -1]])]])
	_setting("Rests")
	_tells(u, [["N_RATE", "pieces a minute"], ["N_WANT", "pieces still asked for, -1 for all there are"], ["N_MADE", "pieces brought up in all"], ["N_LEFT", "pieces left in the ground that it reaches"], ["N_STOCK", "pieces in the store ahead, -1 when there is none"], ["N_HEADS", "heads at work"], ["N_STATE", "state, 0 to 7"], ["ENABLE", "0 lets it stand"], ["SLOW", "1 is half speed"], ["RUN", ""], ["READY", ""], ["FAULT", ""], ["FULL", ""]])


func _earth(u: EarthUnit) -> void:
	DeskPage.head(left, "Told by hand")
	DeskPage.row(left, [["Let it work", func() -> void: _by_hand([["ENABLE", 1]])], ["Let it stand", func() -> void: _by_hand([["ENABLE", 0]])]])
	DeskPage.row(left, [["Full speed", func() -> void: _by_hand([["SLOW", 0]])], ["Half speed", func() -> void: _by_hand([["SLOW", 1]])]])
	_setting("Levels")
	_number("m3", "many", 1_000_000, 10)
	DeskPage.row(left, [["Move so many", func() -> void: _by_hand([["N_WANT", _asks["many"]]])], ["Until it is level", func() -> void: _by_hand([["N_WANT", -1]])]])
	_tells(u, [["N_RATE", "m3 a minute"], ["N_WANT", "m3 still asked for, -1 until it is level"], ["N_MADE", "soil given in all"], ["N_LEFT", "m3 that still stand above the level"], ["N_SET", "level, 0 to %d" % (SiteWork.LIFTS.size() - 1)], ["N_STOCK", "soil in the store ahead, -1 when there is none"], ["N_STATE", "state, 0 to 7"], ["ENABLE", "0 lets it stand"], ["SLOW", "1 is half speed"], ["RUN", ""], ["READY", ""], ["FAULT", ""]])


func _pump(u: PumpUnit) -> void:
	DeskPage.head(left, "Told by hand")
	DeskPage.row(left, [["Let it work", func() -> void: _by_hand([["ENABLE", 1]])], ["Let it stand", func() -> void: _by_hand([["ENABLE", 0]])]])
	DeskPage.row(left, [["Full speed", func() -> void: _by_hand([["SLOW", 0]])], ["Half speed", func() -> void: _by_hand([["SLOW", 1]])]])
	_number("Pieces", "many", 100_000, 10)
	DeskPage.row(left, [["Pump so many", func() -> void: _by_hand([["N_WANT", _asks["many"]]])], ["All there is", func() -> void: _by_hand([["N_WANT", -1]])]])
	_tells(u, [["N_WANT", "pieces still asked for, -1 for all there are"], ["N_STOCK", "pieces in its hopper"], ["N_MADE", "pieces pumped in all"], ["N_STATE", "state, 0 to 7"], ["ENABLE", "0 lets it stand"], ["SLOW", "1 is half speed"], ["RUN", ""], ["READY", ""], ["FAULT", "1 without a hose"], ["FULL", "1 when no formwork takes any more"]])


## The setting a machine keeps, with keys to change it.
func _setting(words: String) -> void:
	var sets: Array = BuildingDB.INFO[b()["kind"]]["sets"]
	var turn: Callable = func(by: int) -> void:
		plant.sim.build.configure(cell, "set", posmod(int(b().get("set", 0)) + by, sets.size()))
		worked.emit("switch")
		refresh()
	DeskPage.row(left, [["-", turn.bind(-1)], ["%s %s" % [words, sets[int(b().get("set", 0)) % sets.size()]], turn.bind(1)], ["+", turn.bind(1)]])


func _tells(u: NetUnit, list: Array) -> void:
	DeskPage.head(_table, "What it tells over the data cable")
	for x: Array in list:
		var l: Label = DeskPage.say(_table, "", 14)
		_cells.append([l, func() -> String: return "%s  %s   %s" % [x[0], u.tag(x[0]), x[1]]])


# ---------------------------------------------------------------- crane

func _crane(u: WarehouseUnit) -> void:
	DeskPage.head(left, "A job by hand")
	_number("From place", "from", u.places())
	_number("To place", "to", u.places())
	_number("Pieces", "many", CraneCore.HOLDS)
	DeskPage.row(left, [["Carry it", func() -> void: _by_hand([["N_FROM", _asks["from"]], ["N_TO", _asks["to"]], ["N_MANY", _asks["many"]], ["N_JOB", maxi(int(u.core.s["job"]), int(u.core.s["done"])) + 1]])]])
	DeskPage.say(left, "Six places to a metre of rail: three above each other on the left, then three on the right. A crate has one place, the lowest.", 12, UiKit.DIM)
	DeskPage.head(_table, "Its places")
	if u.places() == 0:
		DeskPage.say(_table, "None yet. Lay crane rails straight ahead of it, and put racks on both sides of them.", 13, UiKit.DIM)
		return
	var grid: GridContainer = GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 10)
	_table.add_child(grid)
	for word: String in ["Left, low", "middle", "high", "Right, low", "middle", "high"]:
		grid.add_child(UiKit.label(word, 12, UiKit.DIM))
	for place in range(1, u.places() + 1):
		_cell(grid, func() -> String:
			var l: Array = u.look(place)
			return "%d  %s" % [place, "-" if l.is_empty() else "empty" if int(l[1]) == 0 else "%d %s" % [l[1], ItemDB.item_name(l[0]).to_lower()]])


# ---------------------------------------------------------------- vehicles

func _fleet(u: FleetUnit) -> void:
	DeskPage.head(left, "Vehicles")
	var all: Array = u.core.all.filter(func(v: Dictionary) -> bool: return not v.is_empty())
	for v: Dictionary in all:
		DeskPage.entry(left, "Vehicle %d" % v["n"], _asks["vehicle"] == v["n"], func() -> void:
			_asks["vehicle"] = v["n"]
			refresh())
	if all.is_empty():
		DeskPage.say(left, "None on these lanes. Take one in your hand and click a lane.", 13, UiKit.DIM)
	var v_: Dictionary = FleetUnit.of(session, _asks["vehicle"])
	if not v_.is_empty() and all.has(v_):
		DeskPage.head(left, "Send vehicle %d by hand" % v_["n"])
		DeskPage.row(left, u.stops.keys().map(func(n: int) -> Array: return ["Stop %d" % n, func() -> void:
			_asks["stop"] = n
			refresh(), _asks["stop"] == n]))
		var go: Callable = func(what: int) -> void:
			_by_hand([["N_GO%d" % v_["n"], _asks["stop"]], ["N_DO%d" % v_["n"], what], ["N_TAKE%d" % v_["n"], 0], ["N_MANY%d" % v_["n"], FleetCore.HOLDS], ["N_CMD%d" % v_["n"], maxi(int(v_["cmd"]), int(v_["done"])) + 1]])
		DeskPage.row(left, [["Go there", go.bind(0)], ["and load", go.bind(1)], ["and unload", go.bind(2)]])
		DeskPage.say(left, "It goes to the next stop on its way, not through one.", 12, UiKit.DIM)
	DeskPage.head(_table, "On the lanes")
	for v: Dictionary in all:
		var l: Label = DeskPage.say(_table, "", 13)
		_cells.append([l, func() -> String: return u.core.state(v)])
	DeskPage.head(_table, "Stops")
	for n: int in u.stops:
		var beside: Array = u._beside(n).filter(func(c: Vector2i) -> bool: return session.buildings.has(session.covers.get(c, c)))
		DeskPage.say(_table, "%d   %s" % [n, ", ".join(beside.map(func(c: Vector2i) -> String: return BuildingDB.display_name(session.buildings[session.covers.get(c, c)]["kind"]))) if not beside.is_empty() else "nothing beside it"], 13)


# ---------------------------------------------------------------- port and node

func _port(u: PortUnit) -> void:
	DeskPage.head(left, "By hand")
	DeskPage.row(left, [["Hold trains", _by_hand.bind([["HOLD", 1 - int(u.core.hold)]]), u.core.hold == 1], ["Let them go", _by_hand.bind([["GO", 1 - int(u.core.go)]]), u.core.go == 1]])
	DeskPage.row(left, [["Fill wagons", _by_hand.bind([["N_MODE", 0]]), u.core.mode == 0], ["Empty wagons", _by_hand.bind([["N_MODE", 1]]), u.core.mode == 1]])
	DeskPage.head(_table, "At the platform")
	for x: Array in [["Train", "train"], ["Pieces in it", "cargo"], ["Room in it", "room"], ["Pieces on the platform", "stock"], ["Room on the platform", "free"]]:
		var l: Label = DeskPage.say(_table, "", 14)
		_cells.append([l, func() -> String: return "%s: %d" % [x[0], u.now()[x[1]]]])


func _node(u: BusUnit) -> void:
	DeskPage.head(left, "When nobody speaks to it")
	DeskPage.row(left, [["-", _wait.bind(u, -5)], ["Outputs off after %.1f s" % (u.core.wait / 10.0), refresh], ["+", _wait.bind(u, 5)]])
	DeskPage.head(_table, "What it tells and hears")
	for k in BusCore.WAYS:
		var l: Label = DeskPage.say(_table, "", 14)
		_cells.append([l, func() -> String: return "N_IN%d  %d%s      OUT%d  %s" % [k + 1, u.core.ins[k], "" if u.core.ok[k] == 1 else " (no wire)", k + 1, "on" if u.core.outs[k] == 1 else "off"]])
	DeskPage.say(_table, "Its own number: %d" % u.core.id, 13, UiKit.DIM)


func _wait(u: BusUnit, by: int) -> void:
	u.core.wait = clampi(u.core.wait + by, 5, 600)
	session.dirty = true
	refresh()
