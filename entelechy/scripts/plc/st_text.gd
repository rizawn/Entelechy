class_name StText
extends RefCounted
## Structured text for the modular controller, a small part of what such languages can do elsewhere. It is read into the
## same names, rungs and orders as the lines of PlcText, so inputs, outputs, limits, tests and saving are the same.
##
##   PROGRAM Tank                       the first word tells that it is structured text
##   VAR                                VAR RETAIN: stays when the current is gone, with a memory module
##     LEVEL AT %IW1.1 : INT;           %IX input, %QX output, %IW and %QW analog ones: place and channel of the module
##     PUMP AT %QX2.1 : BOOL;
##     N : INT := 5;   T1 : TON;   C1 : CTU;   STOCK : ARRAY [1..8] OF INT;
##   END_VAR
##   # switch AUTO "Runs by itself"     lines with # are those of the panel and the cable, as in PlcText: key, switch,
##                                      set, show, lamp, bar, trend, plot, page, node, alarm
##   PUMP := AUTO AND LEVEL < 800;                               + - * / MOD  < <= > >= = <>  AND OR NOT  MIN MAX ABS
##   IF A THEN ... ELSIF B THEN ... ELSE ... END_IF;             RISE(X) FALL(X): once, when it changes
##   CASE N OF 1: ...; 2, 3: ...; ELSE ... END_CASE;
##   FOR I := 1 TO 8 BY 1 DO ... END_FOR;                        between fixed numbers, at most 256 rounds
##   T1(IN := A, PT := T#5s);  T1.Q  T1.ET                       TON TOF TP, outside of IF and FOR
##   C1(CU := A, R := B, PV := 10);  C1.Q  C1.CV                 CTU CTD
##   END_PROGRAM
## Left out: WHILE, REPEAT, EXIT, XOR, REAL, STRING, own functions and types. Numbers are whole.

const ROUNDS: int = 256
const RUNGS: int = 1500
const WORDS: PackedStringArray = ["PROGRAM", "END_PROGRAM", "VAR", "RETAIN", "END_VAR", "AT", "BOOL", "INT", "DINT", "TON", "TOF", "TP", "CTU", "CTD", "ARRAY", "OF", "IF", "THEN", "ELSIF", "ELSE", "END_IF", "CASE", "END_CASE", "FOR", "TO", "BY", "DO", "END_FOR", "AND", "OR", "NOT", "MOD"]
const TURNS: Dictionary = {"AND": "&", "OR": "|", "NOT": "!", "=": "==", "<>": "!=", "MOD": "mod", "MIN": "min", "MAX": "max", "ABS": "abs", "RISE": "rise", "FALL": "fall"}
const BLOCKS: Dictionary = {"TON": "on", "TOF": "off", "TP": "pulse", "CTU": "up", "CTD": "down"}
const PLACES: Dictionary = {"I": "in", "Q": "out"}

var p: PlcText = null

var _w: Array = [] # [[word, line], ...]
var _at: int = 0
var _blocks: Dictionary = {} # timers and counters -> their word in PlcText
var _temps: Dictionary = {} # place in the text -> name of what an IF decided there
var _alarms: Dictionary = {} # line -> its words
var _loops: int = 0
static var _lexer: RegEx = null


static func is_it(text: String) -> bool:
	for row: String in text.split("\n"):
		var words: String = row.strip_edges()
		if words != "" and not words.begins_with("//"):
			return words == "PROGRAM" or words.begins_with("PROGRAM ")
	return false


func _init(into: PlcText) -> void:
	p = into


func read(text: String) -> void:
	_cut(text)
	_at = 1
	if not _word() in ["VAR", ";"] and p.good():
		_at += 1
	_is(";")
	while _is("VAR"):
		_names()
	while p.good() and _more() and not _is("END_PROGRAM"):
		_statement("")
	if p.good() and _more():
		_bad("nothing is expected after END_PROGRAM")
	p._end_of_sequences()


