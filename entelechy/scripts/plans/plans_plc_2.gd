class_name PlansPlc2
extends RefCounted
## The book of `plans_plc.gd` goes on here.

const ALL: Dictionary = {
	"BP-093": {"name": "Loads one after the other", "tier": 11, "family": "energy", "sort": "plc", "with": ["current_sensor", "voltage_sensor", "contactor", "plc_relays"], "purpose": "After a power cut the machines come back one by one, and only as many as the current is enough for.",
		"use": ["A hall behind one generator"], "limits": "Each load is let in when the voltage is good and the used share leaves room for it. The last one goes first when it gets too much. LOAD is a current sensor at the main line.",
		"params": {"room": [70, 20, 90, "Next one below, percent"], "most": [90, 30, 99, "Too much above, percent"], "gap": [4, 3, 60, "Between two, seconds"]}, "rule": [["room<most", "The first limit has to be below the second"]],
		"text": """
			in VOLTS 1.1 analog
			in LOAD 1.2 analog
			@i<4 in WANT{i} 2.{i+1}
			@i<4 out LET{i} 3.{i+1}
			num ON
			bit GOOD
			num ASKED
			GOOD = valid(VOLTS) & valid(LOAD) & VOLTS > 40%
			CALM on {gap}s if GOOD & LOAD < {room}% & !CALM
			HEAVY on 1s if GOOD & LOAD > {most}% & !HEAVY
			ON = min(ON + 1, 4) if CALM
			ON = max(ON - 1, 0) if HEAVY
			ON = 0 if !GOOD
			@i<4 LET{i} = GOOD & WANT{i} & ON > {i}
			show LOAD "Load"
			show ON "Released\"""",
		"tests": [["One by one", "VOLTS=80% LOAD=10% [i<4 WANT{i}=1] LET0?0 wait={gap+1} LET0?1 LET1?0 wait={gap+0} LET1?1 wait={gap*2+1} LET3?1"], ["Too much", "VOLTS=80% LOAD=10% [i<4 WANT{i}=1] wait={gap*4+3} LET3?1 LOAD={most+1}% wait=1.5 LET3?0 LET2?1 LOAD={room+1}% wait={gap*2} LET3?0"], ["Current gone", "VOLTS=80% LOAD=10% WANT0=1 wait={gap+1} LET0?1 VOLTS=0% LET0?0 VOLTS=80% LET0?0 wait={gap+1} LET0?1"]]},
	"BP-094": {"name": "Panel for a machine", "tier": 11, "family": "monitoring", "sort": "plc", "with": ["hmi_panel", "machine_interface"], "purpose": "Everything about one machine on a screen: what it does, what is wrong, and four keys.",
		"use": ["Beside every press and furnace"], "limits": "What is asked for goes through the rules of the program; the panel by itself moves nothing. Is the panel off, the machine goes on as it was told. SET_BATCH outside its limits is not taken.",
		"text": """
			in RUNNING 1.1
			in M_FAULT 1.2
			in INPUT 1.3
			in SPACE 1.4
			in DONE 1.5
			out ENABLE 2.1
			out HOLD 2.2
			key GO "Start"
			key HALT "Stop"
			switch BATCH_ON "Stop after a batch"
			set SET_BATCH 1..500 = 20 "Pieces in a batch"
			bit ON
			keep num MADE
			num BATCH
			num STATE
			MADE = MADE + 1 if rise(DONE)
			BATCH = BATCH + 1 if rise(DONE)
			BATCH = 0 if rise(GO) & !ON
			ON = (GO | ON) & !HALT & !M_FAULT & !(BATCH_ON & BATCH >= SET_BATCH)
			ENABLE = ON
			HOLD = !ON
			STATE = 0
			STATE = 1 if ON & RUNNING
			STATE = 2 if ON & !INPUT
			STATE = 3 if ON & !SPACE
			STATE = 4 if M_FAULT
			show STATE "0 off, 1 runs, 2 no material, 3 full, 4 fault"
			show MADE "Made"
			show BATCH "In this batch"
			lamp RUNNING "Runs"
			alarm BROKEN if M_FAULT "The machine reports a fault"
			alarm EMPTY if ON & !INPUT "No material\"""",
		"tests": [["Start and stop", "INPUT=1 SPACE=1 GO^ ENABLE?1 RUNNING=1 STATE?1 HALT^ ENABLE?0 HOLD?1 STATE?0"], ["A batch", "INPUT=1 SPACE=1 SET_BATCH=3 BATCH_ON=1 GO^ DONE^3 ENABLE?0 BATCH?3 GO^ ENABLE?1 BATCH?0"], ["Wrong number", "SET_BATCH=9999 SET_BATCH?500"], ["What is wrong", "INPUT=0 SPACE=1 GO^ STATE?2 EMPTY?1 M_FAULT=1 STATE?4 ENABLE?0"]]},
	"BP-095": {"name": "Alarms that have to be seen", "tier": 11, "family": "monitoring", "sort": "plc", "with": ["hmi_panel", "signal_tower"], "purpose": "Six faults, each with its words, a horn until somebody has looked, a lamp until it is over.",
		"use": ["The board at the door of a hall"], "limits": "Seen is not gone: ACK never clears a fault. What came and went before anybody looked still waits to be seen. The horn may be silenced for a while by the setting, the lamp may not.",
		"params": {"quiet": [0, 0, 1, "The horn", ["until it is seen", "for ten seconds only"]]},
		"text": """
			@i<6 in F{i} 1.{i+1}
			in KEY 1.7
			out LAMP 2.1
			out HORN 2.2
			bit NEW
			keep num COUNT
			@i<6 alarm FAULT{i+1} if F{i} "Fault {i+1}"
			NEW = FAULT1.new & !KEY | FAULT2.new & !KEY | FAULT3.new & !KEY | FAULT4.new & !KEY | FAULT5.new & !KEY | FAULT6.new & !KEY
			ACK_OUT pulse 200ms if rise(KEY)
			?quiet=0 HORN = NEW
			?quiet=1 LOUD pulse 10s if rise(NEW)
			?quiet=1 HORN = NEW & LOUD
			LAMP = NEW & SECOND | !NEW & (FAULT1 | FAULT2 | FAULT3 | FAULT4 | FAULT5 | FAULT6)
			COUNT = COUNT + 1 if rise(NEW)
			show COUNT "Times it rang\"""",
		"tests": [["Seen, over", "F2=1 HORN?1 ACK=1 ACK=0 HORN?0 LAMP?1 FAULT3?1 F2=0 LAMP?0"], ["Gone before it was seen", "F1=1 F1=0 wait=1 HORN?1 FAULT2?0 ACK=1 ACK=0 HORN?0"], ["?quiet=1 Ten seconds", "F1=1 HORN?1 wait=11 HORN?0 NEW?1"]]},
}
