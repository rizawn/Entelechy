class_name LabView
extends Control
## Standing close at anything electronic: workbench, housing, controller, computer, monitoring station. One frame with
## the pages that this machine has; what a page does is its own business.

signal toggled(open: bool)
signal worked(sound: String)

const DESK: Array = ["Blueprints", "Circuit drawings", "Tests", "Logic"] # what a drawing goes through before it is a board

var world: WorldView = null
var session: GameSession = null
var cell: Vector2i = Vector2i.ZERO
var page: String = ""
var bench: BenchPage = null
var boards: PcbPage = null
var library: LibraryPage = null
var program: ProgramPage = null
var station: StationPage = null
var designs: DesignsPage = null
var sheet: SheetPage = null
var tests: TestPage = null
var logic: LogicPage = null
var device: DevicePage = null
var plans: PlansPage = null
var unit: UnitPage = null
var screen: PanelPage = null
var equip: EquipPage = null
var starters: StartersPage = null

var _tabs: HBoxContainer = HBoxContainer.new()
var _title: Label = UiKit.label("", 17, UiKit.ACCENT)
var _address: Label = UiKit.label("", 13, UiKit.DIM)
var _tag: LineEdit = LineEdit.new()
var _pages: Dictionary = {}
var _part: int = -1 # microcontroller whose program is open
var _time: float = 0.0


func _init(w: WorldView, s: GameSession) -> void:
	world = w
	session = s
	visible = false
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.05, 0.06, 0.07, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var all: MarginContainer = MarginContainer.new()
	all.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		all.add_theme_constant_override("margin_" + side, 10)
	add_child(all)
	var col: VBoxContainer = VBoxContainer.new()
	all.add_child(col)
	var bar: PanelContainer = PanelContainer.new()
	col.add_child(bar)
	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	bar.add_child(top)
	top.add_child(_title)
	top.add_child(_tabs)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(gap)
	top.add_child(_address)
	_tag.placeholder_text = "Name on the cable"
	_tag.custom_minimum_size.x = 170.0
	_tag.max_length = ElIo.TAG
	_tag.text_submitted.connect(func(t: String) -> void:
		if t.strip_edges() == "":
			_b().erase("tag")
		else:
			_b()["tag"] = Designs.clean(t).left(ElIo.TAG)
		session.dirty = true
		_tag.release_focus())
	top.add_child(_tag)
	top.add_child(InventoryPanel.small_button("Leave", close))
	bench = BenchPage.new(world, session)
	boards = PcbPage.new(session)
	library = LibraryPage.new(session, bench)
	program = ProgramPage.new(world.sim.plant, session)
	station = StationPage.new(world.sim.plant, session)
	designs = DesignsPage.new(session)
	designs.boards_back.connect(world.sim.mark_dirty)
	sheet = SheetPage.new(session)
	tests = TestPage.new(session)
	logic = LogicPage.new(session)
	device = DevicePage.new(world, session)
	plans = PlansPage.new(session)
	unit = UnitPage.new(world, session)
	screen = PanelPage.new(world, session)
	equip = EquipPage.new(world, session)
	starters = StartersPage.new(world.sim.plant, session)
	starters.taken.connect(func(text: String) -> void:
		var to: String = "Program" if starters.lang() == "asm" else "Control"
		show_page(to)
		_pages[to].take(text))
	plans.taken.connect(func(text: String) -> void:
		show_page("Control")
		unit.take(text))
	plans.placed.connect(func(plan: Dictionary) -> void:
		close()
		world.interaction.plans.start(plan))
	_pages = {"Templates": starters, "Equipment": equip, "Circuit": bench, "Blueprints": designs, "Circuit drawings": sheet, "Tests": tests, "Logic": logic, "Circuit boards": boards, "Library": library, "Program": program, "Measurements": station, "Plans": plans, "Control": unit, "Screen": screen, "Settings": device}
	for name: String in _pages:
		_pages[name].worked.connect(func(sound: String) -> void: worked.emit(sound))
		_pages[name].visible = false
		col.add_child(_pages[name])
	bench.program_asked.connect(func(i: int) -> void:
		_part = i
		show_page("Program"))
	bench.board_asked.connect(make_board)
	library.board_asked.connect(make_board)
	designs.chosen_design.connect(draw_design)
	logic.drawn.connect(draw_design)
	sheet.opened.connect(func(kind: String) -> void:
		show_page("Blueprints")
		designs.open(kind))
	designs.board_made.connect(func(id: String) -> void:
		boards.id = id
		show_page("Circuit boards"))


