class_name SheetLogic
extends RefCounted
## Sums and logic about levels, for the tests of a circuit: "S = A ^ B", "A > B", "(S & !R) | (Q & !R)".
## A name is a port or a row of ports: A stands for A0, A1 ... as one number. It only calculates; there is
## nothing in it that could reach further.

const RANKS: Array = [["|"], ["^"], ["&"], ["==", "!="], ["<=", ">=", "<", ">"], ["+", "-"], ["*", "%"]]
const DEEP: int = 40

var why: String = ""
var tree: Variant = null

var _words: PackedStringArray = []
var _at: int = 0
var _deep: int = 0


func _init(text: String) -> void:
	var shape: RegEx = RegEx.create_from_string("[A-Za-z_~][\\w.~]*|\\d+|==|!=|<=|>=|[-+*%&|^!()<>]")
	var bare: String = text.replace(" ", "")
	var length: int = 0
	for m: RegExMatch in shape.search_all(bare):
		_words.append(m.get_string())
		length += m.get_string().length()
	if RegEx.create_from_string("[\\w.]\\s+[\\w.]").search(text) != null: # two names with nothing between them
		why = "\"%s\" makes no sense" % text
		return
	if length != bare.length() or _words.is_empty() or _words.size() > 200:
		why = "\"%s\" makes no sense" % text
		return
	tree = _rank(0)
	if why == "" and _at < _words.size():
		why = "\"%s\" is left over in \"%s\"" % [_words[_at], text]


func _rank(k: int) -> Variant:
	if k == RANKS.size():
		return _one()
	var a: Variant = _rank(k + 1)
	while why == "" and _at < _words.size() and (RANKS[k] as Array).has(_words[_at]):
		_at += 1
		a = [_words[_at - 1], a, _rank(k + 1)]
	return a


func _one() -> Variant:
	_deep += 1
	if _at >= _words.size() or _deep > DEEP * 10:
		why = "Something is missing at the end"
		return 0
	var w: String = _words[_at]
	_at += 1
	if w == "!":
		return ["!", _one()]
	if w == "(":
		var inside: Variant = _rank(0)
		if _at >= _words.size() or _words[_at] != ")":
			why = "A bracket is not closed"
		_at += 1
		return inside
	if w.is_valid_int():
		return w.to_int()
	if w.is_valid_identifier() or w.replace(".", "_").is_valid_identifier():
		return w
	why = "\"%s\" stands where a value is expected" % w
	return 0


## Every name in it.
func names(t: Variant = tree) -> PackedStringArray:
	if t is String:
		return [t]
	var out: PackedStringArray = []
	if t is Array:
		for x: Variant in (t as Array).slice(1):
			for n: String in names(x):
				if not out.has(n):
					out.append(n)
	return out


## Its value with these numbers for the names.
func of(env: Dictionary, t: Variant = tree) -> int:
	if t is int:
		return t
	if t is String:
		return int(env.get(t, 0))
	var a: int = of(env, t[1])
	if t[0] == "!":
		return int(a == 0)
	var b: int = of(env, t[2])
	match t[0]:
		"|": return a | b
		"^": return a ^ b
		"&": return a & b
		"==": return int(a == b)
		"!=": return int(a != b)
		"<=": return int(a <= b)
		">=": return int(a >= b)
		"<": return int(a < b)
		">": return int(a > b)
		"+": return a + b
		"-": return a - b
		"*": return a * b
		"%": return a % b if b != 0 else 0
	return 0
