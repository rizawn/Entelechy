extends RefCounted
## The Era IV part of tests/gitbook.gd: pages of components, chips and instruments, and the references of the
## computer. Truth tables come from the gates that run in the game, clocks from the machine that runs the bytes.

const LOGIC: Script = preload("res://tests/test_era4_logic.gd")
const FOLDERS: Dictionary = {"components": "Electronic components", "chips": "Integrated circuits", "electronics": "Electronics and computers"}
const SCREENS: PackedStringArray = ["screen_tube", "keyboard", "computer_case", "computer_supply", "motherboard", "ram_chip", "rom_chip", "processor_chip", "sensor_cable", "data_cable", "circuit_mask"]
## How each kind behaves, by ElParts "as".
const ACTS: Dictionary = {
	"r": "Volts across it are amperes times ohms. Everything it takes becomes heat.", "pot": "Two resistors in a row that share its track; the wiper stands between them.",
	"ntc": "Its resistance falls as the board gets warm.", "ldr": "Its resistance falls with the light at the place where the board stands.",
	"c": "Keeps charge: its volts change only as fast as a current fills or empties it. A steady voltage finds no way through.", "l": "Keeps its current: the volts across it are how fast that current changes. Switched off it kicks back.",
	"trafo": "Only a changing current gets across. Direct current makes it hot and brings nothing.", "d": "Current from A to K above its threshold, almost none back. The curve is exponential, as in a real one.",
	"led": "A diode that turns the current through it into light. Its volts hardly change, so a resistor has to set the current.", "pd": "A diode whose current backwards follows the light.",
	"npn": "The current into B sets the current from C to E. Fully open it keeps about 0.1 V.", "pnp": "The current out of B sets the current from E to C.",
	"nmos": "The volts at G against S set how well it conducts from D to S. Backwards it is a diode.", "pmos": "Opens when G is below S. Backwards it is a diode.",
	"reg": "Holds its output against GND. What is too much becomes heat: amperes times the volts between IN and OUT.", "amp": "Its output moves until both inputs are the same, as far as its supply lets it. Without a resistor back to IN- it only knows full up and full down.",
	"dip": "Four contacts.", "relay": "A coil that moves a contact. The contact knows nothing of the coil's circuit.", "leds": "Diodes with resistors built in, all against GND.",
	"sink": "Transistors that pull their outputs down, with a diode each towards V+.", "bridge": "Four transistors around the motor.", "module": "A transistor, a diode and a relay in one.",
}
const PURE: Array = ["BUF", "NOT", "AND", "OR", "NAND", "NOR", "XOR", "XNOR", "MUX", "TRI", "ONE", "ZERO"]


static func folder(id: String) -> String:
	if ElChips.INFO.has(id):
		return "chips"
	if ElParts.PARTS.has(id) or id in ["jumper_wire"]:
		return "components"
	if id in EraFourItems.INSTRUMENTS or id in SCREENS or BuildingDB.INFO.has(id) and BuildingDB.group(id) == "Electronics":
		return "electronics"
	return ""


static func _figure(v: float, unit: String) -> String:
	return ElParts.figure(v, unit)


## Pins, behaviour, limits, examples and what kills it.
static func page(t: PackedStringArray, id: String) -> void:
	if ElParts.has(id) and (ElParts.PARTS.has(id) or ElChips.INFO.has(id)):
		_component(t, id)
	elif id in EraFourItems.INSTRUMENTS:
		t.append_array(["", "## Use", "", "Set it up at an electronics workbench. It then stays there and shows itself beside the board; what it reads are the volts and amperes of the running circuit."])
	if BuildingDB.INFO.has(id):
		_station(t, id)


