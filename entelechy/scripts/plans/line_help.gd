class_name LineHelp
extends RefCounted
## What one line of a program does, in words, for whoever puts the caret on it. By its first word, or by its shape.

const PLC: Dictionary = {
	"in": "An input: its name, then slot.channel of a module. \"analog\" gives 0 to 1000, \"count\" counts pulses, nothing behind it is on or off.",
	"out": "An output: its name, then slot.channel. \"signal\" gives 1 to 9 V, \"analog\" 0 to 10 V, nothing behind it switches.",
	"node": "Another device on the data cable, by its address. NAME.X is what it tells or takes, valid(NAME) whether it answers.",
	"bit": "A place for on or off that only this program knows.", "num": "A place for a whole number.", "keep": "Stays when the current goes, with a memory module.",
	"list": "Numbers in a row, counted from 1.", "item": "Gives a kind of thing a name: on a cable every kind goes by a number.",
	"key": "A key on the panel: on for one round each time it is pressed.", "switch": "A switch on the panel: it stays as it was put.", "set": "A number one can change at the panel, between its two ends.",
	"show": "Writes a number on the panel.", "lamp": "A lamp on the panel.", "bar": "A bar on the panel, from its lower to its upper end.", "trend": "A line over the last minutes on the panel.", "plot": "Draws a list on the panel.",
	"page": "What comes below stands on a page of its own.", "alarm": "Comes when what stands behind \"if\" is so, stays until somebody has seen it.",
	"sequence": "Steps one after the other. \"if\" starts it, \"stop if\" holds it, \"reset if\" brings it back to the beginning.", "step": "A step: \"do\" is on during it, \"when\" ends it, \"fail after\" gives up."}
const ROBOT: Dictionary = {
	"arm": "The kind of robot this is written for.", "use": "The tool it has to have at the beginning.", "place": "A place: its name, what stands there (or any), cells ahead, cells to the right. Less than nothing is behind and left.",
	"point": "A point in the air: metres ahead, right and up.", "zone": "The zone marker with this number.", "input": "One of its posts that others switch.", "output": "One of its posts that it switches.", "num": "A number it keeps; others on the data cable can read it.",
	"home": "Goes slowly until it has found where its joints are. Without this it moves nowhere.", "move": "Goes there the quickest way.", "line": "Goes there in a straight line.",
	"pick": "Waits until something lies there, goes there and takes it. \"for 10s else NONE\": goes on at NONE when nothing comes.", "put": "Goes there, waits for room and lets go. \"for 10s else FULL\": goes on at FULL when there is none.", "back": "Brings what it holds back to where it came from.",
	"wait": "Stands until this is so.", "pause": "Stands for so long.", "on": "Switches its post on.", "off": "Switches its post off.", "pulse": "Switches its post on for a moment.", "set": "Works out a number.",
	"repeat": "Does everything up to \"end\" so many times.", "if": "Does what follows, up to \"else\" or \"end\", only when this is so.", "else": "Otherwise this.", "end": "The end of repeat or if.", "go": "Goes on at this name.", "stop": "Stands still until somebody starts it.",
	"claim": "Waits until no other robot is in this zone, then keeps it.", "free": "Lets others into the zone.", "change": "Lays its tool down at the rack and takes another.", "work": "Works at the station.", "look": "Looks what lies there: GOOD says whether it is right.", "fail": "Stops with these words."}
const JOB: Dictionary = {
	"unit": "The machine this is for.", "bar": "What it is cut from: material, diameter, length in mm.", "block": "What it is cut from: material, width, height, thickness in mm.", "wire": "It is printed from wire.",
	"make": "What it has to be in the end: the drawing. It is compared with what came out.", "with": "A pocket or slot the drawing has.", "tol": "So many mm a measure may be off.", "from": "Where it takes from.", "to": "Where it lays good ones.", "bad": "Where bad ones go.",
	"tool": "A tool in its magazine and the number the job calls it by.", "clamp": "Closes the jaws. Nothing is cut before.", "release": "Opens the jaws: the part is done.", "face": "Takes so many mm off its end or top.", "turn": "Down to this diameter, over this length.", "drill": "A hole into the middle: diameter, depth.",
	"cut": "Cuts the part off at this length.", "outline": "Around the part: width, height, depth; \"round\" for a disc.", "pocket": "x, y, width, height, depth.", "slot": "x, y, length, width, depth.", "hole": "x, y, diameter, depth.", "circle": "Holes in a circle: how many, circle, diameter, depth.",
	"teeth": "Cuts gear teeth: how many, module.", "print": "Lays the part down layer by layer, so many hundredths full inside.", "probe": "Feels the piece in the machine.", "check": "Feels the part and sorts it."}
