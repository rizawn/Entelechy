class_name BlueprintsTiming
extends RefCounted
## BP-041 to BP-050: time, order, turns and motors. See BlueprintBook.
## All of them stand still after a power cut and wait to be told.

const ALL: Dictionary = {
	"BP-041": {"name": "Timer", "tier": 8, "stage": 7, "family": "timing", "with": ["operator_panel", "machine_interface"], "purpose": "Counts time from START on and says when it is up.",
		"use": ["A furnace that has to stay hot for a while", "A mixer that runs for half a minute", "Waits before the next pump starts"],
		"limits": "START works when it rises. RESET ends it at any moment. ELAPSED is the time gone, in the same unit; the last tenth of a unit may be missing. After a power cut it stands at nothing and waits for START: a circuit without current remembers nothing.",
		"params": {"set": [5, 1, 255, "Time"], "unit": [1, 0, 4, "Counts in", ["0.1 s", "1 s", "5 s", "10 s", "20 s"]], "again": [0, 0, 1, "START while it runs", ["is ignored", "begins anew"]]},
		"make": """
			in START@1 RESET@2
			out RUNNING@3 DONE@4
			@i<8 out ELAPSED{i}@{i+5}
			r:100k START -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			or RESET fresh clear
			schmitt START s
			schmitt s go
			dff + go clear RUNNING idle
			?again=0 join zero idle
			?again=1 cf#0 go e
			?again=1 r:100k e -
			?again=1 d - e
			?again=1 schmitt e e1
			?again=1 schmitt e1 begin
			?again=1 or idle begin zero
			?unit=0 clock#7 c
			?unit=1 clock#4 c
			?unit=2 clock#2 c
			?unit=3 clock#1 c
			?unit=4 clock#0 c
			and RUNNING less busy
			ic_decade C=c R=zero EN=busy CO=full
			BP-014(n=8,make=4) CLOCK=c ENABLE=full RESET=zero [i<8 COUNT{i}=ELAPSED{i}]
			dip#{set%16} [i<4 {i+1}=+ {i+1}'=t{i}]
			dip#{set/16} [i<4 {i+1}=+ {i+1}'=t{i+4}]
			@i<8 r:10k t{i} -
			BP-008(n=8,make=4) LESS=less [i<8 A{i}=ELAPSED{i} B{i}=t{i}]
			not less over
			and RUNNING over DONE""",
		"tests": [["?unit=1 ?set<20 Runs out", "steps", "wait=0.3 START^ RUNNING?1 DONE?0 wait={set-1} DONE?0 ELAPSED?{set-1} wait=1.2 DONE?1 ELAPSED?{set} wait=2 DONE?1 ELAPSED?{set}"],
			["?unit=0 Runs out", "steps", "wait=0.3 START^ wait={set/10} DONE?0 wait=0.5 wait=1 DONE?1 ELAPSED?{set} RESET=1 DONE?0 ELAPSED?0"],
			["?unit=1 ?set>2 Called off", "steps", "wait=0.3 START^ wait=1.5 ELAPSED?1 RESET=1 RUNNING?0 ELAPSED?0 RESET=0 wait=2 RUNNING?0 ELAPSED?0"],
			["?unit=1 ?set>3 ?again=0 Started twice", "steps", "wait=0.3 START^ wait=2.2 ELAPSED?2 START^ wait=0.1 ELAPSED?2 RUNNING?1"], ["?unit=1 ?set>3 ?again=1 Started twice", "steps", "wait=0.3 START^ wait=2.2 ELAPSED?2 START^ wait=0.1 ELAPSED?0 RUNNING?1 wait=1.2 ELAPSED?1"],
			["?unit=1 ?set>2 After a power cut", "steps", "wait=0.3 START^ wait=2 off=1 wait=0.5 RUNNING?0 DONE?0 ELAPSED?0"]]},
	"BP-042": {"name": "Pulse of a set length", "tier": 8, "stage": 7, "family": "timing", "with": ["proximity_sensor", "machine_interface"], "purpose": "However long the trigger lasts, what comes out is as long as you set it.",
		"use": ["Opens a valve for five seconds for each batch", "Makes a short signal long enough to be seen"],
		"limits": "It begins when TRIGGER rises; a trigger that stays high gives one pulse. The length is right within a tenth. WIDTH may stay free; a voltage there changes the length: 1 V a tenth of it, 9 V more than double.",
		"params": {"width": [1, 0, 5, "Length", ["0.1 s", "1 s", "5 s", "10 s", "47 s", "100 s"]], "again": [0, 0, 1, "A trigger during the pulse", ["is ignored", "makes it longer"]]},
		"make": """
			in TRIGGER@1 WIDTH@2
			out PULSE@3 REST@4
			r:100k TRIGGER -
			rp:3k + WIDTH
			rp:4.99k WIDTH -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			schmitt TRIGGER s
			schmitt s go
			dff + go over PULSE REST
			rp:100k PULSE t
			ce#{width} t -
			opamp up WIDTH t
			r:10k up up1
			c:100n up1 -
			schmitt up1 up2
			schmitt up2 late
			or late fresh over
			?again=0 join empty REST
			?again=1 cf#0 go e
			?again=1 r:100k e -
			?again=1 d - e
			?again=1 schmitt e e1
			?again=1 schmitt e1 anew
			?again=1 or REST anew empty
			r:10 t u
			power_mosfet empty u -""",
		"tests": [["?width=1 One trigger", "steps", "WIDTH=~ wait=0.3 PULSE?0 TRIGGER=1 PULSE?1 wait=0.6 PULSE?1 wait=0.7 PULSE?0 wait=1 PULSE?0 REST?1 TRIGGER=0 wait=0.2 PULSE?0 TRIGGER^ PULSE?1 burnt?0"],
			["?width=1 ?again=0 A second one during the pulse", "steps", "WIDTH=~ wait=0.3 TRIGGER^ wait=0.6 TRIGGER^ PULSE?1 wait=0.6 PULSE?0"], ["?width=1 ?again=1 A second one during the pulse", "steps", "WIDTH=~ wait=0.3 TRIGGER^ wait=0.6 TRIGGER^ PULSE?1 wait=0.6 PULSE?1 wait=0.8 PULSE?0"],
			["?width=0 Short", "steps", "WIDTH=~ wait=0.3 TRIGGER^ PULSE?1 wait=0.3 PULSE?0"], ["?width=2 Long", "steps", "WIDTH=~ wait=0.3 TRIGGER^ wait=4 PULSE?1 wait=1.6 PULSE?0"],
			["?width=1 Length by voltage", "steps", "WIDTH=2V wait=0.3 TRIGGER^ PULSE?1 wait=0.3 PULSE?0 WIDTH=9V TRIGGER^ wait=1.6 PULSE?1 wait=1.6 PULSE?0"], ["?width=1 After a power cut", "steps", "WIDTH=~ wait=0.3 TRIGGER^ PULSE?1 off=1 wait=0.5 PULSE?0"]]},
	"BP-043": {"name": "Sequence control", "tier": 8, "stage": 7, "family": "timing", "with": ["operator_panel", "machine_interface", "signal_tower"], "purpose": "One step after the other. The next begins when the one before has said that it is done.",
		"use": ["Fill, heat, stir, empty", "Starts a works machine by machine"],
		"limits": "STEP counts from 0 and only means something while ENABLE is high: lead both to BP-010 for one signal a step. STEP_DONE has to go low before it counts again. A step that takes too long stops everything with FAULT, until STOP is pressed. It stops without remembering where it was.",
		"params": {"n": [4, 2, 8, "Steps"], "round": [0, 0, 1, "After the last", ["stops", "begins again"]], "limit": [2, 0, 4, "Longest step", ["no limit", "1 s", "5 s", "11 s", "52 s"]]},
		"make": """
			in START@1 STEP_DONE@2 STOP@3
			out STEP0@4 STEP1@5 STEP2@6 ENABLE@7 COMPLETE@8 FAULT@9
			r:100k START -
			r:100k STEP_DONE -
			r:100k STOP -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			or STOP fresh clear
			schmitt START s
			schmitt s s1
			schmitt STEP_DONE d0
			schmitt d0 done
			not FAULT fine
			BP-004(n=3,make=3) clear end FAULT halt
			dff fine s1 halt ENABLE idle
			or idle around zero
			BP-014(n=4,make=4) CLOCK=done ENABLE=ENABLE RESET=zero COUNT0=STEP0 COUNT1=STEP1 COUNT2=STEP2 COUNT3=c3
			BP-008(n=4,make=4) A0=STEP0 A1=STEP1 A2=STEP2 A3=c3 EQUAL=last B0=v{n%2} B1=v{n/2%2} B2=v{n/4%2} B3=v{n/8}
			join v0 -
			join v1 +
			?round=0 join end last
			?round=0 join around -
			?round=1 join end -
			?round=1 join around last
			or clear s1 forget
			BP-011(wins=1) last forget COMPLETE .
			?limit=0 join FAULT_NO -
			?limit=0 and FAULT_NO FAULT_NO FAULT
			?limit>0 r:100k ENABLE t
			?limit>0 ce#{limit} t -
			?limit>0 r:47 t u
			?limit>0 or idle done rest
			?limit>0 power_mosfet rest u -
			?limit>0 schmitt t t1
			?limit>0 schmitt t1 late
			?limit>0 BP-011(wins=1) late clear FAULT .""",
		"tests": [["?round=0 From the first to the last", "steps", "wait=0.3 ENABLE?0 START^ ENABLE?1 STEP?0 [i<n-1 STEP_DONE^ STEP?{i+1} ENABLE?1 COMPLETE?0] STEP_DONE^ ENABLE?0 COMPLETE?1 STEP_DONE^ ENABLE?0 START^ ENABLE?1 STEP?0 COMPLETE?0"],
			["?round=1 Round and round", "steps", "wait=0.3 START^ [i<n STEP?{i} STEP_DONE^] STEP?0 ENABLE?1 STEP_DONE^ STEP?1"],
			["Stops", "steps", "wait=0.3 START^ STEP_DONE^ STEP?1 STOP=1 ENABLE?0 STEP?0 START^ ENABLE?0 STOP=0 ENABLE?0 START^ ENABLE?1 FAULT?0"],
			["?limit=2 A step that never ends", "steps", "wait=0.3 START^ wait=4 STEP_DONE^ STEP?1 wait=4 FAULT?0 wait=2.5 FAULT?1 ENABLE?0 START^ ENABLE?0 STOP^ FAULT?0 START^ ENABLE?1"],
			["After a power cut", "steps", "wait=0.3 START^ STEP_DONE^ off=1 wait=0.3 ENABLE?0 STEP?0 FAULT?0"]]},
	"BP-044": {"name": "Three machines in a row", "tier": 8, "stage": 7, "family": "timing", "with": ["machine_interface", "operator_panel"], "purpose": "Lets three machines work one after the other on the same order, each only when it has its material.",
		"use": ["Crush, sieve, melt", "Press, cure, cut"],
		"limits": "Lead INPUT of each machine interface to READY and its DONE to COMPLETE. A machine without material is waited for: the yellow lamp on the board is lit. FAULT holds the machine whose turn it is; it goes on when FAULT is gone. STOP ends the order.",
		"params": {"round": [1, 0, 1, "After the third", ["stops", "begins again"]]},
		"make": """
			@i<3 in READY{i}@{i+1}
			@i<3 in COMPLETE{i}@{i+4}
			in START@7 STOP@8 FAULT@9
			@i<3 out MACHINE{i}@{i+10}
			@i<3 r:100k READY{i} -
			@i<3 r:100k COMPLETE{i} -
			r:100k START -
			r:100k STOP -
			r:100k FAULT -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			or STOP fresh clear
			clock#8 c
			@i<3 dff COMPLETE{i} c clear x{i} .
			@i<3 dff x{i} c clear y{i} z{i}
			@i<3 BP-003(n=3,make=3) x{i} z{i} on{i} e{i}
			@i<3 not e{i} k{i}
			@i<3 and on{i} k{i} stay{i}
			dff START c clear a0 .
			dff a0 c clear a1 na
			BP-004(n=3,make=3) on0 on1 on2 some
			not some none
			BP-003(n=3,make=3) a0 na none begin
			?round=1 BP-004(n=3,make=3) stay0 begin e2 d0
			?round=0 or stay0 begin d0
			or stay1 e0 d1
			or stay2 e1 d2
			@i<3 dff d{i} c clear on{i} .
			not FAULT fine
			@i<3 BP-003(n=3,make=3) on{i} READY{i} fine MACHINE{i}
			BP-004(n=3,make=3) MACHINE0 MACHINE1 MACHINE2 any
			not any still
			and some still waits
			r:1k waits l
			led:yellow l -""",
		"tests": [["In their order", "steps", "wait=0.3 READY=7 MACHINE?0 START^ MACHINE?1 COMPLETE1^ MACHINE?1 COMPLETE0^ MACHINE?2 COMPLETE1^ MACHINE?4 COMPLETE2^ MACHINE?{round}"],
			["No material", "steps", "wait=0.3 READY=5 START^ COMPLETE0^ MACHINE?0 wait=1 MACHINE?0 READY=7 MACHINE?2 READY=0 MACHINE?0"], ["Fault and stop", "steps", "wait=0.3 READY=7 START^ COMPLETE0^ FAULT=1 MACHINE?0 FAULT=0 MACHINE?2 STOP=1 MACHINE?0 STOP=0 MACHINE?0 START^ MACHINE?1"],
			["A long DONE counts once", "steps", "wait=0.3 READY=7 START^ COMPLETE=7 wait=0.5 MACHINE?2 COMPLETE=0 MACHINE?2"], ["After a power cut", "steps", "wait=0.3 READY=7 START^ off=1 READY=7 wait=0.3 MACHINE?0"]]},
	"BP-045": {"name": "Timetable for a machine", "tier": 8, "stage": 7, "family": "timing", "with": ["machine_interface", "operator_panel"], "purpose": "Runs a machine every so often for a set time, and once more when somebody asks.",
		"use": ["Blows down a boiler every five minutes", "Empties a buffer now and then", "Turns a pump that stands still too long"],
		"limits": "The time that counts is that of the works while it is awake and the board has current. While ENABLE is low the clock stands. What is due waits for READY and is done then; when it is due again before that, MISSED is lit until RESET, and it is done once, not twice.",
		"params": {"every": [10, 2, 255, "Every so many"], "unit": [0, 0, 2, "Counts in", ["1 s", "5 s", "10 s"]], "length": [1, 0, 5, "Runs for", ["0.1 s", "1 s", "5 s", "10 s", "47 s", "100 s"]]},
		"make": """
			in ENABLE@1 READY@2 REQUEST@3 RESET@4
			out RUN@5 DUE@6 MISSED@7
			r:100k ENABLE -
			r:100k READY +
			r:100k REQUEST -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			or RESET fresh clear
			?unit=0 clock#4 c
			?unit=1 clock#2 c
			?unit=2 clock#1 c
			ic_decade C=c R=clear EN=ENABLE CO=full
			or clear turn zero
			BP-014(n=8,make=4) CLOCK=c ENABLE=full RESET=zero [i<8 COUNT{i}=n{i}]
			dip#{every%16} [i<4 {i+1}=+ {i+1}'=t{i}]
			dip#{every/16} [i<4 {i+1}=+ {i+1}'=t{i+4}]
			@i<8 r:10k t{i} -
			BP-008(n=8,make=4) LESS=less [i<8 A{i}=n{i} B{i}=t{i}]
			not less now
			dff now c clear turn .
			and REQUEST ENABLE ask
			or turn ask want
			or RUN clear served
			BP-011(wins=1) want served DUE .
			dff DUE c clear old .
			and turn old again
			or again MISSED m
			dff m c clear MISSED .
			BP-003(n=3,make=3) DUE READY ENABLE go
			BP-042(width={length}) TRIGGER=go PULSE=RUN""",
		"tests": [["?every=10 ?unit=0 ?length=1 When it is due", "steps", "ENABLE=1 READY=1 wait=9.5 RUN?0 wait=1.2 RUN?1 DUE?0 wait=1.5 RUN?0 MISSED?0 wait=7 RUN?0 wait=1.4 RUN?1"],
			["?every=10 ?unit=0 ?length=1 Not ready", "steps", "ENABLE=1 READY=0 wait=11 RUN?0 DUE?1 MISSED?0 wait=10 MISSED?1 RUN?0 READY=1 RUN?1 DUE?0 wait=2 RUN?0 MISSED?1 RESET^ MISSED?0"],
			["?length=1 Asked for", "steps", "ENABLE=1 READY=1 wait=0.3 REQUEST^ RUN?1 wait=1.5 RUN?0 ENABLE=0 REQUEST^ wait=0.1 RUN?0"], ["?every=10 ?unit=0 Its clock stands", "steps", "ENABLE=1 READY=0 wait=5 ENABLE=0 wait=10 DUE?0 ENABLE=1 wait=6 DUE?1"],
			["After a power cut", "steps", "ENABLE=1 READY=0 wait=0.3 REQUEST^ DUE?1 off=1 ENABLE=1 wait=0.3 DUE?0 RUN?0"]]},
	"BP-046": {"name": "Who may go first", "tier": 8, "stage": 7, "family": "timing", "with": ["route_gate", "machine_interface"], "purpose": "Four want the same thing. One gets it and keeps it until it lets go, then the next.",
		"use": ["One crane for four machines", "A crossing of two tracks", "One pump for four tanks"],
		"limits": "Never two at once. Taking turns, everybody comes round; with a limit whoever keeps it too long goes to the end of the row. With fixed ranks REQUEST0 goes first and REQUEST3 may wait for ever. READY low means that the thing itself is out of order: nobody has it, and its owner gets it back.",
		"params": {"way": [0, 0, 1, "Order", ["in turns", "fixed ranks"]], "limit": [0, 0, 4, "Longest", ["no limit", "1 s", "5 s", "11 s", "52 s"]]}, "caps": [["way=1", "limit", 0]],
		"make": """
			@i<4 in REQUEST{i}@{i+1}
			in READY@5
			@i<4 out GRANT{i}@{i+6}
			out BUSY@10
			@i<4 r:100k REQUEST{i} -
			r:100k READY +
			clock#8 c
			r:100k + p
			ce:1u p -
			schmitt p fresh
			ic_decoder A=a B=b C=- E=+ [i<4 Y{i}=y{i}]
			@i<4 and y{i} REQUEST{i} h{i}
			BP-004(n=4,make=3) h0 h1 h2 h3 owned
			@i<4 and h{i} READY GRANT{i}
			and owned READY BUSY
			not owned free
			?way=0 BP-014(n=2,make=3) CLOCK=c ENABLE=next RESET=fresh COUNT0=a COUNT1=b
			?limit=0 ?way=0 join next free
			?limit>0 r:100k owned t
			?limit>0 ce#{limit} t -
			?limit>0 d t owned
			?limit>0 schmitt t t1
			?limit>0 schmitt t1 late
			?limit>0 dff late c fresh gone still
			?limit>0 and late still push
			?limit>0 or free push next
			?limit>0 r:10 t u
			?limit>0 power_mosfet gone u -
			?way=1 BP-033(first=1) REQUEST0 REQUEST1 REQUEST2 REQUEST3 + n0 n1 .
			?way=1 BP-013(n=2,make=3) DATA_IN0=n0 DATA_IN1=n1 CLOCK=c ENABLE=free RESET=fresh DATA_OUT0=a DATA_OUT1=b""",
		"tests": [["One at a time", "steps", "READY=1 wait=0.3 GRANT?0 BUSY?0 REQUEST2=1 GRANT?4 BUSY?1 REQUEST=15 GRANT?4 REQUEST=11 GRANT?{0-7*way+8} REQUEST=0 GRANT?0"],
			["?way=0 Everybody comes round", "steps", "READY=1 wait=0.3 REQUEST=15 wait=0.1 [i<8 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1] BUSY?1 REQUEST=1 GRANT?1 REQUEST=9 GRANT?1 REQUEST=8 GRANT?8 REQUEST=9 GRANT?8 REQUEST=1 GRANT?1"],
			["?way=1 By rank", "steps", "READY=1 wait=0.3 REQUEST=12 GRANT?4 REQUEST=13 GRANT?4 REQUEST=9 GRANT?1 REQUEST=8 GRANT?8"], ["Out of order", "steps", "READY=1 wait=0.3 REQUEST=2 GRANT?2 READY=0 GRANT?0 BUSY?0 REQUEST=3 GRANT?0 READY=1 GRANT?2"],
			["?limit=1 Too long", "steps", "READY=1 wait=0.3 REQUEST=3 GRANT?1 wait=1.3 GRANT?2 wait=1.3 GRANT?1 REQUEST=2 GRANT?2 wait=1.3 GRANT?2"]]},
	# ---- motors
	"BP-047": {"name": "Interlock for three motors", "tier": 8, "stage": 7, "family": "motors", "with": ["contactor", "machine_interface", "speed_sensor"], "purpose": "Only one of three motors may run, and the next one starts only when the one before really stands.",
		"use": ["Three drives on one shaft", "Three pumps on a cable that carries one", "A line that runs one way or the other"],
		"limits": "RUNNING has to come from the motor itself, RUN of a machine interface for instance, not from the order. A motor that does not do what it is told for two seconds, or runs without being told, raises FAULT and all stop. RESET works once all of them stand.",
		"make": """
			@i<3 in REQUEST{i}@{i+1}
			@i<3 in RUNNING{i}@{i+4}
			in STOP@7 RESET@8
			@i<3 out ENABLE{i}@{i+9}
			out FAULT@12
			@i<3 r:100k REQUEST{i} -
			@i<3 r:100k RUNNING{i} -
			r:100k STOP -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			BP-004(n=3,make=3) STOP FAULT fresh clear
			clock#8 c
			@i<3 or ENABLE{i} RUNNING{i} b{i}
			nor b1 b2 q0
			nor b0 b2 q1
			nor b0 b1 q2
			not REQUEST0 n0
			nor REQUEST0 REQUEST1 n1
			or n0 ENABLE1 r1
			or n1 ENABLE2 r2
			and REQUEST0 q0 d0
			BP-003(n=3,make=3) REQUEST1 q1 r1 d1
			BP-003(n=3,make=3) REQUEST2 q2 r2 d2
			@i<3 dff d{i} c clear ENABLE{i} .
			@i<3 xor ENABLE{i} RUNNING{i} w{i}
			BP-004(n=3,make=3) w0 w1 w2 wrong
			r:220k wrong t
			ce:10u t -
			d t wrong
			schmitt t t1
			schmitt t1 long
			not wrong right
			and RESET right ok
			or ok fresh rest
			BP-011(wins=1) long rest FAULT .""",
		"tests": [["One after the other", "steps", "wait=0.3 REQUEST=2 ENABLE?2 RUNNING=2 REQUEST=3 ENABLE?2 REQUEST=1 ENABLE?0 wait=0.5 ENABLE?0 RUNNING=0 ENABLE?1 RUNNING=1 FAULT?0"],
			["All three at once", "steps", "wait=0.3 REQUEST=7 ENABLE?1 RUNNING=1 wait=3 ENABLE?1 FAULT?0"], ["It does not start", "steps", "wait=0.3 REQUEST=4 ENABLE?4 wait=1 FAULT?0 wait=3 FAULT?1 ENABLE?0 REQUEST=0 RESET^ FAULT?0"],
			["It does not stop", "steps", "wait=0.3 REQUEST=1 RUNNING=1 wait=0.5 REQUEST=2 ENABLE?0 wait=4 FAULT?1 ENABLE?0 RESET^ FAULT?1 RUNNING=0 RESET^ FAULT?0 ENABLE?2"], ["Stop beats all", "steps", "wait=0.3 REQUEST=1 RUNNING=1 STOP=1 ENABLE?0 RUNNING=0 STOP=0 ENABLE?1"]]},
	"BP-048": {"name": "Two belts at one speed", "tier": 8, "stage": 7, "family": "motors", "with": ["speed_sensor", "motor_drive"], "purpose": "Measures how fast the first belt runs and turns the drive of the second until it runs as fast.",
		"use": ["Belts that hand pieces over", "A mill that follows the belt before it"],
		"limits": "Only for a motor behind a motor drive: DRIVE leads to its S. A motor straight on the line cannot be told a speed. Both speed sensors need the same scale. It takes a few seconds. FAULT: a sensor is cut off, or the drive gives all it has for five seconds and the second belt is still slow. It never drives without a reading.",
		"params": {"band": [1, 0, 2, "In step within", ["3 %", "6 %", "13 %"]]},
		"make": """
			in SPEED_A@1 SPEED_B@2 ENABLE@3
			out DRIVE@4 IN_STEP@5 FAULT@6
			r:22k SPEED_A -
			r:22k SPEED_B -
			r:100k ENABLE -
			rp:20k + z
			rp:1k z -
			opamp va z SPEED_A
			opamp vb z SPEED_B
			BP-003(n=3,make=3) va vb ENABLE go
			not go rest
			// the speed asked for in front, what is measured behind: the difference adds up in the capacitor
			rp:499k SPEED_B m
			cf:1u sum m
			opamp sum m SPEED_A
			r:1k sum m1
			relay A1=+ A2=k 11=m1 12=m
			npn b k -
			r:2.2k go b
			d k +
			r:10k sum o
			nmos rest o -
			opamp DRIVE DRIVE o
			// how far apart they are
			opamp a1 a1 SPEED_A
			rp:10k a1 h
			?band=0 rp:499k + h
			?band=1 rp:200k + h
			?band=2 rp:100k + h
			rp:10k a1 l
			?band=0 rp:499k l -
			?band=1 rp:200k l -
			?band=2 rp:100k l -
			opamp below SPEED_B h
			opamp above l SPEED_B
			BP-003(n=3,make=3) below above go IN_STEP
			rp:1k + f
			rp:10k f -
			opamp full f DRIVE
			not above slow
			BP-003(n=3,make=3) full slow go weak
			nand va vb lost
			and lost ENABLE cut
			or weak cut bad
			r:100k bad t
			ce:47u t -
			d t bad
			schmitt t t1
			schmitt t1 long
			or long cut FAULT""",
		"tests": [["Too slow, too fast", "steps", "ENABLE=1 SPEED_A=50% SPEED_B=50% wait=1 IN_STEP?1 FAULT?0 SPEED_B=30% wait=1 IN_STEP?0 DRIVE?>6V SPEED_B=70% wait=4 DRIVE?<4V IN_STEP?0 FAULT?0"],
			["The second belt is stuck", "steps", "ENABLE=1 SPEED_A=60% SPEED_B=0% wait=1.5 FAULT?0 wait=8 FAULT?1 DRIVE?>9V"], ["Sensor cut off", "steps", "ENABLE=1 SPEED_A=50% SPEED_B=40% wait=1 DRIVE?>4V SPEED_B=~ wait=0.3 DRIVE?<0.5V FAULT?1 SPEED_B=40% wait=0.3 FAULT?0"],
			["Switched off", "steps", "ENABLE=1 SPEED_A=50% SPEED_B=40% wait=1 ENABLE=0 wait=0.2 DRIVE?<0.5V FAULT?0 IN_STEP?0"]]},
	"BP-049": {"name": "Stall detector", "tier": 8, "stage": 7, "family": "motors", "with": ["speed_sensor", "current_sensor", "machine_interface"], "purpose": "Tells a motor that is stuck from one that is still starting, and from one that has no current.",
		"use": ["A crusher with a stone too many", "A belt whose drive has slipped off"],
		"limits": "TRIP: it is told to run, stands and draws much: take it off the line. FAULT: it is told to run and stands, whatever the reason, also when the speed sensor is cut off. Both stay until RESET. A motor nobody told to run is never stuck.",
		"params": {"slow": [1, 1, 8, "Stands below, tenths of the scale"], "heavy": [6, 2, 9, "Draws much above, tenths of the scale"], "grace": [2, 0, 3, "Time to start", ["0.1 s", "1 s", "5 s", "11 s"]]},
		"make": """
			in SPEED@1 CURRENT@2 RUN@3 RESET@4
			out FAULT@5 TRIP@6 READY@7
			r:22k SPEED -
			r:22k CURRENT -
			r:100k RUN -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			rp:300 + a
			rp:300 a hi
			rp:300 lo b
			rp:300 b -
			pot#{slow} lo ps hi
			pot#{heavy} lo ph hi
			opamp still SPEED ps
			opamp much ph CURRENT
			and RUN still stuck
			r:100k stuck t
			ce#{grace} t -
			d t stuck
			schmitt t t1
			schmitt t1 long
			or RESET fresh clear
			BP-011(wins=1) long clear FAULT fine
			and long much jam
			BP-011(wins=1) jam clear TRIP .
			and fine fine READY""",
		"tests": [["?grace=2 Starts in time", "steps", "RUN=0 SPEED=0% CURRENT=0% wait=7 FAULT?0 READY?1 RUN=1 CURRENT=90% wait=4 FAULT?0 SPEED={slow*10+15}% CURRENT=30% wait=4 FAULT?0 TRIP?0"],
			["?grace=2 Stuck", "steps", "wait=0.3 RUN=1 SPEED={slow*10+15}% CURRENT=30% wait=1 SPEED=0% CURRENT={heavy*10+5}% wait=3 TRIP?0 wait=4 TRIP?1 FAULT?1 READY?0 RUN=0 wait=0.5 TRIP?1 RESET^ TRIP?0 FAULT?0 READY?1"],
			["?grace=2 It has no current", "steps", "wait=0.3 RUN=1 SPEED=0% CURRENT=0% wait=7 FAULT?1 TRIP?0"], ["?grace=2 Sensor cut off", "steps", "wait=0.3 RUN=1 SPEED=95% CURRENT=10% wait=1 SPEED=~ wait=7 FAULT?1 TRIP?0"],
			["?grace=0 Quick", "steps", "wait=0.3 RUN=1 SPEED=80% wait=1 SPEED=0% CURRENT={heavy*10+5}% wait=0.4 TRIP?1"]]},
	"BP-050": {"name": "Motor starter", "tier": 8, "stage": 7, "family": "motors", "with": ["operator_panel", "contactor", "speed_sensor"], "purpose": "START and STOP for a motor behind a contactor. It holds itself, and it does not start again by itself.",
		"use": ["Any motor that is started by hand", "A pump that must not run on after a power cut"],
		"limits": "K1 works the coil of a contactor. STOP beats START. OVERLOAD or a motor that does not run in time after it was told to stop it with FAULT: press RESET, then START anew. Overload relays, fuses and breakers stay where they are; this board only tells them apart from a stop.",
		"params": {"answer": [2, 0, 2, "Waits for the motor", ["not at all", "1 s", "5 s"]]},
		"make": """
			in START@1 STOP@2 READY@3 OVERLOAD@4 RUNNING@5 RESET@6
			out CONTACTOR@7 FAULT@8 STOPPED@9
			r:100k START -
			r:100k STOP -
			r:100k READY +
			r:100k OVERLOAD -
			r:100k RUNNING -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			not READY nr
			BP-004(n=4,make=3) STOP fresh FAULT nr halt
			schmitt START s
			schmitt s go
			dff + go halt CONTACTOR STOPPED
			?answer=0 join late -
			?answer>0 not RUNNING quiet
			?answer>0 and CONTACTOR quiet mute
			?answer>0 r:100k mute t
			?answer>0 ce#{answer} t -
			?answer>0 d t mute
			?answer>0 schmitt t t1
			?answer>0 schmitt t1 late
			or OVERLOAD late bad
			not OVERLOAD cool
			and RESET cool ok
			or ok fresh rest
			BP-011(wins=0) bad rest FAULT .
			BP-020(kind=1) CONTACTOR""",
		"tests": [["Starts, holds, stops", "steps", "READY=1 wait=0.3 CONTACTOR?0 START^ CONTACTOR?1 K1?1 RUNNING=1 wait=2 CONTACTOR?1 STOP^ CONTACTOR?0 K1?0 STOPPED?1 FAULT?0 START=1 STOP=1 CONTACTOR?0 STOP=0 CONTACTOR?0 START=0 START=1 CONTACTOR?1"],
			["Overload", "steps", "READY=1 wait=0.3 START^ RUNNING=1 OVERLOAD=1 wait=0.1 CONTACTOR?0 FAULT?1 RESET^ FAULT?1 START^ CONTACTOR?0 OVERLOAD=0 RUNNING=0 START^ CONTACTOR?0 RESET^ FAULT?0 CONTACTOR?0 START^ CONTACTOR?1"],
			["?answer=2 The motor does not answer", "steps", "READY=1 wait=0.3 START^ wait=3 CONTACTOR?1 FAULT?0 wait=4 CONTACTOR?0 FAULT?1"], ["Not ready", "steps", "READY=0 wait=0.3 START^ CONTACTOR?0 READY=1 CONTACTOR?0 START^ CONTACTOR?1 READY=0 CONTACTOR?0"],
			["After a power cut", "steps", "READY=1 wait=0.3 START^ RUNNING=1 CONTACTOR?1 off=1 READY=1 wait=0.5 CONTACTOR?0 K1?0"]]},
}
