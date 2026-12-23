class_name Hotbar
extends HBoxContainer
## The nine quick slots at the bottom of the screen: the first nine slots of the inventory, or
## in creative worlds the nine kinds to build.

const COUNT: int = Inventory.QUICK

var slots: Array[ItemSlot] = []


func _init() -> void:
	add_theme_constant_override("separation", 4)
	for i in COUNT:
		var s: ItemSlot = ItemSlot.new(["inv", i])
		s.key = str(i + 1)
		s.hint = "Empty quick slot"
		add_child(s)
		slots.append(s)


## Slot side that fits nine slots into `room` pixels.
func fit_width(room: float) -> void:
	var side: float = clampf(floorf((room - 4.0 * (COUNT - 1)) / COUNT), 34.0, 58.0)
	if slots[0].custom_minimum_size.x != side:
		for s: ItemSlot in slots:
			s.custom_minimum_size = Vector2(side, side)


func refresh(session: GameSession, selected: int, carried: Variant) -> void:
	for i in COUNT:
		var id: String = session.quick_id(i)
		slots[i].show_item(id, 1 if session.is_creative() else session.inventory.count_at(i), i == selected,
			carried == i or (id != "" and not Quests.unlocked(session, id)))
