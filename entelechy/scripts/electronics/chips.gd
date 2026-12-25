class_name Chips
extends RefCounted
## What is inside every packaged circuit, written as gates: nothing in here works by a rule of its own.
##
## pins: from pin 1 on, along one side and back along the other. VCC and GND feed it.
## logic: "OUT=GATE(in,in)", separated by blanks or line ends. A name that is a pin is that pin; any other
##   is a wire inside. A pin that the chip drives itself is read back from outside as "NAME<".
## clock: this wire swings at the part's own pace.  schmitt: inputs hold their level between 1/3 and 2/3.
## at: input wire -> [pin, share of the supply]: a comparator on that pin.
## The same text makes the native circuit, the truth tables in the book and the drawing of the inside.

const GATES: PackedStringArray = ["BUF", "NOT", "AND", "OR", "NAND", "NOR", "XOR", "XNOR", "TRI", "MUX", "SR", "LATCH", "DFF", "JK", "TFF", "ONE", "ZERO"]
const LEAST: float = 3.0 # V
const MOST: float = 18.0
const QUAD: String = "1A 1B 1Y 2A 2B 2Y GND 3Y 3A 3B 4Y 4A 4B VCC"

const CHIPS: Dictionary = {
	"ic_inverter": {"pins": "1A 1Y 2A 2Y 3A 3Y GND 4Y 4A 5Y 5A 6Y 6A VCC", "logic": "1Y=NOT(1A) 2Y=NOT(2A) 3Y=NOT(3A) 4Y=NOT(4A) 5Y=NOT(5A) 6Y=NOT(6A)"},
	"ic_schmitt": {"pins": "1A 1Y 2A 2Y 3A 3Y GND 4Y 4A 5Y 5A 6Y 6A VCC", "schmitt": true, "logic": "1Y=NOT(1A) 2Y=NOT(2A) 3Y=NOT(3A) 4Y=NOT(4A) 5Y=NOT(5A) 6Y=NOT(6A)"},
	"ic_and": {"pins": QUAD, "logic": "1Y=AND(1A,1B) 2Y=AND(2A,2B) 3Y=AND(3A,3B) 4Y=AND(4A,4B)"},
	"ic_or": {"pins": QUAD, "logic": "1Y=OR(1A,1B) 2Y=OR(2A,2B) 3Y=OR(3A,3B) 4Y=OR(4A,4B)"},
	"ic_nand": {"pins": QUAD, "logic": "1Y=NAND(1A,1B) 2Y=NAND(2A,2B) 3Y=NAND(3A,3B) 4Y=NAND(4A,4B)"},
	"ic_nor": {"pins": QUAD, "logic": "1Y=NOR(1A,1B) 2Y=NOR(2A,2B) 3Y=NOR(3A,3B) 4Y=NOR(4A,4B)"},
	"ic_xor": {"pins": QUAD, "logic": "1Y=XOR(1A,1B) 2Y=XOR(2A,2B) 3Y=XOR(3A,3B) 4Y=XOR(4A,4B)"},
	"ic_xnor": {"pins": QUAD, "logic": "1Y=XNOR(1A,1B) 2Y=XNOR(2A,2B) 3Y=XNOR(3A,3B) 4Y=XNOR(4A,4B)"},
	"ic_buffer": {"pins": "1A 1E 1Y 2A 2E 2Y GND 3Y 3A 3E 4Y 4A 4E VCC", "logic": "1Y=TRI(1A,1E) 2Y=TRI(2A,2E) 3Y=TRI(3A,3E) 4Y=TRI(4A,4E)"},
	"ic_mux": {"pins": "S 1A 1B 1Y 2A 2B 2Y GND 3Y 3A 3B 4Y 4A 4B E VCC",
		"logic": "m1=MUX(1A,1B,S) m2=MUX(2A,2B,S) m3=MUX(3A,3B,S) m4=MUX(4A,4B,S) 1Y=AND(m1,E) 2Y=AND(m2,E) 3Y=AND(m3,E) 4Y=AND(m4,E)"},
	"ic_decoder": {"pins": "A B C E Y0 Y1 GND Y2 Y3 Y4 Y5 Y6 Y7 VCC",
		"logic": "a=NOT(A) b=NOT(B) c=NOT(C) Y0=AND(a,b,c,E) Y1=AND(A,b,c,E) Y2=AND(a,B,c,E) Y3=AND(A,B,c,E) Y4=AND(a,b,C,E) Y5=AND(A,b,C,E) Y6=AND(a,B,C,E) Y7=AND(A,B,C,E)"},
	"ic_encoder": {"pins": "I0 I1 I2 I3 I4 I5 GND I6 I7 A B C ANY VCC",
		"logic": "C=OR(I4,I5,I6,I7) n2=NOT(I2) n4=NOT(I4) n5=NOT(I5) n6=NOT(I6) o23=OR(I2,I3) x=AND(o23,n4,n5) B=OR(I6,I7,x) y1=AND(I1,n2,n4,n6) y3=AND(I3,n4,n6) y5=AND(I5,n6) A=OR(I7,y5,y3,y1) ANY=OR(I0,I1,I2,I3,I4,I5,I6,I7)"},
	"ic_adder": {"pins": "A0 B0 A1 B1 A2 B2 CI GND CO A3 B3 S0 S1 S2 S3 VCC",
		"logic": "x0=XOR(A0,B0) S0=XOR(x0,CI) g0=AND(A0,B0) p0=AND(x0,CI) c1=OR(g0,p0) x1=XOR(A1,B1) S1=XOR(x1,c1) g1=AND(A1,B1) p1=AND(x1,c1) c2=OR(g1,p1)
			x2=XOR(A2,B2) S2=XOR(x2,c2) g2=AND(A2,B2) p2=AND(x2,c2) c3=OR(g2,p2) x3=XOR(A3,B3) S3=XOR(x3,c3) g3=AND(A3,B3) p3=AND(x3,c3) CO=OR(g3,p3)"},
	"ic_comparator": {"pins": "A0 A1 A2 A3 B0 B1 GND B2 B3 LT EQ GT E VCC",
		"logic": "e0=XNOR(A0,B0) e1=XNOR(A1,B1) e2=XNOR(A2,B2) e3=XNOR(A3,B3) EQ=AND(e0,e1,e2,e3,E) n0=NOT(B0) n1=NOT(B1) n2=NOT(B2) n3=NOT(B3)
			g3=AND(A3,n3) g2=AND(e3,A2,n2) g1=AND(e3,e2,A1,n1) g0=AND(e3,e2,e1,A0,n0) g=OR(g3,g2,g1,g0) GT=AND(g,E) l=NOR(g,EQ) LT=AND(l,E)"},
	"ic_latch": {"pins": "1S 1R 1Q 2S 2R 2Q GND 3Q 3D 3E 4Q 4D 4E VCC", "logic": "1Q=SR(1S,1R) 2Q=SR(2S,2R) 3Q=LATCH(3D,3E) 4Q=LATCH(4D,4E)"},
	"ic_flipflop": {"pins": "1D 1C 1R 1Q 1N NC GND NC 2N 2Q 2R 2C 2D VCC", "logic": "1Q=DFF(1D,1C,1R) 1N=NOT(1Q) 2Q=DFF(2D,2C,2R) 2N=NOT(2Q)"},
	"ic_jk": {"pins": "1J 1K 1C 1R 1Q 1N GND 2N 2Q 2R 2C 2K 2J VCC", "logic": "1Q=JK(1J,1K,1C,1R) 1N=NOT(1Q) 2Q=JK(2J,2K,2C,2R) 2N=NOT(2Q)"},
	"ic_register": {"pins": "D0 D1 D2 D3 C LD GND R OE Q3 Q2 Q1 Q0 VCC",
		"logic": "m0=MUX(q0,D0,LD) m1=MUX(q1,D1,LD) m2=MUX(q2,D2,LD) m3=MUX(q3,D3,LD) q0=DFF(m0,C,R) q1=DFF(m1,C,R) q2=DFF(m2,C,R) q3=DFF(m3,C,R) Q0=TRI(q0,OE) Q1=TRI(q1,OE) Q2=TRI(q2,OE) Q3=TRI(q3,OE)"},
	"ic_register_8": {"pins": "D0 D1 D2 D3 D4 D5 D6 D7 C LD GND R OE Q7 Q6 Q5 Q4 Q3 Q2 Q1 Q0 VCC",
		"logic": "m0=MUX(q0,D0,LD) m1=MUX(q1,D1,LD) m2=MUX(q2,D2,LD) m3=MUX(q3,D3,LD) m4=MUX(q4,D4,LD) m5=MUX(q5,D5,LD) m6=MUX(q6,D6,LD) m7=MUX(q7,D7,LD)
			q0=DFF(m0,C,R) q1=DFF(m1,C,R) q2=DFF(m2,C,R) q3=DFF(m3,C,R) q4=DFF(m4,C,R) q5=DFF(m5,C,R) q6=DFF(m6,C,R) q7=DFF(m7,C,R)
			Q0=TRI(q0,OE) Q1=TRI(q1,OE) Q2=TRI(q2,OE) Q3=TRI(q3,OE) Q4=TRI(q4,OE) Q5=TRI(q5,OE) Q6=TRI(q6,OE) Q7=TRI(q7,OE)"},
	"ic_counter": {"pins": "C R EN LD D0 D1 D2 GND D3 CO Q3 Q2 Q1 Q0 NC VCC",
		"logic": "t1=AND(EN,Q0) t2=AND(EN,Q0,Q1) t3=AND(EN,Q0,Q1,Q2) CO=AND(EN,Q0,Q1,Q2,Q3) x0=XOR(Q0,EN) x1=XOR(Q1,t1) x2=XOR(Q2,t2) x3=XOR(Q3,t3)
			m0=MUX(x0,D0,LD) m1=MUX(x1,D1,LD) m2=MUX(x2,D2,LD) m3=MUX(x3,D3,LD) Q0=DFF(m0,C,R) Q1=DFF(m1,C,R) Q2=DFF(m2,C,R) Q3=DFF(m3,C,R)"},
	"ic_decade": {"pins": "C R EN Q0 GND Q1 Q2 Q3 CO VCC",
		"logic": "nine=AND(Q0,Q3) other=NOT(nine) t1=AND(EN,Q0,other) t2=AND(EN,Q0,Q1) u3=AND(EN,Q0,Q1,Q2) CO=AND(EN,nine) t3=OR(u3,CO)
			x0=XOR(Q0,EN) x1=XOR(Q1,t1) x2=XOR(Q2,t2) x3=XOR(Q3,t3) Q0=DFF(x0,C,R) Q1=DFF(x1,C,R) Q2=DFF(x2,C,R) Q3=DFF(x3,C,R)"},
	"ic_shift": {"pins": "D C R E Q0 Q1 GND Q2 Q3 Q4 Q5 Q6 Q7 VCC",
		"logic": "m0=MUX(Q0,D,E) m1=MUX(Q1,Q0,E) m2=MUX(Q2,Q1,E) m3=MUX(Q3,Q2,E) m4=MUX(Q4,Q3,E) m5=MUX(Q5,Q4,E) m6=MUX(Q6,Q5,E) m7=MUX(Q7,Q6,E)
			Q0=DFF(m0,C,R) Q1=DFF(m1,C,R) Q2=DFF(m2,C,R) Q3=DFF(m3,C,R) Q4=DFF(m4,C,R) Q5=DFF(m5,C,R) Q6=DFF(m6,C,R) Q7=DFF(m7,C,R)"},
	"ic_bus": {"pins": "A0 A1 A2 A3 A4 A5 A6 A7 DIR GND E B7 B6 B5 B4 B3 B2 B1 B0 VCC",
		"logic": "back=NOT(DIR) f=AND(DIR,E) r=AND(back,E) B0=TRI(A0<,f) B1=TRI(A1<,f) B2=TRI(A2<,f) B3=TRI(A3<,f) B4=TRI(A4<,f) B5=TRI(A5<,f) B6=TRI(A6<,f) B7=TRI(A7<,f)
			A0=TRI(B0<,r) A1=TRI(B1<,r) A2=TRI(B2<,r) A3=TRI(B3<,r) A4=TRI(B4<,r) A5=TRI(B5<,r) A6=TRI(B6<,r) A7=TRI(B7<,r)"},
	"ic_timer": {"pins": "GND TR OUT RS NC TH DIS VCC", "at": {"tr": ["TR", 1.0 / 3.0], "th": ["TH", 2.0 / 3.0]}, "ohm": 15.0,
		"logic": "low=NOT(tr) off=NOT(RS) s=AND(low,RS) over=AND(th,tr) r=OR(over,off) q=SR(s,r) OUT=BUF(q) z=ZERO() n=NOT(q) DIS=TRI(z,n)"},
	"ic_clock_buffer": {"pins": "IN Y0 Y1 GND Y2 Y3 Y4 VCC", "schmitt": true, "ohm": 15.0, "logic": "Y0=BUF(IN) Y1=BUF(IN) Y2=BUF(IN) Y3=BUF(IN) Y4=BUF(IN)"},
	"crystal_clock": {"pins": "NC GND OUT VCC", "clock": "osc", "logic": "OUT=BUF(osc)"},
	"clock_module": {"pins": "NC GND OUT VCC", "clock": "osc", "logic": "OUT=BUF(osc)"},
	"pulse_button": {"pins": "GND NC OUT VCC", "logic": "never=ZERO() OUT=LATCH(never,never)"},
	"serial_interface": {"pins": "SER GND NC VCC", "logic": "in=BUF(SER)"},
	"binary_display": {"pins": "D0 D1 D2 D3 GND D4 D5 D6 D7 VCC", "logic": "a=BUF(D0) b=BUF(D1) c=BUF(D2) d=BUF(D3) e=BUF(D4) f=BUF(D5) g=BUF(D6) h=BUF(D7)"},
	"character_display": {"pins": "D0 D1 D2 D3 D4 D5 D6 GND D7 STB R NC NC NC NC VCC",
		"logic": "q0=DFF(D0,STB) q1=DFF(D1,STB) q2=DFF(D2,STB) q3=DFF(D3,STB) q4=DFF(D4,STB) q5=DFF(D5,STB) q6=DFF(D6,STB) q7=DFF(D7,STB) up=ONE() turn=TFF(up,STB,R) wipe=BUF(R)"},
}

static var _made: Dictionary = {}


static func has(kind: String) -> bool:
	return CHIPS.has(kind) or _build().has(kind)


static func pins_of(kind: String) -> PackedStringArray:
	return spec(kind)["pins"]


## {pins, in: [[pin name, wire, low, high, hold]], out: [[pin name, wire]], wires, gates: [[kind, [wires], out wire]], names, ohm, clock}
static func spec(kind: String) -> Dictionary:
	var all: Dictionary = _build()
	if not all.has(kind):
		all[kind] = compile(CHIPS[kind])
	return all[kind]


## Chips whose text is generated: too regular to write by hand.
static func _build() -> Dictionary:
	if _made.is_empty():
		_made["ic_display_decoder"] = compile(_segments())
		_made["ic_alu"] = compile(_alu())
		_made["ic_memory"] = compile(_memory())
		_made["ic_adc"] = compile(_adc())
		_made["ic_dac"] = compile({"pins": "D0 D1 D2 D3 D4 GND D5 D6 D7 NC OUT VCC", "inner": 8, "ohm": 10.0,
			"logic": " ".join(range(8).map(func(i: int) -> String: return "#%d=BUF(D%d)" % [i, i]))})
		_made["microcontroller"] = compile(_controller())
	return _made


## A chip a player designed, or none under this name any more.
static func own(kind: String, text: Dictionary) -> void:
	_build()[kind] = compile(text)


static func forget(kind: String) -> void:
	_build().erase(kind)


## Text to numbers. "#3" is an output that ends on the third post inside the package instead of a pin.
static func compile(text: Dictionary) -> Dictionary:
	var pins: PackedStringArray = String(text["pins"]).split(" ", false)
	var wire: Dictionary = {}
	var driven: Dictionary = {}
	var gates: Array = []
	var rows: PackedStringArray = String(text["logic"]).replace("\n", " ").replace("\t", " ").split(" ", false)
	for row: String in rows:
		driven[row.get_slice("=", 0)] = true
	var clock: String = text.get("clock", "")
	for row: String in rows:
		var name: String = row.get_slice("=", 0)
		var call: String = row.get_slice("=", 1)
		var from: Array = []
		for x: String in call.get_slice("(", 1).trim_suffix(")").split(",", false):
			from.append(wire.get_or_add(x, wire.size()))
		gates.append([GATES.find(call.get_slice("(", 0)), from, wire.get_or_add(name, wire.size())])
	var ins: Array = []
	var outs: Array = []
	for w: String in wire:
		var bare: String = w.trim_suffix("<")
		var at: Array = (text.get("at", {}) as Dictionary).get(w, [])
		if not at.is_empty():
			ins.append([at[0], wire[w], at[1], at[1], 0])
		elif pins.has(bare) and (bare != w or not driven.has(w)):
			ins.append([bare, wire[w], 1.0 / 3.0 if text.get("schmitt", false) else 0.3, 2.0 / 3.0 if text.get("schmitt", false) else 0.7, int(text.get("schmitt", false))])
		elif driven.has(w) and (pins.has(w) or w.begins_with("#")):
			outs.append([w, wire[w]])
	return {"pins": pins, "in": ins, "out": outs, "wires": wire.size(), "gates": gates, "names": wire.keys(), "ohm": text.get("ohm", 50.0), "clock": wire.get(clock, -1), "inner": text.get("inner", 0), "logic": text["logic"]}


# ---------------------------------------------------------------- what is generated

const DIGITS: PackedStringArray = ["abcdef", "bc", "abdeg", "abcdg", "bcfg", "acdfg", "acdefg", "abc", "abcdefg", "abcdfg", "abcefg", "cdefg", "adef", "bcdeg", "adefg", "aefg"]


## Four bits to the seven strokes of a figure, 0 to F.
static func _segments() -> Dictionary:
	var t: PackedStringArray = ["na=NOT(A)", "nb=NOT(B)", "nc=NOT(C)", "nd=NOT(D)"]
	for i in 16:
		t.append("is%X=AND(%s,%s,%s,%s)" % [i, "A" if i & 1 else "na", "B" if i & 2 else "nb", "C" if i & 4 else "nc", "D" if i & 8 else "nd"])
	for k in 7:
		var on: Array = range(16).filter(func(i: int) -> bool: return DIGITS[i].contains("abcdefg"[k]))
		var few: Array = on if on.size() <= 8 else range(16).filter(func(i: int) -> bool: return not on.has(i))
		t.append("s%d=%s(%s)" % [k, "OR" if on.size() <= 8 else "NOR", ",".join(few.map(func(i: int) -> String: return "is%X" % i))])
		t.append("%s=AND(s%d,E)" % ["abcdefg"[k], k])
	return {"pins": "A B C D E a GND b c d e f g VCC", "logic": " ".join(t)}


## Four bits of arithmetic: 0 A+B+CI, 1 A-B (CI high: no borrow), 2 and, 3 or, 4 xor, 5 not A, 6 A shifted up, 7 B.
static func _alu() -> Dictionary:
	var t: PackedStringArray = ["n0=NOT(S0)", "n1=NOT(S1)", "n2=NOT(S2)", "c0=BUF(CI)"]
	for k in 8:
		t.append("op%d=AND(%s,%s,%s)" % [k, "S0" if k & 1 else "n0", "S1" if k & 2 else "n1", "S2" if k & 4 else "n2"])
	t.append("sum=OR(op0,op1)")
	for i in 4:
		t.append_array(["b%d=XOR(B%d,op1)" % [i, i], "x%d=XOR(A%d,b%d)" % [i, i, i], "s%d=XOR(x%d,c%d)" % [i, i, i], "g%d=AND(A%d,b%d)" % [i, i, i], "p%d=AND(x%d,c%d)" % [i, i, i],
			"c%d=OR(g%d,p%d)" % [i + 1, i, i], "d%d=AND(A%d,B%d)" % [i, i, i], "e%d=OR(A%d,B%d)" % [i, i, i], "f%d=XOR(A%d,B%d)" % [i, i, i], "h%d=NOT(A%d)" % [i, i]])
		var over: String = "CI" if i == 0 else "A%d" % (i - 1)
		var terms: Array = ["s%d,sum" % i, "d%d,op2" % i, "e%d,op3" % i, "f%d,op4" % i, "h%d,op5" % i, "%s,op6" % over, "B%d,op7" % i]
		for k in terms.size():
			t.append("t%d%d=AND(%s)" % [i, k, terms[k]])
		t.append("F%d=OR(%s)" % [i, ",".join(range(terms.size()).map(func(k: int) -> String: return "t%d%d" % [i, k]))])
	t.append_array(["u0=AND(c4,sum)", "u1=AND(A3,op6)", "CO=OR(u0,u1)", "Z=NOR(F0,F1,F2,F3)"])
	return {"pins": "A0 A1 A2 A3 B0 B1 B2 B3 S0 GND S1 S2 CI F0 F1 F2 F3 CO Z VCC", "logic": " ".join(t)}


## Sixteen words of four bits, each bit a latch.
static func _memory() -> Dictionary:
	var t: PackedStringArray = []
	for k in 4:
		t.append("n%d=NOT(A%d)" % [k, k])
	for i in 16:
		var row: String = ",".join(range(4).map(func(k: int) -> String: return "A%d" % k if i >> k & 1 else "n%d" % k))
		t.append_array(["r%d=AND(%s)" % [i, row], "w%d=AND(r%d,WE)" % [i, i]])
		for k in 4:
			t.append_array(["m%d.%d=LATCH(D%d,w%d)" % [i, k, k, i], "o%d.%d=AND(m%d.%d,r%d)" % [i, k, i, k, i]])
	for k in 4:
		t.append_array(["x%d=OR(%s)" % [k, ",".join(range(8).map(func(i: int) -> String: return "o%d.%d" % [i, k]))], "y%d=OR(%s)" % [k, ",".join(range(8, 16).map(func(i: int) -> String: return "o%d.%d" % [i, k]))],
			"z%d=OR(x%d,y%d)" % [k, k, k], "Q%d=TRI(z%d,OE)" % [k, k]])
	return {"pins": "A0 A1 A2 A3 WE D0 D1 GND D2 D3 OE Q3 Q2 Q1 Q0 VCC", "logic": " ".join(t)}


## Fifteen comparators, a sixteenth of the supply apart, and the gates that count them.
static func _adc() -> Dictionary:
	var at: Dictionary = {}
	for i in range(1, 16):
		at["c%d" % i] = ["IN", i / 16.0]
	return {"pins": "IN NC NC GND D0 D1 D2 D3 NC VCC", "at": at, "logic": "D3=BUF(c8) n12=NOT(c12) n8=NOT(c8) n4=NOT(c4) d2=AND(c4,n8) D2=OR(d2,c12)
		b1=AND(c2,n4) b2=AND(c6,n8) b3=AND(c10,n12) D1=OR(b1,b2,b3,c14) n2=NOT(c2) n6=NOT(c6) n10=NOT(c10) n14=NOT(c14)
		a1=AND(c1,n2) a3=AND(c3,n4) a5=AND(c5,n6) a7=AND(c7,n8) a9=AND(c9,n10) a11=AND(c11,n12) a13=AND(c13,n14) D0=OR(a1,a3,a5,a7,a9,a11,a13,c15)"}


## The pins of a small computer: eight that go both ways. What it wants of them stands in two latches for
## each, whose state the machine (Electronics) sets.
static func _controller() -> Dictionary:
	var t: PackedStringArray = ["never=ZERO()"]
	for i in 8:
		t.append_array(["d%d=LATCH(never,never)" % i, "e%d=LATCH(never,never)" % i, "P%d=TRI(d%d,e%d)" % [i, i, i], "r%d=BUF(P%d<)" % [i, i]])
	t.append("rs=BUF(RST)")
	return {"pins": "RST P0 P1 P2 P3 P4 P5 GND P6 P7 A0 A1 A2 A3 SER VCC", "logic": " ".join(t), "ohm": 60.0}


## Whether the text of a player's chip out of a save can be trusted to compile() and to the solver.
static func sound(pin_text: String, logic: String, most_gates: int, most_pins: int) -> bool:
	if pin_text.length() > 200 or logic.length() > 20000:
		return false
	var names: PackedStringArray = pin_text.split(" ", false)
	var rows: PackedStringArray = logic.split(" ", false)
	if names.size() > most_pins or rows.size() > most_gates or rows.is_empty() or not names.has("VCC") or not names.has("GND"):
		return false
	var shape: RegEx = RegEx.create_from_string("^[A-Za-z0-9.]+=([A-Z]+)\\(([A-Za-z0-9.,]*)\\)$")
	for row: String in rows:
		var m: RegExMatch = shape.search(row)
		if m == null or not GATES.has(m.get_string(1)):
			return false
		var n: int = m.get_string(2).split(",", false).size()
		var want: Array = {"BUF": [1, 1], "NOT": [1, 1], "TRI": [2, 2], "MUX": [3, 3], "SR": [2, 2], "LATCH": [2, 2], "DFF": [2, 3], "JK": [3, 4], "TFF": [2, 3], "ONE": [0, 0], "ZERO": [0, 0]}.get(m.get_string(1), [2, 8])
		if n < want[0] or n > want[1]:
			return false
	return true