func _b() -> Dictionary:
	return session.buildings.get(cell, {})


## Which pages this machine has.
func pages_of(kind: String) -> Array:
	return _pages_of(kind) + (["Templates"] if not Starters.at(_starts(kind)).is_empty() else [])


## Whose programs to begin with it shows: those of the processor on its board, or its own.
func _starts(kind: String) -> String:
	return "microcontroller" if BuildingDB.INFO[kind].has("bench") and _controller() >= 0 else kind


func _pages_of(kind: String) -> Array:
	if kind == "rail_signal" or BuildingDB.INFO[kind].has("shop"): # these have nothing else to show here
		return []
	if kind == "monitoring_station":
		return ["Measurements"]
	if kind == "control_station":
		return ["Screen", "Control", "Plans"]
	if kind == "plc_cpu" or BuildingDB.INFO[kind].has("robot"):
		return ["Control", "Plans"]
	if BuildingDB.INFO[kind].has("unit"):
		return ["Equipment"]
	if ElText.SCREENS.has(kind):
		return ["Screen"]
	if BuildingDB.INFO[kind].has("gadget") or BuildingDB.INFO[kind].has("rack"):
		return ["Settings"]
	if kind == "design_desk":
		return DESK + ["Circuit boards"] + ["Plans"]
	if kind == "computer" or BuildingDB.INFO[kind].has("own"):
		return ["Program"]
	var out: Array = ["Circuit"]
	if kind == "electronics_workbench":
		out.append_array((DESK if session.is_creative() or Quests.tier(session) > Quests.ERA_FOUR else []) + ["Circuit boards", "Library"])
	else:
		out.append("Library")
	if _controller() >= 0:
		out.append("Program")
	return out


## The microcontroller on the board, -1 when there is none.
func _controller() -> int:
	var all: Array = bench.parts() if bench.cell == cell else []
	if _part >= 0 and _part < all.size() and all[_part]["k"] == "microcontroller":
		return _part
	return all.find_custom(func(p: Dictionary) -> bool: return p["k"] == "microcontroller")


func open(at: Vector2i) -> void:
	cell = at
	_part = -1
	var node: Node3D = world.build.nodes[cell]
	var covers: Array = BuildingDB.INFO[_b()["kind"]].get("covers", [])
	var x: float = 0.5 if covers.has(Vector2i(1, 0)) else 0.0
	var eye: Vector3 = Vector3(x, 1.75, 0.95)
	var at_: Vector3 = Vector3(x, 0.95, 0.0)
	if x == 0.0: # a case on a stand shows its face to +X
		eye = Vector3(1.05, 1.15, 0.0)
		at_ = Vector3(0.13, 1.0, 0.0)
	if not covers.is_empty() and x == 0.0: # wide ones that look to +X
		var mid: float = covers.size() * 0.5
		eye = Vector3(1.1 + covers.size() * 0.5, 1.5, mid)
		at_ = Vector3(0.0, 1.0 + covers.size() * 0.3, mid)
	world.rig.bench_view = node.global_transform * Transform3D(Basis.looking_at(at_ - eye), eye)
	visible = true
	if BuildingDB.INFO[_b()["kind"]].has("bench"):
		bench.open(cell)
	show_page(pages_of(_b()["kind"])[0])
	toggled.emit(true)


