class_name WorldsList
extends VBoxContainer
## The saved worlds: play, rename, delete.

signal play_pressed(path: String)
signal back_pressed

var dir: String = SaveManager.DEFAULT_PATH.get_base_dir()
var _rows: VBoxContainer = VBoxContainer.new()
var _note: Label = UiKit.label("", 13, UiKit.BAD)
var _ask: ConfirmationDialog = ConfirmationDialog.new()
var _doomed: String = ""


func _init() -> void:
	add_theme_constant_override("separation", 10)
	add_child(UiKit.title("Worlds"))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(440, 330)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 8)
	scroll.add_child(_rows)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	add_child(_note)
	var back: Button = UiKit.button("Back", 150)
	back.pressed.connect(func() -> void: back_pressed.emit())
	add_child(back)
	_ask.title = "Delete world"
	_ask.ok_button_text = "Delete"
	_ask.confirmed.connect(delete_asked)
	add_child(_ask)


func refresh() -> void:
	_note.text = ""
	InventoryPanel.clear(_rows)
	for w: Dictionary in SaveManager.worlds(dir):
		_rows.add_child(_row(w))
	if _rows.get_child_count() == 0:
		_rows.add_child(UiKit.label("No worlds yet", 14, UiKit.DIM))


static func describe(w: Dictionary) -> String:
	var when: String = Time.get_datetime_string_from_unix_time(int(w["time"]) + int(Time.get_time_zone_from_system()["bias"]) * 60, true).left(16)
	if w["state"] != "ok":
		return "Damaged: %s\n%s" % [w["error"], when]
	var stage: String = WorldRules.title(w["mode"])
	if w["mode"] in [GameSession.MODE_SURVIVAL, GameSession.MODE_CUSTOM]:
		stage += ", " + Quests.place_name(w["stage"]) + ("" if w["rules"] == "" else " (%s)" % w["rules"])
	elif w["mode"] == GameSession.MODE_CHALLENGE:
		stage += ": %s%s" % [Challenges.LIST[w["task"]["id"]]["name"], ", done " + Challenges.result(w["task"]) if float(w["task"]["done"]) > 0.0 else ""]
	var text: String = "%s\nSeed %d   %d min played   last %s" % [stage, w["seed"], w["minutes"], when]
	if w["backup"]:
		text += "\nThe main file is damaged; its backup will be used."
	if int(w["version"]) < SaveManager.VERSION:
		text += "\nFrom an older version. It loads, and the old file is kept when you save."
	return text


func _row(w: Dictionary) -> Control:
	var frame: PanelContainer = PanelContainer.new()
	frame.theme_type_variation = &"InsetPanel"
	var vb: VBoxContainer = VBoxContainer.new()
	frame.add_child(vb)
	var called: LineEdit = LineEdit.new()
	called.text = w["name"]
	called.max_length = GameSession.NAME_MAX
	called.editable = w["state"] == "ok"
	called.tooltip_text = "Type a new name and press Enter"
	called.text_submitted.connect(func(t: String) -> void:
		var r: Dictionary = SaveManager.rename_world(w["path"], t if t.strip_edges() != "" else "World")
		refresh()
		_note.text = "" if r["ok"] else "Could not rename it: %s" % r["error"])
	vb.add_child(called)
	vb.add_child(UiKit.label(describe(w), 12, UiKit.DIM if w["state"] == "ok" else UiKit.BAD))
	var bar: HBoxContainer = HBoxContainer.new()
	vb.add_child(bar)
	var play: Button = UiKit.button("Play", 110)
	play.theme_type_variation = &"AccentButton"
	play.disabled = w["state"] != "ok"
	play.pressed.connect(func() -> void: play_pressed.emit(w["path"]))
	bar.add_child(play)
	var del: Button = UiKit.button("Delete", 110)
	del.pressed.connect(func() -> void: ask_delete(w))
	bar.add_child(del)
	return frame


func ask_delete(w: Dictionary) -> void:
	_doomed = w["path"]
	_ask.dialog_text = "Move \"%s\" and its backups to the recycle bin?" % w["name"]
	_ask.popup_centered()


func delete_asked() -> void:
	var ok: bool = SaveManager.trash_world(_doomed)
	refresh()
	if not ok:
		_note.text = "Not every file could be moved to the recycle bin."