## Words with their lines. Lines with # go straight to PlcText: names at once, alarms in their turn.
func _cut(text: String) -> void:
	if _lexer == null:
		_lexer = RegEx.create_from_string("\\(\\*[\\s\\S]*?\\*\\)|//.*|\\n|#.*|T#[0-9.]+(?:ms|s|m)|%[IQ][XW]\\d+\\.\\d+|[A-Za-z_][A-Za-z0-9_]*(?:\\.[A-Za-z0-9_]+)?|\\d+(?:\\.\\d+)?%?|\\.\\.|:=|<=|>=|<>|\\S")
	var line: int = 1
	for m: RegExMatch in _lexer.search_all(text):
		var w: String = m.get_string()
		if w == "\n":
			line += 1
		elif w.begins_with("(*"):
			line += w.count("\n")
		elif w.begins_with("//"):
			pass
		elif w.begins_with("#"):
			_line(line, PlcText._words(w.substr(1)))
			if not p._w.is_empty() and not p._declares():
				if p._w[0] == "alarm":
					p._foresee()
					_alarms[line] = p._w
					_w.append(["#", line])
				else:
					p._bad("with # go key, switch, set, show, lamp, bar, trend, plot, page, node, alarm")
		else:
			_w.append([w, line])


# ---------------------------------------------------------------- words

func _more() -> bool:
	return _at < _w.size()


func _word() -> String:
	return _w[_at][0] if _more() else ""


func _is(word: String) -> bool:
	if _word() == word:
		_at += 1
		return true
	return false


func _need(word: String) -> bool:
	if not _is(word):
		_bad("%s is missing" % word)
		return false
	return true


func _bad(why: String) -> void:
	p._line = _w[mini(_at, _w.size() - 1)][1] if not _w.is_empty() else 1
	p._bad(why)


func _line(line: int, words: Array) -> void:
	p._line = line
	p._w = words
	p._at = 0


## A line of PlcText made out of a statement, worked where it stands.
func _rung(line: int, words: Array) -> void:
	_line(line, words)
	p._written.clear() # one statement after the other: the last one counts
	var had: int = p.faults.size()
	p._rung()
	if p.faults.size() == had and p._at < p._w.size():
		p._bad("nothing is expected after %s" % p._w[p._at - 1])
	if p.rungs.size() > RUNGS:
		p._bad("this is more work than the processor does in a round")


## Words up to one of these, as PlcText writes them.
func _until(stops: Array) -> Array:
	var out: Array = []
	var deep: int = 0
	while _more() and (deep > 0 or not _word() in stops):
		var w: String = _word()
		if w in [";", ":=", "THEN", "DO"] or WORDS.has(w) and not TURNS.has(w):
			break
		deep += int(w in ["(", "["]) - int(w in [")", "]"])
		if deep < 0:
			break
		_at += 1
		var name: String = w.get_slice(".", 0)
		if TURNS.has(w):
			w = TURNS[w]
		elif w.begins_with("T#"):
			w = w.substr(2) + ("in" if w.ends_with("m") else "")
		elif w.contains(".") and _blocks.has(name):
			var timer: bool = _blocks[name] in ["on", "off", "pulse"]
			var end: String = {"Q": "", "ET": ".time" if timer else "?", "CV": "?" if timer else ".n"}.get(w.get_slice(".", 1), "?")
			if end == "?":
				_at -= 1
				_bad("%s has .Q and .%s" % [name, "ET" if timer else "CV"])
				return out
			w = name + end
		out.append(w)
	if out.is_empty():
		_bad("something is missing here")
	return out


# ---------------------------------------------------------------- VAR ... END_VAR

