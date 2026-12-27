class_name WorldMap
extends Control
## Full-screen map drawn from the real terrain functions. Tiles are computed on worker threads
## and kept in a bounded cache. Drag to move, wheel to zoom, right-click sets a marker, a click on
## a marker makes it the waypoint.

signal toggled(open: bool)

const TILE: int = 128 # pixels on the map
const SIDE: int = 64 # samples along a tile
const MAX_TILES: int = 360
const MAX_JOBS: int = 4
const ZOOMS: Array[float] = [0.25, 0.5, 1.0, 2.0, 4.0, 8.0, 16.0, 32.0, 64.0, 128.0] # metres per pixel
const COLORS: Array[Color] = [Color("d9a441"), Color("f07a6a"), Color("7cc47f"), Color("6fb0e6"), Color("c792e0"), Color("ebe6dc")]
const PANEL_W: float = 300.0
## Deposits the player has come near.
const DEPOSITS: Dictionary = {"coal": Color("6c6c74"), "iron_ore": Color("a8583a"), "copper_ore": Color("4fae8c"), "clay": Color("b9785a"), "sand": Color("e0cd92"), "limestone": Color("c9c4ad"), "gravel_patch": Color("8a8782"), "tin_ore": Color("7f8fa8"), "silica": Color("f0ead8"), "fireclay": Color("c49a6c"), "latex_tree": Color("f4f4ee")}

var world: WorldView = null
var session: GameSession = null
var centre: Vector2 = Vector2.ZERO # world x, z
var zoom: int = 4

var _tiles: Dictionary = {} # Vector3i(x, z, zoom) -> [ImageTexture, last frame used]
var _plain: WorldGen = null # for the painting threads
var _jobs: Dictionary = {} # key -> {task, out}
var _list: VBoxContainer = VBoxContainer.new()
var _where: Label = UiKit.label("", 13, UiKit.DIM)
var _drag: Vector2 = Vector2.INF
var _moved: bool = false
var _clock: float = 0.0
var _search: Dictionary = {} # {task, out}: the deposits a thread is looking up
var _spots: Dictionary = {} # chunk -> [kind, x and z of the middle]


func _init(w: WorldView, s: GameSession) -> void:
	world = w
	session = s
	visible = false
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	var side: PanelContainer = PanelContainer.new()
	side.custom_minimum_size.x = PANEL_W
	side.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	add_child(side)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	side.add_child(vb)
	vb.add_child(UiKit.label("World map", 22, UiKit.ACCENT))
	vb.add_child(_where)
	var bar: HBoxContainer = HBoxContainer.new()
	vb.add_child(bar)
	bar.add_child(InventoryPanel.small_button("To you", func() -> void: _look(_player())))
	bar.add_child(InventoryPanel.small_button("To workshop", func() -> void: _look(workshop())))
	bar.add_child(InventoryPanel.small_button("Close", toggle))
	var tip: Label = UiKit.label("Drag to move, wheel to zoom. Right-click sets a marker, a click on a marker makes it your waypoint.", 12, UiKit.DIM)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD
	vb.add_child(tip)
	var legend: HFlowContainer = HFlowContainer.new()
	vb.add_child(legend)
	for kind: String in DEPOSITS:
		var l: Label = UiKit.label(" %s " % ItemDB.RESOURCES[kind]["name"], 12)
		l.add_theme_stylebox_override("normal", UiKit.box(Color(0, 0, 0, 0), DEPOSITS[kind], 3, 4))
		legend.add_child(l)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)


func toggle() -> void:
	visible = not visible
	if is_inside_tree():
		get_viewport().disable_3d = visible # nothing of the world shows behind the map
	if visible:
		centre = _player()
		_refresh_list()
	toggled.emit(visible)


func _look(at: Vector2) -> void:
	centre = at
	queue_redraw()


func _player() -> Vector2:
	var p: Vector3 = world.rig.stream_point()
	return Vector2(p.x, p.z)


