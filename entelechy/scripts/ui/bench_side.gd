class_name BenchSide
extends PanelContainer
## Right side of the electronics workbench: the part that was chosen, supply, generator and signals, what is wrong, and
## the tasks a circuit can be tried against. In a housing it shows the supply and the relays instead.

const SHORT: Dictionary = {"lab_supply": "Supply", "digital_multimeter": "Meter", "oscilloscope": "Scope", "function_generator": "Generator", "frequency_counter": "Counter",
	"component_tester": "Tester", "logic_analyzer": "Analyzer"}

var page: BenchPage = null

var _col: VBoxContainer = VBoxContainer.new()
var _facts: Label = UiKit.label("", 13)
var _faults: Label = UiKit.label("", 13, UiKit.WARN)
var _supply: Label = UiKit.label("", 13)
var _signals: Array[Button] = []
var _task: OptionButton = null
var _proof: Label = UiKit.label("", 13)
var _proved: String = ""
var _good: bool = false
var _name: LineEdit = LineEdit.new()
var _named: int = -1


func _init(p: BenchPage) -> void:
	page = p
	custom_minimum_size.x = 292.0
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col.add_theme_constant_override("separation", 5)
	scroll.add_child(_col)
	for l: Label in [_facts, _faults, _supply, _proof]:
		BenchView._wrapped(l)
		l.custom_minimum_size.x = 250.0
	_facts.custom_minimum_size.y = 112.0
	clip_contents = true
	_name.text_submitted.connect(_give_name)


func lab() -> Dictionary:
	return ElHouse.lab_of(page.b())


func set_lab(key: String, v: Variant) -> void:
	var l: Dictionary = page.b().get("lab", ElHouse.LAB.duplicate(true))
	l[key] = v
	page.b()["lab"] = l
	page.session.dirty = true
	if page.house() != null:
		page.house().wake()


func power() -> void:
	if ElWork.bench(page.b()):
		set_lab("on", not lab()["on"])
		page.worked.emit("switch")
		page.refresh()


# ---------------------------------------------------------------- building the column

func refresh() -> void:
	for keep: Node in [_facts, _faults, _supply, _proof, _name]:
		if keep.get_parent() != null:
			keep.get_parent().remove_child(keep)
	InventoryPanel.clear(_col)
	_signals.clear()
	_task = null
	_col.add_child(_facts)
	var b: Dictionary = page.b()
	var has: bool = b.has("bread") or b.has("made")
	if page.chosen >= 0 and page.chosen < page.parts().size():
		_part_row(page.chosen)
	if has:
		var row: Array = []
		if page.from is Array and page.from.size() == 2:
			row.append(["to +", page.to_screw.bind(0)])
			row.append(["to -", page.to_screw.bind(1)])
			for k in 12:
				row.append([str(k + 1), page.to_screw.bind(2 + k)])
			_row(row)
	if ElWork.bench(b):
		_bench(b)
	elif has or b.has("node"):
		_col.add_child(UiKit.label("Supply and relays", 15, UiKit.ACCENT))
		_col.add_child(_supply)
	if has:
		_col.add_child(UiKit.label("What is wrong", 15, UiKit.ACCENT))
		_col.add_child(_faults)
		if b.has("made") and (b.get("live", []) as Array).any(func(p: Dictionary) -> bool: return p.get("burnt", false)):
			_row([["Solder in new parts for the burnt ones", func() -> void:
				var why: String = ElWork.mend(page.session, b["live"])
				page.worked.emit("place" if why == "" else "operate")
				page.say(why if why != "" else "It is whole again")
				page.changed()]])
		_row([["Take the board out", _out]] if b.has("made") or not ElWork.bench(b) else [["Clear the board", _clear], ["Take the breadboard", _out]])
	else:
		_col.add_child(BenchView._wrapped(UiKit.label("There is no board here. Click one in your bag: a breadboard%s." % ("" if ElWork.bench(b) else ", or a finished circuit board"), 14)))
	if b.has("bread") and ElWork.bench(b):
		_tasks()


func _row(all: Array) -> HFlowContainer:
	var row: HFlowContainer = HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 4)
	for x: Array in all:
		row.add_child(InventoryPanel.small_button(x[0], x[1]))
	_col.add_child(row)
	return row


