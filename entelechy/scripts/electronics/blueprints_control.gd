class_name BlueprintsControl
extends RefCounted
## BP-016 to BP-030: from a bouncing contact to a board that runs a machine. Sensors give 1 V at nothing and 9 V at
## the end of their scale; what is below half a volt is a sensor that is cut off, and every board here treats
## it as that. Limits are set in tenths of the scale. See BlueprintBook.

const TENTH: String = "tenths of the scale"
const PULL: String = "Its inputs are pulled to a known side, so that a cut cable means STOP and not RUN."

const ALL: Dictionary = {
	"BP-016": {"name": "Input conditioner", "tier": 4, "stage": 4, "purpose": "Makes one clean edge out of a contact that chatters, and tells when a level is neither high nor low.",
		"use": ["Push buttons and limit switches", "The signal at the end of a long cable"], "limits": "What is shorter than its time is lost: do not lead fast counts through it. An open input counts as low.",
		"params": {"slow": [4, 0, 4, "Waits", ["1 ms", "2.5 ms", "5 ms", "11 ms", "25 ms"]], "valid": [1, 0, 1, "Watches the level", ["no", "yes"]]},
		"make": """
			in RAW@1
			out CLEAN@2
			r:100k RAW -
			rp:10k RAW a
			cf#{slow} a -
			schmitt a b
			schmitt b CLEAN
			?valid=1 out VALID@3
			?valid=1 rp:30k + h
			?valid=1 rp:20k h m
			?valid=1 rp:20k m l
			?valid=1 rp:30k l -
			?valid=1 opamp o1 h RAW
			?valid=1 opamp o2 RAW l
			?valid=1 or o1 o2 VALID""",
		"tests": [["?slow=4 Chatter does not pass", "steps", "RAW=0 wait=0.2 CLEAN?0 RAW^5 CLEAN?0 RAW=1 wait=0.1 CLEAN?1 RAW=0 wait=0.015 RAW=1 wait=0.02 CLEAN?1 RAW=0 wait=0.2 CLEAN?0"],
			["Follows a steady level", "steps", "RAW=1 wait=0.2 CLEAN?1 RAW=0 wait=0.2 CLEAN?0 RAW=~ wait=0.2 CLEAN?0"], ["?valid=1 Neither high nor low", "steps", "RAW=1 VALID?1 RAW=5V VALID?0 RAW=0 VALID?1"],
			["After a power cut", "steps", "RAW=1 wait=0.2 CLEAN?1 off=1 wait=0.2 CLEAN?0 RAW=1 wait=0.2 CLEAN?1"]]},
	"BP-017": {"name": "Regulated supply", "tier": 4, "stage": 4, "purpose": "Makes a steady voltage out of a higher one, up to one and a half amperes.",
		"use": ["Feeds chips and sensors from a rough supply", "A second voltage on a board"], "limits": "The supply has to be 3 V higher than what comes out. What is too much becomes heat: 15 W at most. It gives nothing that did not come in.",
		"params": {"volts": [0, 0, 2, "Gives", ["5 V", "9 V", "12 V"]]},
		"make": """
			out OUTPUT@1 READY@2
			power_diode + a
			ce:470u a -
			reg#{volts} a OUTPUT
			ce:10u OUTPUT -
			cf#0 OUTPUT -
			?volts=0 rp:3k OUTPUT s
			?volts=0 rp:7.5k s -
			?volts=1 rp:15k OUTPUT s
			?volts=2 rp:20k OUTPUT s
			?volts>0 rp:10k s -
			r:1k + z
			dz:3.3 - z
			opamp READY z s""",
		"tests": [["?volts=0 No load", "steps", "wait=0.5 OUTPUT?4.8..5.2V READY?1"], ["?volts=0 Half an ampere", "steps", "load=OUTPUT:10 wait=0.5 OUTPUT?4.7..5.2V READY?1 burnt?0"],
			["?volts=0 Supply too low", "steps", "supply=5V load=OUTPUT:100 wait=1 OUTPUT?<4V READY?0"], ["?volts=0 Too much asked", "steps", "load=OUTPUT:1 wait=1 OUTPUT?<3V READY?0 load=OUTPUT:100 wait=1 OUTPUT?4.8..5.2V burnt?0"],
			["?volts=0 No supply", "steps", "load=OUTPUT:100 wait=0.5 off=2 supply=0V wait=2 OUTPUT?<0.2V"],
			["?volts=1 No load, rated load", "steps", "wait=0.5 OUTPUT?8.7..9.3V READY?1 load=OUTPUT:18 wait=0.5 OUTPUT?8.6..9.3V READY?1 supply=9V wait=1 READY?0", 14.0],
			["?volts=2 No load, rated load", "steps", "wait=0.5 OUTPUT?11.6..12.4V READY?1 load=OUTPUT:24 wait=0.5 OUTPUT?11.5..12.4V READY?1 supply=11V wait=1 READY?0", 18.0]]},
	"BP-018": {"name": "Threshold with hysteresis", "tier": 4, "stage": 4, "purpose": "Two limits instead of one: switches at the first, holds in between, switches back at the second.",
		"use": ["Fills a tank from 30 to 80 %", "Keeps a temperature or a pressure", "Charges a battery only when it is low"],
		"limits": "It starts switched off and waits until the first limit is passed. A sensor that is cut off, or ENABLE low, switches it off. Settings are steps of a tenth; the potentiometers on the board can be turned later.",
		"params": {"low": [3, 1, 8, "Lower limit, tenths of the scale"], "high": [8, 2, 9, "Upper limit, tenths of the scale"], "mode": [0, 0, 1, "Switches on", ["below the lower limit", "above the upper limit"]]},
		"rule": [["low<high", "The lower limit has to be below the upper one"]],
		"make": """
			in MEASUREMENT@1 ENABLE@2
			out CONTROL@3 VALID@4 BELOW@5 ABOVE@6
			r:22k MEASUREMENT -
			r:100k ENABLE -
			rp:300 + a
			rp:300 a hi
			rp:300 lo b
			rp:300 b -
			pot#{low} lo pl hi
			pot#{high} lo ph hi
			rp:20k + z
			rp:1k z -
			opamp BELOW MEASUREMENT pl
			opamp ABOVE ph MEASUREMENT
			opamp VALID z MEASUREMENT
			r:100k + p
			ce:1u p -
			schmitt p fresh
			BP-003(make=3) ENABLE VALID go
			BP-002(make=3) go stop
			?mode=0 join s BELOW
			?mode=0 join r ABOVE
			?mode=1 join s ABOVE
			?mode=1 join r BELOW
			BP-004(n=3,make=3) r stop fresh off
			BP-011(wins=1) s off CONTROL .""",
		"tests": [["?mode=0 Fills", "steps", "ENABLE=1 MEASUREMENT={low+high*5}% wait=0.5 CONTROL?0 VALID?1 MEASUREMENT={low*10-5}% CONTROL?1 BELOW?1 MEASUREMENT={low+high*5}% CONTROL?1 MEASUREMENT={high*10+5}% CONTROL?0 ABOVE?1 MEASUREMENT={low+high*5}% CONTROL?0"],
			["?mode=1 Empties", "steps", "ENABLE=1 MEASUREMENT={low+high*5}% wait=0.5 CONTROL?0 VALID?1 MEASUREMENT={high*10+5}% CONTROL?1 MEASUREMENT={low+high*5}% CONTROL?1 MEASUREMENT={low*10-5}% CONTROL?0 MEASUREMENT={low+high*5}% CONTROL?0"],
			["?mode=0 Sensor cut off", "steps", "ENABLE=1 MEASUREMENT={low*10-5}% wait=0.5 CONTROL?1 MEASUREMENT=~ wait=0.1 VALID?0 CONTROL?0 MEASUREMENT={low*10-5}% CONTROL?1 ENABLE=0 CONTROL?0"],
			["?mode=0 After a power cut", "steps", "ENABLE=1 MEASUREMENT={low*10-5}% wait=0.5 CONTROL?1 MEASUREMENT={low+high*5}% off=1 ENABLE=1 MEASUREMENT={low+high*5}% wait=0.5 CONTROL?0 MEASUREMENT={low*10-5}% CONTROL?1"]]},
	"BP-019": {"name": "Sensor to number", "tier": 4, "stage": 4, "purpose": "Turns the voltage of a sensor into a number of four bits, a few times a second.",
		"use": ["A level for a comparator or a computer", "Shows a temperature as a figure"],
		"limits": "DATA is the voltage in sixteenths of the supply: 1 at nothing, 8 just above the middle, 14 at the end of the scale. VALID is low at 0 (no sensor) and at 15 (more than a sensor can give).",
		"params": {"rate": [4, 0, 8, "Reads", ["every 2 s", "every second", "2 times a second", "5 times a second", "10 times a second", "20 times a second", "50 times a second", "100 times a second", "200 times a second"]]},
		"make": """
			in SENSOR@1
			@i<4 out DATA{i}@{i+2}
			out VALID@6
			r:22k SENSOR -
			opamp b b SENSOR
			ic_adc IN=b [i<4 D{i}=d{i}]
			clock#{rate} c
			BP-013(n=4,make=4) CLOCK=c ENABLE=+ RESET=- [i<4 DATA_IN{i}=d{i} DATA_OUT{i}=DATA{i}]
			BP-004(n=4,make=3) DATA0 DATA1 DATA2 DATA3 some
			BP-003(n=4,make=3) DATA0 DATA1 DATA2 DATA3 all
			BP-002(make=3) all less
			BP-003(make=3) some less VALID""",
		"tests": [["?rate>2 From end to end", "steps", "settle=0.6 SENSOR=0% DATA?1 VALID?1 SENSOR=53% DATA?8 VALID?1 SENSOR=100% DATA?14 VALID?1"], ["?rate>2 Out of range", "steps", "settle=0.6 SENSOR=0V DATA?0 VALID?0 SENSOR=9.8V DATA?15 VALID?0 SENSOR=~ VALID?0"],
			["?rate=1 Holds between two readings", "steps", "SENSOR=53% wait=2.2 DATA?8 SENSOR=100% wait=1.2 DATA?14"]]},
	"BP-020": {"name": "Relay driver", "tier": 4, "stage": 4, "purpose": "A signal of a few milliamperes works a contact that carries a machine.",
		"use": ["Pumps, valves and contactors", "Everything a chip is too weak for"],
		"limits": "The relay on the board carries 2 A and 24 V between its two screws; the relay module 10 A and 400 V at the posts K of the housing. The coil takes 30 to 40 mA. A diode catches its kick.",
		"params": {"kind": [0, 0, 1, "Works", ["a relay on the board", "a relay module, posts K"]]},
		"make": """
			in CONTROL@1
			r:100k CONTROL -
			?kind=0 io COMMON@2 CLOSES@3
			?kind=0 r:2.2k CONTROL b
			?kind=0 npn b c -
			?kind=0 relay A1=+ A2=c 11=COMMON 14=CLOSES
			?kind=0 d c +
			?kind=0 r:1k + l
			?kind=0 led:green l c
			?kind=1 relay_board CONTROL""",
		"tests": [["?kind=0 Closes and opens", "steps", "COMMON=9V load=CLOSES:2000 CONTROL=0 wait=0.2 CLOSES?<0.5V CONTROL=1 wait=0.2 CLOSES?>8V CONTROL=0 wait=0.2 CLOSES?<0.5V burnt?0"],
			["?kind=0 Without supply it opens", "steps", "COMMON=9V load=CLOSES:2000 CONTROL=1 wait=0.2 CLOSES?>8V supply=0V wait=0.3 CLOSES?<0.5V"],
			["?kind=1 Closes and opens", "steps", "CONTROL=0 wait=0.2 K1?0 CONTROL=1 wait=0.2 K1?1 CONTROL=~ wait=0.2 K1?0 burnt?0"], ["?kind=1 Without supply it opens", "steps", "CONTROL=1 wait=0.2 K1?1 CONTROL=0 off=1 wait=0.1 K1?0"]]},
	# ---- machines
	"BP-021": {"name": "Direction control", "tier": 5, "stage": 5, "purpose": "Forward or back, never both, and a rest between them.",
		"use": ["A belt that runs both ways", "Two contactors that must never close together", "D and S of a motor drive"],
		"limits": "Both requests at once stop the motor and raise FAULT. Only for motors that may turn both ways: a pump may not. " + PULL,
		"params": {"pause": [0, 0, 2, "Rest between", ["0.1 s", "1 s", "5 s"]], "relays": [0, 0, 1, "Contacts", ["signals only", "K1 forward, K2 back"]]},
		"make": """
			in FORWARD@1 REVERSE@2 ENABLE@3 STOP@4
			out FORWARD_DRIVER@5 REVERSE_DRIVER@6 FAULT@7
			r:100k FORWARD -
			r:100k REVERSE -
			r:100k ENABLE -
			r:100k STOP -
			BP-002(make=3) STOP ns
			BP-003(make=3) ENABLE ns go
			BP-002(make=3) FORWARD nf
			BP-002(make=3) REVERSE nr
			BP-003(n=3,make=3) FORWARD nr go f
			BP-003(n=3,make=3) REVERSE nf go v
			r:100k f a
			d a f
			ce#{pause} a -
			schmitt a a1
			schmitt a1 a2
			r:100k v b
			d b v
			ce#{pause} b -
			schmitt b b1
			schmitt b1 b2
			BP-002(make=3) FORWARD_DRIVER ff
			BP-002(make=3) REVERSE_DRIVER vv
			BP-003(n=3,make=3) f a2 vv FORWARD_DRIVER
			BP-003(n=3,make=3) v b2 ff REVERSE_DRIVER
			BP-003(make=3) FORWARD REVERSE FAULT
			?relays=1 BP-020(kind=1) FORWARD_DRIVER
			?relays=1 BP-020(kind=1) REVERSE_DRIVER""",
		"tests": [["?pause=0 Both ways", "steps", "ENABLE=1 FORWARD=1 FORWARD_DRIVER?0 wait=0.3 FORWARD_DRIVER?1 REVERSE_DRIVER?0 FORWARD=0 FORWARD_DRIVER?0 REVERSE=1 REVERSE_DRIVER?0 wait=0.3 REVERSE_DRIVER?1 FORWARD_DRIVER?0 FAULT?0"],
			["?pause=0 Both at once", "steps", "ENABLE=1 FORWARD=1 wait=0.3 REVERSE=1 FORWARD_DRIVER?0 REVERSE_DRIVER?0 FAULT?1 wait=0.5 FORWARD_DRIVER?0 REVERSE_DRIVER?0 FORWARD=0 wait=0.3 REVERSE_DRIVER?1 FAULT?0"],
			["?pause=0 Stop beats all", "steps", "ENABLE=1 FORWARD=1 wait=0.3 FORWARD_DRIVER?1 STOP=1 FORWARD_DRIVER?0 STOP=0 wait=0.3 FORWARD_DRIVER?1 ENABLE=~ wait=0.1 FORWARD_DRIVER?0"],
			["?pause=0 After a power cut", "steps", "ENABLE=1 REVERSE=1 wait=0.3 REVERSE_DRIVER?1 off=1 REVERSE_DRIVER?0 FORWARD_DRIVER?0"],
			["?pause=1 Rests a second", "steps", "ENABLE=1 FORWARD=1 wait=0.7 FORWARD_DRIVER?0 wait=1 FORWARD_DRIVER?1"], ["?relays=1 ?pause=0 Contacts", "steps", "ENABLE=1 FORWARD=1 wait=0.4 K1?1 K2?0 FORWARD=0 REVERSE=1 wait=0.4 K1?0 K2?1"]]},
	"BP-022": {"name": "Pulse width motor control", "tier": 5, "stage": 5, "purpose": "Switches a motor on and off many times a second. The share of the time it is on sets its speed.",
		"use": ["A small motor or a lamp on the board, up to 3 A", "SMOOTH leads to S of a motor drive: speed with an enable and a soft start"],
		"limits": "SPEED goes from 0 to 10 V; below half a volt it stands. MOTOR pulls to minus: the motor hangs between it and plus.",
		"params": {"pace": [4, 3, 4, "Pulses a second", ["72", "33"]]},
		"make": """
			in SPEED@1 ENABLE@2
			out DRIVE@3 SMOOTH@4
			io MOTOR@5
			r:100k SPEED -
			r:100k ENABLE -
			schmitt o q
			rp:10k q o
			cf#{pace} o -
			rp:10k SPEED m
			rp:10k + m1
			rp:750 m1 m
			rp:750 m m2
			rp:10k m2 -
			opamp c1 o m
			r:1M c1 m
			rp:20k + z
			rp:1k z -
			opamp some z SPEED
			BP-003(n=3,make=3) c1 some ENABLE DRIVE
			r:100 DRIVE g
			r:100k g -
			power_mosfet g MOTOR -
			power_diode MOTOR +
			rp:10k DRIVE slow
			ce:10u slow -
			opamp SMOOTH SMOOTH slow""",
		"tests": [["Share of the time", "steps", "ENABLE=1 SPEED=5V wait=0.3 DRIVE?50% SPEED=2.5V wait=0.1 DRIVE?25% SPEED=7.5V wait=0.1 DRIVE?75%"], ["Nothing and everything", "steps", "ENABLE=1 SPEED=0V wait=0.2 DRIVE?0% SPEED=10V wait=0.2 DRIVE?100%"],
			["Not enabled it stands", "steps", "ENABLE=1 SPEED=5V wait=0.2 ENABLE=0 DRIVE?0% ENABLE=~ DRIVE?0%"], ["Smooth for a drive", "steps", "ENABLE=1 SPEED=5V wait=1 SMOOTH?4..6V ENABLE=0 wait=1 SMOOTH?<0.3V"],
			["Works a load", "steps", "ENABLE=1 SPEED=10V pull=MOTOR:10 wait=0.2 MOTOR?<0.5V I?0.8..1.2 ENABLE=0 wait=0.1 MOTOR?>9V burnt?0"]]},
	"BP-023": {"name": "Protection monitor", "tier": 5, "stage": 5, "purpose": "Watches volts and amperes of a machine and asks for a stop when they stay wrong.",
		"use": ["A press that jams and draws too much", "A branch whose voltage sags"],
		"limits": "It asks, it does not cut: TRIP_REQUEST has to lead to STOP of the machine or a contactor. Fuses and breakers stay necessary. A trip stays until RESET is pressed and the cause is gone.",
		"params": {"volts": [5, 1, 9, "Least voltage, tenths of the scale"], "amps": [8, 2, 9, "Most current, tenths of the scale"], "delay": [1, 0, 1, "Waits", ["0.1 s", "1 s"]]},
		"make": """
			in VOLTAGE@1 CURRENT@2 ENABLE@3 RESET@4
			out WARNING@5 TRIP_REQUEST@6 READY@7
			r:22k VOLTAGE -
			r:22k CURRENT -
			r:100k ENABLE -
			r:100k RESET -
			rp:300 + a
			rp:300 a hi
			rp:300 lo b
			rp:300 b -
			pot#{volts} lo pv hi
			pot#{amps} lo pa hi
			pot#{amps-1} lo pw hi
			rp:20k + z
			rp:1k z -
			opamp under VOLTAGE pv
			opamp over pa CURRENT
			opamp near pw CURRENT
			opamp vok z VOLTAGE
			opamp iok z CURRENT
			BP-003(make=3) vok iok valid
			BP-002(make=3) valid lost
			BP-004(n=3,make=3) under over lost fault
			r:100k fault t
			ce#{delay} t -
			d t fault
			schmitt t t1
			schmitt t1 long
			BP-003(make=3) long ENABLE set
			r:100k + p
			ce:1u p -
			schmitt p fresh
			BP-002(make=3) fault well
			BP-003(make=3) RESET well clear
			BP-004(make=3) clear fresh res
			BP-011(wins=1) set res TRIP_REQUEST calm
			BP-004(make=3) near fault w
			BP-003(make=3) w ENABLE WARNING
			BP-003(n=3,make=3) ENABLE calm well READY""",
		"tests": [["In order", "steps", "ENABLE=1 VOLTAGE={volts*10+5}% CURRENT=5% wait=2 READY?1 WARNING?0 TRIP_REQUEST?0"],
			["Too much current", "steps", "ENABLE=1 VOLTAGE={volts*10+5}% CURRENT=5% wait=1 CURRENT={amps*10-5}% WARNING?1 TRIP_REQUEST?0 READY?1 CURRENT={amps*10+5}% wait=2 TRIP_REQUEST?1 READY?0 RESET=1 TRIP_REQUEST?1 RESET=0 CURRENT=5% wait=0.1 TRIP_REQUEST?1 RESET=1 TRIP_REQUEST?0 RESET=0 READY?1"],
			["Too little voltage", "steps", "ENABLE=1 VOLTAGE={volts*10+5}% CURRENT=5% wait=1 VOLTAGE={volts*10-5}% wait=2 TRIP_REQUEST?1 WARNING?1"],
			["?delay=1 A short peak passes", "steps", "ENABLE=1 VOLTAGE={volts*10+5}% CURRENT=5% wait=1 CURRENT={amps*10+5}% wait=0.3 CURRENT=5% wait=2 TRIP_REQUEST?0 READY?1"],
			["Sensor cut off", "steps", "ENABLE=1 VOLTAGE={volts*10+5}% CURRENT=5% wait=1 CURRENT=~ wait=2 TRIP_REQUEST?1 READY?0"]]},
	"BP-024": {"name": "Water level control", "tier": 5, "stage": 5, "purpose": "Keeps a tank between two levels: starts the pump at the lower one and stops it at the upper one.",
		"use": ["A pump through a contactor at K1", "Feed water for boilers", "Cooling water for the crystal grower"],
		"limits": "Without a reading it stops the pump and raises FAULT. It asks for the pump; without current, water or an open valve nothing flows. " + PULL,
		"params": {"low": [3, 1, 8, "Starts at, tenths of the tank"], "high": [8, 2, 9, "Stops at, tenths of the tank"]}, "rule": [["low<high", "The pump has to start below the level where it stops"]],
		"make": """
			in TANK_LEVEL@1 SOURCE_OK@2 AUTO@3 STOP@4
			out PUMP_REQUEST@5 LOW_WARNING@6 FAULT@7
			r:100k SOURCE_OK +
			r:100k AUTO -
			r:100k STOP -
			BP-002(make=3) STOP ns
			BP-003(n=3,make=3) AUTO SOURCE_OK ns en
			BP-018(low={low},high={high},mode=0) TANK_LEVEL en PUMP_REQUEST v below .
			BP-003(make=3) below v LOW_WARNING
			BP-002(make=3) v nv
			BP-003(make=3) AUTO nv FAULT
			BP-020(kind=1) PUMP_REQUEST""",
		"tests": [["Fills once and waits", "steps", "AUTO=1 SOURCE_OK=1 TANK_LEVEL={low*10-5}% wait=0.5 PUMP_REQUEST?1 K1?1 LOW_WARNING?1 TANK_LEVEL={low+high*5}% wait=0.2 PUMP_REQUEST?1 LOW_WARNING?0 TANK_LEVEL={high*10+5}% wait=0.2 PUMP_REQUEST?0 K1?0 TANK_LEVEL={low+high*5}% wait=0.2 PUMP_REQUEST?0 FAULT?0"],
			["Sensor cut off", "steps", "AUTO=1 SOURCE_OK=1 TANK_LEVEL={low*10-5}% wait=0.5 K1?1 TANK_LEVEL=~ wait=0.2 PUMP_REQUEST?0 K1?0 FAULT?1"], ["No water at the source", "steps", "AUTO=1 SOURCE_OK=0 TANK_LEVEL={low*10-5}% wait=0.5 PUMP_REQUEST?0 SOURCE_OK=~ wait=0.2 PUMP_REQUEST?1"],
			["Stop, and by hand", "steps", "AUTO=1 SOURCE_OK=1 TANK_LEVEL={low*10-5}% wait=0.5 PUMP_REQUEST?1 STOP=1 wait=0.1 PUMP_REQUEST?0 STOP=0 wait=0.1 PUMP_REQUEST?1 AUTO=0 wait=0.1 PUMP_REQUEST?0 FAULT?0"],
			["After a power cut", "steps", "AUTO=1 SOURCE_OK=1 TANK_LEVEL={low*10-5}% wait=0.5 K1?1 off=1 AUTO=1 SOURCE_OK=1 TANK_LEVEL={low*10-5}% wait=0.5 K1?1"]]},
	"BP-025": {"name": "Reservoir transfer", "tier": 5, "stage": 5, "purpose": "Moves water from one tank to another, while the first has enough and the second has room.",
		"use": ["A tower tank filled out of a basin", "A chain of tanks across a factory"],
		"limits": "The source counts as good once it is two tenths above its least level. With a flow sensor it stops after five seconds without flow, a closed valve for instance, and waits until ENABLE goes low once.",
		"params": {"least": [2, 1, 7, "Least in the source, tenths"], "low": [3, 1, 8, "Starts at, tenths of the second tank"], "high": [8, 2, 9, "Stops at, tenths of the second tank"], "flow": [0, 0, 1, "Flow sensor", ["none", "watched"]]},
		"rule": [["low<high", "The pump has to start below the level where it stops"]],
		"make": """
			in SOURCE_LEVEL@1 DESTINATION_LEVEL@2 ENABLE@3
			out PUMP_REQUEST@5 SOURCE_LOW@6 DESTINATION_FULL@7 FAULT@8
			BP-018(low={least},high={least+2},mode=1) SOURCE_LEVEL ENABLE enough sv below .
			BP-018(low={low},high={high},mode=0) DESTINATION_LEVEL ENABLE wants dv . DESTINATION_FULL
			BP-003(n=3,make=3) enough wants free PUMP_REQUEST
			BP-003(make=3) below sv SOURCE_LOW
			BP-003(make=3) sv dv both
			BP-002(make=3) both lost
			BP-004(make=3) lost dry bad
			BP-003(make=3) ENABLE bad FAULT
			BP-002(make=3) dry free
			?flow=0 join dry -
			?flow=1 in FLOW@4
			?flow=1 r:22k FLOW -
			?flow=1 rp:20k + y
			?flow=1 rp:4.99k y -
			?flow=1 opamp still FLOW y
			?flow=1 BP-003(make=3) PUMP_REQUEST still idle
			?flow=1 r:100k idle t
			?flow=1 d t idle
			?flow=1 ce:47u t -
			?flow=1 schmitt t t1
			?flow=1 schmitt t1 long
			?flow=1 r:100k + p
			?flow=1 ce:1u p -
			?flow=1 schmitt p fresh
			?flow=1 BP-002(make=3) ENABLE off
			?flow=1 BP-004(make=3) off fresh rest
			?flow=1 BP-011(wins=1) long rest dry .
			BP-020(kind=1) PUMP_REQUEST""",
		"tests": [["Moves while it may", "steps", "ENABLE=1 FLOW:=50% SOURCE_LEVEL=95% DESTINATION_LEVEL={low*10-5}% wait=0.5 PUMP_REQUEST?1 K1?1 DESTINATION_LEVEL={high*10+5}% wait=0.2 PUMP_REQUEST?0 DESTINATION_FULL?1 K1?0"],
			["Leaves the source its least", "steps", "ENABLE=1 FLOW:=50% SOURCE_LEVEL=95% DESTINATION_LEVEL={low*10-5}% wait=0.5 PUMP_REQUEST?1 SOURCE_LEVEL={least*10-5}% wait=0.2 PUMP_REQUEST?0 SOURCE_LOW?1 SOURCE_LEVEL={least*10+10}% wait=0.2 PUMP_REQUEST?0 SOURCE_LEVEL=95% wait=0.2 PUMP_REQUEST?1"],
			["Sensor cut off", "steps", "ENABLE=1 FLOW:=50% SOURCE_LEVEL=95% DESTINATION_LEVEL={low*10-5}% wait=0.5 FAULT?0 DESTINATION_LEVEL=~ wait=0.2 PUMP_REQUEST?0 FAULT?1"],
			["?flow=1 Nothing flows", "steps", "ENABLE=1 FLOW:=50% SOURCE_LEVEL=95% DESTINATION_LEVEL={low*10-5}% wait=0.5 PUMP_REQUEST?1 FLOW=0% wait=2 PUMP_REQUEST?1 wait=5 PUMP_REQUEST?0 FAULT?1 ENABLE=0 wait=0.2 ENABLE=1 wait=0.3 PUMP_REQUEST?1"]]},
	# ---- several machines
	"BP-026": {"name": "Boiler supervisor", "tier": 6, "stage": 5, "purpose": "Keeps water and pressure of a boiler and asks for a stop when something is wrong.",
		"use": ["Feed pump at K1, fuel arm at K2", "One lamp that says look here"],
		"limits": "The safety valve and the float of the boiler stay what they are: this board cannot switch them off. After a stop ENABLE has to go low once.",
		"params": {"low": [5, 2, 8, "Feeds water at, tenths"], "high": [8, 3, 9, "Stops feeding at, tenths"], "press": [6, 1, 7, "Burns below this pressure, tenths"], "hot": [9, 3, 9, "Too hot at, tenths of the scale"]}, "rule": [["low<high", "Feeding has to start below the level where it stops"]],
		"make": """
			in WATER_LEVEL@1 TEMPERATURE@2 PRESSURE@3 FUEL_OK@4 ENABLE@5
			out WATER_FEED@6 FUEL_FEED@7 WARNING@8 SHUTDOWN@9
			r:100k FUEL_OK +
			BP-018(low={low},high={high},mode=0) WATER_LEVEL ENABLE WATER_FEED wv wl .
			BP-018(low={press},high={press+2},mode=0) PRESSURE ENABLE burn pv . .
			BP-018(low={hot-1},high={hot},mode=1) TEMPERATURE ENABLE heat tv . .
			rp:7.5k + q
			rp:1.5k q y
			rp:2k y -
			opamp dry WATER_LEVEL y
			BP-003(n=3,make=3) wv pv tv valid
			BP-002(make=3) valid lost
			BP-004(n=3,make=3) dry heat lost bad
			r:100k bad t
			ce:10u t -
			d t bad
			schmitt t t1
			schmitt t1 long
			r:100k + p
			ce:1u p -
			schmitt p fresh
			BP-002(make=3) ENABLE idle
			BP-004(make=3) idle fresh rest
			BP-011(wins=1) long rest SHUTDOWN calm
			BP-003(n=3,make=3) burn calm ENABLE FUEL_FEED
			BP-002(make=3) FUEL_OK none
			BP-004(n=3,make=3) wl none bad w
			BP-003(make=3) w ENABLE WARNING
			BP-020(kind=1) WATER_FEED
			BP-020(kind=1) FUEL_FEED""",
		"tests": [["In order", "steps", "ENABLE=1 FUEL_OK=1 WATER_LEVEL={low+high*5}% TEMPERATURE=10% PRESSURE={press*10-5}% wait=2 FUEL_FEED?1 K2?1 WATER_FEED?0 WARNING?0 SHUTDOWN?0 PRESSURE={press*10+25}% wait=0.2 FUEL_FEED?0 WATER_LEVEL={low*10-5}% wait=0.2 WATER_FEED?1 K1?1"],
			["Runs dry", "steps", "ENABLE=1 FUEL_OK=1 WATER_LEVEL={low+high*5}% TEMPERATURE=10% PRESSURE={press*10-5}% wait=1 WATER_LEVEL=3% wait=2 SHUTDOWN?1 FUEL_FEED?0 WATER_FEED?1 WATER_LEVEL={low+high*5}% wait=0.5 SHUTDOWN?1 ENABLE=0 wait=0.5 ENABLE=1 wait=0.5 SHUTDOWN?0 FUEL_FEED?1"],
			["Too hot", "steps", "ENABLE=1 FUEL_OK=1 WATER_LEVEL={low+high*5}% TEMPERATURE=10% PRESSURE={press*10-5}% wait=1 TEMPERATURE={hot*10+5}% wait=2 SHUTDOWN?1 FUEL_FEED?0"], ["Fuel is short", "steps", "ENABLE=1 FUEL_OK=0 WATER_LEVEL={low+high*5}% TEMPERATURE=10% PRESSURE={press*10-5}% wait=1 WARNING?1 SHUTDOWN?0"],
			["Sensor cut off", "steps", "ENABLE=1 FUEL_OK=1 WATER_LEVEL={low+high*5}% TEMPERATURE=10% PRESSURE={press*10-5}% wait=1 PRESSURE=~ wait=2 SHUTDOWN?1 FUEL_FEED?0 WARNING?1"],
			["After a power cut", "steps", "ENABLE=1 FUEL_OK=1 WATER_LEVEL={low+high*5}% TEMPERATURE=10% PRESSURE={press*10-5}% wait=1 off=1 ENABLE=1 FUEL_OK=1 WATER_LEVEL={low+high*5}% TEMPERATURE=10% PRESSURE={press*10-5}% wait=1 SHUTDOWN?0 FUEL_FEED?1"]]},
	"BP-027": {"name": "Cooling control", "tier": 6, "stage": 5, "purpose": "Runs a cooling pump when it gets warm and a fan as well when that is not enough.",
		"use": ["Cooling water for a hall of silicon furnaces", "A fan at K2 beside the pump at K1"], "limits": "The pump runs only while there is coolant. Warm without coolant raises WARNING.",
		"params": {"off": [2, 1, 7, "Pump stops below, tenths"], "on": [4, 2, 8, "Pump starts above, tenths"], "fan": [6, 3, 9, "Fan starts above, tenths"]}, "rule": [["off<on", "The pump has to stop below the point where it starts"], ["on<fan", "The fan has to start above the pump"]],
		"make": """
			in TEMPERATURE@1 COOLANT_LEVEL@2 ENABLE@3
			out PUMP_REQUEST@4 FAN_REQUEST@5 WARNING@6
			BP-018(low={off},high={on},mode=1) TEMPERATURE ENABLE warm tv . .
			BP-018(low={on},high={fan},mode=1) TEMPERATURE ENABLE FAN_REQUEST . . .
			BP-018(low=1,high=2,mode=1) COOLANT_LEVEL ENABLE wet cv . .
			BP-003(make=3) warm wet PUMP_REQUEST
			BP-002(make=3) wet dry
			BP-003(make=3) warm dry short
			BP-003(make=3) tv cv both
			BP-002(make=3) both lost
			BP-004(make=3) short lost w
			BP-003(make=3) w ENABLE WARNING
			BP-020(kind=1) PUMP_REQUEST
			BP-020(kind=1) FAN_REQUEST""",
		"tests": [["Warmer and cooler", "steps", "ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE=5% wait=0.5 PUMP_REQUEST?0 FAN_REQUEST?0 WARNING?0 TEMPERATURE={on*10+5}% wait=0.2 PUMP_REQUEST?1 K1?1 TEMPERATURE={fan*10+5}% wait=0.2 FAN_REQUEST?1 K2?1 TEMPERATURE={on*10-5}% wait=0.2 FAN_REQUEST?0 PUMP_REQUEST?1 TEMPERATURE={off*10-5}% wait=0.2 PUMP_REQUEST?0"],
			["No coolant", "steps", "ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE={on*10+5}% wait=0.5 PUMP_REQUEST?1 COOLANT_LEVEL=3% wait=0.2 PUMP_REQUEST?0 WARNING?1 COOLANT_LEVEL=90% wait=0.2 PUMP_REQUEST?1 WARNING?0"],
			["Sensor cut off", "steps", "ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE={on*10+5}% wait=0.5 TEMPERATURE=~ wait=0.2 PUMP_REQUEST?0 WARNING?1"], ["After a power cut", "steps", "ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE={on*10+5}% wait=0.5 off=1 ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE={on*10+5}% wait=0.5 PUMP_REQUEST?1"]]},
	"BP-028": {"name": "Jam detector", "tier": 6, "stage": 5, "purpose": "A piece that lies still on a running belt with room ahead for too long is a jam.",
		"use": ["Stops the belt before it", "Rings a bell when a machine is stuck"], "limits": "A short halt is no jam. A full destination is none either: it only holds what comes behind. The warning goes away by itself once the piece moves.",
		"params": {"wait": [2, 1, 4, "Waits", ["1 s", "5 s", "11 s", "50 s"]]},
		"make": """
			in ITEM_PRESENT@1 ITEM_MOVE@2 CONVEYOR_ENABLE@3 DESTINATION_READY@4
			out JAM_WARNING@5 UPSTREAM_STOP@6 READY@7
			r:100k ITEM_PRESENT -
			r:100k ITEM_MOVE -
			r:100k CONVEYOR_ENABLE -
			r:100k DESTINATION_READY +
			BP-002(make=3) ITEM_MOVE still
			BP-003(n=4,make=3) ITEM_PRESENT CONVEYOR_ENABLE DESTINATION_READY still stuck
			BP-002(make=3) stuck fine
			r:100k + t
			ce#{wait} t -
			r:100 t e
			nmos fine e -
			schmitt t t1
			schmitt t1 JAM_WARNING
			BP-002(make=3) DESTINATION_READY full
			BP-003(make=3) ITEM_PRESENT full held
			BP-004(make=3) JAM_WARNING held UPSTREAM_STOP
			BP-002(make=3) JAM_WARNING well
			BP-003(make=3) CONVEYOR_ENABLE well READY""",
		"tests": [["?wait=1 Pieces pass", "steps", "CONVEYOR_ENABLE=1 DESTINATION_READY=1 wait=0.3 READY?1 [i<4 ITEM_PRESENT=1 wait=0.4 ITEM_MOVE^ ITEM_PRESENT=0 wait=0.2] JAM_WARNING?0 UPSTREAM_STOP?0"],
			["?wait=1 A piece is stuck", "steps", "CONVEYOR_ENABLE=1 DESTINATION_READY=1 wait=0.3 ITEM_PRESENT=1 wait=0.5 JAM_WARNING?0 wait=1.2 JAM_WARNING?1 UPSTREAM_STOP?1 READY?0 ITEM_MOVE^ ITEM_PRESENT=0 wait=0.2 JAM_WARNING?0 READY?1"],
			["?wait=2 A piece is stuck", "steps", "CONVEYOR_ENABLE=1 DESTINATION_READY=1 wait=0.3 ITEM_PRESENT=1 wait=3 JAM_WARNING?0 wait=4 JAM_WARNING?1 ITEM_PRESENT=0 wait=0.2 JAM_WARNING?0"],
			["No room, no current", "steps", "CONVEYOR_ENABLE=1 DESTINATION_READY=0 ITEM_PRESENT=1 wait=8 JAM_WARNING?0 UPSTREAM_STOP?1 DESTINATION_READY=1 CONVEYOR_ENABLE=0 wait=8 JAM_WARNING?0 READY?0"]]},
	"BP-029": {"name": "Sorter control", "tier": 6, "stage": 6, "purpose": "Sends each piece where its kind belongs, when there is room.",
		"use": ["Ore, coal and stone from one belt", "Parts to three assemblers"],
		"limits": "It needs an item reader before and a route gate behind it. CLASS 1 to 3 are the three things chosen at the reader, 0 is anything else. ROUTE is 0 while nothing may pass.",
		"params": {"rest": [3, 0, 3, "Other things go", ["nowhere", "to 1", "to 2", "to 3"]]},
		"make": """
			in ITEM_VALID@1 CLASS0@2 CLASS1@3 READY1@4 READY2@5 READY3@6 ENABLE@7
			out ROUTE0@8 ROUTE1@9 TRANSFER@10 BLOCKED@11
			@i<3 r:100k READY{i+1} -
			r:100k ITEM_VALID -
			r:100k ENABLE -
			r:100k CLASS0 -
			r:100k CLASS1 -
			BP-003(make=3) ITEM_VALID ENABLE go
			BP-010(make=3) CLASS0 CLASS1 go y0 y1 y2 y3
			?rest>0 BP-004(make=3) y0 y{rest} w{rest}
			@i<3 ?i+1!=rest join y{i+1} w{i+1}
			@i<3 BP-003(make=3) w{i+1} READY{i+1} k{i+1}
			BP-004(make=3) k1 k3 ROUTE0
			BP-004(make=3) k2 k3 ROUTE1
			BP-004(make=3) ROUTE0 ROUTE1 TRANSFER
			BP-002(make=3) TRANSFER none
			BP-003(make=3) go none BLOCKED""",
		"tests": [["Every kind", "steps", "ENABLE=1 READY1=1 READY2=1 READY3=1 ITEM_VALID=1 [i<3 CLASS={i+1} ROUTE?{i+1} TRANSFER?1 BLOCKED?0] CLASS=0 ROUTE?{rest}"], ["Full, then free", "steps", "ENABLE=1 READY1=1 READY2=0 READY3=1 ITEM_VALID=1 CLASS=2 ROUTE?0 TRANSFER?0 BLOCKED?1 READY2=1 ROUTE?2 BLOCKED?0"],
			["Nothing there", "steps", "ENABLE=1 READY1=1 READY2=1 READY3=1 ITEM_VALID=0 CLASS=1 ROUTE?0 TRANSFER?0 BLOCKED?0 ITEM_VALID=1 ENABLE=0 ROUTE?0 BLOCKED?0 ENABLE=1 ITEM_VALID=~ ROUTE?0"]]},
	"BP-030": {"name": "Batch control", "tier": 6, "stage": 6, "purpose": "Lets a machine make so many pieces and then stops it.",
		"use": ["Twenty boards and no more", "Parts for one order"],
		"limits": "Every piece that comes out is counted up to the target, also the second of a pair: DONE of a machine interface pulses once for each. What a machine has begun it finishes, so a machine that makes twelve at once may end a run or two above the target. Without current the count is gone and it stands. A target of 0 is complete at once.",
		"params": {"target": [8, 0, 255, "Pieces wanted"], "n": [4, 4, 8, "Bits of the count", ["4", "", "", "", "8"]], "show": [0, 0, 1, "Display on the board", ["no", "yes"]]}, "caps": [["n<8", "n", 4], ["n<8", "target", 15]],
		"make": """
			in EVENT@1 START@2 STOP@3 RESET@4 MACHINE_OK@5
			out PRODUCTION_ENABLE@6 BATCH_COMPLETE@7 WARNING@8
			@i<n out COUNT{i}@{i+9}
			r:100k EVENT -
			r:100k START -
			r:100k STOP -
			r:100k RESET -
			r:100k MACHINE_OK +
			dip#{target%16} [i<4 {i+1}=+ {i+1}'=t{i}]
			?n=8 dip#{target/16%16} [i<4 {i+1}=+ {i+1}'=t{i+4}]
			@i<n r:10k t{i} -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			schmitt EVENT e1
			schmitt e1 e2
			BP-004(make=3) RESET fresh clear
			BP-014(n={n},make=4) CLOCK=e2 ENABLE=less RESET=clear [i<n COUNT{i}=COUNT{i}]
			BP-008(n={n},make=4) LESS=less [i<n A{i}=COUNT{i} B{i}=t{i}]
			BP-002(make=3) less BATCH_COMPLETE
			BP-004(n=3,make=3) STOP clear BATCH_COMPLETE halt
			BP-011(wins=1) START halt run .
			BP-003(make=3) run MACHINE_OK PRODUCTION_ENABLE
			BP-002(make=3) MACHINE_OK bad
			BP-003(make=3) run bad WARNING
			?show=1 binary_display [i<n D{i}=COUNT{i}] [i<8-n D{i+n}=-]""",
		"tests": [["?target>1 Makes its number", "steps", "MACHINE_OK=1 wait=0.5 PRODUCTION_ENABLE?0 COUNT?0 START^ PRODUCTION_ENABLE?1 EVENT^{target-1} COUNT?{target-1} PRODUCTION_ENABLE?1 BATCH_COMPLETE?0 EVENT^ COUNT?{target} PRODUCTION_ENABLE?0 BATCH_COMPLETE?1 START^ PRODUCTION_ENABLE?0 RESET^ COUNT?0 BATCH_COMPLETE?0 START^ PRODUCTION_ENABLE?1"],
			["?target>1 Stops and goes on", "steps", "MACHINE_OK=1 wait=0.5 START^ EVENT^ STOP^ PRODUCTION_ENABLE?0 COUNT?1 START^ PRODUCTION_ENABLE?1 COUNT?1 MACHINE_OK=0 PRODUCTION_ENABLE?0 WARNING?1 MACHINE_OK=1 PRODUCTION_ENABLE?1 WARNING?0"],
			["?target>1 More comes than was wanted", "steps", "MACHINE_OK=1 wait=0.5 START^ EVENT^{target+19} COUNT?{target} BATCH_COMPLETE?1 PRODUCTION_ENABLE?0"],
			["?target=0 Nothing wanted", "steps", "MACHINE_OK=1 wait=0.5 START^ PRODUCTION_ENABLE?0 BATCH_COMPLETE?1"], ["?target>1 After a power cut", "steps", "MACHINE_OK=1 wait=0.5 START^ EVENT^ off=1 MACHINE_OK=1 wait=0.5 COUNT?0 PRODUCTION_ENABLE?0"]]},
}