const MACHINE: Dictionary = {
	"unit": "A part of the machine: a drive, a circuit of oil or air, a controller, a robot.", "wire": "Leads a signal from one part to another. STAND.IN1 and STAND.OUT1 are the posts outside.", "motor": "Power and speed of its motor.", "gearbox": "Slower and stronger.", "belt": "Drum, length, from where to where.", "screw": "Pitch and way of a nut that pushes.", "shaft": "Turns what is outside.",
	"pump": "Presses oil from the tank into the line.", "relief": "Lets oil go above this pressure.", "valve": "Two coils say to which side the oil goes.", "cylinder": "Bore, rod and stroke.", "wall": "There it meets something that does not give way.", "press": "What lies under it becomes something else."}
## In the middle of a line of a controller.
const SHAPES: Array = [[" set if ", "Goes on when this is so and stays on."], [" reset if ", "Goes off when this is so and stays off."], [" on ", "A timer: comes on when this has been so for so long."], [" off ", "A timer: stays on for so long after this is over."], [" pulse ", "On for so long, once each time this begins."],
	[" up if ", "Counts up each time this begins."], [" down if ", "Counts down each time this begins."], [" add ", "Lays a number into the first free place of the list."], [" shift ", "Lays a number in front, the rest moves on."], [" drop", "Takes the first one out of the list."], [" clear", "Empties the list."]]


static func say(lang: String, row: String) -> String:
	if lang == "asm":
		return _asm(row)
	var t: String = row.get_slice("//", 0).strip_edges()
	var note: String = row.get_slice("//", 1).strip_edges() if row.contains("//") else ""
	var out: String = _of(lang, t)
	return out if note == "" else note.left(1).to_upper() + note.substr(1) + "." if out == "" else "%s Here: %s." % [out, note]


static func _of(lang: String, t: String) -> String:
	if t == "":
		return ""
	var word: String = t.get_slice(" ", 0)
	match lang:
		"robot":
			return "A place in the program. RECOVER: is where it goes on after a fault." if t.ends_with(":") else ROBOT.get(word, "")
		"job":
			return "Changes to this tool: the spindle stands first." if word.length() < 4 and word.begins_with("T") else JOB.get(word, "")
		"machine":
			if MACHINE.has(word):
				return MACHINE[word]
	if PLC.has(word):
		return PLC[word]
	if t.contains(" = "):
		return "Gives %s a new value%s. This is worked out in every round." % [word, ", only when what stands behind \"if\" is so" if t.contains(" if ") else ": what stands on the right"]
	for x: Array in SHAPES:
		if (t + " ").contains(x[0]):
			return x[1]
	return ""


static func _asm(row: String) -> String:
	var t: String = row.get_slice(";", 0).strip_edges()
	var note: String = row.get_slice(";", 1).strip_edges() if row.contains(";") else ""
	while t.contains(":") and t.get_slice(":", 0).is_valid_ascii_identifier():
		t = t.substr(t.find(":") + 1).strip_edges()
	var word: String = t.get_slice(" ", 0).to_upper()
	var out: String = "%s: %s." % [word, Assembler.MEANS[word]] if Assembler.MEANS.has(word) else "A name for a number or a place in memory." if t.contains("=") else ""
	if word in ["IN", "OUT"] and ControllerBook.PORTS.has(t.substr(word.length()).strip_edges().to_int()):
		out += " Port %s." % ControllerBook.PORTS[t.substr(word.length()).strip_edges().to_int()]
	return out if note == "" else note if out == "" else "%s Here: %s." % [out, note]
