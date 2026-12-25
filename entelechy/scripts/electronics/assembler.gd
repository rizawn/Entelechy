class_name Assembler
extends RefCounted
## Turns text into the bytes an E8 runs (core/include/genesis/computer.h), and back.
##
##   ; a comment
##   LIMIT = 200            a name for a number
##   start:  LDA #LIMIT     a number: 200, 0xC8, 0b11001000, 'A', <name (low byte), >name (high byte)
##           ADD count      an address; with ",X" the index is added to it
##           ADD B          a register
##           OUT 3          a port, 0 to 15
##           JNZ start
##           .org 0x100  .byte 1, 2, "text"  .word table  .space 16
##   count = 0x800          the first place in data memory
##
## Nothing here runs anything: the result is a list of numbers.

const PLAIN: Dictionary = {"NOP": 0x00, "HLT": 0x01, "EI": 0x02, "DI": 0x03, "RTI": 0x04, "RET": 0x05, "WAI": 0x06,
	"TAB": 0x20, "TBA": 0x21, "TAX": 0x22, "TXA": 0x23, "INX": 0x24, "DEX": 0x25, "INC": 0x26, "DEC": 0x27, "PSH": 0x28, "PUL": 0x29, "PSX": 0x2A, "PLX": 0x2B,
	"NOT": 0x50, "SHL": 0x51, "SHR": 0x52, "ROL": 0x53, "ROR": 0x54}
## What each instruction allows: "#" number, "a" address, "x" address and index, "b" register B, "p" port.
const WITH: Dictionary = {
	"LDA": {"#": 0x10, "a": 0x11, "x": 0x12}, "LDB": {"#": 0x13, "a": 0x14}, "LDX": {"#": 0x15, "a": 0x16},
	"STA": {"a": 0x18, "x": 0x19}, "STB": {"a": 0x1A}, "STX": {"a": 0x1B},
	"ADD": {"#": 0x30, "a": 0x31, "b": 0x32, "x": 0x33}, "ADC": {"#": 0x34, "a": 0x35, "b": 0x36, "x": 0x37},
	"SUB": {"#": 0x38, "a": 0x39, "b": 0x3A, "x": 0x3B}, "SBC": {"#": 0x3C, "a": 0x3D, "b": 0x3E, "x": 0x3F},
	"AND": {"#": 0x40, "a": 0x41, "b": 0x42, "x": 0x43}, "OR": {"#": 0x44, "a": 0x45, "b": 0x46, "x": 0x47},
	"XOR": {"#": 0x48, "a": 0x49, "b": 0x4A, "x": 0x4B}, "CMP": {"#": 0x4C, "a": 0x4D, "b": 0x4E, "x": 0x4F}, "CPX": {"#": 0x55},
	"JMP": {"a": 0x60}, "JZ": {"a": 0x61}, "JNZ": {"a": 0x62}, "JC": {"a": 0x63}, "JNC": {"a": 0x64}, "JN": {"a": 0x65}, "JNN": {"a": 0x66}, "JSR": {"a": 0x67},
	"IN": {"p": 0x70}, "OUT": {"p": 0x71}}
const MEANS: Dictionary = {
	"NOP": "does nothing", "HLT": "stops the machine", "EI": "allows interrupts", "DI": "forbids interrupts", "RTI": "goes back from an interrupt", "RET": "goes back from JSR", "WAI": "sleeps until an interrupt",
	"TAB": "B = A", "TBA": "A = B", "TAX": "X = A", "TXA": "A = X", "INX": "X = X + 1", "DEX": "X = X - 1", "INC": "A = A + 1", "DEC": "A = A - 1", "PSH": "puts A on the stack", "PUL": "takes A off the stack", "PSX": "puts X on the stack", "PLX": "takes X off the stack",
	"NOT": "turns every bit of A round", "SHL": "moves A one bit up, the top bit goes to C", "SHR": "moves A one bit down, the lowest bit goes to C", "ROL": "moves A up through C", "ROR": "moves A down through C",
	"LDA": "A = value", "LDB": "B = value", "LDX": "X = value", "STA": "memory = A", "STB": "memory = B", "STX": "memory = X",
	"ADD": "A = A + value", "ADC": "A = A + value + C", "SUB": "A = A - value, C when it went below 0", "SBC": "A = A - value - C", "AND": "A = A and value", "OR": "A = A or value", "XOR": "A = A xor value", "CMP": "compares A: Z when equal, C when A is less", "CPX": "compares X",
	"JMP": "goes on at the address", "JZ": "goes there when Z is set", "JNZ": "goes there when Z is not set", "JC": "goes there when C is set (after CMP: A was less)", "JNC": "goes there when C is not set", "JN": "goes there when bit 7 was set", "JNN": "goes there when bit 7 was not set", "JSR": "calls a part of the program that ends with RET",
	"IN": "A = what stands at the port", "OUT": "port = A"}
