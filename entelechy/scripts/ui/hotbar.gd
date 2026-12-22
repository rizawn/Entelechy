class_name Hotbar
extends HBoxContainer
## The ten build slots. What they hold lives in the session, so it is saved with the world.
## A slot takes a kind that is dragged from the inventory panel.

signal slot_pressed(slot: int)
signal dropped(slot: int, kind: String)

const COUNT: int = 10
const MAX_W: float = 118.0
const MIN_W: float = 60.0

var slots: Array[Button] = []
var _w: float = MAX_W


func _init() -> void:
	add_theme_constant_override("separation", 4)
	for i in COUNT:
		var b: Button = Button.new()
		b.toggle_mode = true
		b.theme_type_variation = &"SlotButton"
		b.custom_minimum_size = Vector2(MAX_W, 52)
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 12)
		b.pressed.connect(func() -> void: slot_pressed.emit(i))
		b.set_drag_forwarding(Callable(),
			func(_at: Vector2, data: Variant) -> bool: return typeof(data) == TYPE_DICTIONARY and data.has("kind"),
			func(_at: Vector2, data: Variant) -> void: dropped.emit(i, String(data["kind"])))
		add_child(b)
		slots.append(b)


## Slot width that fits `count` slots into `room` pixels; true when it changed.
func fit_width(room: float) -> bool:
	var w: float = clampf(floorf((room - 4.0 * (COUNT - 1)) / COUNT), MIN_W, MAX_W)
	if w == _w:
		return false
	_w = w
	for b: Button in slots:
		b.custom_minimum_size = Vector2(w, 52)
	return true


func refresh(session: GameSession, building: String) -> void:
	for i in COUNT:
		var kind: String = session.hotbar[i]
		var b: Button = slots[i]
		var key: String = str((i + 1) % 10)
		if kind == "":
			b.text = "%s\n" % key
			b.tooltip_text = "Empty slot. Open the inventory and drag something here."
		else:
			var state: String = "free"
			if not Quests.unlocked(session, kind):
				state = "locked"
			elif not session.is_creative():
				state = "own %d" % session.inventory.count(kind)
			b.text = "%s  %s\n%s" % [key, BuildingDB.display_name(kind), state]
			b.tooltip_text = "%s: %s" % [BuildingDB.display_name(kind), ItemDB.cost_text(ItemDB.RECIPES[kind]["cost"])]
		b.set_pressed_no_signal(kind != "" and building == kind)
