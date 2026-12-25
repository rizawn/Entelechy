class_name BlueprintsLogic
extends RefCounted
## BP-001 to BP-015: gates, sums, memories. Everything grows out of the first one. See BlueprintBook.

const WAYS: Array = ["MOSFETs", "transistors", "NAND chips", "chips of their own"]
const WAYS_4: Array = ["MOSFETs", "transistors", "NAND chips", "chips of their own", "one ready chip"]

const ALL: Dictionary = {
	"BP-001": {"name": "NAND", "tier": 1, "stage": 0, "purpose": "Low only while both inputs are high. Every other gate can be made of it.",
		"use": ["Two signals that must not both be there", "The brick of all other blueprints"],
		"limits": "Made of MOSFETs or transistors an open input counts as low. A chip wants every input connected.",
		"params": {"make": [0, 0, 2, "Made of", ["MOSFETs", "transistors", "a NAND chip"]]},
		"make": """
			in A@1 B@2
			out Y@3
			?make=0 pmos A Y +
			?make=0 pmos B Y +
			?make=0 nmos A Y m
			?make=0 nmos B m -
			?make<2 r:1M A -
			?make<2 r:1M B -
			?make=1 r:10k A a
			?make=1 r:10k B b
			?make=1 npn a Y m
			?make=1 npn b m -
			?make=1 r:1k + Y
			?make=2 nand A B Y""",
		"tests": [["Truth table", "table", "Y = !(A & B)"], ["Carries a load", "steps", "A=0 B=1 load=Y:10000 Y?1 A=1 Y?0"], ["No supply, no signal", "steps", "A=0 B=0 Y?1 supply=0V wait=1 Y?<1V"],
			["?make<2 Open inputs are low", "steps", "A=~ B=~ Y?1 B=1 Y?1"]]},
	"BP-002": {"name": "Inverter", "tier": 1, "stage": 0, "purpose": "Turns a signal round.",
		"use": ["TANK FULL becomes PUMP MAY RUN", "A contact that opens becomes a signal that rises"], "limits": "None of its own.",
		"params": {"make": [2, 0, 3, "Made of", WAYS]},
		"make": """
			in A@1
			out Y@2
			?make<3 BP-001(make={make}) A A Y
			?make=3 not A Y""",
		"tests": [["Truth table", "table", "Y = !A"]]},
	"BP-003": {"name": "AND", "tier": 1, "stage": 0, "purpose": "High while all of its inputs are.",
		"use": ["Power there AND material there", "Pump wanted AND water there", "Belt on AND room at its end"], "limits": "Two to six inputs.",
		"params": {"n": [2, 2, 6, "Inputs"], "make": [2, 0, 3, "Made of", WAYS]},
		"make": """
			@i<n in {$i}@{i+1}
			out Y@{n+1}
			@i<n-1 ?make<3 BP-001(make={make}) t{i} {$i+1} x{i}
			@i<n-1 ?make<3 BP-002(make={make}) x{i} t{i+1}
			@i<n-1 ?make=3 and t{i} {$i+1} t{i+1}
			join t0 A
			join t{n-1} Y""",
		"tests": [["?n=2 Truth table", "table", "Y = A & B"], ["?n=3 Truth table", "table", "Y = A & B & C"], ["?n=4 Truth table", "table", "Y = A & B & C & D"],
			["?n=5 Truth table", "table", "Y = A & B & C & D & E"], ["?n=6 Truth table", "table", "Y = A & B & C & D & E & F"]]},
	"BP-004": {"name": "OR", "tier": 1, "stage": 0, "purpose": "High while at least one of its inputs is.",
		"use": ["One lamp for several warnings", "Two buttons that start the same machine"], "limits": "Two to six inputs.",
		"params": {"n": [2, 2, 6, "Inputs"], "make": [2, 0, 3, "Made of", WAYS]},
		"make": """
			@i<n in {$i}@{i+1}
			out Y@{n+1}
			@i<n-1 ?make<3 BP-002(make={make}) t{i} a{i}
			@i<n-1 ?make<3 BP-002(make={make}) {$i+1} b{i}
			@i<n-1 ?make<3 BP-001(make={make}) a{i} b{i} t{i+1}
			@i<n-1 ?make=3 or t{i} {$i+1} t{i+1}
			join t0 A
			join t{n-1} Y""",
		"tests": [["?n=2 Truth table", "table", "Y = A | B"], ["?n=3 Truth table", "table", "Y = A | B | C"], ["?n=4 Truth table", "table", "Y = A | B | C | D"],
			["?n=5 Truth table", "table", "Y = A | B | C | D | E"], ["?n=6 Truth table", "table", "Y = A | B | C | D | E | F"]]},
	"BP-005": {"name": "XOR", "tier": 1, "stage": 0, "purpose": "High while its inputs differ. Four NAND do it.",
		"use": ["The sum of two bits", "Tells when a machine does not do what it is asked to"], "limits": "Two inputs.",
		"params": {"make": [2, 0, 3, "Made of", WAYS]},
		"make": """
			in A@1 B@2
			out Y@3
			?make<3 BP-001(make={make}) A B m
			?make<3 BP-001(make={make}) A m p
			?make<3 BP-001(make={make}) B m q
			?make<3 BP-001(make={make}) p q Y
			?make=3 xor A B Y""",
		"tests": [["Truth table", "table", "Y = A ^ B"]]},
	# ---- sums and choices
	"BP-006": {"name": "Half adder", "tier": 2, "stage": 2, "purpose": "Adds two bits.",
		"use": ["The first place of every sum", "What a counter does at each of its bits"], "limits": "It has no input for a carry.",
		"params": {"make": [2, 0, 3, "Made of", WAYS]},
		"make": """
			in A@1 B@2
			out SUM@3 CARRY@4
			BP-005(make={make}) A B SUM
			BP-003(make={make}) A B CARRY""",
		"tests": [["Truth table", "table", "SUM = A ^ B; CARRY = A & B"]]},
	"BP-007": {"name": "Full adder", "tier": 2, "stage": 2, "purpose": "Adds two numbers and the carry from the place before.",
		"use": ["Sums of any width, one beside the other", "Two counters added up"], "limits": "From four bits on it has more signals than a housing has screws: use it inside a bigger board.",
		"params": {"n": [1, 1, 8, "Bits"], "make": [2, 2, 4, "Made of", ["NAND chips", "chips of their own", "adder chips"]]}, "caps": [["n%4!=0", "make", 3]],
		"make": """
			?n=1 in A@1 B@2 CARRY_IN@3
			?n=1 out SUM@4 CARRY_OUT@5
			?n>1 @i<n in A{i}@{i+1}
			?n>1 @i<n in B{i}@{n+i+1}
			?n>1 @i<n out SUM{i}@{2*n+i+1}
			?n>1 in CARRY_IN@{3*n+1}
			?n>1 out CARRY_OUT@{3*n+2}
			@i<n ?make<4 BP-006(make={make}) A{i} B{i} x{i} g{i}
			@i<n ?make<4 BP-006(make={make}) x{i} c{i} SUM{i} p{i}
			@i<n ?make<4 BP-004(make={make}) g{i} p{i} c{i+1}
			@j<n/4 ?make=4 ic_adder CI=c{j*4} CO=c{j*4+4} [i<4 A{i}=A{j*4+i} B{i}=B{j*4+i} S{i}=SUM{j*4+i}]
			join c0 CARRY_IN
			join c{n} CARRY_OUT
			?n=1 join A0 A
			?n=1 join B0 B
			?n=1 join SUM0 SUM""",
		"tests": [["Every sum", "table", "A + B + CARRY_IN == SUM + CARRY_OUT * {2^n}"]]},
	"BP-008": {"name": "Comparator", "tier": 2, "stage": 4, "purpose": "Tells which of two numbers is greater, or that they are equal.",
		"use": ["Pieces counted against pieces wanted", "A level that became a number against its limit"], "limits": "Whole numbers without a sign. Exactly one of its outputs is high.",
		"params": {"n": [4, 1, 8, "Bits"], "make": [3, 2, 4, "Made of", ["NAND chips", "chips of their own", "comparator chips"]]}, "caps": [["n%4!=0", "make", 3]],
		"make": """
			@i<n in A{i}@{i+1}
			@i<n in B{i}@{n+i+1}
			out GREATER@{2*n+1} EQUAL@{2*n+2} LESS@{2*n+3}
			@i<n ?make<4 BP-002(make={make}) B{i} b{i}
			@i<n ?make<4 BP-003(make={make}) A{i} b{i} g{i}
			@i<n ?make<4 BP-005(make={make}) A{i} B{i} d{i}
			@i<n ?make<4 BP-002(make={make}) d{i} e{i}
			@i<n-1 ?make<4 BP-003(make={make}) e{i+1} w{i} h{i+1}
			@i<n-1 ?make<4 BP-004(make={make}) g{i+1} h{i+1} w{i+1}
			@i<n-1 ?make<4 BP-003(make={make}) e{i+1} s{i} s{i+1}
			?make<4 BP-004(make={make}) GREATER EQUAL o
			?make<4 BP-002(make={make}) o LESS
			?make<4 join g0 w0
			?make<4 join e0 s0
			?make<4 join w{n-1} GREATER
			?make<4 join s{n-1} EQUAL
			?make=4 ic_comparator E=u EQ=EQUAL GT=g1 LT=l1 [i<4 A{i}=A{i} B{i}=B{i}]
			?make=4 ?n=8 ic_comparator E=+ EQ=u GT=g2 LT=l2 [i<4 A{i}=A{i+4} B{i}=B{i+4}]
			?make=4 ?n=8 or g1 g2 GREATER
			?make=4 ?n=8 or l1 l2 LESS
			?make=4 ?n=4 join u +
			?make=4 ?n=4 join g1 GREATER
			?make=4 ?n=4 join l1 LESS""",
		"tests": [["Every pair", "table", "GREATER = A > B; EQUAL = A == B; LESS = A < B"]]},
	"BP-009": {"name": "Selector, 2 to 1", "tier": 2, "stage": 4, "purpose": "Passes A on while SELECT is low and B while it is high.",
		"use": ["By hand or by itself", "One display for two sensors"], "limits": "Digital signals only. From five channels on it is a module.",
		"params": {"n": [1, 1, 8, "Channels"], "make": [2, 0, 3, "Made of", ["MOSFETs", "transistors", "NAND chips", "selector chips"]]},
		"make": """
			?n=1 in A@1 B@2 SELECT@3
			?n=1 out Y@4
			?n>1 @i<n in A{i}@{i+1}
			?n>1 @i<n in B{i}@{n+i+1}
			?n>1 @i<n out Y{i}@{2*n+i+2}
			?n>1 in SELECT@{2*n+1}
			?make<3 BP-002(make={make}) SELECT s
			@i<n ?make<3 BP-001(make={make}) A{i} s a{i}
			@i<n ?make<3 BP-001(make={make}) B{i} SELECT b{i}
			@i<n ?make<3 BP-001(make={make}) a{i} b{i} Y{i}
			@j<n+3/4 ?make=3 ic_mux S=SELECT E=+ [i<4 {i+1}A=A{j*4+i} {i+1}B=B{j*4+i} {i+1}Y=Y{j*4+i}]
			@i<8 ?i>=n join A{i} -
			@i<8 ?i>=n join B{i} -
			?n=1 join A0 A
			?n=1 join B0 B
			?n=1 join Y0 Y""",
		"tests": [["Every row", "table", "Y = A * (1 - SELECT) + B * SELECT"]]},
	"BP-010": {"name": "Decoder, 2 to 4", "tier": 2, "stage": 4, "purpose": "A number of two bits raises one of four outputs. While ENABLE is low all are low.",
		"use": ["Chooses one of four belts", "Addresses one of four devices"], "limits": "All outputs are low when it is not enabled.",
		"params": {"make": [2, 2, 4, "Made of", ["NAND chips", "chips of their own", "a decoder chip"]]},
		"make": """
			in A0@1 A1@2 ENABLE@3
			@i<4 out Y{i}@{i+4}
			?make<4 BP-002(make={make}) A0 a0
			?make<4 BP-002(make={make}) A1 b0
			@i<4 ?make<4 BP-003(n=3,make={make}) a{i%2} b{i/2} ENABLE Y{i}
			?make<4 join a1 A0
			?make<4 join b1 A1
			?make=4 ic_decoder A=A0 B=A1 C=- E=ENABLE [i<4 Y{i}=Y{i}]""",
		"tests": [["Every row", "table", "Y0 = ENABLE & (A == 0); Y1 = ENABLE & (A == 1); Y2 = ENABLE & (A == 2); Y3 = ENABLE & (A == 3)"]]},
	# ---- memory
	"BP-011": {"name": "Set-reset latch", "tier": 3, "stage": 4, "purpose": "Remembers which of its two inputs was high last.",
		"use": ["Start and stop buttons", "An alarm that stays until somebody has seen it"],
		"limits": "Inputs work while they are high. Both at once: Q and Q_BAR are both high and the one that is let go last decides; or, by its setting, RESET wins. It forgets without current and may start either way: give it a RESET first.",
		"params": {"wins": [0, 0, 1, "Both inputs high", ["both outputs high", "RESET wins"]], "make": [2, 0, 2, "Made of", ["MOSFETs", "transistors", "NAND chips"]]},
		"make": """
			in SET@1 RESET@2
			out Q@3 Q_BAR@4
			?wins=0 BP-002(make={make}) SET s
			?wins=1 BP-001(make={make}) SET r s
			BP-002(make={make}) RESET r
			BP-001(make={make}) s Q_BAR Q
			BP-001(make={make}) r Q Q_BAR""",
		"tests": [["Sets, holds, resets", "steps", "RESET=1 RESET=0 Q?0 Q_BAR?1 SET=1 Q?1 Q_BAR?0 SET=0 Q?1 RESET=1 Q?0 RESET=0 Q?0 Q_BAR?1 SET^3 Q?1 RESET^2 Q?0"],
			["?wins=0 Both at once", "steps", "SET=1 RESET=1 Q?1 Q_BAR?1 RESET=0 Q?1 Q_BAR?0 SET=0 Q?1"], ["?wins=1 Both at once", "steps", "SET=1 RESET=1 Q?0 Q_BAR?1 SET=0 RESET=0 Q?0"],
			["Without current it forgets", "steps", "SET=1 SET=0 Q?1 off=1 RESET=1 RESET=0 Q?0"]]},
	"BP-012": {"name": "D flip-flop", "tier": 3, "stage": 4, "purpose": "Takes D over at the moment CLOCK rises and keeps it until the next time. RESET clears it at any moment.",
		"use": ["One bit of a register", "Takes a slow signal over in step with the others"],
		"limits": "D has to stand still while CLOCK rises. What changes in that very moment is taken old or new, never half. Two latches in a row: the first is open while CLOCK is low, the second while it is high.",
		"params": {"make": [2, 2, 3, "Made of", ["NAND chips", "a flip-flop chip"]]},
		"make": """
			in D@1 CLOCK@2 RESET@3
			out Q@4
			?make=2 BP-002 CLOCK c
			?make=2 BP-002 D d
			?make=2 BP-003 D c s1
			?make=2 BP-003 d c z1
			?make=2 BP-004 z1 RESET r1
			?make=2 BP-011(wins=1) s1 r1 m w
			?make=2 BP-003 m CLOCK s2
			?make=2 BP-003 w CLOCK z2
			?make=2 BP-004 z2 RESET r2
			?make=2 BP-011(wins=1) s2 r2 Q .
			?make=3 dff D CLOCK RESET Q .""",
		"tests": [["Only the edge counts", "steps", "RESET=1 RESET=0 Q?0 D=1 Q?0 CLOCK=1 Q?1 D=0 Q?1 CLOCK=0 Q?1 CLOCK=1 Q?0 D=1 Q?0 CLOCK=0 Q?0 CLOCK^ Q?1 CLOCK^3 Q?1"],
			["Reset wins", "steps", "D=1 CLOCK^ Q?1 RESET=1 Q?0 CLOCK^ Q?0 RESET=0 Q?0 CLOCK^ Q?1"], ["Without current it forgets", "steps", "D=1 CLOCK^ Q?1 off=1 RESET=1 RESET=0 Q?0"]]},
	"BP-013": {"name": "Register", "tier": 3, "stage": 4, "purpose": "Keeps a number. Takes DATA_IN over when CLOCK rises while ENABLE is high.",
		"use": ["Holds the reading of a sensor", "Keeps how many pieces are wanted", "A place in a computer"], "limits": "With eight bits it is a module. It forgets without current.",
		"params": {"n": [4, 1, 8, "Bits"], "make": [3, 2, 4, "Made of", ["NAND chips", "flip-flop chips", "a register chip"]]}, "caps": [["n%4!=0", "make", 3]],
		"make": """
			@i<n in DATA_IN{i}@{i+1}
			in CLOCK@{n+1} ENABLE@{n+2} RESET@{n+3}
			@i<n out DATA_OUT{i}@{n+i+4}
			?make<4 ?n>1 BP-009(n={n},make={make}) SELECT=ENABLE [i<n A{i}=DATA_OUT{i} B{i}=DATA_IN{i} Y{i}=y{i}]
			?make<4 ?n=1 BP-009(n=1,make={make}) A=DATA_OUT0 B=DATA_IN0 SELECT=ENABLE Y=y0
			@i<n ?make<4 BP-012(make={make}) y{i} CLOCK RESET DATA_OUT{i}
			?make=4 ?n=4 ic_register C=CLOCK LD=ENABLE R=RESET OE=+ [i<4 D{i}=DATA_IN{i} Q{i}=DATA_OUT{i}]
			?make=4 ?n=8 ic_register_8 C=CLOCK LD=ENABLE R=RESET OE=+ [i<8 D{i}=DATA_IN{i} Q{i}=DATA_OUT{i}]""",
		"tests": [["Takes and holds", "steps", "RESET=1 RESET=0 DATA_OUT?0 ENABLE=1 DATA_IN={2^n-1} DATA_OUT?0 CLOCK^ DATA_OUT?{2^n-1} DATA_IN=0 DATA_OUT?{2^n-1} CLOCK^ DATA_OUT?0 DATA_IN=1 CLOCK^ DATA_OUT?1"],
			["Not enabled it keeps", "steps", "ENABLE=1 DATA_IN=1 CLOCK^ ENABLE=0 DATA_IN=0 CLOCK^3 DATA_OUT?1 RESET=1 DATA_OUT?0"],
			["?n=4 Every number", "steps", "ENABLE=1 [i<14 DATA_IN={i+2} CLOCK^ DATA_OUT?{i+2}]"],
			["Without current it forgets", "steps", "ENABLE=1 DATA_IN=1 CLOCK^ DATA_OUT?1 off=1 RESET=1 RESET=0 DATA_OUT?0"]]},
	"BP-014": {"name": "Counter", "tier": 3, "stage": 4, "purpose": "Counts how often CLOCK rises while ENABLE is high. After its highest number comes 0; OVERFLOW is high at the highest.",
		"use": ["Counts pieces on a belt", "Counts how often a machine ran", "Lead OVERFLOW to ENABLE of a second one for more bits"], "limits": "It forgets without current. With more than eight signals out it is a module.",
		"params": {"n": [4, 1, 8, "Bits"], "make": [3, 2, 4, "Made of", ["NAND chips", "chips of their own", "counter chips"]]}, "caps": [["n%4!=0", "make", 3]],
		"make": """
			in CLOCK@1 ENABLE@2 RESET@3
			@i<n out COUNT{i}@{i+4}
			out OVERFLOW@{n+4}
			@i<n ?make<4 BP-006(make={make}) COUNT{i} c{i} s{i} c{i+1}
			@i<n ?make<4 BP-012(make={make}) s{i} CLOCK RESET COUNT{i}
			@j<n/4 ?make=4 ic_counter C=CLOCK R=RESET EN=c{j*4} LD=- CO=c{j*4+4} [i<4 D{i}=- Q{i}=COUNT{j*4+i}]
			join c0 ENABLE
			join c{n} OVERFLOW""",
		"tests": [["Counts and comes round", "steps", "RESET=1 RESET=0 COUNT?0 ENABLE=1 CLOCK^ COUNT?1 CLOCK^{2^n-2} COUNT?{2^n-1} OVERFLOW?1 CLOCK^ COUNT?0 OVERFLOW?0"],
			["Not enabled it waits", "steps", "RESET=1 RESET=0 ENABLE=1 CLOCK^ ENABLE=0 CLOCK^5 COUNT?1 OVERFLOW?0 RESET=1 COUNT?0"], ["Without current it forgets", "steps", "ENABLE=1 CLOCK^ off=1 RESET=1 RESET=0 COUNT?0"]]},
	"BP-015": {"name": "Clock divider", "tier": 3, "stage": 4, "purpose": "Makes a slow clock out of a fast one: half, a quarter, an eighth ... of its pace.",
		"use": ["Reads a sensor once a second", "Steps through the parts of a process"], "limits": "It divides by 2, 4, 8 ... 256. No clock in, no clock out: it stands still where it was.",
		"params": {"n": [3, 1, 8, "Halvings"], "make": [3, 2, 4, "Made of", ["NAND chips", "chips of their own", "counter chips"]]}, "caps": [["n%4!=0", "make", 3]],
		"make": """
			in CLOCK_IN@1 ENABLE@2 RESET@3
			out CLOCK_OUT@4 TICK@5
			BP-014(n={n},make={make}) CLOCK=CLOCK_IN ENABLE=ENABLE RESET=RESET OVERFLOW=TICK COUNT{n-1}=CLOCK_OUT""",
		"tests": [["Divides", "steps", "RESET=1 RESET=0 ENABLE=1 CLOCK_OUT?0 CLOCK_IN^{2^n/2} CLOCK_OUT?1 CLOCK_IN^{2^n/2-1} CLOCK_OUT?1 TICK?1 CLOCK_IN^ CLOCK_OUT?0 TICK?0 CLOCK_IN^{2^n/2} CLOCK_OUT?1"],
			["Waits without a clock", "steps", "RESET=1 RESET=0 ENABLE=1 CLOCK_IN^{2^n/2} wait=2 CLOCK_OUT?1 ENABLE=0 CLOCK_IN^{2^n} CLOCK_OUT?1 RESET=1 CLOCK_OUT?0"]]},
}
