class_name ScreenDisplay
extends Node3D
## What stands on the glass of a computer or a monitoring station, readable from in front of it. Lives in the
## machine's own node.

const NEAR: float = 7.0
const INK: Color = Color(0.55, 1.0, 0.66)
## kind -> [[middle of a pane, its size, how it is turned]]
const PANES: Dictionary = {"hmi_panel": [[Vector3(0.082, 1.163, 0.0), Vector2(0.56, 0.33), Vector3(-0.279, PI / 2.0, 0.0)]], "computer": [[Vector3(0.0, 1.05, 0.092), Vector2(0.42, 0.30)]],
	"control_station": [[Vector3(-0.072, 1.157, 0.06), Vector2(0.66, 0.38), Vector3(-0.1745, PI / 2.0, 0.0)], [Vector3(-0.072, 1.157, 0.94), Vector2(0.66, 0.38), Vector3(-0.1745, PI / 2.0, 0.0)]],
	"wall_display": [[Vector3(0.092, 1.62, 1.90), Vector2(0.84, 1.12), Vector3(0.0, PI / 2.0, 0.0)], [Vector3(0.092, 1.62, 1.0), Vector2(0.84, 1.12), Vector3(0.0, PI / 2.0, 0.0)], [Vector3(0.092, 1.62, 0.10), Vector2(0.84, 1.12), Vector3(0.0, PI / 2.0, 0.0)]],
	"monitoring_station": [[Vector3(-0.10, 1.36, -0.180), Vector2(0.40, 0.26)], [Vector3(0.50, 1.36, -0.180), Vector2(0.40, 0.26)], [Vector3(1.10, 1.36, -0.180), Vector2(0.40, 0.26)]]}
const LINES: int = 8 # of a station's pane
const HIGH: Dictionary = {"wall_display": 17, "control_station": 9} # lines of others
const FAR: Dictionary = {"wall_display": 25.0}
const TURN: float = 8.0 # seconds a page stays when there are more than panes

var _glass: Array[Label3D] = []
var _tubes: Array[MeshInstance3D] = [] # the lit dark behind the letters


func _init(kind: String) -> void:
	var font: Font = UiKit.theme().get_font("font", "ReadoutLabel")
	var columns: int = ElComputer.COLUMNS if kind == "computer" else 24
	var rows: int = ElComputer.ROWS if kind == "computer" else HIGH.get(kind, LINES)
	var letter: Vector2 = Vector2(font.get_string_size("0".repeat(columns), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x, font.get_height(32) * rows)
	for pane: Array in PANES[kind]:
		var quad: QuadMesh = QuadMesh.new()
		quad.size = pane[1] + Vector2(0.03, 0.03)
		var dark: StandardMaterial3D = StandardMaterial3D.new()
		dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dark.albedo_color = Color(0.012, 0.045, 0.028)
		quad.material = dark
		var tube: MeshInstance3D = MeshInstance3D.new()
		tube.mesh = quad
		var turn: Basis = Basis.from_euler(pane[2]) if (pane as Array).size() > 2 else Basis.IDENTITY
		tube.transform = Transform3D(turn, pane[0] - turn * Vector3(0.0, 0.0, 0.004))
		tube.visible = false
		tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(tube)
		_tubes.append(tube)
		var l: Label3D = Label3D.new()
		l.font = font
		l.font_size = 32
		l.outline_size = 0
		l.modulate = INK
		l.pixel_size = minf(pane[1].x / letter.x, pane[1].y / letter.y)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		l.transform = Transform3D(turn, pane[0] + turn * Vector3(-pane[1].x, pane[1].y, 0.0) * 0.5)
		l.visibility_range_end = FAR.get(kind, NEAR)
		l.double_sided = false
		add_child(l)
		_glass.append(l)


func update(run: Object) -> void:
	var says: PackedStringArray = []
	if run is ElComputer and run.on:
		says = [run.screen]
	elif run is ElStation and run.on:
		says = _table(run)
	elif run is PanelUnit and run.on() or run is StationUnit and run.fed():
		says = _panel(run.panel if run is StationUnit else run)
	for i in _glass.size():
		_tubes[i].visible = not says.is_empty()
		var text: String = says[i] if i < says.size() else ""
		if _glass[i].text != text:
			_glass[i].text = text


## The pages of a program, one for each pane. When there are more, they take turns.
func _panel(run: PanelUnit) -> PackedStringArray:
	var u: PlcUnit = run.unit()
	if u == null:
		return ["NO CONNECTION"]
	var pages: Array = PanelUnit.pages(u.core.prog)
	if pages.is_empty():
		return ["READY"]
	var n: int = _glass.size()
	var first: int = int(Time.get_ticks_msec() / 1000.0 / TURN) % ceili(float(pages.size()) / n) * n
	var out: PackedStringArray = []
	for page: Array in pages.slice(first, first + n):
		out.append("\n".join(lines(run, u, page, HIGH.get(run.b["kind"], LINES))))
	return out


static func lines(run: PanelUnit, u: PlcUnit, page: Array, most: int) -> PackedStringArray:
	var out: PackedStringArray = [String(page[0]).to_upper().left(24)] if page[0] != "" else []
	for w: Array in page[1]:
		var v: Variant = run.value(u, w[1]) if w[0] != "plot" else 0
		if out.size() >= most or w[0] == "key" or w[0] == "alarm" and v == 0:
			continue
		var words: String = w[2] if w[2] != "" else w[1]
		match String(w[0]):
			"plot":
				var all: Array = PanelUnit.names(u.core.prog, w).map(func(n: String) -> Variant: return run.value(u, n))
				out.append(words.left(24))
				if not all.has(null) and out.size() < most:
					out.append(" ".join(all.slice(0, 8).map(func(x: int) -> String: return str(x))).left(24))
			"bar":
				var part: float = clampf((float(v) - w[3].get("lo", 0)) / maxf(w[3].get("hi", 1000) - w[3].get("lo", 0), 1.0), 0.0, 1.0) if v != null else 0.0
				out.append("%-14s %s" % [words.left(14), PanelUnit.show(u.core.prog, w, v)])
				if out.size() < most:
					out.append("[" + "#".repeat(roundi(part * 22.0)) + ".".repeat(22 - roundi(part * 22.0)) + "]")
			"alarm":
				out.append("! " + (words if words.length() <= 22 else words.left(19).strip_edges() + "...")) # the page of the panel has all of it
			"show", "set", "trend":
				out.append("%-16s %s" % [words.left(16), PanelUnit.show(u.core.prog, w, v)])
			_:
				out.append("%-16s %s" % [words.left(16), "?" if v == null else "ON" if v != 0 else "OFF"])
	return out if not out.is_empty() else PackedStringArray(["READY"])


static func _table(run: ElStation) -> PackedStringArray:
	var names: Dictionary = run.b.get("watch", {})
	var all: Array = run.now.keys()
	all.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
	var out: PackedStringArray = []
	for pane in 2:
		var t: PackedStringArray = []
		for line: String in all.slice(pane * LINES, (pane + 1) * LINES):
			var name: String = names.get(line, {}).get("name", "")
			t.append("%-12s %s" % [(name if name != "" else line).left(12), run.read(line).left(11)])
		out.append("\n".join(t))
	out.append("ADDRESS %d\n%d OF %d LINES\nEVERY %d S" % [int(run.b.get("node", 0)), all.size(), ElStation.LINES, int(ElStation.EVERY[int(run.b.get("set", 0)) % ElStation.EVERY.size()])])
	return out
