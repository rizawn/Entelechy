class_name WorksTab
extends VBoxContainer
## Construction: what can be cast and what it takes, and every open concrete site.

const SAMPLE: PackedInt32Array = [1, 4, 9, 25, 100, 400]

var panel: InventoryPanel = null
var kind: String = ""


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 10)


func refresh() -> String:
	InventoryPanel.clear(self)
	var use: SiteUse = panel.site_use
	var open: Array = use.open_kinds()
	if open.is_empty():
		return "Concrete work opens with stage %d of the journal: %s." % [Quests.tier_of("concrete_foundation"), Quests.TIERS[Quests.tier_of("concrete_foundation") - 1]["name"]]
	if not open.has(kind):
		kind = use.kind if open.has(use.kind) else open[0]
	var flow: HFlowContainer = HFlowContainer.new()
	add_child(flow)
	for k: String in open:
		var b: Button = InventoryPanel.small_button(BuildingDB.display_name(k), func() -> void:
			kind = k
			use.kind = k
			panel.refresh(panel.session))
		b.toggle_mode = true
		b.button_pressed = k == kind
		flow.add_child(b)
	var over: String = BuildingDB.STRUCTURES[kind]["cast"]["over"]
	_line(BuildingDB.role(kind), UiKit.TEXT)
	for n: int in ([1] if over == "piece" else [1, 4, 10, 20] if over == "line" else SAMPLE):
		var cells: Array = []
		var side: int = ceili(sqrt(n)) if over == "area" else n
		for c in n:
			cells.append(Vector2i(c % side, c / side))
		_line("%s: %s, cures %.0f s" % ["%d x %d" % [side, ceili(float(n) / side)], ItemDB.cost_text(Concrete.needs(kind, cells, 0)), Concrete.cure_time(kind, n)], UiKit.DIM)
	var tape: bool = panel.session.is_creative() or panel.session.inventory.count(SiteUse.TAPE) > 0
	add_child(InventoryPanel.small_button("Mark it with the tape" if tape else "Needs a measuring tape", func() -> void:
		if tape and use.i.take_in_hand(SiteUse.TAPE):
			use.kind = kind
			panel.close_requested.emit()))
	_line("Open sites: %d" % panel.session.sites.size(), UiKit.ACCENT)
	for key: Vector3i in panel.session.sites:
		var t: Dictionary = panel.session.sites[key]
		_line("%s at %d, %d:  %s" % [BuildingDB.display_name(t["kind"]), key.x, key.y, "   ".join(SiteUse.lines(t))], UiKit.TEXT)
	return "Mark the place with the tape, put up formwork with the carpenter's hammer, lay the cages, pour, smooth, wait, and strip with the crowbar. The formwork comes back."


func _line(text: String, color: Color) -> void:
	var l: Label = UiKit.label(text, 13, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size = Vector2(panel.text_width(), 0)
	add_child(l)