## Middle of all machines, or of the start when there are none.
func workshop() -> Vector2:
	var sum: Vector2 = Vector2.ZERO
	for c: Vector2i in session.buildings:
		sum += Vector2(c) + Vector2(0.5, 0.5)
	return sum / maxi(session.buildings.size(), 1)


## Middle of the free part of the map, right of the side panel.
func _mid() -> Vector2:
	return Vector2(PANEL_W + (size.x - PANEL_W) * 0.5, size.y * 0.5)


func to_screen(at: Vector2) -> Vector2:
	return _mid() + (at - centre) / ZOOMS[zoom]


func to_world(p: Vector2) -> Vector2:
	return centre + (p - _mid()) * ZOOMS[zoom]


# ---------------------------------------------------------------- tiles

func _process(delta: float) -> void:
	for key: Vector3i in _jobs.keys():
		if WorkerThreadPool.is_task_completed(_jobs[key]["task"]):
			WorkerThreadPool.wait_for_task_completion(_jobs[key]["task"])
			_tiles[key] = [ImageTexture.create_from_image(_jobs[key]["out"]["image"]), Engine.get_process_frames()]
			_jobs.erase(key)
			queue_redraw()
	if not _search.is_empty() and WorkerThreadPool.is_task_completed(_search["task"]):
		WorkerThreadPool.wait_for_task_completion(_search["task"])
		_spots.merge(_search["out"])
		_search = {}
		queue_redraw()
	if not visible:
		return
	_clock -= delta
	if _clock <= 0.0: # the player and the machines go on
		_clock = 0.25
		queue_redraw()
	var m: Vector2 = to_world(get_local_mouse_position())
	_where.text = "%d m per 100 px    x %d  z %d  height %d m" % [int(ZOOMS[zoom] * 100.0), int(m.x), int(m.y), int(world.gen.height(m.x, m.y))]


func _untouched() -> WorldGen:
	if _plain == null or _plain.world_seed != world.gen.world_seed:
		_plain = world.gen.untouched()
	return _plain


func _want(key: Vector3i) -> void:
	if _jobs.size() < MAX_JOBS and not _jobs.has(key):
		var out: Dictionary = {}
		var gen: WorldGen = _untouched()
		_jobs[key] = {"out": out, "task": WorkerThreadPool.add_task(func() -> void: out["image"] = paint(gen, key))}
	if _tiles.size() > MAX_TILES:
		var old: Array = _tiles.keys()
		old.sort_custom(func(a: Vector3i, b: Vector3i) -> bool: return _tiles[a][1] < _tiles[b][1])
		for k: Vector3i in old.slice(0, MAX_TILES / 4):
			_tiles.erase(k)