static func _component(t: PackedStringArray, id: String) -> void:
	var e: Dictionary = ElParts.of(id)
	var pins: PackedStringArray = []
	for k in (e["pins"] as Array).size():
		pins.append("%d %s" % [k + 1, e["pins"][k]])
	t.append_array(["", "## Component", "", "| | |", "|---|---|", "| Symbol in the drawing | %s |" % e["sign"], "| Pins | %s |" % ", ".join(pins)])
	if e["as"] == "chip":
		t.append("| Supply | %d to %d V between VCC and GND |" % [int(Chips.LEAST), int(Chips.MOST)])
	else:
		t.append("| Behaviour | %s |" % ACTS.get(e["as"], ""))
	if e.has("sets"):
		var all: PackedStringArray = []
		for i in (e["sets"] as Array).size():
			all.append(ElParts.label(id, i))
		t.append("| Can be chosen | %s |" % ", ".join(all))
	for row: Array in [["w", "Stands for good", "W"], ["a", "Current, at most", "A"], ["v", "Voltage, at most", "V"]]:
		if e.has(row[0]) and not (e["as"] == "chip" and row[0] != "a"):
			t.append("| %s | %s |" % [row[1], _figure(float(e[row[0]]), row[2])])
	if e.has("scatter"):
		t.append("| Spread | a real one is up to %d %% off what is printed on it |" % roundi(100.0 * float(e["scatter"])))
	if e.get("polar", false):
		t.append("| Way round | matters |")
	if e["as"] == "chip" and Chips.has(e["chip"]):
		_chip(t, e["chip"], e["pins"])
	t.append_array(["", "### What ends it", ""])
	var ends: PackedStringArray = []
	if e["as"] == "chip":
		ends.append_array(["More than %d V, or its supply the wrong way round" % int(Chips.MOST), "An output that is held down by force: two outputs on one line that want different things"])
	else:
		if e.has("w"):
			ends.append("More heat than %s for a few seconds" % _figure(float(e["w"]), "W"))
		if e.has("a"):
			ends.append("More than %s" % _figure(float(e["a"]), "A"))
		if e.has("v"):
			ends.append("More than %s" % _figure(float(e["v"]), "V"))
		if e["as"] == "c" and e.get("polar", false):
			ends.append("Plus and minus exchanged")
	for x: String in ends:
		t.append("- " + x)
	t.append("- A dead one stays on the board, black, until it is taken off. The bench says which it is." if not ends.is_empty() else "- Nothing on a board of this era.")
	var shown: PackedStringArray = []
	for x: String in ElExamples.ALL:
		if (ElExamples.lay(x)["parts"] as Array).any(func(p: Dictionary) -> bool: return p["k"] == id):
			shown.append("%s: %s" % [ElExamples.ALL[x]["name"], ElExamples.ALL[x]["text"]])
	t.append_array(["", "### Example circuits in the library of the bench", ""])
	for x: String in shown.slice(0, 4):
		t.append("- " + x)
	if shown.is_empty():
		t.append("- None. The description above tells how it is wired.")


static func _chip(t: PackedStringArray, kind: String, pins: Array) -> void:
	if not Chips.CHIPS.has(kind):
		t.append_array(["", "Inside: %d gates." % (Chips.spec(kind)["gates"] as Array).size()])
		return
	t.append_array(["", "### Inside", "", "The game runs these gates, nothing else:", "", "```"])
	var line: String = ""
	for g: String in String(Chips.CHIPS[kind]["logic"]).split(" ", false):
		for part: String in g.replace("\t", "").split("\n", false):
			if line.length() + part.length() > 96:
				t.append(line)
				line = ""
			line += ("" if line == "" else "  ") + part
	t.append_array([line, "```"])
	_truth(t, kind)


## Runs through every setting of the inputs of a chip without a memory. Of four gates alike the first is enough.
static func _truth(t: PackedStringArray, kind: String) -> void:
	var logic: String = Chips.CHIPS[kind]["logic"]
	var own: RegEx = RegEx.create_from_string("=([A-Z]+)\\(")
	for m: RegExMatch in own.search_all(logic):
		if not m.get_string(1) in PURE:
			return
	var s: Dictionary = Chips.spec(kind)
	var ins: Array = (s["in"] as Array).map(func(x: Array) -> String: return x[0])
	var outs: Array = (s["out"] as Array).map(func(x: Array) -> String: return x[0])
	if outs.has("1Y"): # gates alike
		ins = ins.filter(func(n: String) -> bool: return n.begins_with("1") or not n.left(1).is_valid_int())
		outs = ["1Y"]
	if ins.is_empty() or ins.size() > 4 or outs.is_empty() or Chips.CHIPS[kind].has("clock"):
		return
	var chip: RefCounted = LOGIC.Lone.new(kind)
	t.append_array(["", "### Truth table", "", "| %s | %s |" % [" | ".join(ins), " | ".join(outs)], "|" + "---|".repeat(ins.size() + outs.size())])
	for x in 1 << ins.size():
		var to: Dictionary = {}
		for i in ins.size():
			to[ins[i]] = x >> (ins.size() - 1 - i) & 1
		chip.put(to)
		t.append("| %s | %s |" % [" | ".join(to.values().map(str)), " | ".join(outs.map(func(n: String) -> String: return ["0", "1", "open", "?"][clampi(int(chip.out.get(n, 3)), 0, 3)]))])


static func _station(t: PackedStringArray, id: String) -> void:
	var info: Dictionary = BuildingDB.INFO[id]
	if info.has("reads"):
		var what: String = info["reads"]
		t.append_array(["", "### Signal", "", "- 1 V at S means nothing, 9 V the end of the scale, 0 V a sensor without current or with a cut cable.",
			"- Scale: %s." % _scale(what), "- Stands against %s." % ElSensors.BEHIND.get(what, "what it measures"), "- Needs 8 V or more at + and -. A housing or a controller gives 10 V."])
	if info.has("own"):
		var own: Dictionary = ControllerBook.OWN[info["own"]]
		t.append_array(["", "### Posts and pins", "", "- Posts: %s." % ControllerBook.wiring(info["own"]), "- Leaves the works with the program \"%s\": %s" % [ProgramBook.ALL[own["program"]]["name"], ProgramBook.ALL[own["program"]]["about"]]])


static func _scale(what: String) -> String:
	return "%s, 0 to %s" % [ElSensors.SCALES[what][0], " or ".join((ElSensors.SCALES[what][1] as Array).map(func(end: float) -> String: return ElSensors.show(what, end)))]


# ---------------------------------------------------------------- the computer

