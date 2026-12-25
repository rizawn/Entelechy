class_name BlueprintsUtilities
extends RefCounted
## BP-051 to BP-062: water, heat and energy. See BlueprintBook. They ask; valves, pumps, contactors and their own
## protection do.

const ALL: Dictionary = {
	"BP-051": {"name": "One source, three tanks", "tier": 9, "stage": 8, "family": "fluids", "with": ["level_sensor", "solenoid_valve", "electric_pump", "contactor"], "purpose": "Fills three tanks one after the other from one source, and leaves the source its reserve.",
		"use": ["Boilers, cooling and a workshop from one lake pump", "A tower that feeds three halls"],
		"limits": "Pump at K1, valves at K2 to K4. One tank at a time; the one that began is filled up first. In turns everybody comes round, by rank tank 0 goes first. A tank whose sensor is cut off is left out and FAULT is raised. Water only comes out of the source: below its least level all stop.",
		"params": {"least": [2, 1, 7, "Least in the source, tenths"], "low": [3, 1, 8, "Fills below, tenths"], "high": [8, 2, 9, "Full at, tenths"], "way": [0, 0, 1, "Order", ["in turns", "by rank"]]}, "rule": [["low<high", "Filling has to start below the level where it stops"]],
		"make": """
			@i<3 in LEVEL{i}@{i+1}
			in SOURCE@4 ENABLE@5
			@i<3 out VALVE{i}@{i+6}
			out PUMP@9 SOURCE_LOW@10 FAULT@11
			BP-018(low={least},high={least+2},mode=1) SOURCE ENABLE enough sv below .
			@i<3 BP-018(low={low},high={high},mode=0) LEVEL{i} ENABLE w{i} v{i} . .
			BP-046(way={way}) w0 w1 w2 - enough VALVE0 VALVE1 VALVE2 . PUMP
			and below sv SOURCE_LOW
			BP-003(n=4,make=3) v0 v1 v2 sv all
			not all lost
			and lost ENABLE FAULT
			BP-020(kind=1) PUMP
			@i<3 BP-020(kind=1) VALVE{i}""",
		"tests": [["One tank at a time", "steps", "ENABLE=1 SOURCE=95% LEVEL0={high*10+5}% LEVEL1={low*10-5}% LEVEL2={high*10+5}% wait=0.5 VALVE?2 PUMP?1 K1?1 K3?1 K2?0 LEVEL0={low*10-5}% wait=0.2 VALVE?2 LEVEL1={high*10+5}% wait=0.2 VALVE?1 PUMP?1 LEVEL0={high*10+5}% wait=0.2 VALVE?0 PUMP?0 K1?0 FAULT?0"],
			["The source runs low", "steps", "ENABLE=1 SOURCE=95% LEVEL0={low*10-5}% LEVEL1=95% LEVEL2=95% wait=0.5 PUMP?1 SOURCE={least*10-5}% wait=0.2 PUMP?0 VALVE?0 SOURCE_LOW?1 SOURCE=95% wait=0.2 VALVE?1"],
			["Sensor cut off", "steps", "ENABLE=1 SOURCE=95% LEVEL0={low*10-5}% LEVEL1={low*10-5}% LEVEL2=95% wait=0.5 VALVE0?1 LEVEL0=~ wait=0.2 VALVE?2 FAULT?1 SOURCE=~ wait=0.2 PUMP?0"]]},
	"BP-052": {"name": "Valve control", "tier": 9, "stage": 8, "family": "fluids", "with": ["solenoid_valve", "position_sensor", "level_sensor"], "purpose": "Opens a valve when it is asked to and there is room behind it, and looks whether it really opened.",
		"use": ["Cooling water on demand", "Fills a mixing tank to a mark"],
		"limits": "The solenoid valve hangs at K1 and closes by itself without current. A valve that does not do what it is told for two seconds raises FAULT and is closed until RESET. Without a level it stays closed.",
		"params": {"full": [9, 2, 9, "Closes at, tenths of the tank"]},
		"make": """
			in REQUEST@1 LEVEL@2 POSITION@3 ENABLE@4 RESET@5
			out VALVE@6 OPEN@7 FULL@8 FAULT@9
			r:100k REQUEST -
			r:100k ENABLE -
			r:100k RESET -
			r:22k POSITION -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			BP-018(low={full-1},high={full},mode=1) LEVEL + FULL sees . .
			not FULL room
			not FAULT fine
			BP-003(n=5,make=3) REQUEST ENABLE sees room fine VALVE
			rp:10k + h
			rp:10k h -
			rp:20k + z
			rp:1k z -
			opamp OPEN h POSITION
			opamp there z POSITION
			xor VALVE OPEN differs
			nand there ENABLE x
			not x known
			not known blind
			and blind ENABLE cut
			or differs cut wrong
			r:220k wrong t
			ce:10u t -
			d t wrong
			schmitt t t1
			schmitt t1 long
			or RESET fresh clear
			BP-011(wins=0) long clear FAULT .
			BP-020(kind=1) VALVE""",
		"tests": [["Opens and closes", "steps", "ENABLE=1 LEVEL={full*10-10}% POSITION=0% wait=0.4 VALVE?0 REQUEST=1 VALVE?1 K1?1 POSITION=100% wait=0.5 OPEN?1 wait=3 FAULT?0 LEVEL={full*10+5}% wait=0.1 VALVE?0 FULL?1 K1?0 POSITION=0% wait=3 FAULT?0 REQUEST=0 LEVEL={full*10-10}% VALVE?0"],
			["It does not open", "steps", "ENABLE=1 LEVEL={full*10-10}% POSITION=0% wait=0.4 REQUEST=1 wait=1 VALVE?1 FAULT?0 wait=3 FAULT?1 VALVE?0 REQUEST=0 wait=0.5 RESET^ FAULT?0"],
			["Sensors cut off", "steps", "ENABLE=1 LEVEL={full*10-10}% POSITION=0% wait=0.4 REQUEST=1 POSITION=100% wait=0.5 LEVEL=~ wait=0.1 VALVE?0 LEVEL={full*10-10}% wait=0.1 VALVE?1 POSITION=~ wait=4 FAULT?1 VALVE?0"],
			["Without current", "steps", "ENABLE=1 LEVEL={full*10-10}% POSITION=0% wait=0.4 REQUEST=1 VALVE?1 off=1 K1?0"]]},
	"BP-053": {"name": "Flow monitor", "tier": 9, "stage": 8, "family": "fluids", "with": ["flow_sensor", "signal_tower"], "purpose": "Tells a pipe in which nothing is wanted from one in which nothing comes.",
		"use": ["A pump that runs and brings nothing", "Water that runs away while all is shut"],
		"limits": "BLOCKED: it should flow and does not. LEAK: it flows although it should not. Both only after a while. A sensor that is cut off is neither: VALID goes low. The lamps go out by themselves.",
		"params": {"least": [2, 1, 7, "Counts as flowing above, tenths of the scale"], "wait": [2, 0, 3, "Waits", ["0.1 s", "1 s", "5 s", "11 s"]]},
		"make": """
			in FLOW@1 EXPECTED@2 ENABLE@3
			out FLOWING@4 BLOCKED@5 LEAK@6 VALID@7 WARN@8
			r:100k EXPECTED -
			BP-018(low={least},high={least+1},mode=1) FLOW ENABLE FLOWING VALID . .
			not FLOWING still
			not EXPECTED quiet
			BP-003(n=4,make=3) EXPECTED still VALID ENABLE dry
			and FLOWING quiet runs
			r:100k dry t
			ce#{wait} t -
			d t dry
			schmitt t t1
			schmitt t1 BLOCKED
			r:100k runs u
			ce#{wait} u -
			d u runs
			schmitt u u1
			schmitt u1 LEAK
			not VALID lost
			BP-004(n=3,make=3) BLOCKED LEAK lost bad
			and bad ENABLE WARN""",
		"tests": [["?wait=2 As it should be", "steps", "ENABLE=1 EXPECTED=0 FLOW=0% wait=7 WARN?0 FLOWING?0 VALID?1 EXPECTED=1 wait=2 FLOW=90% wait=7 FLOWING?1 WARN?0"],
			["?wait=2 Nothing comes", "steps", "ENABLE=1 EXPECTED=1 FLOW=90% wait=1 FLOW=0% wait=3 BLOCKED?0 wait=4 BLOCKED?1 WARN?1 LEAK?0 FLOW=90% wait=0.3 BLOCKED?0 WARN?0"],
			["?wait=2 It runs away", "steps", "ENABLE=1 EXPECTED=0 FLOW=90% wait=3 LEAK?0 wait=4 LEAK?1 WARN?1 BLOCKED?0"], ["Sensor cut off", "steps", "ENABLE=1 EXPECTED=1 FLOW=90% wait=0.5 VALID?1 FLOW=~ wait=0.1 VALID?0 WARN?1 wait=6 BLOCKED?0 LEAK?0"]]},
	"BP-054": {"name": "Cooling for three branches", "tier": 9, "stage": 8, "family": "thermal", "with": ["temperature_sensor", "solenoid_valve", "electric_pump", "flow_sensor"], "purpose": "Three machines share one cooling pump. When it cannot serve them all, the first ones come first.",
		"use": ["Crystal growers and silicon furnaces on one ring", "Three halls with one cooling pond"],
		"limits": "Pump at K1, valves at K2 to K4. Never more branches at once than you allow. FAN is high as soon as two are warm. No coolant: everything stays shut and WARNING is on; the same when the pump runs for five seconds and nothing flows, or a sensor is cut off.",
		"params": {"off": [3, 1, 8, "Cool enough below, tenths"], "on": [5, 2, 9, "Too warm above, tenths"], "most": [2, 1, 3, "Branches at once"]}, "rule": [["off<on", "Cool enough has to be below too warm"]],
		"make": """
			@i<3 in TEMP{i}@{i+1}
			in COOLANT@4 FLOW@5 ENABLE@6
			@i<3 out VALVE{i}@{i+7}
			out PUMP@10 FAN@11 WARNING@12
			r:22k FLOW -
			@i<3 BP-018(low={off},high={on},mode=1) TEMP{i} ENABLE h{i} v{i} . .
			BP-018(low=1,high=2,mode=1) COOLANT ENABLE wet cv . .
			or h0 h1 e01
			and h0 h1 b01
			and h2 e01 b2
			or b01 b2 FAN
			?most=1 not h0 f1
			?most=1 not e01 f2
			?most=2 join f1 +
			?most=2 not b01 f2
			?most=3 join f1 +
			?most=3 join f2 +
			and h0 wet VALVE0
			BP-003(n=3,make=3) h1 wet f1 VALVE1
			BP-003(n=3,make=3) h2 wet f2 VALVE2
			BP-004(n=3,make=3) VALVE0 VALVE1 VALVE2 PUMP
			BP-004(n=3,make=3) h0 h1 h2 warm
			not wet dry
			and warm dry short
			rp:7.5k + y
			rp:1.5k y1 -
			rp:1k y y1
			opamp still FLOW y
			and PUMP still idle
			r:100k idle t
			ce:47u t -
			d t idle
			schmitt t t1
			schmitt t1 long
			BP-003(n=4,make=3) v0 v1 v2 cv all
			not all lost
			BP-004(n=3,make=3) short long lost w
			and w ENABLE WARNING
			BP-020(kind=1) PUMP
			@i<3 BP-020(kind=1) VALVE{i}""",
		"tests": [["?most=2 The first ones first", "steps", "ENABLE=1 COOLANT=90% FLOW=60% TEMP0=5% TEMP1=5% TEMP2=95% wait=0.5 VALVE?4 PUMP?1 FAN?0 TEMP1=95% wait=0.2 VALVE?6 FAN?1 TEMP0=95% wait=0.2 VALVE?3 K2?1 K3?1 K4?0 TEMP1=5% wait=0.2 VALVE?5 WARNING?0"],
			["?most=1 One at a time", "steps", "ENABLE=1 COOLANT=90% FLOW=60% TEMP0=95% TEMP1=95% TEMP2=95% wait=0.5 VALVE?1 TEMP0=5% wait=0.2 VALVE?2 TEMP1=5% wait=0.2 VALVE?4"],
			["Hysteresis", "steps", "ENABLE=1 COOLANT=90% FLOW=60% TEMP0=95% TEMP1=5% TEMP2=5% wait=0.5 VALVE?1 TEMP0={on+off*5}% wait=0.2 VALVE?1 TEMP0=5% wait=0.2 VALVE?0 PUMP?0 TEMP0={on+off*5}% wait=0.2 VALVE?0"],
			["No coolant, no flow", "steps", "ENABLE=1 COOLANT=90% FLOW=60% TEMP0=95% TEMP1=5% TEMP2=5% wait=0.5 PUMP?1 COOLANT=2% wait=0.2 PUMP?0 VALVE?0 WARNING?1 COOLANT=90% wait=0.2 PUMP?1 WARNING?0 FLOW=0% wait=3 WARNING?0 wait=4 WARNING?1"],
			["Sensor cut off", "steps", "ENABLE=1 COOLANT=90% FLOW=60% TEMP0=95% TEMP1=95% TEMP2=5% wait=0.5 TEMP0=~ wait=0.2 VALVE?2 WARNING?1"]]},
	"BP-055": {"name": "Condenser control", "tier": 9, "stage": 8, "family": "thermal", "with": ["condenser", "cooling_tower", "level_sensor", "pressure_sensor", "machine_interface"], "purpose": "Runs the forced cooler of a condenser while there is steam and pumps the water that was won back away.",
		"use": ["Water of a big engine back into its boiler", "Saves the current of the cooler while the engine stands"],
		"limits": "Forced cooler at K1, return pump at K2. FAULT: the cooler gets no current for two seconds although it should run, or the condenser stays full for five seconds although the return pump is asked for. A condenser has no temperature to measure: how much water stands in it tells how it does.",
		"params": {"steam": [2, 1, 8, "Cools above this pressure, tenths"], "low": [2, 1, 7, "Return stops below, tenths"], "high": [6, 2, 8, "Return starts above, tenths"]}, "rule": [["low<high", "Return has to stop below the level where it starts"]],
		"make": """
			in STEAM@1 WATER@2 COOLER_RUNS@3 ENABLE@4
			out COOLER@5 RETURN@6 FAULT@7
			r:100k COOLER_RUNS -
			BP-018(low={steam-1},high={steam},mode=1) STEAM ENABLE COOLER sv . .
			BP-018(low={low},high={high},mode=1) WATER ENABLE RETURN wv . .
			rp:1k + f
			rp:7.5k f -
			opamp brim f WATER
			and RETURN brim stays
			not COOLER_RUNS quiet
			and COOLER quiet mute
			r:220k mute t
			ce:10u t -
			d t mute
			schmitt t t1
			schmitt t1 long
			r:100k stays u
			ce:47u u -
			d u stays
			schmitt u u1
			schmitt u1 full
			nand sv wv lost
			BP-004(n=3,make=3) long full lost bad
			and bad ENABLE FAULT
			BP-020(kind=1) COOLER
			BP-020(kind=1) RETURN""",
		"tests": [["Steam comes and goes", "steps", "ENABLE=1 STEAM=1% WATER=5% wait=0.5 COOLER?0 RETURN?0 STEAM=95% COOLER_RUNS=1 wait=0.3 COOLER?1 K1?1 WATER={high*10+5}% wait=0.2 RETURN?1 K2?1 WATER={low*10+5}% wait=0.2 RETURN?1 WATER=2% wait=0.2 RETURN?0 STEAM=1% wait=0.2 COOLER?0 FAULT?0"],
			["The cooler fails", "steps", "ENABLE=1 STEAM=95% WATER=5% COOLER_RUNS=1 wait=3 FAULT?0 COOLER_RUNS=0 wait=1 FAULT?0 wait=3 FAULT?1"], ["The return is blocked", "steps", "ENABLE=1 STEAM=95% WATER=100% COOLER_RUNS=1 wait=3 RETURN?1 FAULT?0 wait=5 FAULT?1 WATER=50% wait=0.2 FAULT?0"],
			["Sensor cut off", "steps", "ENABLE=1 STEAM=95% WATER=50% COOLER_RUNS=1 wait=0.5 STEAM=~ wait=0.2 COOLER?0 FAULT?1"]]},
	"BP-056": {"name": "Feed water for a boiler", "tier": 9, "stage": 8, "family": "thermal", "with": ["level_sensor", "flow_sensor", "electric_pump"], "purpose": "Keeps the water of a boiler between two marks and notices when the pump brings none.",
		"use": ["One board for each boiler of a power house", "Behind BP-026 for the feed pump alone"],
		"limits": "Feed pump at K1. It stops when nothing flows for five seconds and waits for RESET, so that no pump runs dry for hours. DRY means that hardly any water is left: lead it to whatever holds the fuel. TRIP holds the pump. The float and the safety valve of the boiler work without this board.",
		"params": {"low": [5, 2, 8, "Feeds below, tenths"], "high": [8, 3, 9, "Stops at, tenths"]}, "rule": [["low<high", "Feeding has to start below the level where it stops"]],
		"make": """
			in WATER@1 FLOW@2 SOURCE_OK@3 ENABLE@4 TRIP@5 RESET@6
			out FEED@7 LOW@8 DRY@9 FAULT@10
			r:22k FLOW -
			r:100k SOURCE_OK +
			r:100k TRIP -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			BP-018(low={low},high={high},mode=0) WATER ENABLE want wv wl .
			and wl wv LOW
			not TRIP free
			not NOFLOW fine
			BP-003(n=4,make=3) want SOURCE_OK free fine FEED
			rp:7.5k + q
			rp:1k q y
			rp:1.5k y -
			opamp still FLOW y
			rp:7.5k + g
			rp:1.5k g w
			rp:2k w -
			opamp gone WATER w
			and gone ENABLE DRY
			and FEED still idle
			r:100k idle t
			ce:47u t -
			d t idle
			schmitt t t1
			schmitt t1 long
			or RESET fresh clear
			BP-011(wins=1) long clear NOFLOW .
			not wv lost
			or NOFLOW lost bad
			and bad ENABLE FAULT
			BP-020(kind=1) FEED""",
		"tests": [["Between the marks", "steps", "ENABLE=1 SOURCE_OK=1 FLOW=60% WATER={low*10-5}% wait=0.5 FEED?1 K1?1 LOW?1 DRY?0 WATER={low+high*5}% wait=0.2 FEED?1 LOW?0 WATER={high*10+5}% wait=0.2 FEED?0 WATER={low+high*5}% wait=0.2 FEED?0 FAULT?0"],
			["Nothing flows", "steps", "ENABLE=1 SOURCE_OK=1 FLOW=60% WATER={low*10-5}% wait=0.5 FLOW=0% wait=3 FEED?1 wait=4 FEED?0 FAULT?1 FLOW=60% wait=1 FEED?0 RESET^ FEED?1 FAULT?0"],
			["Trip, source, dry", "steps", "ENABLE=1 SOURCE_OK=1 FLOW=60% WATER={low*10-5}% wait=0.5 TRIP=1 FEED?0 TRIP=0 FEED?1 SOURCE_OK=0 FEED?0 FAULT?0 WATER=2% wait=0.2 DRY?1"],
			["Sensor cut off", "steps", "ENABLE=1 SOURCE_OK=1 FLOW=60% WATER={low*10-5}% wait=0.5 WATER=~ wait=0.2 FEED?0 FAULT?1 DRY?1"]]},
	"BP-057": {"name": "Fuel feed", "tier": 9, "stage": 8, "family": "thermal", "with": ["machine_interface", "electric_inserter", "level_sensor"], "purpose": "Lets an arm bring fuel while it is wanted, and notices when none arrives.",
		"use": ["The arm that stokes a boiler", "A belt of coal that is only to run on demand"],
		"limits": "FEED leads to ENABLE of a machine interface against the arm or belt, its DONE to FED. DEMAND comes from BP-018 or BP-026. BLOCKED: it was asked for and not a piece came in all that time; it goes out with the next piece. TRIP stops it whatever else is wanted. Draught and safety valve of the boiler stay their own.",
		"params": {"least": [1, 1, 5, "Fuel is short below, tenths of the store"], "wait": [2, 0, 3, "A piece has to come within", ["5 s", "11 s", "52 s", "110 s"]]},
		"make": """
			in FUEL_LEVEL@1 DEMAND@2 FED@3 ENABLE@4 TRIP@5
			out FEED@6 LOW_FUEL@7 BLOCKED@8 VALID@9
			r:100k DEMAND -
			r:100k FED -
			r:100k TRIP -
			BP-018(low={least},high={least+1},mode=0) FUEL_LEVEL ENABLE LOW_FUEL VALID . .
			not TRIP free
			BP-003(n=3,make=3) DEMAND ENABLE free FEED
			not FEED rest
			or rest FED anew
			r:100k FEED t
			ce#{wait+2} t -
			r:22 t u
			power_mosfet anew u -
			schmitt t t1
			schmitt t1 BLOCKED""",
		"tests": [["Pieces come", "steps", "ENABLE=1 FUEL_LEVEL=90% DEMAND=0 wait=0.5 FEED?0 LOW_FUEL?0 DEMAND=1 FEED?1 [i<5 wait=2 FED^] BLOCKED?0 DEMAND=0 FEED?0"], ["?wait=0 None comes", "steps", "ENABLE=1 FUEL_LEVEL=90% DEMAND=1 wait=4 BLOCKED?0 wait=3 BLOCKED?1 FEED?1 FED^ BLOCKED?0"],
			["Trip", "steps", "ENABLE=1 FUEL_LEVEL=90% DEMAND=1 wait=0.5 TRIP=1 FEED?0 TRIP=0 FEED?1"], ["The store runs out", "steps", "ENABLE=1 FUEL_LEVEL=90% DEMAND=1 wait=0.5 FUEL_LEVEL=2% wait=0.2 LOW_FUEL?1 FEED?1 FUEL_LEVEL=~ wait=0.2 VALID?0"]]},
	# ---- energy
	"BP-058": {"name": "Generator control", "tier": 9, "stage": 8, "family": "energy", "with": ["governor_drive", "speed_sensor", "current_sensor"], "purpose": "Holds the speed of an engine and its generator while the load changes, and says when the engine can give no more.",
		"use": ["Keeps 50 hertz while machines come and go", "Tells BP-060 to switch something off"],
		"limits": "GOVERNOR leads to SPEED of a governor drive, its STEAM to READY, against a steam engine or turbine; other engines cannot be told a speed. LIMIT: it gives all it has for five seconds and the speed is still low, or the speed is not known. It makes no power: more steam does. At a stop the governor is told nothing and closes.",
		"params": {"speed": [5, 1, 8, "Speed, tenths of the scale of the sensor"], "heavy": [8, 2, 9, "Load is high above, tenths"]},
		"make": """
			in SPEED@1 LOAD@2 READY@3 ENABLE@4
			out GOVERNOR@5 AT_SPEED@6 LIMIT@7 HEAVY@8
			r:100k READY +
			r:100k ENABLE -
			and READY ENABLE go
			rp:300 + a
			rp:300 a hi
			rp:300 lo b
			rp:300 b -
			pot#{speed} lo asked hi
			opamp want want asked
			BP-048(band=1) want SPEED go GOVERNOR AT_SPEED LIMIT
			BP-018(low={heavy-1},high={heavy},mode=1) LOAD ENABLE HEAVY . . .""",
		"tests": [["Holds the speed", "steps", "ENABLE=1 READY=1 LOAD=10% SPEED={speed*10}% wait=1 AT_SPEED?1 LIMIT?0 HEAVY?0 GOVERNOR?>0.5V SPEED={speed*10+15}% wait=6 GOVERNOR?<2V AT_SPEED?0"],
			["More than the engine has", "steps", "ENABLE=1 READY=1 LOAD=95% SPEED=2% wait=0.5 HEAVY?1 wait=25 GOVERNOR?>9V LIMIT?1"], ["Speed unknown, not ready", "steps", "ENABLE=1 READY=1 LOAD=10% SPEED={speed*10}% wait=1 SPEED=~ wait=0.3 GOVERNOR?<0.5V LIMIT?1 SPEED={speed*10}% READY=0 wait=0.3 GOVERNOR?<0.5V LIMIT?0"]]},
	"BP-059": {"name": "Battery charging", "tier": 9, "stage": 8, "family": "energy", "with": ["battery_charger", "level_sensor", "voltage_sensor", "current_sensor", "contactor"], "purpose": "Charges a battery when it is low, stops when it is full and never from a source that does not fit.",
		"use": ["A bank that carries the works over the night", "Charging only while the turbine has power to spare"],
		"limits": "The contactor before the charger hangs at K1. CHARGE_LEVEL is a level sensor at the battery, VOLTAGE and CURRENT are measured at the charger's line. A wrong voltage only makes it wait. Too much current for a second stops it until RESET. The charger limits the battery's current by itself.",
		"params": {"low": [4, 1, 8, "Charges below, tenths"], "high": [9, 2, 9, "Full at, tenths"], "least": [3, 1, 8, "Least voltage of the source, tenths"], "most": [6, 2, 9, "Highest voltage, tenths"], "amps": [8, 2, 9, "Most current, tenths"]},
		"rule": [["low<high", "Charging has to start below full"], ["least<most", "The least voltage has to be below the highest"]],
		"make": """
			in CHARGE_LEVEL@1 VOLTAGE@2 CURRENT@3 ENABLE@4 RESET@5
			out CHARGE@6 FULL@7 SOURCE_BAD@8 FAULT@9
			r:22k VOLTAGE -
			r:22k CURRENT -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			BP-018(low={low},high={high},mode=0) CHARGE_LEVEL ENABLE want bv . FULL
			rp:300 + a
			rp:300 a hi
			rp:300 lo b
			rp:300 b -
			pot#{least} lo pl hi
			pot#{most} lo pm hi
			pot#{amps} lo pa hi
			opamp under VOLTAGE pl
			opamp above pm VOLTAGE
			opamp much pa CURRENT
			rp:20k + z
			rp:1k z -
			opamp ci z CURRENT
			or under above off
			and off ENABLE SOURCE_BAD
			not off fits
			not TRIPPED calm
			BP-003(n=5,make=3) want fits calm ci bv CHARGE
			and much ENABLE heavy
			r:100k heavy t
			ce:10u t -
			d t heavy
			schmitt t t1
			schmitt t1 long
			or RESET fresh clear
			BP-011(wins=1) long clear TRIPPED .
			nand bv ci lost
			or TRIPPED lost bad
			and bad ENABLE FAULT
			BP-020(kind=1) CHARGE""",
		"tests": [["Low, full, between", "steps", "ENABLE=1 VOLTAGE={least+most*5}% CURRENT=20% CHARGE_LEVEL={low*10-5}% wait=0.5 CHARGE?1 K1?1 CHARGE_LEVEL={low+high*5}% wait=0.2 CHARGE?1 CHARGE_LEVEL={high*10+5}% wait=0.2 CHARGE?0 FULL?1 CHARGE_LEVEL={low+high*5}% wait=0.2 CHARGE?0 FAULT?0"],
			["A source that does not fit", "steps", "ENABLE=1 VOLTAGE={least*10-5}% CURRENT=0% CHARGE_LEVEL={low*10-5}% wait=0.5 CHARGE?0 SOURCE_BAD?1 VOLTAGE={most*10+5}% wait=0.2 CHARGE?0 SOURCE_BAD?1 VOLTAGE={least+most*5}% wait=0.2 CHARGE?1 SOURCE_BAD?0"],
			["Too much current", "steps", "ENABLE=1 VOLTAGE={least+most*5}% CURRENT=20% CHARGE_LEVEL={low*10-5}% wait=0.5 CURRENT={amps*10+5}% wait=0.5 CHARGE?1 wait=1.5 CHARGE?0 FAULT?1 CURRENT=0% wait=1 CHARGE?0 RESET^ CHARGE?1 FAULT?0"],
			["Sensor cut off", "steps", "ENABLE=1 VOLTAGE={least+most*5}% CURRENT=20% CHARGE_LEVEL={low*10-5}% wait=0.5 CHARGE_LEVEL=~ wait=0.2 CHARGE?0 FAULT?1"]]},
	"BP-060": {"name": "Load shedding", "tier": 9, "stage": 8, "family": "energy", "with": ["current_sensor", "contactor"], "purpose": "When the load grows too great it switches off one group after the other, and brings them back one by one.",
		"use": ["Keeps the pumps running when a boiler fails", "Starts a works in steps after a power cut"],
		"limits": "Contactors of the groups at K1 to K4: group 3 goes first, group 0 last. Twice a second one goes while the load is above its limit; while it is below the lower limit one comes back every so often. After switching on, and while SUPPLY_OK is low, all are off. Without a reading nothing changes and FAULT is on. Fuses and breakers stay what they are.",
		"params": {"high": [8, 2, 9, "Switches off above, tenths of the scale"], "low": [5, 1, 8, "Brings back below, tenths"], "pace": [0, 0, 2, "One comes back every", ["2 s", "4 s", "8 s"]]}, "rule": [["low<high", "Bringing back has to begin below switching off"]],
		"make": """
			in LOAD@1 SUPPLY_OK@2 ENABLE@3
			@i<4 out GROUP{i}@{i+4}
			out SHEDDING@8 FAULT@9
			r:22k LOAD -
			r:100k SUPPLY_OK +
			r:100k ENABLE -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			rp:300 + a
			rp:300 a hi
			rp:300 lo b
			rp:300 b -
			pot#{high} lo ph hi
			pot#{low} lo pl hi
			rp:20k + z
			rp:1k z -
			opamp over ph LOAD
			opamp under LOAD pl
			opamp valid z LOAD
			nand ENABLE SUPPLY_OK dead
			or dead fresh clear
			clock#2 c
			not over quiet
			or clear over anew
			BP-014(n={pace+2},make=3) CLOCK=c ENABLE=quiet RESET=anew OVERFLOW=turn
			BP-003(n=3,make=3) turn under valid up
			and over valid down
			BP-009(n=4,make=3) SELECT=up A0=GROUP0 A1=GROUP1 A2=GROUP2 A3=GROUP3 B0=+ B1=GROUP0 B2=GROUP1 B3=GROUP2 [i<4 Y{i}=m{i}]
			BP-009(n=4,make=3) SELECT=down [i<4 A{i}=m{i} Y{i}=d{i}] B0=GROUP1 B1=GROUP2 B2=GROUP3 B3=-
			@i<4 dff d{i} c clear GROUP{i} .
			nand GROUP3 + part
			and part ENABLE SHEDDING
			not valid lost
			and lost ENABLE FAULT
			@i<4 BP-020(kind=1) GROUP{i}""",
		"tests": [["?pace=0 One by one", "steps", "ENABLE=1 SUPPLY_OK=1 LOAD=5% wait=0.4 GROUP?0 SHEDDING?1 wait=2 GROUP?1 K1?1 K2?0 wait=2 GROUP?3 wait=4 GROUP?15 SHEDDING?0"],
			["?pace=0 Too much", "steps", "ENABLE=1 SUPPLY_OK=1 LOAD=5% wait=9 GROUP?15 LOAD={high*10+5}% wait=0.6 GROUP3?0 GROUP0?1 SHEDDING?1 LOAD={low+high*5}% wait=4 GROUP3?0 GROUP0?1 LOAD={low*10-5}% wait=6 GROUP?15 LOAD={high*10+5}% wait=2.6 GROUP?0"],
			["?pace=0 Supply and sensor", "steps", "ENABLE=1 SUPPLY_OK=1 LOAD=5% wait=9 GROUP?15 LOAD=~ wait=2 GROUP?15 FAULT?1 LOAD=5% SUPPLY_OK=0 wait=0.1 GROUP?0 SUPPLY_OK=1 wait=0.1 GROUP?0 wait=2.5 GROUP?1"]]},
	"BP-061": {"name": "Backup supply", "tier": 9, "stage": 8, "family": "energy", "with": ["voltage_sensor", "contactor", "battery_bank"], "purpose": "Goes over to a second source when the first one fails and comes back when it is steady again. Never both.",
		"use": ["Battery and inverter behind the pumps", "An engine that starts when the river turbine stops"],
		"limits": "Contactor of the mains at K1, of the backup at K2, and a second of rest between them: the two sources never meet. CALL asks the backup to get ready. The mains have to be steady for ten seconds before it goes back. FAULT: neither is any good. Give both contactors a mechanical interlock as well if you have one.",
		"params": {"good": [4, 2, 8, "Good above, tenths of the scale"], "bad": [3, 1, 7, "Bad below, tenths"]}, "rule": [["bad<good", "Bad has to be below good"]],
		"make": """
			in MAINS@1 BACKUP@2 ENABLE@3
			out USE_MAINS@4 USE_BACKUP@5 CALL@6 TRANSFER@7 FAULT@8
			r:100k ENABLE -
			BP-018(low={bad},high={good},mode=1) MAINS ENABLE m . . .
			BP-018(low={bad},high={good},mode=1) BACKUP ENABLE k . . .
			r:100k + p
			ce:1u p -
			schmitt p fresh
			// after a failure the mains have to last ten seconds, at the start they need not
			r:100k m t
			ce:100u t -
			d t m
			schmitt t t1
			schmitt t1 steady
			not m gone
			and gone k away
			or USE_BACKUP away set
			nor steady fresh held
			and set held s
			or steady fresh back
			BP-011(wins=1) s back LEFT .
			not LEFT home
			and m home want
			not want nw
			and nw k alt
			BP-021(pause=1,relays=1) want alt ENABLE - USE_MAINS USE_BACKUP .
			and gone ENABLE x
			and LEFT ENABLE y
			or x y CALL
			nor USE_MAINS USE_BACKUP none
			and none ENABLE TRANSFER
			nor m k neither
			and neither ENABLE FAULT""",
		"tests": [["Over and back", "steps", "ENABLE=1 MAINS=95% BACKUP=95% wait=2 USE_MAINS?1 USE_BACKUP?0 K1?1 CALL?0 MAINS=0% wait=0.2 USE_MAINS?0 USE_BACKUP?0 TRANSFER?1 CALL?1 wait=2 USE_BACKUP?1 K2?1 K1?0 TRANSFER?0 MAINS=95% wait=5 USE_BACKUP?1 USE_MAINS?0 wait=9 USE_MAINS?1 USE_BACKUP?0"],
			["The mains flicker", "steps", "ENABLE=1 MAINS=95% BACKUP=95% wait=2 MAINS=0% wait=2 USE_BACKUP?1 MAINS=95% wait=6 MAINS=0% wait=1 MAINS=95% wait=6 USE_BACKUP?1 USE_MAINS?0"],
			["Nothing left", "steps", "ENABLE=1 MAINS=0% BACKUP=0% wait=2 USE_MAINS?0 USE_BACKUP?0 FAULT?1 CALL?1 BACKUP=95% wait=2 USE_BACKUP?1 FAULT?0"], ["Between good and bad", "steps", "ENABLE=1 MAINS=95% BACKUP=95% wait=2 MAINS={bad+good*5}% wait=1 USE_MAINS?1 MAINS=~ wait=2 USE_MAINS?0 USE_BACKUP?1"]]},
	"BP-062": {"name": "Energy counter", "tier": 9, "stage": 8, "family": "energy", "with": ["voltage_sensor", "current_sensor", "signal_tower"], "purpose": "Volts times amperes, added up over time: how much a machine really took.",
		"use": ["What a hundred boards cost in energy", "Rings when a budget is spent"],
		"limits": "With both sensors at the end of their scale it counts five and a half times a second. With scales of 500 V and 10 A one count is about 920 joules; it is right within a tenth. It counts to 63 and starts at 0 again, and ROLLED stays high from then on. Without current the count is gone. It works with direct current and with a load that takes no more current than it uses.",
		"params": {"budget": [40, 1, 63, "Alarm at"], "slow": [0, 0, 2, "Counts", ["all of them", "every second", "every fourth"]]},
		"make": """
			in VOLTAGE@1 CURRENT@2 RESET@3
			out PULSE@4 ALARM@5 ROLLED@6
			@i<6 out ENERGY{i}@{i+7}
			r:22k VOLTAGE -
			r:22k CURRENT -
			r:100k RESET -
			r:100k + p
			ce:1u p -
			schmitt p fresh
			or RESET fresh clear
			// the share of the time that belongs to the volts
			schmitt o q
			rp:100k q o
			cf#4 o -
			opamp vb vb VOLTAGE
			rp:10k vb m
			rp:15k + m
			rp:15k m -
			opamp part o m
			// a current that belongs to the amperes, for that share
			rp:30k CURRENT i
			rp:10k i -
			r:4.7k i j
			not part rest
			nmos rest j -
			opamp g e j
			r:1k g gb
			npn gb x e
			rp:49.9k e ref
			rp:15k + r1
			rp:4.99k r1 r2
			rp:20k r1 r2
			rp:499 r2 r3
			rp:499 r3 -
			opamp ref ref r3b
			rp:10k r3 r3b
			// it empties a capacitor; each time it is empty it is filled again and counts one
			cf#4 + x
			schmitt x low
			not low lift
			pmos lift x1 +
			r:22 x1 x
			join tick low
			BP-014(n={slow+6},make=3) CLOCK=tick ENABLE=+ RESET=clear [i<6 COUNT{i+slow}=ENERGY{i}] OVERFLOW=top
			and tick tick PULSE
			dff + n5 clear ROLLED .
			not ENERGY5 n5
			dip#{budget%16} [i<4 {i+1}=+ {i+1}'=t{i}]
			dip#{budget/16} [i<2 {i+1}=+ {i+1}'=t{i+4}]
			@i<6 r:10k t{i} -
			BP-008(n=6,make=3) LESS=less [i<6 A{i}=ENERGY{i} B{i}=t{i}]
			not less enough
			or enough ROLLED ALARM""",
		"tests": [["Nothing taken, nothing counted", "steps", "RESET^ VOLTAGE=0% CURRENT=100% wait=3 ENERGY?0 VOLTAGE=100% CURRENT=0% wait=3 ENERGY?0"],
			["?slow=0 Known powers", "steps", "RESET^ VOLTAGE=100% CURRENT=100% wait=0.2 ENERGY0?2.7Hz VOLTAGE=50% wait=0.1 ENERGY0?1.3Hz"],
			["?slow=0 Comes round", "steps", "RESET^ VOLTAGE=100% CURRENT=100% wait=9 ROLLED?0 ENERGY5?1 wait=5 ROLLED?1 ALARM?1 RESET^ ROLLED?0"]]},
}