## Thread-safe picture of one tile: ground colour by height and biome, light from the north-west.
static func paint(gen: WorldGen, key: Vector3i) -> Image:
	var step: float = ZOOMS[key.z] * TILE / SIDE
	var ox: float = key.x * step * SIDE
	var oz: float = key.y * step * SIDE
	var row: int = SIDE + 1
	var hs: PackedFloat32Array = PackedFloat32Array()
	hs.resize(row * row)
	for j in row:
		for i in row:
			hs[j * row + i] = gen.height(ox + i * step, oz + j * step, step)
	var data: PackedByteArray = PackedByteArray()
	data.resize(SIDE * SIDE * 3)
	var water: float = gen.water_level()
	for j in SIDE:
		for i in SIDE:
			var h: float = hs[j * row + i]
			var c: Color
			if h >= water and gen.river_distance(ox + i * step, oz + j * step) < step * 0.5: # a grid this coarse has no river bed
				c = Color(0.16, 0.34, 0.45)
			elif h < water:
				c = Color(0.20, 0.40, 0.50).lerp(Color(0.07, 0.18, 0.28), clampf((water - h) / 8.0, 0.0, 1.0))
			else:
				var w: Color = gen.ground_weights(ox + i * step, oz + j * step, h)
				c = Color(0.44, 0.50, 0.27).lerp(Color(0.60, 0.55, 0.34), w.g * 0.8)
				c = c.lerp(Color(0.17, 0.29, 0.15), w.r * 0.9)
				c = c.lerp(Color(0.50, 0.48, 0.45), w.a * 0.8)
				c = c.lerp(Color(0.93, 0.94, 0.95), smoothstep(105.0, 135.0, h))
				var slope: float = (hs[j * row + i + 1] - h + hs[(j + 1) * row + i] - h) / step
				c = c * clampf(1.0 + slope * 0.9, 0.45, 1.5)
				if step <= 16.0 and (floorf(h / 20.0) != floorf(hs[j * row + i + 1] / 20.0) or floorf(h / 20.0) != floorf(hs[(j + 1) * row + i] / 20.0)):
					c = c.darkened(0.25)
			var at: int = (j * SIDE + i) * 3
			data[at] = clampi(int(c.r * 255.0), 0, 255)
			data[at + 1] = clampi(int(c.g * 255.0), 0, 255)
			data[at + 2] = clampi(int(c.b * 255.0), 0, 255)
	return Image.create_from_data(SIDE, SIDE, false, Image.FORMAT_RGB8, data)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.BG)
	var span: float = TILE * ZOOMS[zoom]
	var lo: Vector2 = to_world(Vector2(PANEL_W, 0)) / span
	var hi: Vector2 = to_world(size) / span
	var keys: Array[Vector3i] = []
	for z in range(floori(lo.y), floori(hi.y) + 1):
		for x in range(floori(lo.x), floori(hi.x) + 1):
			keys.append(Vector3i(x, z, zoom))
	keys.sort_custom(func(a: Vector3i, b: Vector3i) -> bool: # the middle first
		return (Vector2(a.x, a.y) + Vector2(0.5, 0.5) - centre / span).length_squared() < (Vector2(b.x, b.y) + Vector2(0.5, 0.5) - centre / span).length_squared())
	for key: Vector3i in keys:
		var rect: Rect2 = Rect2(to_screen(Vector2(key.x, key.y) * span), Vector2(TILE, TILE))
		if _tiles.has(key):
			_tiles[key][1] = Engine.get_process_frames()
			draw_texture_rect(_tiles[key][0], rect.grow(0.5), false)
			continue
		_want(key)
		var up: Vector3i = Vector3i(floori(key.x / 2.0), floori(key.y / 2.0), key.z + 1)
		if _tiles.has(up): # a quarter of the coarser tile until the fine one is there
			draw_texture_rect_region(_tiles[up][0], rect.grow(0.5), Rect2(Vector2(posmod(key.x, 2), posmod(key.y, 2)) * SIDE * 0.5, Vector2.ONE * SIDE * 0.5))
	var asked: Array[Vector2i] = [] # chunks whose deposits nobody has looked up yet
	for c: Vector2i in session.found:
		var at: Vector2 = to_screen(Vector2(c) * WorldGen.CHUNK_SIZE)
		if at.x < PANEL_W - 20.0 or at.x > size.x or at.y < -20.0 or at.y > size.y:
			continue
		if not _spots.has(c):
			asked.append(c)
			continue
		for spot: Array in _spot(c):
			var r: float = maxf(spot[2] / ZOOMS[zoom], 5.0)
			draw_circle(to_screen(spot[1]), r + 1.5, UiKit.BG)
			draw_circle(to_screen(spot[1]), r, DEPOSITS[spot[0]])
			if spot[3] != "" and ZOOMS[zoom] <= 0.5:
				_text(get_theme_default_font(), to_screen(spot[1]) + Vector2(r + 5.0, 5.0), spot[3], UiKit.TEXT)
	if _search.is_empty() and not asked.is_empty():
		var out: Dictionary = {}
		var gen: WorldGen = _untouched()
		_search = {"out": out, "task": WorkerThreadPool.add_task(func() -> void:
			for c: Vector2i in asked:
				out[c] = deposits_of(gen, c))}
	var dot: float = maxf(1.0 / ZOOMS[zoom], 3.0)
	for c: Vector2i in session.buildings:
		var p: Vector2 = to_screen(Vector2(c))
		if p.x > PANEL_W and p.x < size.x and p.y > 0.0 and p.y < size.y:
			draw_rect(Rect2(p, Vector2(dot, dot)), UiKit.ACCENT)
	var font: Font = get_theme_default_font()
	if not session.buildings.is_empty():
		_text(font, to_screen(workshop()) + Vector2(10, -10), "Workshop", UiKit.ACCENT)
	for i in session.markers.size():
		var m: Dictionary = session.markers[i]
		var p: Vector2 = to_screen(Vector2(m["x"], m["z"]))
		diamond(self, p, 8.0, COLORS[m["color"]])
		if i == session.waypoint:
			draw_arc(p, 14.0, 0.0, TAU, 32, COLORS[m["color"]], 2.0, true)
		_text(font, p + Vector2(14, 5), m["name"], UiKit.TEXT)
	var here: Vector2 = to_screen(_player())
	var ahead: Vector2 = Vector2(-sin(world.rig.yaw), -cos(world.rig.yaw))
	draw_colored_polygon([here + ahead * 13.0, here + ahead.rotated(2.5) * 10.0, here + ahead.rotated(-2.5) * 10.0], Color.WHITE)
	draw_polyline([here + ahead * 13.0, here + ahead.rotated(2.5) * 10.0, here + ahead.rotated(-2.5) * 10.0, here + ahead * 13.0], UiKit.BG, 1.5, true)