const HOW: Dictionary = {"#": "number", "a": "address", "x": "address,X", "b": "B", "p": "port"}
const FLAGS: Dictionary = {"ZN": ["LDA", "LDB", "LDX", "TAB", "TBA", "TAX", "TXA", "INX", "DEX", "INC", "DEC", "PUL", "PLX", "AND", "OR", "XOR", "NOT", "IN"], "ZNC": ["ADD", "ADC", "SUB", "SBC", "CMP", "CPX", "SHL", "SHR", "ROL", "ROR"]}


## One instruction on a machine of its own: the clocks it takes, counted.
static func _clocks(code: PackedByteArray) -> int:
	var cpu: Processor = Processor.new(2048, 2048)
	cpu.burn(code)
	cpu.reset()
	return int(cpu.step())


static func _touches(before: int, code: PackedByteArray) -> String:
	# flags are looked at by running the instruction with every flag down and with every flag up
	var out: String = ""
	for k in 3:
		var moved: bool = false
		for up in [0, 7]:
			for a in [0, 1, 128, 255]:
				var cpu: Processor = Processor.new(2048, 2048)
				cpu.burn(code)
				cpu.reset()
				cpu.m[Processor.HEAD.find("a")] = a
				cpu.m[Processor.HEAD.find("flags")] = up
				cpu.step()
				moved = moved or (int(cpu.of("flags")) ^ up) >> k & 1 == 1
		out += "ZNC"[k] if moved else "-"
	return out


static func instructions() -> PackedStringArray:
	var t: PackedStringArray = ["# Instruction set of the Entelechy E8", "", "Written by `entelechy/tests/gitbook.gd` from the assembler, clocks counted and flags looked at on the machine itself. Do not edit by hand.", "",
		"One clock for every byte fetched, one for every byte of memory touched, one to do it. Flags: Z the result is 0, N its bit 7, C carry; after SUB, SBC, CMP and CPX, C means that the first was less.", "",
		"| Instruction | Code | Bytes | Clocks | Flags | What it does |", "|---|---|---|---|---|---|"]
	var count: int = 0
	for word: String in Assembler.PLAIN:
		t.append("| `%s` | %02X | 1 | %d | %s | %s |" % [word, Assembler.PLAIN[word], _clocks([Assembler.PLAIN[word]]), _touches(0, [Assembler.PLAIN[word]]), Assembler.MEANS[word]])
		count += 1
	for word: String in Assembler.WITH:
		for how: String in Assembler.WITH[word]:
			var code: PackedByteArray = [Assembler.WITH[word][how]]
			code.append_array({"#": [5], "p": [3], "b": []}.get(how, [0x10, 0x08]))
			t.append("| `%s %s` | %02X | %d | %d | %s | %s |" % [word, "#" + HOW[how] if how == "#" else HOW[how], code[0], code.size(), _clocks(code), _touches(0, code), Assembler.MEANS[word]])
			count += 1
	t.append_array(["", "%d instructions with all their ways to address. Any other byte stops the machine with \"%s\"." % [count, Processor.STOPS[2].trim_prefix("Stopped: ")], "", "An address is stored with its low byte first. `address,X` adds the index to it.", "",
		"## Ports", "", "| Port | Microcontroller |", "|---|---|"])
	for p: int in ControllerBook.PORTS:
		t.append("| %d | %s |" % [p, ControllerBook.PORTS[p]])
	t.append_array(["", "In a computer port 15 is the screen and the keyboard, 12 and 13 the data cable, 14 the timer; the others hold what was written to them.", "", "## Why it stands still", ""])
	for x: String in Processor.STOPS.slice(1):
		t.append("- " + x)
	return t


static func catalogues(write: Callable, table: Callable, new: Array, ref: Callable, stage: Callable) -> void:
	var row: Callable = func(id: String) -> String:
		var e: Dictionary = ElParts.of(id)
		var ends: PackedStringArray = []
		for k: String in ["w", "a", "v"]:
			if e.has(k):
				ends.append(_figure(float(e[k]), k.to_upper()))
		return "| %s | %d | %s | %s | %s |" % [ref.call(id), stage.call(id), " ".join(e["pins"]), e["desc"], ", ".join(ends) if not ends.is_empty() else "-"]
	for era: String in ["IV", "V"]:
		table.call("ERA_%s_COMPONENT_CATALOG.md" % era, "Era %s: electronic components and chips" % era, "| Name | Id | Stage | Pins | What for | Limits |",
			new.filter(func(id: String) -> bool: return (ElParts.PARTS.has(id) or ElChips.INFO.has(id) or EraFiveItems.PARTS.has(id)) and EraFive.owns(id) == (era == "V")), row)
	table.call("ERA_IV_TOOL_CATALOG.md", "Era IV: tools and instruments", "| Name | Id | Stage | What for |", new.filter(func(id: String) -> bool: return EraFourItems.ITEMS.get(id, {}).get("group", "") == "tool"), func(id: String) -> String:
		return "| %s | %d | %s |" % [ref.call(id), stage.call(id), EraFourItems.ITEMS[id]["desc"]])
	write.call("INSTRUCTION_SET_REFERENCE.md", instructions())
