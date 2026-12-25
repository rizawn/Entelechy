class_name MenuArt
extends Control
## Drawn pieces of the menus: the painted name, stripes of a danger zone, a gear and an instrument with a needle.

enum Kind {NAME, STRIPES, GEAR, GAUGE}

const PAINT: Texture2D = preload("res://visuals/textures/ui/paint.png")
const RUST: Color = Color("8f4a20")
## Letters of the name as a stencil cuts them: width, then its pieces, seven units high.
const LETTERS: Dictionary = {
	"E": [5.0, [[0, 0, 1.5, 0, 1.5, 7, 0, 7], [1.9, 0, 5, 0, 5, 1.5, 1.9, 1.5], [1.9, 2.75, 4.4, 2.75, 4.4, 4.25, 1.9, 4.25], [1.9, 5.5, 5, 5.5, 5, 7, 1.9, 7]]],
	"N": [5.6, [[0, 0, 1.5, 0, 1.5, 7, 0, 7], [1.8, 0.1, 3.8, 4.6, 3.8, 6.9, 1.8, 2.4], [4.1, 0, 5.6, 0, 5.6, 7, 4.1, 7]]],
	"T": [5.0, [[0, 0, 5, 0, 5, 1.5, 0, 1.5], [1.75, 1.9, 3.25, 1.9, 3.25, 7, 1.75, 7]]],
	"L": [4.6, [[0, 0, 1.5, 0, 1.5, 7, 0, 7], [1.9, 5.5, 4.6, 5.5, 4.6, 7, 1.9, 7]]],
	"C": [5.0, [[0, 1, 1, 0, 1.5, 0, 1.5, 7, 1, 7, 0, 6], [1.9, 0, 4, 0, 5, 1, 5, 2.2, 3.5, 2.2, 3.5, 1.5, 1.9, 1.5], [1.9, 5.5, 3.5, 5.5, 3.5, 4.8, 5, 4.8, 5, 6, 4, 7, 1.9, 7]]],
	"H": [5.0, [[0, 0, 1.5, 0, 1.5, 7, 0, 7], [1.9, 2.75, 3.1, 2.75, 3.1, 4.25, 1.9, 4.25], [3.5, 0, 5, 0, 5, 7, 3.5, 7]]],
	"Y": [5.0, [[0, 0, 1.6, 0, 2.35, 2.1, 2.35, 3.9, 1.75, 3.9], [5, 0, 3.4, 0, 2.65, 2.1, 2.65, 3.9, 3.25, 3.9], [1.75, 4.3, 3.25, 4.3, 3.25, 7, 1.75, 7]]],
}

var kind: Kind = Kind.NAME
var text: String = ""
var value: float = 0.0 # of a gauge, 0 to 1
var speed: float = 0.0 # of a gear, radians a second
var _turn: float = 0.0


static func make(what: Kind, least: Vector2, said: String = "") -> MenuArt:
	var a: MenuArt = MenuArt.new()
	a.kind = what
	a.custom_minimum_size = least
	a.text = said
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.clip_contents = what == Kind.STRIPES
	a.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	a.set_process(what == Kind.GEAR)
	return a


func show_value(v: float) -> void:
	if absf(v - value) > 0.004:
		value = clampf(v, 0.0, 1.0)
		queue_redraw()


func _process(delta: float) -> void:
	if speed != 0.0 and is_visible_in_tree():
		_turn = fposmod(_turn + speed * delta, TAU)
		queue_redraw()


func _draw() -> void:
	match kind:
		Kind.NAME:
			_name()
		Kind.STRIPES:
			draw_rect(Rect2(Vector2.ZERO, size), Color("14110e"))
			var h: float = size.y
			var x: float = -h
			while x < size.x + h:
				draw_colored_polygon([Vector2(x, h), Vector2(x + h, 0), Vector2(x + 2.0 * h, 0), Vector2(x + h, h)], UiKit.ACCENT.darkened(0.12))
				x += 3.0 * h
		Kind.GEAR:
			_gear(size * 0.5, minf(size.x, size.y) * 0.5, 14)
		Kind.GAUGE:
			_gauge()


