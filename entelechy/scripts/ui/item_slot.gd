class_name ItemSlot
extends Control
## One square that shows an item and its count. What a press means is up to the owner.

signal hit(slot: ItemSlot, event: InputEventMouseButton)

const SIDE: float = 52.0

## Where this slot points: ["inv", slot], ["box", item id], ["in", item id], ["grid", cell], ["new", item id], ["", ...].
var address: Array = [""]
var id: String = ""
var count: int = 0
var key: String = ""
var marked: bool = false
var faded: bool = false
var hint: String = ""
var _hover: bool = false


func _init(where: Array = [""], side: float = SIDE) -> void:
	address = where
	custom_minimum_size = Vector2(side, side)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_to_group("item_slots")
	mouse_entered.connect(func() -> void: _hover = true; queue_redraw())
	mouse_exited.connect(func() -> void: _hover = false; queue_redraw())


func show_item(item: String, n: int, is_marked: bool = false, is_faded: bool = false) -> void:
	id = item
	count = n
	marked = is_marked
	faded = is_faded
	tooltip_text = hint if item == "" else "%s\n%s" % [ItemDB.item_name(item), ItemDB.desc(item)]
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		hit.emit(self, event)
		accept_event()


func _draw() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(r, UiKit.PANEL_HI if _hover else UiKit.PANEL_LO)
	draw_rect(r.grow(-0.5), UiKit.EDGE, false, 1.0)
	var font: Font = get_theme_default_font()
	if id != "":
		var tint: Color = Color(1, 1, 1, 0.35 if faded else 1.0)
		var pic: Texture2D = Icons.of(id)
		if pic != null:
			draw_texture_rect(pic, r.grow(-3.0), false, tint)
		else:
			draw_string(font, Vector2(4, size.y * 0.55), ItemDB.item_name(id), HORIZONTAL_ALIGNMENT_LEFT, size.x - 6.0, 11, UiKit.TEXT)
		if count != 1 and not (faded and count == 0):
			var text: String = str(count) if count < 10000 else "%dk" % (count / 1000)
			var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var at: Vector2 = Vector2(size.x - w - 4.0, size.y - 5.0)
			draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color(0, 0, 0, 0.85))
			draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiKit.BAD if count == 0 else UiKit.TEXT)
	if key != "":
		draw_string_outline(font, Vector2(4, 13), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color(0, 0, 0, 0.8))
		draw_string(font, Vector2(4, 13), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiKit.ACCENT if marked else UiKit.DIM)
	if marked:
		draw_rect(r.grow(-1.5), UiKit.ACCENT, false, 3.0)