func _names() -> void:
	var keep: bool = _is("RETAIN")
	while p.good() and _more() and not _is("END_VAR"):
		var line: int = _w[_at][1]
		var name: String = _word()
		_at += 1
		var place: String = ""
		if _is("AT"):
			place = _word()
			_at += 1
		if not _need(":"):
			return
		var type: String = _word()
		_at += 1
		var row: Array = []
		if BLOCKS.has(type):
			_line(line, [name, BLOCKS[type]])
			p._foresee()
			_blocks[name] = BLOCKS[type]
		elif type == "ARRAY":
			var n: String = _w[_at + 3][0] if _at + 3 < _w.size() else ""
			if not (_is("[") and _is("1") and _is("..")) or not n.is_valid_int():
				_bad("write it like: %s : ARRAY [1..8] OF INT;" % name)
				return
			_at += 1
			if not (_need("]") and _need("OF") and _need("INT")):
				return
			row = (["keep"] if keep else []) + ["list", name, n]
		elif not type in ["BOOL", "INT", "DINT"]:
			_at -= 1
			_bad("a name is BOOL, INT, TON, TOF, TP, CTU, CTD or ARRAY [1..n] OF INT")
			return
		elif place != "":
			if not place.begins_with("%") or place.length() < 5 or (place[2] == "X") != (type == "BOOL"):
				_bad("write it like: %s AT %%IX1.1 : BOOL; or AT %%IW1.1 : INT;" % name)
				return
			row = [PLACES[place[1]], name, place.substr(3)] + (["analog"] if place[2] == "W" else [])
		else:
			row = (["keep"] if keep else []) + ["bit" if type == "BOOL" else "num", name]
		if _is(":="):
			var v: String = _word()
			_at += 1
			if v == "-":
				v += _word()
				_at += 1
			row += ["="] + (["-", v.substr(1)] if v.begins_with("-") else [{"TRUE": "1", "FALSE": "0"}.get(v, v)])
		if not _need(";"):
			return
		if not row.is_empty():
			_line(line, row)
			p._declares()


# ---------------------------------------------------------------- statements

## while_: what an IF around it decided, "" outside.
func _statement(while_: String) -> void:
	var line: int = _w[_at][1]
	var name: String = _word()
	if name == ";":
		_at += 1
		return
	if name == "#":
		_at += 1
		if while_ != "" or _loops > 0:
			_at -= 1
			_bad("an alarm stands outside of IF and FOR")
			return
		_rung(line, _alarms[line])
		return
	if name in ["IF", "CASE", "FOR"]:
		_at += 1
		{"IF": _if, "CASE": _case, "FOR": _for}[name].call(while_, line)
		return
	if WORDS.has(name) or not name.get_slice(".", 0).is_valid_ascii_identifier():
		_bad("%s is not expected here" % name)
		return
	if name in ["WHILE", "REPEAT", "EXIT"]:
		_bad("%s is not known here: the controller goes round by itself" % name)
		return
	_at += 1
	if _is("("):
		_call(name, while_, line)
		return
	var row: Array = [name]
	if _is("["):
		row += ["["] + _until(["]"]) + ["]"]
		_need("]")
	if not _need(":="):
		return
	row += ["="] + _until([])
	if not p.good() or not _need(";"):
		return
	_rung(line, row + (["if", while_] if while_ != "" else []))


func _body(while_: String, stops: Array) -> void:
	while p.good() and not _word() in stops:
		if not _more():
			_bad("%s is missing" % stops[-1])
			return
		_statement(while_)


## A name of its own for what is decided at this place of the text; the same one in every round of a loop.
func _temp(what: String) -> String:
	if not _temps.has(_at):
		_temps[_at] = "_%s%d" % [what, _temps.size() + 1]
		p._line = _w[mini(_at, _w.size() - 1)][1]
		p._tag(_temps[_at], "var", "n" if what == "CASE" else "b", {"keep": false, "init": 0})
	return _temps[_at]


func _if(while_: String, line: int) -> void:
	var before: Array = [] if while_ == "" else ["&", while_]
	while true:
		var it: String = _temp("IF")
		var cond: Array = _until(["THEN"])
		if not p.good() or not _need("THEN"):
			return
		_rung(line, [it, "=", "("] + cond + [")"] + before)
		_body(it, ["ELSIF", "ELSE", "END_IF"])
		before += ["&", "!", it]
		line = _w[mini(_at, _w.size() - 1)][1]
		if not _is("ELSIF"):
			break
	if _is("ELSE"):
		var it: String = _temp("IF")
		_rung(line, [it, "="] + before.slice(1))
		_body(it, ["END_IF"])
	if p.good() and _need("END_IF"):
		_need(";")