func _name() -> void:
	var u: float = size.y / 7.6
	var x: float = 0.0
	for l: String in text:
		for piece: Array in LETTERS[l][1]:
			var at: PackedVector2Array = []
			var uv: PackedVector2Array = []
			for i in range(0, piece.size(), 2):
				at.append(Vector2(x + piece[i], piece[i + 1]) * u)
				uv.append(at[-1] / 384.0)
			var under: PackedVector2Array = Transform2D(0.0, Vector2(0.28, 0.42) * u) * at
			draw_colored_polygon(under, Color(0.03, 0.025, 0.02, 0.85))
			draw_colored_polygon(at, Color.WHITE, uv, PAINT)
			at.append(at[0])
			for i in at.size() - 1: # light from above on the upper and left edges
				var way: Vector2 = at[i + 1] - at[i]
				draw_line(at[i], at[i + 1], Color(1.0, 0.86, 0.66, 0.75) if way.x > 0.1 or way.y < -0.1 else Color(0.16, 0.07, 0.03, 0.8), maxf(1.0, u * 0.12), true)
		x += LETTERS[l][0] + 1.0


## How wide the name stands at a height.
static func name_width(said: String, height: float) -> float:
	var x: float = -0.6
	for l: String in said:
		x += LETTERS[l][0] + 1.0
	return x * height / 7.6


func _gear(mid: Vector2, r: float, teeth: int) -> void:
	var rim: PackedVector2Array = []
	for i in teeth:
		var a: float = _turn + TAU * i / teeth
		var step: float = TAU / teeth
		for p: Array in [[-0.29, 0.86], [-0.17, 1.0], [0.17, 1.0], [0.29, 0.86]]:
			rim.append(mid + Vector2.from_angle(a + step * p[0]) * r * p[1])
	draw_colored_polygon(rim, UiKit.PANEL_HI)
	rim.append(rim[0])
	draw_polyline(rim, UiKit.EDGE.lightened(0.15), 2.0, true)
	draw_arc(mid, r * 0.72, 0.0, TAU, 48, RUST, r * 0.05, true)
	for i in 5:
		draw_circle(mid + Vector2.from_angle(_turn + TAU * i / 5.0) * r * 0.45, r * 0.15, UiKit.BG, true, -1.0, true)
	draw_circle(mid, r * 0.2, UiKit.EDGE, true, -1.0, true)
	draw_circle(mid, r * 0.1, UiKit.BG, true, -1.0, true)


func _gauge() -> void:
	var r: float = minf(size.x, size.y) * 0.5 - 2.0
	var mid: Vector2 = size * 0.5
	draw_circle(mid, r, UiKit.EDGE.lightened(0.1), true, -1.0, true)
	draw_circle(mid, r * 0.92, Color("120f0d"), true, -1.0, true)
	draw_circle(mid, r * 0.86, Color("1f2a28"), true, -1.0, true)
	draw_arc(mid, r * 0.7, _angle(0.0), _angle(0.25), 12, UiKit.BAD, 4.0, true)
	draw_arc(mid, r * 0.7, _angle(0.25), _angle(1.0), 32, UiKit.TECH.darkened(0.35), 4.0, true)
	for i in 13:
		var way: Vector2 = Vector2.from_angle(_angle(i / 12.0))
		draw_line(mid + way * r * 0.8, mid + way * r * (0.6 if i % 3 == 0 else 0.7), UiKit.TEXT, 2.0 if i % 3 == 0 else 1.0, true)
	var font: Font = get_theme_default_font()
	draw_string(font, mid + Vector2(-r, r * 0.55), text, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, int(r * 0.24), UiKit.TECH)
	var to: Vector2 = Vector2.from_angle(_angle(value))
	draw_line(mid - to * r * 0.15, mid + to * r * 0.68, UiKit.ACCENT_HI, 3.0, true)
	draw_circle(mid, r * 0.1, UiKit.EDGE.lightened(0.3), true, -1.0, true)


static func _angle(v: float) -> float:
	return deg_to_rad(140.0 + 260.0 * v)
