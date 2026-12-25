class_name ScreenEdit
extends RefCounted
## Arranges the operator screen in the text of a program: every entry is one line of it, and "at" behind its words says
## where it stands on the glass. Works for the lines of PlcText and for the # lines of structured text alike.

const WIDE: int = 12
const HIGH: int = 10
## How large something is at first
const SIZES: Dictionary = {"key": Vector2i(2, 1), "switch": Vector2i(3, 1), "set": Vector2i(6, 1), "show": Vector2i(4, 1), "lamp": Vector2i(3, 1), "alarm": Vector2i(6, 1), "bar": Vector2i(4, 2), "trend": Vector2i(6, 4), "plot": Vector2i(6, 4)}


static func words(at: Rect2i) -> String:
	return " at %d %d %d %d" % [at.position.x, at.position.y, at.size.x, at.size.y]


## Puts the entry of this line there; the rest of the line and its remark stay.
static func put(text: String, line: int, at: Rect2i) -> String:
	var rows: PackedStringArray = text.split("\n")
	var row: String = rows[line - 1]
	var cut: int = RungEdit._comment_at(row)
	var tail: String = "" if cut < 0 else "   " + row.substr(cut)
	var body: String = (row if cut < 0 else row.left(cut)).strip_edges(false, true)
	var quoted: int = body.rfind("\"")
	var old: RegExMatch = RegEx.create_from_string("\\s+at(\\s+\\d+){4}$").search(body, quoted + 1)
	rows[line - 1] = (body if old == null else body.left(old.get_start())) + words(at) + tail
	return "\n".join(rows)


static func held(at: Rect2i) -> Rect2i:
	at.size = at.size.clamp(Vector2i.ONE, Vector2i(WIDE, HIGH))
	at.position = at.position.clamp(Vector2i.ONE, Vector2i(WIDE + 1, HIGH + 1) - at.size)
	return at


## The first room for something of this size among the entries of a page.
static func room(entries: Array, size: Vector2i) -> Rect2i:
	for y in range(1, HIGH + 2 - size.y):
		for x in range(1, WIDE + 2 - size.x):
			var r: Rect2i = Rect2i(Vector2i(x, y), size)
			if not entries.any(func(w: Array) -> bool: return w[3].has("at") and (w[3]["at"] as Rect2i).intersects(r)):
				return r
	return Rect2i(Vector2i.ONE, size)


## Gives a place to everything on this page that has none yet.
static func arrange(text: String, page: int) -> String:
	while true:
		var all: Array = PanelUnit.pages(PlcText.read(text))
		var open: Array = all[page][1].filter(func(w: Array) -> bool: return not w[3].has("at")) if page < all.size() else []
		if open.is_empty():
			return text
		text = put(text, open[0][3]["line"], room(all[page][1], SIZES[open[0][0]]))
	return text


## A new entry behind the last one of the page. Gives the text and "", or the old one and what is wrong.
static func add(text: String, page: int, kind: String, name: String, says: String) -> Array:
	var p: PlcText = PlcText.read(text)
	var all: Array = PanelUnit.pages(p)
	var here: Array = all[page][1] if page < all.size() else []
	var rows: PackedStringArray = text.split("\n")
	var st: bool = StText.is_it(text)
	var after: int = 0
	for w: Array in here:
		after = maxi(after, int(w[3]["line"]))
	if after == 0: # the first of all: behind the names
		for i in rows.size():
			if (rows[i].strip_edges() == "END_VAR") if st else not PlcText._words(rows[i]).is_empty() and PlcText._words(rows[i])[0] in ["in", "out", "bit", "num", "keep", "node", "list", "item"]:
				after = i + 1
	says = says.replace("\"", "").replace("//", "").strip_edges()
	var range_: String = " 0..1000" if kind in ["bar", "set"] else ""
	rows.insert(after, "%s%s %s%s \"%s\"%s" % ["# " if st else "", kind, name, range_, says if says != "" else name.capitalize(), words(room(here, SIZES[kind]))])
	var out: String = "\n".join(rows)
	var bad: Array = PlcText.read(out).faults.filter(func(f: Array) -> bool: return f[0] == after + 1)
	return [out, ""] if bad.is_empty() else [text, bad[0][1]]


## Names a kind of entry can show; for a key, a switch and a set point the name is new.
static func names(p: PlcText, kind: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for n: String in p.tags:
		var t: Dictionary = p.tags[n]
		if n.begins_with("_") or t["k"] in ["node", "own", "item"]:
			continue
		if t["t"] == {"lamp": "b", "plot": "l"}.get(kind, "n") or kind == "show" and t["t"] == "b":
			out.append(n)
	return out