func _part_row(i: int) -> void:
	var p: Dictionary = page.parts()[i]
	var e: Dictionary = ElParts.of(p["k"])
	var row: Array = []
	if e.has("sets") and (not page.b().has("made") or e.get("turns", false) or e["as"] == "pot"):
		row.append(["-", page.turn_value.bind(i, -1)])
		row.append([ElParts.label(p["k"], p.get("set", 0)), func() -> void: pass])
		row.append(["+", page.turn_value.bind(i, 1)])
	if e["as"] == "dip":
		for k in 4:
			row.append(["%d %s" % [k + 1, "on" if int(p.get("bits", 0)) >> k & 1 else "off"], func() -> void:
				p["bits"] = int(p.get("bits", 0)) ^ (1 << k)
				page.worked.emit("switch")
				page.changed()])
	if p["k"] == "microcontroller":
		row.append(["Program", func() -> void: page.program_asked.emit(i)])
	if not page.b().has("made"):
		row.append(["Take off", page.take_off.bind(i)])
	_row(row)


func _slider(text: String, key: String, least: float, most: float, step: float, unit: String) -> void:
	var line: HBoxContainer = HBoxContainer.new()
	var l: Label = UiKit.label("%s %s" % [text, ElParts.figure(lab()[key], unit)], 13)
	l.custom_minimum_size.x = 122.0
	var s: HSlider = HSlider.new()
	s.min_value = least
	s.max_value = most
	s.step = step
	s.value = lab()[key]
	s.focus_mode = Control.FOCUS_NONE
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(func(v: float) -> void:
		set_lab(key, v)
		l.text = "%s %s" % [text, ElParts.figure(v, unit)])
	line.add_child(l)
	line.add_child(s)
	_col.add_child(line)


func _bench(b: Dictionary) -> void:
	var tools: Array = b.get("tools", [])
	var l: Dictionary = lab()
	_col.add_child(UiKit.label("Current", 15, UiKit.ACCENT))
	var sw: Button = InventoryPanel.small_button("Switched on" if l["on"] else "Switched off", power)
	sw.toggle_mode = true
	sw.button_pressed = l["on"]
	sw.tooltip_text = "Space. Supply, transformer and generator together"
	_col.add_child(sw)
	_col.add_child(_supply)
	if tools.has("lab_supply"):
		_slider("+ and -:", "volts", 0.0, 30.0, 0.5, "V")
		_slider("at most", "amps", 0.05, 3.0, 0.05, "A")
	if tools.has("function_generator"):
		_slider("GEN swings", "hz", 0.5, 500.0, 0.5, "Hz")
		_slider("up to", "peak", 0.0, 12.0, 0.1, "V")
		_row([["Shape: %s" % ElHouse.SHAPES[int(l["shape"])], func() -> void:
			set_lab("shape", 1 - int(lab()["shape"]))
			refresh()]])
	_col.add_child(UiKit.label("On the bench: click to put up or take away", 13, UiKit.DIM))
	var own: Array = Array(EraFourItems.INSTRUMENTS).filter(func(id: String) -> bool: return tools.has(id) or page.session.is_creative() or page.session.inventory.count(id) > 0)
	if own.is_empty():
		_col.add_child(BenchView._wrapped(UiKit.label("You have no instrument yet. A laboratory supply comes first.", 13)))
	for k: Button in _row(own.map(func(id: String) -> Array: return [SHORT[id], func() -> void:
		page.say(ElWork.take_tool(page.session, page.b(), id) if tools.has(id) else ElWork.add_tool(page.session, page.b(), id), "place")
		page.changed(true)])).get_children():
		k.toggle_mode = true
		k.button_pressed = tools.has(SHORT.find_key(k.text))
		k.tooltip_text = ItemDB.item_name(SHORT.find_key(k.text))
	if not b.has("bread") and not b.has("made"):
		return
	_col.add_child(UiKit.label("Signal screws: click for watch, low, high", 13, UiKit.DIM))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 4
	for i in 12:
		var k: Button = InventoryPanel.small_button("", func() -> void:
			var all: Array = (lab()["in"] as Array).duplicate()
			all[i] = (int(all[i]) + 1) % 3
			set_lab("in", all)
			show_now())
		k.custom_minimum_size = Vector2(64, 24)
		k.add_theme_font_size_override("font_size", 12)
		_signals.append(k)
		grid.add_child(k)
	_col.add_child(grid)


