class_name BlueprintsArithmetic
extends RefCounted
## BP-031 to BP-040: sums, choices, memory and the decoder of the E8. See BlueprintBook.

const ALL: Dictionary = {
	"BP-031": {"name": "Arithmetic unit, 8 bits", "tier": 7, "stage": 7, "family": "arithmetic", "purpose": "Two numbers of eight bits and an order what to do with them: the part of a computer that calculates.",
		"use": ["The heart of a processor of your own", "Takes the empty weight off a reading, then compares"],
		"limits": "OP: 0 A + B, 1 A - B, 2 and, 3 or, 4 exclusive or, 5 A one place up, 6 A one place down, 7 B. CARRY is the carry of a sum, the borrow of a difference, the bit that falls out of a shift and low for the rest. OVERFLOW counts for numbers with a sign. It has 31 signals: a module.",
		"make": """
			@i<8 in A{i}@{i+1}
			@i<8 in B{i}@{i+9}
			@i<3 in OP{i}@{i+17}
			@i<8 out RESULT{i}@{i+20}
			out CARRY@28 OVERFLOW@29 ZERO@30 SIGN@31
			not OP0 n0
			not OP1 n1
			not OP2 n2
			and n1 n2 sums
			and sums OP0 less
			@i<8 xor B{i} less b{i}
			BP-007(n=8,make=4) CARRY_IN=less CARRY_OUT=co [i<8 A{i}=A{i} B{i}=b{i} SUM{i}=s{i}]
			@i<8 and A{i} B{i} d{i}
			@i<8 or A{i} B{i} e{i}
			@i<8 xor A{i} B{i} f{i}
			BP-009(n=8,make=3) SELECT=OP0 [i<8 A{i}=d{i} B{i}=e{i} Y{i}=p{i}]
			BP-009(n=8,make=3) SELECT=OP0 A0=f0 B0=- Y0=q0 [i<7 A{i+1}=f{i+1} B{i+1}=A{i} Y{i+1}=q{i+1}]
			BP-009(n=8,make=3) SELECT=OP0 A7=- B7=B7 Y7=r7 [i<7 A{i}=A{i+1} B{i}=B{i} Y{i}=r{i}]
			BP-009(n=8,make=3) SELECT=OP1 [i<8 A{i}=s{i} B{i}=p{i} Y{i}=u{i}]
			BP-009(n=8,make=3) SELECT=OP1 [i<8 A{i}=q{i} B{i}=r{i} Y{i}=w{i}]
			BP-009(n=8,make=3) SELECT=OP2 [i<8 A{i}=u{i} B{i}=w{i} Y{i}=RESULT{i}]
			xor co less c1
			and c1 sums k0
			BP-003(n=4,make=3) OP0 n1 OP2 A7 k1
			BP-003(n=4,make=3) n0 OP1 OP2 A0 k2
			BP-004(n=3,make=3) k0 k1 k2 CARRY
			xnor A7 b7 same
			xor A7 s7 turned
			BP-003(n=3,make=3) same turned sums OVERFLOW
			BP-004(n=4,make=3) RESULT0 RESULT1 RESULT2 RESULT3 z0
			BP-004(n=4,make=3) RESULT4 RESULT5 RESULT6 RESULT7 z1
			nor z0 z1 ZERO
			and RESULT7 RESULT7 SIGN""",
		"tests": [["Add", "table", "with OP=0; RESULT + CARRY * 256 == A + B; OVERFLOW = ((A > 127) == (B > 127)) & ((RESULT > 127) != (A > 127)); ZERO = RESULT == 0; SIGN = RESULT > 127"],
			["Subtract", "table", "with OP=1; RESULT == A - B + CARRY * 256; OVERFLOW = ((A > 127) != (B > 127)) & ((RESULT > 127) != (A > 127)); ZERO = A == B"],
			["And, or", "steps", "[i<2 OP={i+2} A=204 B=170 RESULT?{i*102+136} CARRY?0 OVERFLOW?0 A=255 B=0 RESULT?{i*255} ZERO?{1-i}]"], ["Exclusive or", "table", "with OP=4; RESULT = A ^ B; CARRY = 0; OVERFLOW = 0; ZERO = A == B"],
			["Up", "table", "with OP=5; RESULT + CARRY * 256 == A * 2; OVERFLOW = 0"], ["Down", "table", "with OP=6; RESULT * 2 + CARRY == A; SIGN = 0"], ["B", "table", "with OP=7; RESULT = B; CARRY = 0"],
			["At the ends", "steps", "OP=0 A=255 B=1 RESULT?0 CARRY?1 ZERO?1 OVERFLOW?0 A=127 RESULT?128 CARRY?0 OVERFLOW?1 SIGN?1 OP=1 A=0 RESULT?255 CARRY?1 OVERFLOW?0 A=128 RESULT?127 CARRY?0 OVERFLOW?1 A=1 RESULT?0 ZERO?1 CARRY?0"]]},
	"BP-032": {"name": "Subtractor", "tier": 7, "stage": 7, "family": "arithmetic", "purpose": "Takes B from A by borrowing, place by place, as on paper. No adder is in it.",
		"use": ["How many pieces are still missing", "How far a tank is from full"], "limits": "BORROW is high when B was greater: then DIFF is too great by {2^n}. From four bits on it is a module.",
		"params": {"n": [1, 1, 8, "Bits"], "make": [2, 2, 3, "Made of", ["NAND chips", "chips of their own"]]},
		"make": """
			?n=1 in A@1 B@2 BIN@3
			?n=1 out DIFF@4 BORROW@5
			?n>1 @i<n in A{i}@{i+1}
			?n>1 @i<n in B{i}@{n+i+1}
			?n>1 @i<n out DIFF{i}@{2*n+i+1}
			?n>1 in BIN@{3*n+1}
			?n>1 out BORROW@{3*n+2}
			@i<n BP-005(make={make}) A{i} B{i} x{i}
			@i<n BP-002(make={make}) A{i} a{i}
			@i<n BP-003(make={make}) a{i} B{i} g{i}
			@i<n BP-005(make={make}) x{i} b{i} DIFF{i}
			@i<n BP-002(make={make}) x{i} y{i}
			@i<n BP-003(make={make}) y{i} b{i} p{i}
			@i<n BP-004(make={make}) g{i} p{i} b{i+1}
			join b0 BIN
			join b{n} BORROW
			?n=1 join A0 A
			?n=1 join B0 B
			?n=1 join DIFF0 DIFF""",
		"tests": [["Every difference", "table", "A - B - BIN == DIFF - BORROW * {2^n}"]]},
	"BP-033": {"name": "Priority encoder", "tier": 7, "stage": 7, "family": "arithmetic", "purpose": "Four may ask at once: it gives the number of the one that comes first, and VALID when anybody asks at all.",
		"use": ["Which of four machines gets the next piece", "Which alarm is shown first"], "limits": "ADDR is 0 when nobody asks too: look at VALID. Who comes first never changes; taking turns is BP-046.",
		"params": {"first": [0, 0, 1, "Comes first", ["REQUEST3", "REQUEST0"]], "make": [3, 2, 3, "Made of", ["NAND chips", "chips of their own"]]},
		"make": """
			@i<4 in REQUEST{i}@{i+1}
			in ENABLE@5
			out ADDR0@6 ADDR1@7 VALID@8
			@i<4 r:100k REQUEST{i} -
			?first=0 @i<4 join q{i} REQUEST{i}
			?first=1 @i<4 join q{i} REQUEST{3-i}
			BP-004(make={make}) q2 q3 hi
			BP-002(make={make}) q2 n2
			BP-003(make={make}) q1 n2 lo
			BP-004(make={make}) lo q3 odd
			BP-004(n=3,make={make}) hi q1 q0 any
			BP-003(make={make}) any ENABLE VALID
			?first=1 BP-002(make={make}) hi b1
			?first=1 BP-002(make={make}) odd b0
			?first=0 join b1 hi
			?first=0 join b0 odd
			BP-003(make={make}) b0 VALID ADDR0
			BP-003(make={make}) b1 VALID ADDR1""",
		"tests": [["?first=0 Every request", "table", "VALID = ENABLE & (REQUEST > 0); ADDR = VALID * ((REQUEST > 7) * 3 + (REQUEST > 3) * (REQUEST < 8) * 2 + (REQUEST > 1) * (REQUEST < 4))"],
			["?first=1 Every request", "table", "VALID = ENABLE & (REQUEST > 0); ADDR = VALID * ((REQUEST == 8) * 3 + (REQUEST % 8 == 4) * 2 + (REQUEST % 4 == 2))"]]},
	"BP-034": {"name": "Comparator with sign", "tier": 7, "stage": 7, "family": "arithmetic", "purpose": "Compares two numbers, with a sign or without: MODE says how they are meant.",
		"use": ["A temperature that falls below nothing", "The result of a subtraction against a limit"], "limits": "MODE low: numbers from 0 up. MODE high: the highest bit is a minus, as in BP-031. Exactly one output is high.",
		"params": {"n": [4, 2, 8, "Bits"]},
		"make": """
			@i<n in A{i}@{i+1}
			@i<n in B{i}@{n+i+1}
			in MODE@{2*n+1}
			out GREATER@{2*n+2} EQUAL@{2*n+3} LESS@{2*n+4}
			xor A{n-1} MODE a
			xor B{n-1} MODE b
			?n%4=0 BP-008(n={n},make=4) A{n-1}=a B{n-1}=b [i<n-1 A{i}=A{i} B{i}=B{i}] GREATER=GREATER EQUAL=EQUAL LESS=LESS
			?n%4!=0 BP-008(n={n},make=3) A{n-1}=a B{n-1}=b [i<n-1 A{i}=A{i} B{i}=B{i}] GREATER=GREATER EQUAL=EQUAL LESS=LESS""",
		"tests": [["Without a sign", "table", "with MODE=0; GREATER = A > B; EQUAL = A == B; LESS = A < B"],
			["With a sign", "table", "with MODE=1; GREATER = A - (A >= {2^n/2}) * {2^n} > B - (B >= {2^n/2}) * {2^n}; EQUAL = A == B; LESS = A - (A >= {2^n/2}) * {2^n} < B - (B >= {2^n/2}) * {2^n}"],
			["At the ends", "steps", "A={2^n/2} B={2^n/2-1} MODE=0 GREATER?1 LESS?0 MODE=1 GREATER?0 LESS?1 A={2^n-1} B=0 LESS?1 MODE=0 GREATER?1 B={2^n-1} EQUAL?1 MODE=1 EQUAL?1"]]},
	"BP-035": {"name": "Logic to be set", "tier": 7, "stage": 7, "family": "arithmetic", "purpose": "Four terms of three inputs and two outputs made of them. Switches on the board say what it does: one board, many functions.",
		"use": ["A rule that is still going to change", "Spare boards that fit anywhere"],
		"limits": "Two switches for each input of a term: must be high, must be low, neither: does not matter. Both are a contradiction: INVALID is high and both outputs stay low. A setting counts the inputs in fours: 1 high, 2 low, so A and not B is 1 + 2 times 4 = 9.",
		"params": {"t0": [5, 0, 63, "Term 0"], "t1": [17, 0, 63, "Term 1"], "t2": [20, 0, 63, "Term 2"], "t3": [21, 0, 63, "Term 3"], "o0": [7, 0, 15, "Terms of Y0, one bit each"], "o1": [8, 0, 15, "Terms of Y1, one bit each"]},
		"make": """
			in A@1 B@2 C@3
			out Y0@4 Y1@5 INVALID@6
			dip#{t0%16} [k<4 {k+1}=+ {k+1}'=c{k}]
			dip#{t0/16} [k<2 {k+1}=+ {k+1}'=c{k+4}]
			dip#{t1%16} [k<4 {k+1}=+ {k+1}'=c{k+6}]
			dip#{t1/16} [k<2 {k+1}=+ {k+1}'=c{k+10}]
			dip#{t2%16} [k<4 {k+1}=+ {k+1}'=c{k+12}]
			dip#{t2/16} [k<2 {k+1}=+ {k+1}'=c{k+16}]
			dip#{t3%16} [k<4 {k+1}=+ {k+1}'=c{k+18}]
			dip#{t3/16} [k<2 {k+1}=+ {k+1}'=c{k+22}]
			dip#{o0} [k<4 {k+1}=+ {k+1}'=p{k}]
			dip#{o1} [k<4 {k+1}=+ {k+1}'=q{k}]
			@k<24 r:10k c{k} -
			@k<4 r:10k p{k} -
			@k<4 r:10k q{k} -
			@k<3 not {$k} x{k}
			@k<12 nand c{2*k} x{k%3} h{k}
			@k<12 nand c{2*k+1} {$k%3} l{k}
			@k<12 and c{2*k} c{2*k+1} b{k}
			@k<4 BP-003(n=6,make=3) h{3*k} l{3*k} h{3*k+1} l{3*k+1} h{3*k+2} l{3*k+2} t{k}
			@k<4 BP-004(n=3,make=3) b{3*k} b{3*k+1} b{3*k+2} w{k}
			BP-004(n=4,make=3) w0 w1 w2 w3 INVALID
			not INVALID fine
			@k<4 and t{k} p{k} u{k}
			@k<4 and t{k} q{k} v{k}
			BP-004(n=4,make=3) u0 u1 u2 u3 y0
			BP-004(n=4,make=3) v0 v1 v2 v3 y1
			and y0 fine Y0
			and y1 fine Y1""",
		"tests": [["What is set", "table", "INVALID = (({t0} & {t0/2} & 21) != 0) | (({t1} & {t1/2} & 21) != 0) | (({t2} & {t2/2} & 21) != 0) | (({t3} & {t3/2} & 21) != 0)"],
			["What comes out", "table", "Y0 = !INVALID & ((({o0/1%2} == 1) & (({t0} & (21 + A + B * 4 + C * 16)) == 0)) | (({o0/2%2} == 1) & (({t1} & (21 + A + B * 4 + C * 16)) == 0)) | (({o0/4%2} == 1) & (({t2} & (21 + A + B * 4 + C * 16)) == 0)) | (({o0/8%2} == 1) & (({t3} & (21 + A + B * 4 + C * 16)) == 0))); Y1 = !INVALID & ((({o1/1%2} == 1) & (({t0} & (21 + A + B * 4 + C * 16)) == 0)) | (({o1/2%2} == 1) & (({t1} & (21 + A + B * 4 + C * 16)) == 0)) | (({o1/4%2} == 1) & (({t2} & (21 + A + B * 4 + C * 16)) == 0)) | (({o1/8%2} == 1) & (({t3} & (21 + A + B * 4 + C * 16)) == 0)))"],
			["?t0=5 ?t1=17 ?t2=20 ?t3=21 ?o0=7 ?o1=8 Two of three, and all three", "table", "Y0 = A + B + C > 1; Y1 = A & B & C"]]},
	"BP-036": {"name": "Shift register", "tier": 7, "stage": 7, "family": "memory", "purpose": "A row of memories: at every CLK each hands its bit to the next one. Or it takes a whole number over at once.",
		"use": ["Knows what lies at each of the last places of a belt", "Sends a number over a single wire"],
		"limits": "MODE low: SERIAL comes in at PARALLEL0 and all move one place on. MODE high: DATA_IN is taken over. RESET clears it at any moment. It forgets without current.",
		"params": {"n": [4, 2, 8, "Places"], "load": [0, 0, 1, "Takes whole numbers", ["no", "yes, by MODE"]], "make": [3, 2, 3, "Made of", ["NAND chips", "flip-flop chips"]]},
		"make": """
			in SERIAL@1 CLK@2 RESET@3
			@i<n out PARALLEL{i}@{i+4}
			out SERIAL_OUT@{n+4}
			?load=1 in MODE@{n+5}
			?load=1 @i<n in DATA_IN{i}@{n+i+6}
			r:100k RESET -
			?load=1 r:100k MODE -
			?load=1 @i<n BP-009(make={make}) s{i} DATA_IN{i} MODE d{i}
			?load=0 @i<n join d{i} s{i}
			@i<n BP-012(make={make}) d{i} CLK RESET PARALLEL{i}
			join s0 SERIAL
			@i<n-1 join s{i+1} PARALLEL{i}
			and PARALLEL{n-1} PARALLEL{n-1} SERIAL_OUT""",
		"tests": [["One bit goes through", "steps", "MODE:=0 RESET=1 RESET=0 PARALLEL?0 SERIAL=1 CLK^ PARALLEL?1 SERIAL=0 [i<n-1 SERIAL_OUT?0 CLK^ PARALLEL?{2^i*2}] SERIAL_OUT?1 CLK^ PARALLEL?0 SERIAL_OUT?0"],
			["Reset", "steps", "MODE:=0 SERIAL=1 CLK^{n} PARALLEL?{2^n-1} RESET=1 PARALLEL?0 CLK^ PARALLEL?0 RESET=0 CLK^ PARALLEL?1"],
			["?load=1 Takes a number", "steps", "RESET=1 RESET=0 MODE=1 DATA_IN={2^n-2} PARALLEL?0 CLK^ PARALLEL?{2^n-2} MODE=0 SERIAL=1 CLK^ PARALLEL?{2^n-3}"],
			["Without current it forgets", "steps", "SERIAL=1 CLK^{n} PARALLEL?{2^n-1} off=1 RESET=1 RESET=0 PARALLEL?0"]]},
	"BP-037": {"name": "Address decoder", "tier": 7, "stage": 7, "family": "memory", "purpose": "Which of four devices an address belongs to. Each has a range of its own, from a first to a last address.",
		"use": ["Memory, inputs and outputs on one set of wires", "Boards of a rack that are called by number"],
		"limits": "An address that belongs to nobody raises UNMAPPED. One that belongs to two selects none of them and raises CONFLICT: two devices never answer at once. A range whose first is above its last is empty.",
		"params": {"a0": [0, 0, 15, "First of range 0"], "b0": [3, 0, 15, "Last of range 0"], "a1": [4, 0, 15, "First of range 1"], "b1": [7, 0, 15, "Last of range 1"], "a2": [8, 0, 15, "First of range 2"], "b2": [11, 0, 15, "Last of range 2"], "a3": [12, 0, 15, "First of range 3"], "b3": [13, 0, 15, "Last of range 3"]},
		"make": """
			@i<4 in ADDRESS{i}@{i+1}
			in ENABLE@5
			@i<4 out SELECT{i}@{i+6}
			out UNMAPPED@10 CONFLICT@11
			r:100k ENABLE -
			dip#{a0} [k<4 {k+1}=+ {k+1}'=f0.{k}]
			dip#{b0} [k<4 {k+1}=+ {k+1}'=l0.{k}]
			dip#{a1} [k<4 {k+1}=+ {k+1}'=f1.{k}]
			dip#{b1} [k<4 {k+1}=+ {k+1}'=l1.{k}]
			dip#{a2} [k<4 {k+1}=+ {k+1}'=f2.{k}]
			dip#{b2} [k<4 {k+1}=+ {k+1}'=l2.{k}]
			dip#{a3} [k<4 {k+1}=+ {k+1}'=f3.{k}]
			dip#{b3} [k<4 {k+1}=+ {k+1}'=l3.{k}]
			@j<4 @k<4 r:10k f{j}.{k} -
			@j<4 @k<4 r:10k l{j}.{k} -
			@j<4 BP-008(n=4,make=4) LESS=u{j} [k<4 A{k}=ADDRESS{k} B{k}=f{j}.{k}]
			@j<4 BP-008(n=4,make=4) GREATER=o{j} [k<4 A{k}=ADDRESS{k} B{k}=l{j}.{k}]
			@j<4 nor u{j} o{j} in{j}
			or in0 in1 p
			or in2 in3 q
			nor p q none
			and in0 in1 c0
			and in2 in3 c1
			and p q c2
			BP-004(n=3,make=3) c0 c1 c2 two
			not two one
			and one ENABLE go
			@j<4 and in{j} go SELECT{j}
			and none ENABLE UNMAPPED
			and two ENABLE CONFLICT""",
		"tests": [["Every address", "table", "UNMAPPED = ENABLE & (((ADDRESS >= {a0}) & (ADDRESS <= {b0})) + ((ADDRESS >= {a1}) & (ADDRESS <= {b1})) + ((ADDRESS >= {a2}) & (ADDRESS <= {b2})) + ((ADDRESS >= {a3}) & (ADDRESS <= {b3})) == 0); CONFLICT = ENABLE & (((ADDRESS >= {a0}) & (ADDRESS <= {b0})) + ((ADDRESS >= {a1}) & (ADDRESS <= {b1})) + ((ADDRESS >= {a2}) & (ADDRESS <= {b2})) + ((ADDRESS >= {a3}) & (ADDRESS <= {b3})) > 1); SELECT0 = ENABLE & !CONFLICT & (ADDRESS >= {a0}) & (ADDRESS <= {b0}); SELECT1 = ENABLE & !CONFLICT & (ADDRESS >= {a1}) & (ADDRESS <= {b1}); SELECT2 = ENABLE & !CONFLICT & (ADDRESS >= {a2}) & (ADDRESS <= {b2}); SELECT3 = ENABLE & !CONFLICT & (ADDRESS >= {a3}) & (ADDRESS <= {b3})"]]},
	"BP-038": {"name": "Memory on a bus", "tier": 7, "stage": 7, "family": "memory", "purpose": "Sixteen places of four bits behind four wires that are used both for writing and for reading.",
		"use": ["Keeps how many of each kind went by", "Several memories on the same wires"],
		"limits": "ADDR4 high means another memory: this one neither writes nor speaks. While WRITE is high it lets go of DATA, so that whoever writes is alone on the wires. It writes while CLOCK is high; the address has to stand still then. It forgets without current.",
		"make": """
			@i<5 in ADDR{i}@{i+1}
			in WRITE@6 CLOCK@7
			@i<4 io DATA{i}@{i+8}
			out READY@12
			r:100k WRITE -
			r:100k CLOCK -
			@i<4 r:100k DATA{i} -
			not ADDR4 mine
			not WRITE reads
			BP-003(n=3,make=3) mine WRITE CLOCK we
			and mine reads oe
			nand WRITE CLOCK calm
			and mine calm READY
			ic_memory WE=we OE=oe [i<4 A{i}=ADDR{i} D{i}=DATA{i} Q{i}=DATA{i}]""",
		"tests": [["Writes and reads", "steps", "ADDR=3 DATA=10 WRITE=1 CLOCK^ ADDR=12 DATA=5 CLOCK^ DATA=~ WRITE=0 DATA?5 READY?1 ADDR=3 DATA?10 ADDR=12 DATA?5"],
			["Only at the clock", "steps", "ADDR=7 DATA=9 WRITE=1 CLOCK^ DATA=6 DATA=~ WRITE=0 DATA?9 WRITE=1 CLOCK=1 READY?0 CLOCK=0 READY?1"],
			["Not its address", "steps", "ADDR=2 DATA=15 WRITE=1 CLOCK^ ADDR=18 DATA=4 CLOCK^ READY?0 DATA=~ WRITE=0 DATA?0 ADDR=2 DATA?15 READY?1"],
			["Two on the wires", "steps", "ADDR=1 DATA=15 WRITE=1 CLOCK^ DATA=0 WRITE=1 I?<0.1 DATA?0 burnt?0"]]},
	"BP-039": {"name": "Fixed memory", "tier": 7, "stage": 7, "family": "memory", "purpose": "Eight numbers of four bits set with switches: they stand there without current and nothing can write over them.",
		"use": ["The recipe number for each kind of piece", "The first orders of a computer of your own"],
		"limits": "ADDR3 high is out of range: VALID is low and DATA lets go of its wires, as while ENABLE is low. So two of them make sixteen places. To change a number turn a switch.",
		"params": {"w0": [3, 0, 15, "Number 0"], "w1": [1, 0, 15, "Number 1"], "w2": [4, 0, 15, "Number 2"], "w3": [12, 0, 15, "Number 3"], "w4": [5, 0, 15, "Number 4"], "w5": [9, 0, 15, "Number 5"], "w6": [2, 0, 15, "Number 6"], "w7": [6, 0, 15, "Number 7"]},
		"make": """
			@i<4 in ADDR{i}@{i+1}
			in ENABLE@5
			@i<4 out DATA{i}@{i+6}
			out VALID@10
			r:100k ENABLE -
			not ADDR3 mine
			and mine ENABLE VALID
			ic_decoder A=ADDR0 B=ADDR1 C=ADDR2 E=VALID [i<8 Y{i}=y{i}]
			dip#{w0} [k<4 {k+1}=y0 {k+1}'=s{k}]
			dip#{w1} [k<4 {k+1}=y1 {k+1}'=s{k+4}]
			dip#{w2} [k<4 {k+1}=y2 {k+1}'=s{k+8}]
			dip#{w3} [k<4 {k+1}=y3 {k+1}'=s{k+12}]
			dip#{w4} [k<4 {k+1}=y4 {k+1}'=s{k+16}]
			dip#{w5} [k<4 {k+1}=y5 {k+1}'=s{k+20}]
			dip#{w6} [k<4 {k+1}=y6 {k+1}'=s{k+24}]
			dip#{w7} [k<4 {k+1}=y7 {k+1}'=s{k+28}]
			@k<32 d s{k} t{k%4}
			@k<4 r:10k t{k} -
			@k<4 tri t{k} VALID DATA{k}""",
		"tests": [["Every place", "table", "with ENABLE=1; VALID = ADDR < 8; DATA = VALID * ((ADDR == 0) * {w0} + (ADDR == 1) * {w1} + (ADDR == 2) * {w2} + (ADDR == 3) * {w3} + (ADDR == 4) * {w4} + (ADDR == 5) * {w5} + (ADDR == 6) * {w6} + (ADDR == 7) * {w7})"],
			["Keeps without current", "steps", "ENABLE=1 ADDR=3 DATA?{w3} off=2 ENABLE=1 ADDR=3 DATA?{w3} ENABLE=0 DATA?0 VALID?0"]]},
	"BP-040": {"name": "Instruction decoder", "tier": 7, "stage": 7, "family": "memory", "purpose": "Reads an instruction of the E8 and says what it is going to need, and whether there is such an instruction.",
		"use": ["A processor of your own that runs programs of the E8", "Shows what a computer is doing"],
		"limits": "For all 78 instructions. LENGTH is the number of its bytes. READS and WRITES mean the memory its address points to, not the stack. COMPUTES: the arithmetic unit is needed. An illegal one has all outputs low.",
		"make": """
			@i<8 in OPCODE{i}@{i+1}
			out VALID@9 LENGTH0@10 LENGTH1@11 READS@12 WRITES@13 COMPUTES@14 JUMPS@15 PORTS@16
			@i<4 not OPCODE{i} n{i}
			not OPCODE7 n7
			ic_decoder A=OPCODE4 B=OPCODE5 C=OPCODE6 E=n7 [i<8 Y{i}=y{i}]
			BP-003(n=3,make=3) OPCODE0 OPCODE1 OPCODE2 seven
			and OPCODE1 OPCODE2 six
			not seven s7
			and n3 s7 low7
			and y0 low7 v0
			and OPCODE3 n2 up4
			and y1 low7 v1
			and y1 up4 STORE
			and OPCODE3 OPCODE2 twelve
			not twelve less12
			and y2 less12 v2
			or y3 y4 v3
			not six s6
			BP-003(n=3,make=3) y5 n3 s6 v5
			and y6 n3 JUMPS
			BP-003(n=4,make=3) y7 n3 n2 n1 PORTS
			BP-004(n=4,make=3) v0 v1 STORE v2 w0
			BP-004(n=4,make=3) v3 v5 JUMPS PORTS w1
			or w0 w1 VALID
			// length 3: an address behind it
			or OPCODE1 OPCODE0 low2
			and v3 OPCODE0 far
			nor OPCODE0 OPCODE1 zero
			and v3 zero near
			// 11 12 14 16 of the loads
			BP-003(n=3,make=3) n2 n1 OPCODE0 l1
			BP-003(n=3,make=3) n2 OPCODE1 n0 l2
			and OPCODE2 n0 l4
			BP-004(n=3,make=3) l1 l2 l4 la
			and v1 la load
			or load far READS
			and STORE STORE WRITES
			BP-004(n=3,make=3) READS STORE JUMPS three
			// length 2: 10 13 15 and 55
			BP-003(n=3,make=3) n2 n1 n0 l0
			BP-003(n=3,make=3) n2 OPCODE1 OPCODE0 l3
			BP-003(n=3,make=3) OPCODE2 n1 OPCODE0 l5
			BP-004(n=3,make=3) l0 l3 l5 li
			and v1 li short
			and v5 l5 cpx
			BP-004(n=4,make=3) near short cpx PORTS two
			or two three LENGTH1
			not two t2
			and VALID t2 LENGTH0
			// 24 to 27
			BP-003(n=3,make=3) y2 n3 OPCODE2 step
			BP-004(n=3,make=3) v3 v5 step COMPUTES""",
		"tests": [["Every byte there is", "table", "VALID = (OPCODE < 7) | ((OPCODE > 15) & (OPCODE < 23)) | ((OPCODE > 23) & (OPCODE < 28)) | ((OPCODE > 31) & (OPCODE < 44)) | ((OPCODE > 47) & (OPCODE < 86)) | ((OPCODE > 95) & (OPCODE < 104)) | (OPCODE == 112) | (OPCODE == 113)"],
			["What it needs", "table", "READS = (OPCODE == 17) | (OPCODE == 18) | (OPCODE == 20) | (OPCODE == 22) | ((OPCODE > 47) & (OPCODE < 80) & (OPCODE % 2 == 1)); WRITES = (OPCODE > 23) & (OPCODE < 28); JUMPS = (OPCODE > 95) & (OPCODE < 104); PORTS = (OPCODE == 112) | (OPCODE == 113); COMPUTES = ((OPCODE > 35) & (OPCODE < 40)) | ((OPCODE > 47) & (OPCODE < 86))"],
			["How long it is", "table", "LENGTH = VALID * (1 + (PORTS | (OPCODE == 16) | (OPCODE == 19) | (OPCODE == 21) | (OPCODE == 85) | ((OPCODE > 47) & (OPCODE < 80) & (OPCODE % 4 == 0))) + 2 * (READS | WRITES | JUMPS))"]]},
}