## Thread-safe: the older patches of a chunk that are no part of a field.
static func deposits_of(gen: WorldGen, c: Vector2i) -> Array:
	var fields: Array[Dictionary] = gen.fields_in(c)
	return gen.chunk_resources(c).filter(func(r: Dictionary) -> bool: return DEPOSITS.has(r["kind"]) and not fields.any(func(f: Dictionary) -> bool: return f["kind"] == r["kind"]))


## [kind, middle, radius, text] of the fields and older patches of a chunk that still hold something.
func _spot(c: Vector2i) -> Array:
	var out: Array = []
	var fields: Array[Dictionary] = world.gen.fields_in(c)
	for f: Dictionary in fields:
		if Fields.used(f, session.depleted) < 1.0:
			out.append([f["kind"], f["pos"], f["r"], "%s  %s" % [Fields.title(f), Fields.stock(f, session.depleted)]])
	for r: Dictionary in _spots[c]:
		if int(session.depleted.get(r["id"], 1)) > 0 and not out.any(func(o: Array) -> bool: return o[0] == r["kind"]):
			out.append([r["kind"], Vector2(r["pos"].x, r["pos"].z), 0.0, ""])
	return out


func _text(font: Font, at: Vector2, text: String, color: Color) -> void:
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, UiKit.BG)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, color)


static func diamond(on: CanvasItem, p: Vector2, r: float, color: Color) -> void:
	on.draw_colored_polygon([p + Vector2(0, -r - 2), p + Vector2(r + 2, 0), p + Vector2(0, r + 2), p + Vector2(-r - 2, 0)], UiKit.BG)
	on.draw_colored_polygon([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)], color)


# ---------------------------------------------------------------- input and markers

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _drag != Vector2.INF:
		if event.position.distance_to(_drag) > 4.0 or _moved:
			_moved = true
			centre -= event.relative * ZOOMS[zoom]
			centre = centre.clampf(-GameSession.POS_LIMIT, GameSession.POS_LIMIT)
			queue_redraw()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_drag = event.position
				_moved = false
			else:
				if not _moved:
					set_waypoint(marker_at(event.position))
				_drag = Vector2.INF
		elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			add_marker(to_world(event.position))
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var under: Vector2 = to_world(event.position)
			zoom = clampi(zoom + (-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1), 0, ZOOMS.size() - 1)
			centre += under - to_world(event.position)
			queue_redraw()
	accept_event()


func marker_at(p: Vector2) -> int:
	var best: int = -1
	var near: float = 14.0
	for i in session.markers.size():
		var d: float = to_screen(Vector2(session.markers[i]["x"], session.markers[i]["z"])).distance_to(p)
		if d < near:
			near = d
			best = i
	return best