func _tasks() -> void:
	_col.add_child(UiKit.label("Try it against a task", 15, UiKit.ACCENT))
	_task = OptionButton.new()
	_task.focus_mode = Control.FOCUS_NONE
	_task.add_theme_font_size_override("font_size", 13)
	_task.clip_text = true
	_task.fit_to_longest_item = false
	var ids: Array = ElProof.TASKS.keys()
	for id: String in ids:
		_task.add_item("%s%s" % ["✓ " if page.session.stats.get("bench:" + id, 0) > 0 else "", ElProof.TASKS[id][0]])
	_task.selected = maxi(ids.find(_proved), 0) if _proved != "" else maxi(ids.find_custom(func(id: String) -> bool: return page.session.stats.get("bench:" + id, 0) == 0), 0)
	_task.item_selected.connect(func(n: int) -> void:
		_proved = ids[n]
		_proof.text = ""
		show_now())
	_proved = ids[_task.selected]
	_col.add_child(_task)
	_col.add_child(_proof)
	_row([["Try it", try_it], ["Make a circuit board of it", func() -> void: page.board_asked.emit()]])
	_col.add_child(UiKit.label("Name of the point you clicked last", 13, UiKit.DIM))
	_col.add_child(_name)


func try_it() -> void:
	var why: String = ElWork.prove(page.session, page.b(), _proved)
	_good = why == ""
	_proof.text = "It does what it should." if _good else why
	page.worked.emit("craft" if _good else "operate")
	refresh()


func _give_name(text: String) -> void:
	if _named >= 0 and page.b().has("bread"):
		if text.strip_edges() == "":
			page.b()["bread"]["names"].erase(_named)
		else:
			page.b()["bread"]["names"][_named] = Designs.clean(text).left(16)
		page.session.dirty = true
	_name.release_focus()


func _clear() -> void:
	page.say(ElWork.clear(page.session, page.b()), "operate")
	page.chosen = -1
	page.changed()


func _out() -> void:
	page.say(ElWork.take_board(page.session, page.b()), "operate")
	page.chosen = -1
	page.drop()
	page.changed(true)


# ---------------------------------------------------------------- what changes while one looks

func show_now() -> void:
	_facts.text = _described()
	if page.from is int:
		if _named != page.from:
			_named = page.from
			_name.text = page.b().get("bread", {}).get("names", {}).get(_named, "")
	var h: ElHouse = page.house()
	var b: Dictionary = page.b()
	var live: bool = page.alive()
	if ElWork.bench(b):
		if float(b.get("heat", 0.0)) < 0.2:
			_supply.text = "The bench has no current. Tie its posts L and N to 230 V."
		elif not (b.get("tools", []) as Array).has("lab_supply"):
			_supply.text = "Put up a laboratory supply: it feeds + and -. ~1 and ~2 give 12 V alternating."
		elif live:
			_supply.text = "%.2f V, %s" % [h.screw(0), ElParts.figure(maxf(-h.c.tie_seen[0]["a"], absf(h.c.tie_seen[0]["a"])) if not h.c.tie_seen.is_empty() else 0.0, "A")]
		else:
			_supply.text = ""
	else:
		_supply.text = "%s\nRelays: %s" % ["Fed: 10 V at + and -, it takes %s" % ElParts.figure(float(b.get("took", 0.0)), "W") if h != null and h.fed() else "No supply. It wants 12 to 60 V at L and N.",
			", ".join(range(4).map(func(k: int) -> String: return "K%d %s" % [k + 1, "closed" if int(b.get("rel", 0)) >> k & 1 else "open"]))]
	for i in _signals.size():
		var gets: int = lab()["in"][i]
		_signals[i].text = "%d %s" % [i + 1, "low" if gets == ElHouse.LOWER else "high" if gets == ElHouse.UPPER else "%.1f V" % h.screw(2 + i) if live else "watch"]
		_signals[i].add_theme_color_override("font_color", UiKit.ACCENT if gets != ElHouse.WATCH else UiKit.TEXT)
	var bad: PackedStringArray = ElFaults.of(h.c, PackedInt32Array([h.strip[0], h.strip[1]])) if h != null and not h.strip.is_empty() and not page.parts().is_empty() else PackedStringArray()
	_faults.text = "Nothing found." if bad.is_empty() else "\n".join(bad)
	_faults.add_theme_color_override("font_color", UiKit.DIM if bad.is_empty() else UiKit.WARN)
	page.scheme.ill = _ill(bad)
	if h != null and ElWork.bench(b):
		ElWork.watch(page.session, b, bad, live)
	if _task != null and _proof.text == "":
		_proof.text = ElProof.TASKS[_proved][1]
	_proof.add_theme_color_override("font_color", UiKit.GOOD if _good and _proof.text.begins_with("It does") else UiKit.TEXT)


