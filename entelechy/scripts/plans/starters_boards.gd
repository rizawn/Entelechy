class_name StartersBoards
extends RefCounted
## The first programs of processors: a computer, a microcontroller on a board and the three controllers that come with a
## board built in. "program" names one of ProgramBook, "const" the constants in it that a setting changes. See Starters.

const SENSOR: String = "Below half a volt the sensor counts as broken or its wire as cut. "
const LINK: String = "A data cable"

const ALL: Dictionary = {
	"ST-B1": {"name": "Blink", "lang": "asm", "level": 1, "for": {"microcontroller": {}, "sensor_controller": {}}, "program": "blink", "does": "P0 blinks once a second, P6 grows bright and dark again. The first program for every new board: it shows that supply, program and pins are right.",
		"needs": ["Supply", "A lamp with its resistor at P0"], "gives": ["P0 and P6"], "fails": "Dark: look at the supply first, then whether the program was loaded.", "tests": [["It blinks", "wait=0.1 P0?1 wait=0.6 P0?0 wait=0.5 P0?1"]]},
	"ST-B2": {"name": "Keep between two marks", "lang": "asm", "level": 2, "for": {"microcontroller": {}, "motor_controller": {}, "sensor_controller": {}}, "program": "tank", "const": {"LOW": "{low*204/100+26}", "HIGH": "{high*204/100+26}"},
		"does": "A sensor at A0 starts and stops what hangs at P0. Between the two marks all stays as it is, so nothing flutters.", "needs": ["Supply", "A sensor of 1 to 9 V at A0", "A pump at relay K1 (P0); on a bare board a transistor or relay at P0"], "gives": ["P0, and the same at P6 for a motor drive"], "fails": SENSOR + "Then it stays off: never fill what cannot be seen.",
		"params": {"low": [25, 5, 80, "Begins below, %"], "high": [90, 20, 99, "Stops at, %"]}, "rule": [["low+5<high", "The two marks are too close"]],
		"tests": [["Between the marks all stays", "A0={low-3}% wait=2 P0?1 A0={low+3}% wait=2 P0?1 A0={high+1}% wait=2 P0?0 A0={low+3}% wait=2 P0?0"], ["A cut wire", "A0={low-3}% wait=2 P0?1 A0=~ wait=2 P0?0"]]},
	"ST-B3": {"name": "Run for a while", "lang": "asm", "level": 2, "for": {"microcontroller": {}, "sensor_controller": {}}, "program": "pulse", "does": "A pulse at P4 switches P0 on for five seconds. It uses an interrupt, so no pulse is missed.",
		"needs": ["Supply", "A button or sensor at P4"], "gives": ["P0"], "fails": "Another pulse meanwhile begins the five seconds anew.", "tests": [["Five seconds", "wait=1 P0?0 P4^ wait=1 P0?1 wait=3 P0?1 wait=3 P0?0"], ["Anew", "wait=1 P4^ wait=4 P4^ wait=4 P0?1 wait=3 P0?0"]]},
	"ST-B4": {"name": "Count and stop", "lang": "asm", "level": 3, "for": {"microcontroller": {}, "industrial_controller": {}, "motor_controller": {}}, "program": "count_stop", "does": "Counts the pulses at P4 and switches P0 off after twelve. An order over the data cable begins again.",
		"needs": ["Supply", "A proximity sensor at P4", "The belt at relay K1 (P0)"], "gives": ["P0", "The number over the data cable"], "fails": "No pulses: it runs on, for it has seen nothing. After a power cut it begins at zero.", "tests": [["Twelve", "wait=1 P0?1 P4^11 wait=1 P0?1 P4^ wait=1 P0?0"], ["An order begins again", "wait=1 P4^12 wait=1 P0?0 HEAR=1 wait=1 P0?1"]]},
	"ST-B5": {"name": "Tell four readings", "lang": "asm", "level": 1, "for": {"sensor_controller": {}, "microcontroller": {}}, "program": "report", "does": "Sends what stands at A0 to A3 to everyone on the data cable, once a second.",
		"needs": ["Supply", "Sensors at A0 to A3", LINK], "gives": ["A message: 255, then four numbers"], "fails": "A broken sensor is sent as 0, and who listens can tell.", "tests": [["What it sends", "A0=100 A1=50 A2=0 A3=255 wait=0.5 SAID?255 wait=1 SAID?255,100,50,0,254"]]},
	"ST-B6": {"name": "Lamp when something is wrong", "lang": "asm", "level": 2, "for": {"sensor_controller": {}, "industrial_controller": {}}, "does": "Looks at four sensors. P0 is on while one of them is too high, P1 while one is broken.",
		"needs": ["Supply", "Sensors at A0 to A3; bridge an input nobody uses to one in use", "Lamps at P0 and P1"], "gives": ["P0 too high", "P1 broken"], "fails": SENSOR + "P1 says so.", "params": {"high": [80, 5, 99, "Too high above, %"]},
		"text": """
			; Looks at four sensors: P0 is on while one is too high, P1 while one is broken.
			LIMIT = {high*204/100+26}          ; {high} % of the scale: 1 V and a part of 8 V
			DEAD  = 13                ; less than half a volt: broken, or its wire is cut
			        LDA #0b00000011   ; P0 and P1 are outputs
			        OUT 1
			loop:   LDA #0
			        STA found
			        IN 2              ; A0
			        JSR look
			        IN 3
			        JSR look
			        IN 4
			        JSR look
			        IN 5
			        JSR look
			        LDA found
			        OUT 0
			        JMP loop
			look:   CMP #DEAD         ; C is set when A is less
			        JC dead
			        CMP #LIMIT
			        JC well
			        LDA found
			        OR #0b00000001
			        STA found
			        RET
			dead:   LDA found
			        OR #0b00000010
			        STA found
			well:   RET
			found = 0x800
			""",
		"tests": [["All well", "A0={high-1}% A1=50 A2=50 A3=50 wait=1 P0?0 P1?0"], ["One too high", "A0=50 A1=50 A2={high+1}% A3=50 wait=1 P0?1 P1?0"], ["One broken", "A0=50 A1=50 A2=50 A3=~ wait=1 P0?0 P1?1"]]},
	"ST-B7": {"name": "Four limits", "lang": "asm", "level": 3, "for": {"sensor_controller": {}, "industrial_controller": {}}, "program": "factory", "const": {"ON": "{on*204/100+26}", "OFF": "{off*204/100+26}"}, "does": "Four sensors, four outputs: each is on while its sensor is above the mark. An order over the data cable stops or releases all.",
		"needs": ["Supply", "Sensors at A0 to A3", "What they switch at P0 to P3 (relays K1 to K4)"], "gives": ["P0 to P3", "Readings and outputs over the data cable"], "fails": SENSOR + "Its output is off then.", "params": {"on": [30, 10, 95, "On above, %"], "off": [20, 1, 90, "Off below, %"]}, "rule": [["off<on", "Off has to lie below on"]],
		"tests": [["Each by itself", "A0={on+2}% A1=2% A2={on+2}% A3=2% wait=1 P0?1 P1?0 P2?1 P3?0 A0={off-1}% wait=1 P0?0 P2?1"], ["Stop all", "A0={on+2}% wait=1 P0?1 HEAR=2 wait=1 P0?0 HEAR=1 wait=1 P0?1"]]},
	"ST-B8": {"name": "Start and stop", "lang": "asm", "level": 1, "for": {"motor_controller": {}, "industrial_controller": {"start": 4, "stop": 5}}, "does": "A button starts the machine at relay K1 and it stays on until the other one is pressed.",
		"needs": ["Supply", "START: 5 V while it is pressed", "STOP: 5 V while nobody presses it, so a cut wire stops too"], "gives": ["K1 (P0)"], "fails": "A cut wire at STOP: it stops. After a power cut it waits for START.", "params": {"start": [1, 1, 5, "START at pin P"], "stop": [2, 1, 5, "STOP at pin P"]}, "rule": [["start!=stop", "Both buttons are at the same pin"]],
		"text": """
			; START at P{start}, STOP at P{stop} (high while nobody presses it), the machine at P0.
			START = {2^start}
			STOP  = {2^stop}
			        LDA #1            ; P0 is an output
			        OUT 1
			loop:   IN 0
			        AND #STOP
			        JZ set            ; pressed, or its wire is cut: A is 0
			        IN 0
			        AND #START
			        JNZ on
			        IN 0              ; nobody presses: P0 stays as it is
			        AND #1
			        JZ set
			on:     LDA #1
			set:    OUT 0
			        JMP loop
			""",
		"tests": [["It stays on", "P{stop}=1 wait=0.2 P0?0 P{start}^ wait=0.2 P0?1 P{stop}=0 wait=0.2 P0?0 P{stop}=1 wait=0.2 P0?0"], ["Both: stop wins", "P{stop}=0 P{start}=1 wait=0.2 P0?0"]]},
	"ST-B9": {"name": "Hold a speed", "lang": "asm", "level": 3, "for": {"motor_controller": {}}, "program": "speed", "does": "Gives a motor drive more or less until the speed at A0 is the one at A1.", "needs": ["Supply", "A speed sensor at A0", "The wanted speed as 0 to 10 V at A1", "P6 to S of a motor drive"], "gives": ["P6, 0 to 10 V"], "fails": SENSOR + "Then it stops: without a reading it would race.",
		"tests": [["More when too slow", "A1=200 A0=100 wait=3 PWM?>10"], ["Less when too fast", "A1=200 A0=100 wait=5 A0=255 wait=20 PWM?0"], ["No reading", "A1=200 A0=100 wait=3 A0=0 wait=1 PWM?0"]]},
	"ST-BA": {"name": "Stop at a limit", "lang": "asm", "level": 2, "for": {"motor_controller": {}, "microcontroller": {}}, "program": "stop", "const": {"LIMIT": "{high*204/100+26}"}, "does": "K1 is on until a sensor passes its limit. Then it goes off and stays off until the controller is switched off and on.",
		"needs": ["Supply", "A sensor for heat, speed or pressure at A0", "The machine at relay K1 (P0)"], "gives": ["K1 (P0)"], "fails": SENSOR + "That stops it as well.", "params": {"high": [80, 5, 99, "Limit, %"]}, "tests": [["Once is enough", "A0=30% wait=0.5 P0?1 A0={high+1}% wait=0.5 P0?0 A0=30% wait=1 P0?0"], ["A cut wire", "A0=30% wait=0.5 P0?1 A0=~ wait=0.5 P0?0"]]},
	"ST-BB": {"name": "Go when all is ready", "lang": "asm", "level": 1, "for": {"industrial_controller": {}}, "does": "Lets a machine run while it has material and room, and calls when it reports a fault.",
		"needs": ["Supply", "Post 5 (P4): INPUT of a machine interface", "Post 6 (P5): its SPACE", "Post 7 (P6): its FAULT"], "gives": ["K1 (P0) to its ENABLE", "K2 (P1) to a lamp or horn"], "fails": "A cut wire reads low: the machine stands.",
		"text": """
			; P4 material is there, P5 there is room, P6 a fault. K1 lets it run, K2 calls.
			        LDA #0b00000011   ; P0 and P1 are outputs
			        OUT 1
			loop:   IN 0
			        AND #0b01000000   ; a fault?
			        JNZ call
			        IN 0
			        AND #0b00110000   ; both have to be there
			        CMP #0b00110000
			        JNZ rest
			        LDA #0b00000001
			        JMP set
			call:   LDA #0b00000010
			        JMP set
			rest:   LDA #0
			set:    OUT 0
			        JMP loop
			""",
		"tests": [["Both or nothing", "P4=1 wait=0.2 P0?0 P5=1 wait=0.2 P0?1 P4=0 wait=0.2 P0?0"], ["A fault", "P4=1 P5=1 wait=0.2 P0?1 P6=1 wait=0.2 P0?0 P1?1 P6=0 wait=0.2 P0?1 P1?0"]]},
	"ST-BC": {"name": "Forward and back", "lang": "asm", "level": 2, "for": {"industrial_controller": {}}, "does": "Turns a motor either way by two contactors. They are never on together, and it stands a second before it turns the other way.",
		"needs": ["Supply", "Post 5 (P4): FORWARD, post 6 (P5): BACK", "Post 7 (P6): STOP, 5 V while nobody presses it"], "gives": ["K1 (P0) forward", "K2 (P1) back"], "fails": "Both pressed, STOP pressed or its wire cut: the motor stands.",
		"text": """
			; P4 forward, P5 back, P6 stop (high while nobody presses it). K1 and K2 are never on together.
			        LDA #0b00000011
			        OUT 1
			loop:   IN 0
			        AND #0b01000000
			        JZ off            ; stop, or its wire is cut
			        IN 0
			        AND #0b00110000
			        JZ loop           ; nobody presses: all stays
			        CMP #0b00110000
			        JZ off            ; both at once: neither
			        CMP #0b00010000
			        JZ ahead
			        LDA #0b00000010
			        JMP turn
			ahead:  LDA #0b00000001
			turn:   STA wanted
			        TAB
			        LDA runs          ; kept here: the pins tell a little later what was set
			        CMP B
			        JZ loop           ; it turns that way already
			        LDA #0            ; first both off, for a second
			        OUT 0
			        LDX #10
			        JSR wait
			        LDA wanted
			        JMP set
			off:    LDA #0
			set:    STA runs
			        OUT 0
			        JMP loop
			wanted = 0x800
			runs   = 0x801
			$wait""",
		"tests": [["One way and the other", "P6=1 P4^ wait=1.5 P0?1 P1?0 P5=1 wait=0.5 P0?0 P1?0 wait=1.5 P0?0 P1?1"], ["Stop", "P6=1 P4^ wait=1.5 P0?1 P6=0 wait=0.2 P0?0 P1?0"], ["Both", "P6=1 P4=1 P5=1 wait=2 P0?0 P1?0"]]},
	# ------------------------------------------------ the computer
	"ST-E1": {"name": "Add two numbers", "lang": "asm", "level": 1, "for": {"computer": {}}, "program": "add", "does": "Adds two numbers, keeps the sum in memory and shows it.", "needs": ["Processor, program chip and data memory in their sockets", "230 V"], "gives": ["A line on the screen"], "fails": "A sum above 255 does not fit into eight bits and begins again at 0.", "tests": [["It computes", "wait=1 SCREEN?027+015=042"]]},
	"ST-E2": {"name": "Show a measurement", "lang": "asm", "level": 2, "for": {"computer": {}}, "program": "watch", "does": "Waits for a message on the data cable and shows its first measurement.", "needs": ["Processor, program chip and data memory in their sockets", "230 V", LINK + " to a controller that runs \"Tell four readings\""], "gives": ["The number on the screen"], "fails": "Nobody speaks: the screen stays as it is.", "tests": [["What comes", "wait=0.5 HEAR=255,77,1,2,3 wait=1 SCREEN?MEASUREMENT_1:_077"]]},
	"ST-E3": {"name": "Watch and give orders", "lang": "asm", "level": 3, "for": {"computer": {}}, "does": "Reads the first measurement of a controller and tells the other controllers to stop when it is too high, and to go on when it is not.",
		"needs": ["Processor, program chip and data memory in their sockets", "230 V", LINK + " to a sensor controller with \"Tell four readings\" and an industrial controller with \"Four limits\""], "gives": ["Order 1 go, order 2 stop, to all on the cable"], "fails": "Nobody speaks: no order goes out and the others stay as they are. A dead sensor gives the order to stop.", "params": {"high": [80, 5, 99, "Stop above, %"]},
		"text": """
			; Shows the first measurement and gives an order: 1 go, 2 stop.
			LIMIT = {high*204/100+26}          ; {high} % of the scale
			DEAD  = 13                ; a broken sensor
			        LDA #0
			        OUT 13            ; orders go to all
			loop:   JSR get
			        CMP #255          ; a message begins
			        JNZ loop
			        JSR get
			        STA value
			        CMP #DEAD
			        JC stop
			        CMP #LIMIT
			        JNC stop
			        LDA #1
			        JMP tell
			stop:   LDA #2
			tell:   OUT 12
			        ADD #'0'
			        STA order
			        LDA #12           ; clear the screen
			        OUT 15
			        LDA value
			        JSR print
			        LDA #' '
			        OUT 15
			        LDA order
			        OUT 15
			        JMP loop
			get:    IN 13             ; how many bytes wait
			        JZ get
			        IN 12
			        RET
			value = 0x800
			order = 0x801
			$print""",
		"tests": [["Go and stop", "HEAR=255,100,0,0,0 wait=1 SAID?1 SCREEN?100_1 HEAR=255,{high*204/100+27},0,0,0 wait=1 SAID?2"], ["A dead sensor", "HEAR=255,0,0,0,0 wait=1 SAID?2"]]},
}