func _case(while_: String, line: int) -> void:
	var what: String = _temp("CASE")
	var of: Array = _until(["OF"])
	if not p.good() or not _need("OF"):
		return
	_rung(line, [what, "="] + of)
	var before: Array = [] if while_ == "" else ["&", while_]
	while p.good() and not _word() in ["ELSE", "END_CASE"]:
		line = _w[mini(_at, _w.size() - 1)][1]
		var it: String = _temp("IF")
		var any: Array = []
		while true:
			var minus: Array = ["-"] if _is("-") else []
			if not _word().is_valid_int():
				_bad("a case is a number, like 1: or 2, 3:")
				return
			any += (["|"] if not any.is_empty() else []) + [what, "=="] + minus + [_word()]
			_at += 1
			if not _is(","):
				break
		if not _need(":"):
			return
		_rung(line, [it, "=", "("] + any + [")"] + before)
		while p.good() and _more() and not _word() in ["ELSE", "END_CASE"] and not _word().is_valid_int() and _word() != "-":
			_statement(it)
		before += ["&", "!", it]
	if _is("ELSE"):
		var it: String = _temp("IF")
		_rung(line, [it, "="] + (before.slice(1) if not before.is_empty() else ["TRUE"]))
		_body(it, ["END_CASE"])
	if p.good() and _need("END_CASE"):
		_need(";")


func _for(while_: String, line: int) -> void:
	var name: String = _word()
	_at += 1
	var ends: Array = [0, 0, 1]
	for k in 3:
		if k == 2 and _word() != "BY":
			break
		if not _need([":=", "TO", "BY"][k]):
			return
		var sign_: int = -1 if _is("-") else 1
		if not _word().is_valid_int():
			_bad("a loop goes from one fixed number to another")
			return
		ends[k] = _word().to_int() * sign_
		_at += 1
	if not _need("DO"):
		return
	if ends[2] == 0 or absi((ends[1] - ends[0]) / ends[2]) >= ROUNDS:
		_bad("a loop has at most %d rounds" % ROUNDS)
		return
	var from: int = _at
	_loops += 1
	var x: int = ends[0]
	var ran: bool = false
	while p.good() and (x <= ends[1] if ends[2] > 0 else x >= ends[1]):
		_at = from
		_rung(line, [name, "="] + (["-", str(-x)] if x < 0 else [str(x)]) + (["if", while_] if while_ != "" else []))
		_body(while_, ["END_FOR"])
		x += ends[2]
		ran = true
	_loops -= 1
	if not ran and p.good():
		_bad("this loop has no round")
	if p.good() and _need("END_FOR"):
		_need(";")


## T1(IN := A, PT := T#5s);
func _call(name: String, while_: String, line: int) -> void:
	if not _blocks.has(name):
		_bad("%s is no timer and no counter" % name)
		return
	if while_ != "" or _loops > 0:
		_bad("a timer or counter is called outside of IF and FOR: put the condition at %s" % ("IN" if _blocks[name] in ["on", "off", "pulse"] else "CU"))
		return
	var given: Dictionary = {}
	while p.good() and not _is(")"):
		var pin: String = _word()
		_at += 1
		if not _need(":="):
			return
		given[pin] = _until([",", ")"])
		_is(",")
	var kind: String = _blocks[name]
	var pins: Array = ["IN", "PT"] if kind in ["on", "off", "pulse"] else ["CU" if kind == "up" else "CD", "PV", "R" if kind == "up" else "LD"]
	for pin: String in given:
		if not pins.has(pin):
			_bad("%s has %s" % [name, ", ".join(pins)])
	if not given.has(pins[0]) or not given.has(pins[1]):
		_bad("%s needs %s and %s" % [name, pins[0], pins[1]])
	if not p.good() or not _need(";"):
		return
	if pins[1] == "PT":
		_rung(line, [name, kind] + given["PT"] + ["if"] + given["IN"])
	else:
		_rung(line, [name, kind, "if"] + given[pins[0]] + ["to"] + given["PV"] + (["reset", "if"] + given[pins[2]] if given.has(pins[2]) else []))