func set_waypoint(i: int) -> void:
	if i >= 0:
		session.waypoint = -1 if session.waypoint == i else i
		_marked()


func add_marker(at: Vector2) -> bool:
	if session.markers.size() >= GameSession.MAX_MARKERS or absf(at.x) > GameSession.POS_LIMIT or absf(at.y) > GameSession.POS_LIMIT:
		return false
	var n: int = session.markers.size()
	session.markers.append({"name": "Marker %d" % (n + 1), "x": at.x, "z": at.y, "color": n % COLORS.size()})
	_marked()
	return true


func remove_marker(i: int) -> void:
	session.markers.remove_at(i)
	session.waypoint = -1 if session.waypoint == i else session.waypoint - int(session.waypoint > i)
	_marked()


func _marked() -> void:
	session.dirty = true
	_refresh_list()
	queue_redraw()


func _refresh_list() -> void:
	InventoryPanel.clear(_list)
	for i in session.markers.size():
		var m: Dictionary = session.markers[i]
		var called: LineEdit = LineEdit.new()
		called.text = m["name"]
		called.max_length = GameSession.NAME_MAX
		called.text_changed.connect(func(t: String) -> void:
			m["name"] = t
			session.dirty = true
			queue_redraw())
		_list.add_child(called)
		var bar: HBoxContainer = HBoxContainer.new()
		_list.add_child(bar)
		bar.add_child(UiKit.label("%s " % metres(_player().distance_to(Vector2(m["x"], m["z"]))), 13, COLORS[m["color"]]))
		bar.add_child(InventoryPanel.small_button("Look", func() -> void: _look(Vector2(m["x"], m["z"]))))
		bar.add_child(InventoryPanel.small_button("No waypoint" if session.waypoint == i else "Waypoint", func() -> void: set_waypoint(i)))
		bar.add_child(InventoryPanel.small_button("Delete", func() -> void: remove_marker(i)))


static func metres(d: float) -> String:
	return "%d m" % int(d) if d < 1000.0 else "%.1f km" % (d / 1000.0)


func _exit_tree() -> void:
	if visible:
		get_viewport().disable_3d = false
	for key: Vector3i in _jobs:
		WorkerThreadPool.wait_for_task_completion(_jobs[key]["task"])
	_jobs.clear()
	if not _search.is_empty():
		WorkerThreadPool.wait_for_task_completion(_search["task"])
		_search = {}


## The chosen marker in the world view, held at the edge of the screen when it is out of sight.
class Waypoint extends Control:
	var world: WorldView = null
	var session: GameSession = null

	func _init(w: WorldView, s: GameSession) -> void:
		world = w
		session = s
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)
		show_behind_parent = true

	func _process(_delta: float) -> void:
		visible = session.waypoint >= 0
		if visible:
			queue_redraw()

	func _draw() -> void:
		if session.waypoint < 0:
			return
		var m: Dictionary = session.markers[session.waypoint]
		var at: Vector3 = Vector3(m["x"], world.gen.height(m["x"], m["z"]) + 2.0, m["z"])
		var cam: Camera3D = world.rig.camera
		var local: Vector3 = cam.global_transform.affine_inverse() * at
		var k: Vector2 = size / Vector2(cam.get_viewport().get_visible_rect().size)
		var p: Vector2 = cam.unproject_position(at) * k if local.z < -0.1 else size * 0.5 + Vector2(local.x, -local.y).normalized() * size.length()
		p = p.clamp(Vector2(60, 90), size - Vector2(140, 150))
		var here: Vector3 = world.rig.stream_point()
		WorldMap.diamond(self, p, 7.0, WorldMap.COLORS[m["color"]])
		var text: String = "%s  %s" % [m["name"], WorldMap.metres(Vector2(here.x - at.x, here.z - at.z).length())]
		draw_string_outline(get_theme_default_font(), p + Vector2(14, 5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, UiKit.BG)
		draw_string(get_theme_default_font(), p + Vector2(14, 5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiKit.TEXT)
