class_name DeskPage
extends HBoxContainer
## What the pages of a design desk have in common: a list on the left, room in the middle, facts on the right.

signal worked(sound: String)

var session: GameSession = null
var left: VBoxContainer = VBoxContainer.new()
var middle: VBoxContainer = VBoxContainer.new()
var side: VBoxContainer = VBoxContainer.new()
var note: String = ""


func _init(s: GameSession, wide_left: float = 250.0, wide_right: float = 300.0) -> void:
	session = s
	add_theme_constant_override("separation", 6)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel(left, wide_left)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(middle)
	_panel(side, wide_right)


func _panel(col: VBoxContainer, wide: float) -> void:
	var p: PanelContainer = PanelContainer.new()
	p.custom_minimum_size.x = wide
	add_child(p)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(scroll)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 5)
	scroll.add_child(col)


func typing() -> bool:
	var at: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	return at is LineEdit and is_ancestor_of(at)


func key(_event: InputEventKey) -> bool:
	return false


## Empties a column but keeps its fields, which hold what is being typed.
static func empty(col: VBoxContainer, keep: Array = []) -> void:
	for n: Node in keep:
		if n.get_parent() != null:
			n.get_parent().remove_child(n)
	InventoryPanel.clear(col)


static func head(col: Control, text: String) -> void:
	col.add_child(UiKit.label(text, 15, UiKit.ACCENT))


static func say(col: Control, text: String, size_: int = 13, color: Color = UiKit.TEXT) -> Label:
	var l: Label = BenchView._wrapped(UiKit.label(text, size_, color))
	col.add_child(l)
	return l


## Buttons side by side: [text, what it does, pressed or not (may be left out), hint (may be left out)].
static func row(col: Control, all: Array) -> HFlowContainer:
	var r: HFlowContainer = HFlowContainer.new()
	r.add_theme_constant_override("h_separation", 4)
	for x: Array in all:
		var b: Button = InventoryPanel.small_button(x[0], x[1])
		if x.size() > 2 and x[2] != null:
			b.toggle_mode = true
			b.button_pressed = x[2]
		if x.size() > 3:
			b.tooltip_text = x[3]
		r.add_child(b)
	col.add_child(r)
	return r


## One line of a list, marked when it is the one that is shown.
static func entry(col: Control, text: String, marked: bool, does: Callable, color: Color = UiKit.TEXT) -> Button:
	var b: Button = InventoryPanel.small_button(text, does)
	b.toggle_mode = true
	b.button_pressed = marked
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = text
	if color != UiKit.TEXT:
		b.add_theme_color_override("font_color", color)
	col.add_child(b)
	return b


static func field(hint: String, most: int, done: Callable) -> LineEdit:
	var f: LineEdit = LineEdit.new()
	f.placeholder_text = hint
	f.max_length = most
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.text_submitted.connect(func(t: String) -> void:
		f.release_focus()
		done.call(t))
	return f