const ROOM: int = 2048
const TEXT_MAX: int = 32768 # characters of one program


## {bytes, errors: [[line from 1, why]], line_of: {address: line}, names}
static func build(text: String, room: int = ROOM) -> Dictionary:
	var out: Dictionary = {"bytes": PackedByteArray(), "errors": [], "line_of": {}, "names": {}}
	if text.length() > TEXT_MAX:
		out["errors"].append([1, "The text is longer than %d characters" % TEXT_MAX])
		return out
	var rows: Array = [] # [line, address, what, rest]
	var at: int = 0
	var lines: PackedStringArray = text.replace("\r", "").split("\n")
	for i in lines.size():
		var s: String = _bare(lines[i]).strip_edges()
		while s.contains(":") and s.get_slice(":", 0).strip_edges().is_valid_ascii_identifier():
			_name(out, i + 1, s.get_slice(":", 0).strip_edges(), at)
			s = s.substr(s.find(":") + 1).strip_edges()
		if s == "":
			continue
		var eq: int = s.find("=")
		if eq > 0 and s.left(eq).strip_edges().is_valid_ascii_identifier():
			var v: Variant = _value(s.substr(eq + 1), out["names"])
			if v is String:
				_fault(out, i + 1, v)
			else:
				_name(out, i + 1, s.left(eq).strip_edges(), v)
			continue
		var word: String = s.get_slice(" ", 0).get_slice("\t", 0)
		var rest: String = s.substr(word.length()).strip_edges()
		word = word.to_upper()
		if word == ".ORG":
			var to: Variant = _value(rest, out["names"])
			if to is String or int(to) < at:
				_fault(out, i + 1, to if to is String else ".org cannot go back from %03X to %03X" % [at, to])
			else:
				at = to
			continue
		rows.append([i + 1, at, word, rest])
		at += _size(out, i + 1, word, rest)
		if at > room:
			_fault(out, i + 1, "The program is longer than the %d bytes of program memory" % room)
			return out
	var bytes: PackedByteArray = []
	bytes.resize(at)
	bytes.fill(0)
	for r: Array in rows:
		var made: PackedByteArray = _bytes(out, r[0], r[2], r[3])
		if not String(r[2]).begins_with("."):
			out["line_of"][r[1]] = r[0]
		for k in made.size():
			if r[1] + k < at:
				bytes[r[1] + k] = made[k]
	out["bytes"] = bytes if (out["errors"] as Array).is_empty() else PackedByteArray()
	return out


## One instruction as text: [text, length]. What is no instruction becomes a .byte.
static func read(code: PackedByteArray, at: int) -> Array:
	var c: int = code[at] if at < code.size() else 0
	var one: int = code[at + 1] if at + 1 < code.size() else 0
	var two: int = one | (code[at + 2] if at + 2 < code.size() else 0) << 8
	var plain: Variant = PLAIN.find_key(c)
	if plain != null:
		return [plain, 1]
	for w: String in WITH:
		var how: Variant = (WITH[w] as Dictionary).find_key(c)
		if how != null:
			match how:
				"#": return ["%s #%d" % [w, one], 2]
				"p": return ["%s %d" % [w, one], 2]
				"b": return ["%s B" % w, 1]
				"x": return ["%s 0x%03X,X" % [w, two], 3]
				_: return ["%s 0x%03X" % [w, two], 3]
	return [".byte 0x%02X" % c, 1]


static func _fault(out: Dictionary, line: int, why: String) -> void:
	if (out["errors"] as Array).size() < 20:
		out["errors"].append([line, why])


static func _name(out: Dictionary, line: int, name: String, v: int) -> void:
	if (out["names"] as Dictionary).has(name):
		_fault(out, line, "\"%s\" is already used" % name)
	elif PLAIN.has(name.to_upper()) or WITH.has(name.to_upper()) or name.to_upper() in ["A", "B", "X"]:
		_fault(out, line, "\"%s\" is a word of the machine" % name)
	else:
		out["names"][name] = v


## The line without its comment; a ";" between quotes stays.
static func _bare(line: String) -> String:
	var quote: String = ""
	for i in line.length():
		var c: String = line[i]
		if quote != "":
			quote = "" if c == quote else quote
		elif c in ["\"", "'"]:
			quote = c
		elif c == ";":
			return line.left(i)
	return line


## Parts between commas; commas between quotes stay.
static func _split(rest: String) -> PackedStringArray:
	var out: PackedStringArray = [""]
	var quote: String = ""
	for c: String in rest:
		if quote != "":
			quote = "" if c == quote else quote
		elif c in ["\"", "'"]:
			quote = c
		elif c == ",":
			out.append("")
			continue
		out[-1] += c
	for i in out.size():
		out[i] = out[i].strip_edges()
	return out