## Numbers of the parts that a fault names.
func _ill(bad: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	for i in page.parts().size():
		var name: String = "%s %d" % [ElParts.of(page.parts()[i]["k"])["name"], i + 1]
		if Array(bad).any(func(x: String) -> bool: return x.begins_with(name) and not x.substr(name.length(), 1).is_valid_int()):
			out[i] = true
	return out


func _described() -> String:
	if page.noted() != "":
		return page.noted()
	if page.moving < 0 and page.carry != "":
		var e: Dictionary = ElParts.of(page.carry)
		return "%s  %s\n%s\n%s" % [e["name"], ElParts.label(page.carry, page.value_of(page.carry)), e["desc"], "Click the hole for its second leg" if page.from is int else "Click where it goes" if (e["pins"] as Array).size() != 2 else "Click the hole for %s" % e["pins"][0]]
	var h: ElHouse = page.house()
	var live: bool = page.alive()
	var c: Control = page.canvas if page.canvas.visible else page.scheme if page.scheme.visible else page.board
	var i: int = c.part if c.part >= 0 else page.chosen
	if c == page.canvas and page.canvas.hole >= 0 and page.canvas.part < 0:
		var node: int = page.node_of(page.canvas.hole)
		var out: String = "Hole %s" % Bread.name_of(page.canvas.hole)
		if live and node >= 0:
			out += "\n%.2f V against minus" % (h.c.volts(node) - h.c.volts(h.strip[1]))
		if page.from is int:
			var why: String = Bread.wire_problem(page.b()["bread"], page.from, page.canvas.hole, ElWork.STRIP) if page.from != page.canvas.hole else ""
			out += "\nWire from %s%s" % [Bread.name_of(page.from), "" if why == "" else ": " + why.to_lower()]
		return out
	if c == page.canvas and page.canvas.cord >= 0:
		return "A wire. X takes it off."
	if c == page.scheme and (page.scheme.node >= 0 or not page.scheme.pin.is_empty()):
		var node: int = page.scheme.node
		return "%s%s" % ["%s of %s" % [ElParts.pins(page.parts()[page.scheme.pin[0]]["k"])[page.scheme.pin[1]], ElParts.of(page.parts()[page.scheme.pin[0]]["k"])["name"]] if not page.scheme.pin.is_empty() else "A line",
			"\n%.2f V against minus" % (h.c.volts(node) - h.c.volts(h.strip[1])) if live and node >= 0 else ""]
	if i < 0 or i >= page.parts().size():
		return "%d parts, %d wires" % [page.parts().size(), (page.b().get("bread", {}).get("wires", []) as Array).size()] if page.b().has("bread") else ""
	var p: Dictionary = page.parts()[i]
	var e: Dictionary = ElParts.of(p["k"])
	var out: PackedStringArray = ["%s %d  %s" % [e["name"], i + 1, ElParts.label(p["k"], p.get("set", 0))], e["desc"]]
	if p.get("burnt", false):
		out.append("Burnt out")
	elif live and i < h.c.seen.size():
		var s: Dictionary = h.c.seen[i]
		out.append("%s, %s, %s: %d %% of what it stands" % [ElParts.figure(s["v"], "V"), ElParts.figure(s["a"], "A"), ElParts.figure(s["w"], "W"), roundi(h.c.strain(i) * 100.0)])
	return "\n".join(out)
