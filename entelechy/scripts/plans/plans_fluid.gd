class_name PlansFluid
extends RefCounted
## BP-151 to BP-175: oil under pressure and compressed air. See PlanBook, FluidText and CellBench.

const ALL: Dictionary = {
	# ------------------------------------------------------------ oil
	"BP-151": {"name": "Hydraulic power unit", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["hydraulic_unit", "relief_manifold", "hydraulic_hose", "hydraulic_oil"], "purpose": "A pump, a tank and the valve that protects them: where every hydraulic circuit begins.",
		"use": ["Power for a press, a lift or a clamp"], "limits": "The pump gives nearly the same flow whatever stands against it; the pressure is what the load makes of it. With nowhere to go the oil runs over the relief valve and all the power becomes heat. All oil comes back to the tank, and none is made.",
		"params": {"flow": [20, 5, 40, "Litres a minute"], "set": [160, 40, 170, "Relief, bar"], "tank": [60, 30, 200, "Tank, litres"]},
		"text": """
			unit H oil {tank}
			pump PUMP TANK P {flow} l/min 200 bar {flow*3/8+1} kW
			relief RV P TANK {set} bar
			gauge G P
			line OUT P TANK {flow} l/min
			""",
		"tests": [["Nobody takes anything", "H.OUT=0 H.PUMP=1 wait=2 H.P?>{set-1} H.P?<{set/8+set} H.RV.OPEN?1 H.PUMP.KW?>{flow*set/600}"], ["Somebody does", "H.PUMP=1 wait=2 H.P?<20 H.OUT.LPM?>{flow*8/10} H.RV.OPEN?0"], ["Stands", "H.OUT=0 H.PUMP=0 wait=2 H.P?<1 H.PUMP.KW?0"], ["No oil", "H.TANK=1 H.PUMP=1 wait=1 H.PUMP.DRY?1 H.P?<1"], ["Every litre is there", "H.PUMP=1 wait=10 H.BALANCE?<0.01 H.KJ_IN?>1"]]},
	"BP-152": {"name": "Hydraulic relief manifold", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["relief_manifold", "hydraulic_unit", "pressure_transmitter"], "purpose": "Holds the pressure of a line below what the weakest part can bear, and shows what that costs.",
		"use": ["Beside every pump", "Before a part for lower pressure"], "limits": "It opens at its setting and is wide open a tenth above it. What goes over it is lost: litres times bar are watts, and the oil gets warm. It needs its line back to the tank; when that is shut nothing protects any more except the motor of the pump, which then stands.",
		"params": {"set": [100, 40, 170, "Opens at, bar"]},
		"text": """
			unit H oil 50
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P T {set} bar
			line BACK T TANK 60 l/min
			line LOAD P TANK 6 l/min
			""",
		"tests": [["Below its setting it is shut", "H.LOAD.OPEN=1000 H.RV.SET=195 H.PUMP=1 wait=2 H.RV.OPEN?0"], ["Above it, it opens", "H.LOAD=0 H.PUMP=1 wait=2 H.RV.OPEN?1 H.RV.LPM?>18 H.P?>{set} H.P?<{set/8+set}"], ["What is let go becomes heat", "H.LOAD=0 H.PUMP=1 wait=60 H.TEMP?>21 H.KJ_OUT?0 H.KJ_HEAT?>50"], ["The way back is shut", "H.LOAD=0 H.BACK=0 H.PUMP=1 wait=3 H.P?>195 H.P?<201 H.PUMP.STUCK?1"]]},
	"BP-153": {"name": "Hydraulic directional valve", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["oil_valve", "relief_manifold", "hydraulic_unit"], "purpose": "Out, in, or stay where you are: two coils decide where the oil goes.",
		"use": ["Every cylinder that has to come back"], "limits": "With both coils on it does the same as with none. In the middle this one shuts all four lines, so the cylinder stays, and the pump goes over the relief valve.",
		"text": """
			unit H oil 50
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK 140 bar
			valve V P TANK A B shut
			cylinder CYL A B 50 28 400 mm
			load CYL 5 kN
			""",
		"tests": [["Out", "H.PUMP=1 H.V.A=1 wait=1 H.CYL.MMS?>100 wait=4 H.CYL.END?1"], ["Back, and faster", "H.PUMP=1 H.V.A=1 wait=5 H.V.A=0 H.V.B=1 H.CYL.MMS?<-150 wait=4 H.CYL.HOME?1"], ["It stays", "H.PUMP=1 H.V.A=1 wait=1 H.V.A=0 wait=0.5 H.CYL.MMS?0~0.5 wait=5 H.CYL.MM?>100 H.CYL.MM?<350"], ["Both coils are none", "H.PUMP=1 H.V.A=1 H.V.B=1 wait=2 H.CYL.MM?<50"], ["No litre is lost", "H.PUMP=1 H.V.A=1 wait=3 H.V.A=0 H.V.B=1 wait=3 H.BALANCE?<0.01"]]},
	"BP-154": {"name": "Hydraulic flow regulator", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["flow_regulator", "oil_valve", "hydraulic_unit"], "purpose": "A rod that goes out at the same speed with and without a load.",
		"use": ["Feed of a tool", "A lift that shall not jump"], "limits": "It can only hold back. What the pump gives too much goes over the relief valve. When the load needs more pressure than there is, the rod stands whatever is set here. Backwards it does not regulate.",
		"params": {"flow": [4, 2, 15, "Litres a minute"]},
		"text": """
			unit H oil 50
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK 140 bar
			valve V P TANK A0 B shut
			flow F A0 A {flow} l/min
			cylinder CYL A B 50 28 1000 mm
			""",
		"tests": [["Its speed is flow by area", "H.PUMP=1 H.V.A=1 wait=2 H.CYL.MMS?{flow*85/10}~{flow/2+1}"], ["The same with a load", "H.CYL.LOAD=15 H.PUMP=1 H.V.A=1 wait=2 H.CYL.MMS?{flow*85/10}~{flow/2+1}"], ["Too heavy", "H.CYL.LOAD=40 H.PUMP=1 H.V.A=1 wait=2 H.CYL.MM?<1 H.F.LPM?<0.2"], ["Freely back", "H.PUMP=1 H.V.A=1 wait=4 H.V.A=0 H.V.B=1 H.CYL.MMS?<-100"]]},
	"BP-155": {"name": "Hydraulic cylinder", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["oil_valve", "hydraulic_unit", "relief_manifold", "hydraulic_lift"], "purpose": "What a cylinder can push and how fast it goes, for your bore, rod and stroke.",
		"use": ["Choosing a cylinder before it is built"], "limits": "Force is pressure times area; the rod takes some of the area away on the way back, so it pulls less and goes faster. At its ends it stops, and the pressure climbs to the relief valve.",
		"params": {"bore": [63, 25, 160, "Bore, mm"], "rod": [36, 12, 110, "Rod, mm"], "stroke": [400, 50, 2000, "Stroke, mm"], "load": [20, 0, 200, "Load, kN"], "bar": [150, 40, 190, "Pressure, bar"]}, "rule": [["rod*10<bore*8", "The rod has to be thinner than eight tenths of the bore"], ["load*130000<bore*bore*bar*10", "This load is too heavy for this bore and pressure"]],
		"text": """
			unit H oil 200
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK {bar} bar
			valve V P TANK A B shut
			cylinder CYL A B {bore} {rod} {stroke} mm
			load CYL {load} kN
			""",
		"tests": [["It goes out to its end", "H.PUMP=1 H.V.A=1 wait={bore*bore*stroke/420000+4} H.CYL.END?1 H.CYL.MM?{stroke}~1 H.CYL.STUCK?0"], ["And back", "H.PUMP=1 H.V.A=1 wait=1 H.V.A=0 H.V.B=1 wait={bore*bore*stroke/420000+4} H.CYL.HOME?1"], ["Too heavy: nothing moves, nothing is gained", "H.CYL.LOAD={bore*bore*bar/12700*2+5} H.PUMP=1 H.V.A=1 wait=3 H.CYL.MM?<1 H.KJ_OUT?<0.1"], ["It gives no more than it was given", "H.PUMP=1 H.V.A=1 wait=5 H.BALANCE?<0.01"]]},
	"BP-156": {"name": "Hydraulic motor", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["hydraulic_motor", "oil_valve", "hydraulic_unit"], "purpose": "Turns oil into a slow and strong shaft that may stand still under load.",
		"use": ["A winch", "A mixer full of concrete", "Any shaft that has to start under load"], "limits": "Speed is flow by the size of the motor, torque is pressure times its size. When the load is more than the pressure can turn it stands and takes no harm; the oil goes over the relief valve.",
		"params": {"size": [50, 10, 250, "Size, cm3 a turn"], "load": [40, 1, 400, "Load, N*m"]}, "rule": [["load*50<size*150", "This load is too much for this size"]],
		"text": """
			unit H oil 60
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK 150 bar
			valve V P TANK A B idle
			motor M A B {size} cm3 {load} N*m
			""",
		"tests": [["It turns", "H.PUMP=1 H.V.A=1 wait=3 H.M.RPM?>{15000/size} H.M.RPM?<{21000/size}"], ["The other way", "H.PUMP=1 H.V.B=1 wait=3 H.M.RPM?<-{15000/size}"], ["Too heavy", "H.PUMP=1 H.V.A=1 H.M.LOAD={size*4} wait=3 H.M.RPM?0 H.M.STUCK?1 H.P?>150"], ["Less comes out than goes in", "H.PUMP=1 H.V.A=1 wait=5 H.KJ_OUT?>0.01 H.M.KW?<5"], ["At rest the pump idles", "H.PUMP=1 wait=2 H.M.RPM?0 H.P?<20 H.PUMP.KW?<1"]]},
	"BP-157": {"name": "Hydraulic accumulator", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["oil_accumulator", "hydraulic_unit", "relief_manifold"], "purpose": "A small pump fills it slowly, a big cylinder empties it in a second.",
		"use": ["A press that works for one second in ten", "A clamp that has to hold when the current is gone"], "limits": "It gives back only what was put in, and only down to the pressure of its gas; below that it is empty. A check valve keeps it from running back through the pump.",
		"params": {"size": [10, 2, 50, "Gas, litres"], "gas": [60, 20, 100, "Gas pressure, bar"]},
		"text": """
			unit H oil 100
			pump PUMP TANK P0 6 l/min 200 bar 2.2 kW
			relief RV P0 TANK 160 bar
			check CV P0 P 40 l/min
			store ACC P {size} l {gas} bar
			valve V P TANK A B shut
			cylinder CYL A B 50 28 400 mm
			load CYL {gas/10} kN
			""",
		"tests": [["It fills up to the relief valve", "H.PUMP=1 wait={size*8+10} H.P?>150 H.ACC.L?>{size*3/10} H.ACC.L?<{size}"], ["It works without the pump", "H.PUMP=1 wait={size*8+10} H.PUMP=0 H.V.A=1 wait=2 H.CYL.END?1 H.P?>{gas}"], ["It is not endless", "H.PUMP=0 H.V.A=1 wait=5 H.CYL.MM?<5 H.ACC.L?0~0.01"], ["It gives no more than it took", "H.PUMP=1 wait={size*8+10} H.ACC.KJ?>1 H.BALANCE?<0.01"]]},
	"BP-158": {"name": "Hydraulic filter", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["oil_filter", "pressure_transmitter", "filter_element"], "purpose": "Two gauges tell when a filter is full, before the oil goes past it.",
		"use": ["The way back to the tank"], "limits": "It takes in about twenty thousand litres before it is full. Above five bar it lets the oil past, dirty as it is: better a dirty pump than a burst hose. Only the pressure before and behind it tells; nobody looks inside.",
		"params": {"warn": [2, 2, 4, "Warns at a loss of, bar"]},
		"text": """
			unit H oil 50
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			gauge BEFORE P
			filter F P Q 40 l/min
			gauge BEHIND Q
			line USE Q TANK 20 l/min
			unit PLC plc
			in BEFORE 1.1 analog
			in BEHIND 1.2 analog
			num LOSS
			LOSS = (BEFORE - BEHIND) / 4
			FULL on 5s if LOSS >= {warn}
			alarm SERVICE if FULL "The filter is full"
			show LOSS "Loss in bar"
			wire H.BEFORE PLC.BEFORE
			wire H.BEHIND PLC.BEHIND
			""",
		"tests": [["New", "H.PUMP=1 wait=8 H.F.DROP?<2 PLC.SERVICE?0 H.F.LPM?>15"], ["Full", "H.F.DIRT=1000 H.PUMP=1 wait=10 H.F.DROP?>{warn} PLC.SERVICE?1"], ["It fills by itself", "H.PUMP=1 wait=60 H.F.DIRT?>0"], ["Past it, not through it", "H.F.DIRT=1000 H.PUMP=1 wait=5 H.F.DROP?<8 H.USE.LPM?>15"]]},
	"BP-159": {"name": "Hydraulic test bench", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["hydraulic_unit", "pressure_transmitter", "flow_transmitter", "relief_manifold", "plc_cpu"], "purpose": "Presses a part to its test pressure, shuts it off and watches whether it holds.",
		"use": ["Hoses and cylinders before they are built in"], "limits": "It tells good from bad only when the test pressure was reached. A part that never gets there is bad as well, and it says which of the two it was. Nothing here gives leave to test real parts.",
		"params": {"bar": [150, 50, 180, "Test pressure, bar"], "hold": [5, 2, 60, "Holds for, seconds"], "loss": [10, 2, 40, "May lose, bar"]},
		"text": """
			unit H oil 50
			pump PUMP TANK P 6 l/min 200 bar 3 kW
			relief RV P TANK {bar+15} bar
			check CV P Q 40 l/min
			gauge G Q
			valve3 OFF TANK Q0 VENT
			line OPEN Q TANK 20 l/min
			leak BAD Q 2 l/min
			unit PLC plc
			in BAR 1.1 analog
			key GO "Test"
			out PUMP 2.1
			out LET_GO 2.2
			bit HOLDING
			bit SAYS
			num SEEN
			bit GOOD
			bit BAD
			sequence T if GO reset if ACK
			step PRESS do PUMP then WAIT when BAR >= {bar*4} fail after 20s
			step WAIT then HOLD when T.time >= 1s
			step HOLD do HOLDING then SAY when T.time >= {hold}s
			step SAY do LET_GO, SAYS then end when T.time >= 2s
			SEEN = BAR if HOLDING
			GOOD set if rise(SAYS) & SEEN >= {bar-loss*4}
			BAD set if rise(SAYS) & SEEN < {bar-loss*4} | T.fault
			GOOD reset if GO
			BAD reset if GO
			lamp GOOD "Good"
			lamp BAD "Bad"
			alarm NEVER if T.fault "It never reached the pressure"
			wire H.G PLC.BAR
			wire PLC.PUMP H.PUMP
			wire PLC.LET_GO H.OPEN
			""",
		"tests": [["A good part", "GO^ wait={hold+12} GOOD?1 BAD?0 H.Q?<5"], ["It leaks", "H.BAD=1 GO^ wait={hold+30} GOOD?0 BAD?1"], ["The pump draws air", "H.TANK=1 GO^ wait=25 GOOD?0 BAD?1 NEVER?1"], ["Two after each other", "GO^ wait={hold+12} GOOD?1 GO^ GOOD?0 wait={hold+12} GOOD?1"]]},
	"BP-160": {"name": "Hydraulic press", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["hydraulic_press", "oil_valve", "relief_manifold", "hydraulic_unit", "plc_cpu"], "purpose": "Down with both keys held, through the piece, up again: a press that makes nothing when it is too weak.",
		"use": ["Panels, shells, bearings on their shafts"], "limits": "It needs both keys within half a second, and goes up when one is let go. The piece is made only when the ram has gone all the way; when the pressure is too low it stops on the piece, says so and goes up, and the piece stays as it was.",
		"params": {"bar": [160, 100, 190, "Pressure, bar"], "late": [20, 15, 90, "Longest stroke, seconds"]},
		"text": """
			unit H oil 60
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK {bar} bar
			valve V P TANK A B idle
			cylinder RAM A B 125 70 400 mm
			wall RAM 330 mm
			press TABLE RAM IN OUT pressed_panel
			unit PLC plc
			in LEFT 1.1
			in RIGHT 1.2
			in TOP 1.3
			in MADE 1.4
			in PIECE 1.5
			out DOWN 2.1
			out UP 2.2
			out PUMP 2.3
			bit WEAK
			num MADE_N
			PUMP = GO | UP
			ONE pulse 0.5s if LEFT & !RIGHT
			TWO pulse 0.5s if RIGHT & !LEFT
			bit GO
			GO set if rise(LEFT & RIGHT) & (ONE | TWO | rise(LEFT) & rise(RIGHT)) & TOP & PIECE & !WEAK
			GO reset if !LEFT | !RIGHT | DONE | SLOW
			bit DONE
			DONE set if MADE
			DONE reset if TOP & !LEFT & !RIGHT
			SLOW on {late}s if DOWN
			WEAK set if SLOW
			WEAK reset if ACK
			DOWN = GO & !DONE
			UP = !DOWN & !TOP
			MADE_N = MADE_N + 1 if rise(MADE)
			alarm TOO_WEAK if WEAK "It does not get through the piece"
			show MADE_N "Pieces"
			wire H.RAM.HOME PLC.TOP
			wire H.TABLE.DONE PLC.MADE
			wire H.TABLE.PART PLC.PIECE
			wire PLC.DOWN H.V.A
			wire PLC.UP H.V.B
			wire PLC.PUMP H.PUMP
			""",
		"tests": [["A panel", "IN=steel_sheet*2 wait=1 LEFT=1 RIGHT=1 wait=20 LEFT=0 RIGHT=0 wait=16 OUT?pressed_panel*1 IN?0 H.TABLE.PART?1 H.RAM.HOME?1"], ["One hand is not enough", "IN=steel_sheet wait=1 LEFT=1 wait=1 RIGHT=1 wait=3 H.RAM.MM?<2 OUT?0"], ["A hand let go", "IN=steel_sheet wait=1 LEFT=1 RIGHT=1 wait=2 LEFT=0 wait=6 H.RAM.HOME?1 OUT?0"], ["Too weak: nothing is made", "H.RV.SET=20 IN=steel_sheet wait=1 LEFT=1 RIGHT=1 wait={late+15} OUT?0 WEAK?1 TOO_WEAK?1"], ["Nothing under it", "wait=1 LEFT=1 RIGHT=1 wait=3 H.RAM.MM?<2"]]},
	"BP-161": {"name": "Hydraulic lift", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["hydraulic_lift", "oil_valve", "flow_regulator", "hydraulic_unit"], "purpose": "Carries goods up, waits there until they are off, and comes down slowly.",
		"use": ["From a belt on the ground to one on a platform", "Loading a wagon"], "limits": "The shut valve holds it, not the pump: it stays up without current. Down it goes by its weight through a flow regulator, never faster than that. A load it cannot lift stays at the bottom and is reported.",
		"params": {"kn": [3, 1, 15, "Its own weight, kN"], "slow": [6, 4, 15, "Down with, l/min"]},
		"text": """
			unit H oil 50
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK 140 bar
			valve V P TANK A0 B0 shut
			flow DOWN A A0 {slow} l/min
			cylinder CYL A TANK 50 28 800 mm
			load CYL {kn} kN
			lift L CYL LOW HIGH 20
			unit PLC plc
			in BOTTOM 1.1
			in TOP 1.2
			in LOADED 1.3
			key GO "Up"
			out PUMP 2.1
			out UP 2.2
			out DOWN 2.3
			sequence MOVE if GO & BOTTOM & LOADED reset if ACK
			step RISE do PUMP, UP then EMPTY when TOP fail after 15s
			step EMPTY then SINK when !LOADED
			step SINK do DOWN then end when BOTTOM fail after 60s
			alarm HEAVY if MOVE.fault "It does not get up or down"
			wire H.CYL.HOME PLC.BOTTOM
			wire H.CYL.END PLC.TOP
			wire H.L.PART PLC.LOADED
			wire PLC.PUMP H.PUMP
			wire PLC.UP H.V.A
			wire PLC.DOWN H.V.B
			""",
		"tests": [["Up, off and down", "LOW=steel_plate*5 wait=2 GO^ wait=12 HIGH?steel_plate*5 LOW?0 wait=30 H.CYL.HOME?1"], ["It waits until it is empty", "LOW=steel_plate*5 HIGH.room=3 wait=2 GO^ wait=20 HIGH?3 H.CYL.END?1 HIGH.room=40 wait=30 HIGH?5 H.CYL.HOME?1"], ["The current fails on the way", "LOW=steel_plate wait=2 GO^ wait=2 PLC.power=0 wait=1 H.CYL.MMS?0~1 H.CYL.MM?>50"], ["Too heavy", "H.CYL.LOAD=40 LOW=steel_plate wait=2 GO^ wait=18 H.CYL.HOME?1 HEAVY?1 HIGH?0"], ["Slowly down", "LOW=steel_plate wait=2 GO^ wait=9 H.CYL.MMS?<0 H.CYL.MMS?>-{slow*10}"]]},
	"BP-162": {"name": "Hydraulic clamping fixture", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["hydraulic_clamp", "oil_valve", "hydraulic_unit", "machine_interface"], "purpose": "A drill that turns only while the piece is held, and a clamp that opens only when the drill has stopped.",
		"use": ["Drilling, milling, sawing"], "limits": "Tight means: the arm has met the piece and presses with at least half of its full force. Pressure lost in the middle of the work stops the machine at once.",
		"params": {"wait": [1, 0, 10, "Seconds after the work before it opens"]},
		"text": """
			unit H oil 50
			pump PUMP TANK P 10 l/min 200 bar 3 kW
			relief RV P TANK 120 bar
			valve V P TANK A B shut
			cylinder ARM A B 50 28 100 mm
			wall ARM 60 mm
			unit DRILL machine machine_plate
			unit PLC plc
			in TIGHT 1.1
			in OPEN 1.2
			in THERE 1.3
			in RUNS 1.4
			switch ON "On"
			out PUMP 2.1
			out CLOSE 2.2
			out LET 2.3
			out DRILL 2.4
			REST on {wait}s if !RUNS & !THERE
			PUMP = ON
			CLOSE = ON & THERE | TIGHT & !REST
			LET = !CLOSE & !OPEN
			DRILL = ON & TIGHT
			lamp TIGHT "Tight"
			LATE on 5s if CLOSE & !TIGHT
			alarm NO_GRIP if LATE "The clamp does not get tight"
			wire H.ARM.TIGHT PLC.TIGHT
			wire H.ARM.HOME PLC.OPEN
			wire DRILL.INPUT PLC.THERE
			wire DRILL.RUN PLC.RUNS
			wire PLC.PUMP H.PUMP
			wire PLC.CLOSE H.V.A
			wire PLC.LET H.V.B
			wire PLC.DRILL DRILL.ENABLE
			""",
		"tests": [["Held, then worked", "DRILL=steel_plate*2 ON=1 wait=1 DRILL.out?0 wait=30 DRILL.out?>0 wait=10 H.ARM.HOME?1"], ["Nothing without a grip", "H.RV.SET=10 DRILL=steel_plate*2 ON=1 wait=15 DRILL.out?0 NO_GRIP?1"], ["The pressure is lost", "DRILL=steel_plate*2 ON=1 wait=3 H.ARM.TIGHT?1 H.RV.SET=10 wait=1 H.ARM.TIGHT?0 PLC.DRILL?0"]]},
	"BP-163": {"name": "Several cylinders on one pump", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["hydraulic_unit", "oil_valve", "flow_transmitter", "plc_cpu"], "purpose": "Shares the litres of one pump among cylinders: the clamp first, the others when it holds.",
		"use": ["One hydraulic unit for a whole cell"], "limits": "One pump gives its flow only once. Without order the lightest load takes it all and the others wait. Here one moves at a time, by rank; the clamp keeps its pressure through a check valve while the others work.",
		"text": """
			unit H oil 80
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P TANK 150 bar
			check CV P PC 60 l/min
			valve V1 PC TANK A1 B1 shut
			valve V2 P TANK A2 B2 shut
			valve V3 P TANK A3 B3 shut
			cylinder CLAMP A1 B1 50 28 100 mm
			wall CLAMP 60 mm
			cylinder LEFT A2 B2 50 28 400 mm
			load LEFT 8 kN
			cylinder RIGHT A3 B3 50 28 400 mm
			load RIGHT 2 kN
			unit PLC plc
			in TIGHT 1.1
			in LEFT_OUT 1.2
			in RIGHT_OUT 1.3
			switch ASK_LEFT "Left out"
			switch ASK_RIGHT "Right out"
			switch ON "On"
			out PUMP 2.1
			out CLAMP 2.2
			out LEFT 2.3
			out RIGHT 2.4
			PUMP = ON
			CLAMP = ON
			LEFT = TIGHT & ASK_LEFT & !LEFT_OUT
			RIGHT = TIGHT & ASK_RIGHT & !RIGHT_OUT & (LEFT_OUT | !ASK_LEFT)
			wire H.CLAMP.TIGHT PLC.TIGHT
			wire H.LEFT.END PLC.LEFT_OUT
			wire H.RIGHT.END PLC.RIGHT_OUT
			wire PLC.PUMP H.PUMP
			wire PLC.CLAMP H.V1.A
			wire PLC.LEFT H.V2.A
			wire PLC.RIGHT H.V3.A
			""",
		"tests": [["One after the other", "PLC.ON=1 PLC.ASK_LEFT=1 PLC.ASK_RIGHT=1 wait=1 H.LEFT.MM?>50 H.RIGHT.MM?<5 wait=8 H.LEFT.END?1 H.RIGHT.END?1"], ["Without an order the light one goes first", "H.PUMP=1 PLC.ON=1 PLC.ASK_RIGHT=1 wait=5 H.RIGHT.END?1 H.LEFT.MM?<5"], ["The clamp first", "PLC.ON=1 PLC.ASK_LEFT=1 H.LEFT.MM?<1"], ["The clamp stays tight", "PLC.ON=1 PLC.ASK_LEFT=1 PLC.ASK_RIGHT=1 wait=2 H.CLAMP.TIGHT?1 wait=2 H.CLAMP.TIGHT?1 wait=3 H.CLAMP.TIGHT?1"], ["No litre is given twice", "PLC.ON=1 PLC.ASK_LEFT=1 PLC.ASK_RIGHT=1 wait=6 H.BALANCE?<0.01"]]},
	"BP-164": {"name": "Hydraulic cooling circuit", "tier": 15, "family": "hydraulics", "sort": "fluid", "with": ["oil_cooler", "temperature_sensor", "hydraulic_unit", "plc_cpu"], "purpose": "Cools the oil only when it is hot, and stops the pump before the oil gets too thin.",
		"use": ["A unit that works all day"], "limits": "The cooler takes away in proportion to how hot the oil is, and only out of oil that flows through it. When it does not get cooler the pump stops at the upper limit and stays off until it is cool again.",
		"params": {"warm": [45, 30, 60, "Cools above, degrees"], "stop": [68, 50, 80, "Stops at, degrees"]}, "rule": [["warm+9<stop", "It has to cool well before it stops"]],
		"text": """
			unit H oil 40
			pump PUMP TANK P 20 l/min 200 bar 7.5 kW
			relief RV P T 160 bar
			cooler K T TANK 40 l/min 8 kW
			unit PLC plc
			in OIL 1.1 analog
			switch ON "On"
			out PUMP 2.1
			out FAN 2.2
			bit HOT
			FAN set if OIL > {warm}
			FAN reset if OIL < {warm-4}
			HOT set if OIL > {stop} | !valid(OIL)
			HOT reset if OIL < {warm} & ACK
			PUMP = ON & !HOT
			show OIL "Oil, degrees"
			alarm TOO_HOT if HOT "The oil is too hot: the pump stands"
			wire H.TEMP PLC.OIL
			wire PLC.PUMP H.PUMP
			wire PLC.FAN H.K.WATER
			""",
		"tests": [["Cold oil is not cooled", "ON=1 wait=5 FAN?0 PUMP?1"], ["It keeps it below the limit", "H.TEMP={warm-2} ON=1 wait=400 H.TEMP?>{warm-6} H.TEMP?<{stop} PUMP?1"], ["The cooler is broken", "H.TEMP={stop-1} ON=1 H.K.WATER=0 PLC.FAN?1 H.TEMP={stop+1} wait=1 PUMP?0 TOO_HOT?1"], ["The oil only goes round", "ON=1 wait=60 H.BALANCE?<0.01"]]},
	# ------------------------------------------------------------ air
	"BP-165": {"name": "Pneumatic compressor", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_compressor", "air_tank", "pressure_transmitter", "plc_cpu"], "purpose": "Runs from low to high and then rests, instead of starting every few seconds.",
		"use": ["The beginning of every air line"], "limits": "The last bars cost the most: from 7 to 8 bar takes more work than from 0 to 1. Between switching on and off it needs a tank. When it runs too long without getting there, somebody uses more than it makes, or air is leaking.",
		"params": {"low": [6, 2, 7, "Starts below, bar"], "high": [7, 3, 8, "Stops above, bar"], "tank": [100, 20, 500, "Tank, litres"], "late": [300, 30, 900, "Longest run, seconds"]}, "rule": [["low<high", "It has to start below where it stops"]],
		"text": """
			unit A air
			compressor C AIR P 250 l/min 9 bar 2.2 kW
			vessel TANK1 P {tank} l
			gauge G P
			line USE P AIR 200 l/min
			unit PLC plc
			in BAR 1.1 analog
			switch ON "On"
			out RUN 2.1
			RUN set if ON & BAR < {low*100} & valid(BAR)
			RUN reset if !ON | BAR > {high*100-20} | !valid(BAR)
			LONG on {late}s if RUN
			alarm TOO_LONG if LONG "It does not reach its pressure"
			show BAR "Hundredths of a bar"
			wire A.G PLC.BAR
			wire PLC.RUN A.C
			""",
		"tests": [["It fills and rests", "A.USE=0 ON=1 wait={tank*high/3+20} RUN?0 A.P?{high}~0.4 wait=30 RUN?0"], ["It starts again", "A.USE=0 ON=1 wait={tank*high/3+20} A.USE=1 A.USE.OPEN=300 wait={tank/2+20} A.P?>{low-1}"], ["More is used than it makes", "A.USE.OPEN=1000 ON=1 wait={late+5} TOO_LONG?1"], ["It costs what it gives", "A.USE=0 ON=1 wait=30 A.KJ_IN?>2 A.BALANCE?<0.5"]]},
	"BP-166": {"name": "Compressed air storage", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_tank", "air_compressor", "pressure_transmitter"], "purpose": "How long a tank feeds a machine, and what is left when the compressor stands.",
		"use": ["Choosing the size of a tank"], "limits": "A tank gives only what lies above the pressure the machine needs: from 7 down to 5 bar two litres of open air for every litre of tank. It cannot be filled above what the compressor reaches.",
		"params": {"tank": [100, 50, 500, "Tank, litres"], "use": [120, 20, 400, "Use, litres a minute"], "need": [4, 2, 6, "Needs, bar"]},
		"text": """
			unit A air
			compressor C AIR P 250 l/min 8 bar 2.2 kW
			vessel T P {tank} l
			reducer R P Q {need} bar
			line USE Q AIR {use} l/min
			gauge G Q
			""",
		"tests": [["It fills", "A.USE=0 A.C=1 wait={tank*2+10} A.P?>7 A.P?<8.1"], ["And feeds alone for a while", "A.USE=0 A.C=1 wait={tank*2+10} A.C=0 A.USE=1 wait={tank/8+1} A.Q?>{need-1} A.P?<7.5"], ["It is not endless", "A.USE=0 A.C=1 wait={tank*2+10} A.C=0 A.USE=1 wait={tank*20/use*20+150} A.P?<{need}"], ["Nothing is lost", "A.USE=0 A.C=1 wait=60 A.BALANCE?<0.5"]]},
	"BP-167": {"name": "Air service unit", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_service_unit", "air_tank", "pressure_transmitter"], "purpose": "Whatever the tank does, behind it there is always the same pressure.",
		"use": ["In front of every machine that lives on air", "A gripper that shall not crush"], "limits": "It can only take pressure away. When the tank falls below its setting, or more is drawn than it lets through, the pressure behind it falls too.",
		"params": {"set": [5, 1, 7, "Behind it, bar"]},
		"text": """
			unit A air
			compressor C AIR P 250 l/min 9 bar 2.2 kW
			vessel T P 50 l
			reducer R P Q {set} bar
			line USE Q AIR 100 l/min
			line BIG Q AIR 1500 l/min
			""",
		"tests": [["Steady while the tank rises", "A.USE=0 A.BIG=0 A.C=1 A.T.BAR=7.5 wait=2 A.Q?{set}~0.3 wait=30 A.Q?{set}~0.3 A.P?>7.5"], ["Steady while somebody draws", "A.USE=0 A.BIG=0 A.C=1 A.T.BAR=8 wait=2 A.USE=1 A.USE.OPEN=300 wait=5 A.Q?{set}~0.4"], ["Too much is drawn", "A.USE=0 A.BIG=0 A.C=1 A.T.BAR=8 wait=2 A.BIG=1 wait=5 A.Q?<{set-0}"], ["It cannot make pressure", "A.USE=0 A.BIG=0 A.C=0 wait=2 A.Q?<0.1"]]},
	"BP-168": {"name": "Pneumatic directional valve", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_valve", "air_tank", "silencer"], "purpose": "Feeds one side and lets the other out into the open; with a shut middle the rod stays, softly.",
		"use": ["Every air cylinder"], "limits": "What is let out is gone: each stroke costs its cylinder full of pressed air. In the shut middle a rod stays, but a load still moves it, for air gives way.",
		"text": """
			unit A air
			vessel T P 100 l
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			valve V P AIR A B shut
			cylinder CYL A B 40 16 300 mm
			""",
		"tests": [["Out and back", "A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=1 A.CYL.END?1 A.V.A=0 A.V.B=1 wait=1 A.CYL.HOME?1"], ["The other side is let out", "A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=2 A.B?<0.1 A.A?>5"], ["Without a coil it stays", "A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=1 A.V.A=0 wait=5 A.CYL.END?1 A.A?>4"], ["Every stroke costs air", "A.C=1 A.T.BAR=7 wait=2 A.C=0 A.V.A=1 wait=1 A.V.A=0 A.V.B=1 wait=1 A.V.B=0 A.V.A=1 wait=1 A.V.A=0 A.V.B=1 wait=1 A.P?<6.9"]]},
	"BP-169": {"name": "Pneumatic cylinder", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_valve", "air_pusher", "air_service_unit"], "purpose": "What an air cylinder can push, for your bore, stroke, pressure and load.",
		"use": ["Choosing a cylinder"], "limits": "Six bar on a bore of 40 mm push with 75 kg, no more. When the air is gone, a load pushes it back. It is quick and has no patience: for a slow and even way take oil or a screw.",
		"params": {"bore": [40, 10, 160, "Bore, mm"], "stroke": [300, 20, 1000, "Stroke, mm"], "newton": [200, 0, 5000, "Load, N"], "bar": [6, 2, 7, "Pressure, bar"]}, "rule": [["newton*18<bore*bore*bar", "This load is too heavy for this bore and pressure"]],
		"text": """
			unit A air
			compressor C AIR P 250 l/min 9 bar 2.2 kW
			vessel T P 100 l
			reducer R P Q {bar} bar
			valve V Q AIR A B vent
			cylinder CYL A B {bore} {bore/3} {stroke} mm
			""",
		"tests": [["It goes out with its load", "A.CYL.LOAD={newton}e-3 A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait={stroke*bore/10000+4} A.CYL.END?1"], ["It pushes at its end", "A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait={stroke*bore/10000+6} A.CYL.KN?>{bore*bore*bar/2}e-4"], ["Too heavy", "A.CYL.LOAD={bore*bore*bar/10}e-3 A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=3 A.CYL.MM?<5"], ["The air is gone: the load comes back", "A.CYL.LOAD={bore*bore/20+newton+100}e-3 A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait={stroke*bore/10000+4} A.V.A=0 wait={stroke*bore/5000+5} A.CYL.MM?<5"]]},
	"BP-170": {"name": "Pneumatic gripper", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_gripper", "air_valve", "pressure_transmitter", "plc_cpu"], "purpose": "Picks one piece at a time, and knows at every moment whose it is, also when the air fails.",
		"use": ["From a belt into a fixture"], "limits": "The jaws hold as long as their line has pressure. A check valve and a small vessel keep them shut for a while when the supply fails; the program then brings the piece back to where it came from instead of letting it fall.",
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 50 l
			gauge G P
			check CV P PG 200 l/min
			vessel KEEP PG 5 l
			valve V P AIR A B spring
			valve3 J PG AIR GRIP
			cylinder ARM A B 32 12 900 mm
			spring ARM 0.1 N/mm
			jaws HAND GRIP ARM FROM TO 4 bar
			unit PLC plc
			in BAR 1.1 analog
			in BACK 1.2
			in THERE 1.3
			in HOLDS 1.4
			switch ON "On"
			out AIR_ON 2.1
			out GO 2.2
			out SHUT 2.3
			bit CARRY
			AIR_ON = ON
			ENOUGH on 1s if BAR > 55%
			CARRY set if ON & BACK & HOLDS & ENOUGH
			CARRY reset if REST | !ENOUGH
			bit OPEN
			OPEN set if THERE & CARRY
			OPEN reset if BACK
			REST on 0.5s if OPEN & !HOLDS
			SHUT = ON & (BACK & ENOUGH | HOLDS) & !OPEN
			GO = CARRY
			alarm NO_AIR if ON & !ENOUGH & BAR < 40% "There is not enough air"
			wire A.G PLC.BAR
			wire A.ARM.HOME PLC.BACK
			wire A.ARM.END PLC.THERE
			wire A.HAND.HELD PLC.HOLDS
			wire PLC.AIR_ON A.C
			wire PLC.GO A.V.A
			wire PLC.SHUT A.J.A
			""",
		"tests": [["Three pieces", "FROM=copper_plate*3 ON=1 A.T.BAR=6 wait=30 TO?copper_plate*3 FROM?0 A.FELL?0"], ["Without air nothing is held", "FROM=copper_plate*3 wait=5 FROM?3 A.HAND.HELD?0"], ["The air fails with a piece in the jaws", "FROM=copper_plate ON=1 A.T.BAR=6 A.KEEP.BAR=6 wait=0.8 A.HAND.HELD?1 A.T.BAR=0 wait=5 TO?0 A.FELL?0 A.HAND.HELD?1 A.ARM.HOME?1"], ["Their own line loses its air on the way: the piece falls and is counted", "FROM=copper_plate ON=1 A.T.BAR=6 A.KEEP.BAR=6 wait=1 A.KEEP.BAR=0 wait=1 A.FELL?1 TO?0 FROM?0"]]},
	"BP-171": {"name": "Pneumatic ejector", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_pusher", "air_valve", "item_reader"], "purpose": "Shoves a finished piece out of the way, and waits when there is no room for it.",
		"use": ["Behind a press or a packing machine"], "limits": "When the place behind it is full the rod stops with the piece before it, and after a while it says so. Nothing is pushed into nothing, and the piece is not lost.",
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 50 l
			valve V P AIR A B spring
			cylinder ROD A B 40 16 300 mm
			push E ROD TABLE BOX
			unit PLC plc
			in LIES 1.1
			in OUT_ 1.2
			in HOME 1.3
			in JAM 1.4
			switch ON "On"
			out AIR_ON 2.1
			out PUSH 2.2
			AIR_ON = ON
			READY on 0.3s if LIES & HOME
			PUSH = ON & (READY | PUSH) & !OUT_
			LATE on 3s if JAM
			alarm FULL if LATE "There is no room for the piece"
			wire A.E.PART PLC.LIES
			wire A.ROD.END PLC.OUT_
			wire A.ROD.HOME PLC.HOME
			wire A.E.JAM PLC.JAM
			wire PLC.AIR_ON A.C
			wire PLC.PUSH A.V.A
			""",
		"tests": [["Out with them", "TABLE=copper_plate*4 ON=1 A.T.BAR=6 wait=20 BOX?copper_plate*4 TABLE?0"], ["No room", "BOX.room=2 TABLE=copper_plate*4 ON=1 A.T.BAR=6 wait=20 BOX?2 TABLE?1 A.E.PART?1 FULL?1"], ["Room again", "BOX.room=2 TABLE=copper_plate*4 ON=1 A.T.BAR=6 wait=20 BOX=0 wait=5 BOX?>0 FULL?0 wait=10 BOX?2 TABLE?0"], ["No air", "TABLE=copper_plate*4 wait=20 BOX?0"]]},
	"BP-172": {"name": "Pneumatic sorting cell", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_gate", "air_valve", "item_reader", "plc_cpu"], "purpose": "Sends the chosen kind to the right and everything else to the left, and moves the gate only when nothing passes.",
		"use": ["Two kinds on one belt"], "limits": "The kind is known by the reader before the gate. While the gate is on its way nothing passes it, so nothing goes to the wrong side; without air it stays where it was and the belt has to wait.",
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 50 l
			gauge G P
			valve V P AIR A B spring
			cylinder ROD A B 32 12 200 mm
			gate D ROD BELT LEFT RIGHT
			unit READER store 1
			unit PLC plc
			in BAR 1.1 analog
			in MINE 1.2
			in HOME 1.3
			in END 1.4
			switch ON "On"
			out AIR_ON 2.1
			out OVER 2.2
			out PASS 2.3
			AIR_ON = ON
			OVER = MINE & ON
			PASS = ON & BAR > 40% & (MINE & END | !MINE & HOME)
			STUCK on 5s if ON & BAR > 40% & !PASS
			alarm GATE if STUCK "The gate does not move"
			wire A.G PLC.BAR
			wire READER.ANY PLC.MINE
			wire A.ROD.HOME PLC.HOME
			wire A.ROD.END PLC.END
			wire PLC.AIR_ON A.C
			wire PLC.OVER A.V.A
			wire PLC.PASS A.D
			""",
		"tests": [["The others go left", "BELT=copper_plate*3 ON=1 A.T.BAR=6 wait=10 LEFT?copper_plate*3 RIGHT?0"], ["Mine go right", "READER=iron_ore BELT=iron_ore*3 ON=1 A.T.BAR=6 wait=10 RIGHT?iron_ore*3 LEFT?0"], ["One after the other", "BELT=copper_plate*2 ON=1 A.T.BAR=6 wait=10 LEFT?2 READER=iron_ore BELT=iron_ore*2 wait=5 RIGHT?iron_ore*2 LEFT?copper_plate*2"], ["No air: nothing passes", "BELT=copper_plate*3 wait=10 LEFT?0 RIGHT?0 BELT?3"]]},
	"BP-173": {"name": "Pneumatic assembly fixture", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_clamp", "air_valve", "assembly_station", "plc_cpu"], "purpose": "Holds the parts, lets a machine put them together, and opens when it is done.",
		"use": ["Boards in their housings", "Anything that must not move while it is worked on"], "limits": "The machine gets leave only while the clamp is tight, and loses it at once when the air fails. The clamp opens after the last piece.",
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 50 l
			valve V P AIR A B spring
			cylinder ARM A B 63 20 60 mm
			wall ARM 40 mm
			unit JOB machine machine_plate
			unit PLC plc
			in TIGHT 1.1
			in THERE 1.2
			in RUNS 1.3
			switch ON "On"
			out AIR_ON 2.1
			out CLOSE 2.2
			out WORK 2.3
			AIR_ON = ON
			REST on 1s if !RUNS & !THERE
			CLOSE = ON & !REST
			WORK = ON & TIGHT
			LATE on 60s if CLOSE & !TIGHT
			alarm NO_GRIP if LATE "The clamp does not get tight: is there air?"
			wire A.ARM.TIGHT PLC.TIGHT
			wire JOB.INPUT PLC.THERE
			wire JOB.RUN PLC.RUNS
			wire PLC.AIR_ON A.C
			wire PLC.CLOSE A.V.A
			wire PLC.WORK JOB.ENABLE
			""",
		"tests": [["Held and done", "JOB=steel_plate*2 ON=1 A.T.BAR=6 wait=60 JOB.out?machine_plate*2 wait=3 A.ARM.HOME?1"], ["Not before it is tight", "JOB=steel_plate*2 ON=1 wait=1 JOB.out?0 PLC.WORK?0"], ["No air, no work", "JOB=steel_plate*2 A.C.SPEED=0 ON=1 wait=62 JOB.out?0 NO_GRIP?1"]]},
	"BP-174": {"name": "Pneumatic leak monitor", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["flow_transmitter", "pressure_transmitter", "plc_cpu"], "purpose": "Listens at night, when all machines stand, how much air still flows.",
		"use": ["Finding out why the compressor never rests"], "limits": "It can only tell when nobody draws air on purpose: QUIET has to be high. It knows how much is lost, not where. Without a reading it says that instead of nothing.",
		"params": {"most": [20, 5, 50, "Leaks at most, litres a minute"]},
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 100 l
			meter M P Q 500 l/min
			line USE Q AIR 300 l/min
			leak HOLE Q 60 l/min
			unit PLC plc
			in FLOW 1.1 analog
			in QUIET 1.2
			num LITRES
			LITRES = FLOW / 2
			bit BAD
			SURE on 10s if QUIET & valid(FLOW)
			BAD set if SURE & LITRES > {most}
			BAD reset if SURE & LITRES <= {most}
			show LITRES "Litres a minute"
			alarm LEAK if BAD "Air is lost while all stand"
			alarm BLIND if !valid(FLOW) "The flow is not known"
			wire A.M PLC.FLOW
			""",
		"tests": [["Tight", "A.USE=0 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?0 LITRES?0"], ["A hole", "A.USE=0 A.HOLE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?1"], ["Work is no leak", "A.USE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=0 wait=15 LEAK?0"], ["Mended", "A.USE=0 A.HOLE=1 A.C=1 A.T.BAR=7 wait=2 PLC.QUIET=1 wait=15 LEAK?1 A.HOLE=0 wait=5 LEAK?0"], ["No reading", "PLC.FLOW=~ wait=1 BLIND?1"]]},
	"BP-175": {"name": "Pneumatic sequence", "tier": 15, "family": "pneumatics", "sort": "fluid", "with": ["air_clamp", "air_pusher", "air_valve", "plc_cpu"], "purpose": "Clamp, press, press back, open: each step waits until the one before has really happened.",
		"use": ["Any row of movements with air"], "limits": "It goes by switches at the ends, not by time. When the pressure falls the row stands where it is, with the clamp shut, and goes on when the pressure is back; when a step takes too long it stops and says which.",
		"params": {"late": [8, 2, 60, "Longest step, seconds"]},
		"text": """
			unit A air
			compressor C AIR P 250 l/min 7 bar 2.2 kW
			vessel T P 50 l
			gauge G P
			check CV P PC 300 l/min
			vessel KEEP PC 5 l
			valve V1 PC AIR A1 B1 spring
			valve V2 P AIR A2 B2 shut
			cylinder CLAMP A1 B1 63 20 60 mm
			wall CLAMP 40 mm
			cylinder RAM A2 B2 50 20 200 mm
			unit PLC plc
			in BAR 1.1 analog
			in TIGHT 1.2
			in OPEN 1.3
			in OUT_ 1.4
			in HOME 1.5
			key GO "Go"
			switch ON "On"
			out AIR_ON 2.1
			out CLOSE 2.2
			out PUSH 2.3
			out PULL 2.4
			bit WANT_OUT
			bit WANT_BACK
			num DONE
			AIR_ON = ON
			sequence ROW if GO & BAR > 45% & HOME & OPEN reset if ACK
			step GRIP do CLOSE then PRESS when TIGHT fail after {late}s
			step PRESS do CLOSE, WANT_OUT then RAISE when OUT_ fail after {late}s
			step RAISE do CLOSE, WANT_BACK then LET when HOME fail after {late}s
			step LET then end when OPEN fail after {late}s
			PUSH = WANT_OUT & BAR > 40%
			PULL = WANT_BACK & BAR > 40%
			DONE = DONE + 1 if fall(CLOSE) & !ROW.fault
			show DONE "Rounds"
			alarm STANDS if ROW.fault "A step took too long"
			alarm WEAK if ON & BAR < 40% "The pressure is too low"
			wire A.G PLC.BAR
			wire A.CLAMP.TIGHT PLC.TIGHT
			wire A.CLAMP.HOME PLC.OPEN
			wire A.RAM.END PLC.OUT_
			wire A.RAM.HOME PLC.HOME
			wire PLC.AIR_ON A.C
			wire PLC.CLOSE A.V1.A
			wire PLC.PUSH A.V2.A
			wire PLC.PULL A.V2.B
			""",
		"tests": [["One round", "ON=1 A.T.BAR=6 wait=2 GO^ wait=8 DONE?1 A.RAM.HOME?1 A.CLAMP.HOME?1"], ["Not without pressure", "wait=2 GO^ wait=3 DONE?0 A.CLAMP.MM?<2"], ["The ram is stuck", "ON=1 A.T.BAR=6 wait=2 A.RAM.LOAD=5 GO^ wait={late+4} STANDS?1 DONE?0"], ["Three rounds", "ON=1 A.T.BAR=6 wait=2 GO^ wait=8 GO^ wait=8 GO^ wait=8 DONE?3"], ["It is saved in the middle", "ON=1 A.T.BAR=6 wait=2 GO^ wait=0.5 save wait=1 A.BALANCE?<1"]]},
}