func close() -> void:
	if not visible:
		return
	bench.drop()
	if bench.house() != null:
		bench.house().listen(PackedInt32Array())
	visible = false
	world.rig.bench_view = null
	if _b().has("bread") or _b().has("made"):
		world.build.configure(cell, "lab", _b().get("lab")) # its picture in the world
	toggled.emit(false)


func show_page(name: String) -> void:
	page = name
	for n: String in _pages:
		_pages[n].visible = n == name
	match name:
		"Circuit":
			bench.refresh()
		"Circuit boards":
			boards.show_page()
		"Library":
			library.refresh()
		"Blueprints":
			designs.open(designs.chosen if designs.chosen != "" else sheet.id)
		"Circuit drawings":
			sheet.open(sheet.id)
		"Tests":
			tests.open(sheet.id)
		"Logic":
			logic.id = sheet.id
			logic.refresh()
		"Settings":
			device.open(cell)
		"Program":
			program.open(cell, _controller() if BuildingDB.INFO[_b()["kind"]].has("bench") else -1)
		"Measurements":
			station.open(cell)
		"Control":
			unit.open(cell)
		"Screen":
			screen.open(cell)
		"Equipment":
			equip.open(cell)
		"Templates":
			starters.open(cell, _starts(_b()["kind"]))
		"Plans":
			plans.only = "" if _b()["kind"] == "design_desk" else "robot" if BuildingDB.INFO[_b()["kind"]].has("robot") else "plc"
			plans.open(plans.chosen if plans.fits(plans.sort()) else "")
	_bar()


func _bar() -> void:
	InventoryPanel.clear(_tabs)
	var kind: String = _b()["kind"]
	_title.text = BuildingDB.display_name(kind)
	var all: Array = pages_of(kind)
	for n: String in all if all.size() > 1 else []:
		var t: Button = InventoryPanel.small_button(n, show_page.bind(n))
		t.toggle_mode = true
		t.button_pressed = n == page
		_tabs.add_child(t)
	_tag.visible = BuildingDB.INFO[kind].has("data")
	_address.visible = _tag.visible
	_address.text = "Address %d%s" % [int(_b().get("node", 0)), ", taken twice!" if world.sim.plant.boards.data.same_address(cell) else ""]
	_tag.text = _b().get("tag", "")


## Opens a drawing for work.
func draw_design(id: String) -> void:
	sheet.id = id
	show_page("Circuit drawings")


func make_board() -> void:
	if not _b().has("bread"):
		return
	var why: String = boards.begin(_b()["bread"])
	if why == "":
		show_page("Circuit boards")
	else:
		bench.say(why)


func typing() -> bool:
	var at: Control = get_viewport().gui_get_focus_owner()
	return at is LineEdit or at is TextEdit or (page == "Program" and program.typing()) or (page == "Measurements" and station.typing())


func _input(event: InputEvent) -> void:
	if not visible or not world.is_running() or not event is InputEventKey:
		return
	if typing():
		if event.pressed and event.physical_keycode == KEY_ESCAPE:
			get_viewport().gui_release_focus()
			get_viewport().set_input_as_handled()
		return
	var done: bool = page == "Circuit" and bench.key(event) or page == "Circuit boards" and boards.key(event) or page == "Circuit drawings" and sheet.key(event)
	if not done and event.pressed and not event.echo and event.physical_keycode in [KEY_ESCAPE, KEY_E, KEY_TAB]:
		close()
		done = true
	if done:
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	if not session.buildings.has(cell) or not world.build.nodes.has(cell):
		close()
		return
	_time += delta
	if _time < 0.1:
		return
	_time = 0.0
	if page == "Program":
		program.show_now()
	elif page == "Measurements":
		station.show_now()
	elif page == "Settings":
		device.show_now()
	elif page == "Control":
		unit.show_now()
	elif page == "Screen":
		screen.show_now()
	elif page == "Equipment":
		equip.show_now()
	elif page == "Circuit" and _tabs.get_child_count() != pages_of(_b()["kind"]).size():
		_bar()
