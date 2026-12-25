class_name JournalTab
extends VBoxContainer
## The technology tree: every stage, what it takes and what it opens, top to bottom.

var panel: InventoryPanel = null


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 6)


func refresh() -> String:
	InventoryPanel.clear(self)
	var s: GameSession = panel.session
	var now: int = Quests.tier(s)
	if not s.challenge.is_empty():
		_text(Challenges.LIST[s.challenge["id"]]["name"], UiKit.ACCENT, 17)
		_text(Challenges.LIST[s.challenge["id"]]["text"], UiKit.TEXT)
		_text(Challenges.text(panel.sim).get_slice("\n", 0) if float(s.challenge["done"]) > 0.0 else "\n".join(Challenges.text(panel.sim).split("\n").slice(1)), UiKit.GOOD if float(s.challenge["done"]) > 0.0 else UiKit.DIM)
		return WorldRules.TEXTS[s.mode]
	if WorldRules.words(s.rules) != "":
		_text("Rules of this world: %s." % WorldRules.words(s.rules), UiKit.DIM)
	for t in range(1, Quests.TIERS.size() + 1):
		var era: int = Quests.ENDS.find(t - 1) + 1
		if t == 1 or era > 0:
			_text(Quests.ERAS[era]["name"], UiKit.ACCENT, 17)
		else:
			_text("        needs all of the above", UiKit.TEXT_OFF, 11)
		add_child(_stage(t, now))
	if now > Quests.TIERS.size():
		_text("%s is complete." % Quests.ERAS[Quests.ENDS.size()]["name"], UiKit.GOOD)
	for i in range(Quests.ENDS.size() + 1, Quests.ERAS.size()):
		_text("%s. %s" % [Quests.ERAS[i]["name"], Quests.ERAS[i]["text"]], UiKit.TEXT_OFF)
	_text("Good to know", UiKit.ACCENT, 15)
	for line: String in ["Machines keep running wherever you are. They stop only while the game is paused or closed.",
		"Several power sources may push one line if they turn it the same way. Shafts in a closed loop lock it.",
		"Aim at a machine to see what it does and why it stands still. N shows shafts, steam, water and current in colour, one after the other."]:
		_text(line, UiKit.DIM)
	return "%s: everything is open. The goals count in survival worlds." % WorldRules.title(s.mode) if s.is_creative() else "Finish the goals of a stage to open what stands under it. Click a picture for its recipe."


func _stage(t: int, now: int) -> Control:
	var def: Dictionary = Quests.TIERS[t - 1]
	var box: PanelContainer = PanelContainer.new()
	box.add_theme_stylebox_override("panel", UiKit.box(UiKit.PANEL_LO, UiKit.ACCENT if t == now else UiKit.EDGE, 3, 10))
	var vb: VBoxContainer = VBoxContainer.new()
	box.add_child(vb)
	vb.add_child(UiKit.label("%d   %s   %s" % [t, def["name"], "done" if t < now else ("now" if t == now else "locked")], 15,
		UiKit.GOOD if t < now else (UiKit.TEXT if t == now else UiKit.TEXT_OFF)))
	if t == now:
		vb.add_child(UiKit.label(def["why"], 12, UiKit.DIM))
	if t >= now:
		for g: Dictionary in Quests.goals_of(panel.session, t, panel.sim if t == now else null):
			vb.add_child(UiKit.label(goal_line(g), 13, UiKit.GOOD if g["done"] else (UiKit.TEXT if t == now else UiKit.TEXT_OFF)))
	var flow: HFlowContainer = HFlowContainer.new()
	vb.add_child(flow)
	for k: String in def["unlocks"]:
		var slot: ItemSlot = ItemSlot.new(["", k], 40.0)
		slot.show_item(k, 1, false, t > now)
		slot.hit.connect(func(_s: ItemSlot, _e: InputEventMouseButton) -> void: panel.show_recipes_of(k))
		flow.add_child(slot)
	return box


func _text(text: String, color: Color, size_: int = 13) -> void:
	var l: Label = UiKit.label(text, size_, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size = Vector2(panel.text_width(), 0)
	add_child(l)


static func goal_line(g: Dictionary) -> String:
	if g["done"]:
		return "[x] %s" % g["text"]
	return "[ ] %s%s" % [g["text"], "  %d/%d" % [g["have"], g["need"]] if int(g["need"]) > 1 else ""]