## A number, or a text that says what is wrong with it.
static func _value(text: String, names: Dictionary) -> Variant:
	var s: String = text.strip_edges()
	if s == "":
		return "A number is missing"
	if s[0] in ["<", ">"]:
		var whole: Variant = _value(s.substr(1), names)
		return whole if whole is String else (int(whole) & 255 if s[0] == "<" else int(whole) >> 8 & 255)
	if s.length() == 3 and s[0] == "'" and s[2] == "'":
		return s.unicode_at(1) & 255
	for i in range(1, s.length()):
		if s[i] in ["+", "-"]:
			var a: Variant = _value(s.left(i), names)
			var b: Variant = _value(s.substr(i + 1), names)
			if a is String or b is String:
				return a if a is String else b
			return int(a) + int(b) if s[i] == "+" else int(a) - int(b)
	if s.to_lower().begins_with("0x") and s.is_valid_hex_number(true):
		return s.hex_to_int()
	if s.to_lower().begins_with("0b") and s.substr(2).replace("0", "").replace("1", "") == "" and s.length() > 2 and s.length() < 20:
		return s.bin_to_int()
	if s.is_valid_int() and s.length() < 8:
		return s.to_int()
	if names.has(s):
		return names[s]
	return "\"%s\" is not known" % s


static func _how(word: String, rest: String) -> String:
	if rest.begins_with("#"):
		return "#"
	if rest.to_upper() == "B":
		return "b"
	if WITH[word].has("p"):
		return "p"
	var parts: PackedStringArray = _split(rest)
	return "x" if parts.size() == 2 and parts[1].to_upper() == "X" else "a"


static func _size(out: Dictionary, line: int, word: String, rest: String) -> int:
	if PLAIN.has(word):
		if rest != "":
			_fault(out, line, "%s stands alone" % word)
		return 1
	if WITH.has(word):
		var how: String = _how(word, rest)
		if rest == "":
			_fault(out, line, "%s needs something to work on" % word)
		elif not WITH[word].has(how):
			_fault(out, line, "%s cannot be used with %s" % [word, {"#": "a number", "b": "B", "x": "an index", "a": "an address", "p": "a port"}[how]])
		return {"#": 2, "p": 2, "b": 1}.get(how, 3)
	match word:
		".BYTE":
			var n: int = 0
			for p: String in _split(rest):
				n += p.length() - 2 if _quoted(p) else 1
			return n
		".WORD":
			return 2 * _split(rest).size()
		".SPACE":
			var v: Variant = _value(rest, out["names"])
			if v is String or int(v) < 0:
				_fault(out, line, v if v is String else "Less than nothing")
				return 0
			return v
	_fault(out, line, "\"%s\" is no instruction" % word)
	return 0


static func _quoted(p: String) -> bool:
	return p.length() >= 2 and p[0] == "\"" and p[-1] == "\""


static func _bytes(out: Dictionary, line: int, word: String, rest: String) -> PackedByteArray:
	if PLAIN.has(word):
		return [PLAIN[word]]
	if WITH.has(word):
		var how: String = _how(word, rest)
		if not WITH[word].has(how) or rest == "":
			return []
		if how == "b":
			return [WITH[word]["b"]]
		var v: Variant = _value(rest.substr(1) if how == "#" else _split(rest)[0], out["names"])
		if v is String:
			_fault(out, line, v)
			return []
		match how:
			"#":
				if v < -128 or v > 255:
					_fault(out, line, "%d does not fit into eight bits" % v)
				return [WITH[word][how], v & 255]
			"p":
				if v < 0 or v > 15:
					_fault(out, line, "There are ports 0 to 15, not %d" % v)
				return [WITH[word][how], v & 255]
		if v < 0 or v > 0xFFF:
			_fault(out, line, "There is no address %X" % v)
		return [WITH[word][how], v & 255, v >> 8 & 255]
	var made: PackedByteArray = []
	if word in [".BYTE", ".WORD"]:
		for p: String in _split(rest):
			if word == ".BYTE" and _quoted(p):
				for i in range(1, p.length() - 1):
					made.append(p.unicode_at(i) & 255)
				continue
			var v: Variant = _value(p, out["names"])
			if v is String:
				_fault(out, line, v)
				continue
			if word == ".BYTE" and (v < -128 or v > 255) or word == ".WORD" and (v < 0 or v > 65535):
				_fault(out, line, "%d does not fit" % v)
			made.append(v & 255)
			if word == ".WORD":
				made.append(v >> 8 & 255)
	return made
