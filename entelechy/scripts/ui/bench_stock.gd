class_name BenchStock
extends PanelContainer
## Left side of the electronics workbench: everything in the bag that fits on a board, and boards when there is none.

var page: BenchPage = null
var _slots: HFlowContainer = HFlowContainer.new()
var _find: LineEdit = LineEdit.new()


func _init(p: BenchPage) -> void:
	page = p
	custom_minimum_size.x = 212.0
	var a: VBoxContainer = VBoxContainer.new()
	add_child(a)
	a.add_child(UiKit.label("Components in your bag", 15, UiKit.ACCENT))
	_find.placeholder_text = "Find"
	_find.text_changed.connect(func(_t: String) -> void: fill())
	_find.text_submitted.connect(func(_t: String) -> void: _find.release_focus())
	a.add_child(_find)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	a.add_child(scroll)
	_slots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_slots)
	a.add_child(BenchView._wrapped(UiKit.label("Click a part, then the holes for its legs. Two holes without a part: a wire. R turns, M moves, X takes off, [ and ] set a value, 1 to 8 clip a probe.", 11, UiKit.DIM)))


## Items that belong here now.
func ids() -> Array:
	var d: Dictionary = page.session.designs
	if not page.b().has("bread") and not page.b().has("made"):
		return Bread.BOARDS.keys() + d.keys().filter(func(x: String) -> bool: return d[x].get("ok", false)).map(func(x: String) -> String: return "board_" + x)
	if page.b().has("made"):
		return []
	return ElParts.all().keys() + d.keys().filter(func(x: String) -> bool: return d[x]["kind"] == "chip" and not ElParts.all().has("chip_" + x)).map(func(x: String) -> String: return "chip_" + x) + [ElWork.WIRE]


func fill() -> void:
	InventoryPanel.clear(_slots)
	var words: String = _find.text.to_lower()
	for id: String in ids():
		var n: int = 1 if page.session.is_creative() else page.session.inventory.count(id)
		if n < 1 or (words != "" and not ItemDB.item_name(id).to_lower().contains(words)):
			continue
		var slot: ItemSlot = ItemSlot.new(["", id], 46.0)
		slot.show_item(id, n, id == page.carry)
		slot.hit.connect(func(_s: ItemSlot, _e: InputEventMouseButton) -> void: page.take_up(id))
		_slots.add_child(slot)
