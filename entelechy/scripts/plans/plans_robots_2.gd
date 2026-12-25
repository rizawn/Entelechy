class_name PlansRobots2
extends RefCounted
## The book of `plans_robots.gd` goes on here.

const ALL: Dictionary = {
	"BP-109": {"name": "Robot recovery routine", "tier": 12, "family": "robots", "sort": "robot", "with": ["cartesian_robot", "electric_gripper", "push_button_station"], "purpose": "After a loss of current it goes home, brings back what it still holds, and goes on.",
		"use": ["Every hall whose current fails now and then", "Cells that run alone at night"], "limits": "It never moves by itself after a fault: somebody has to press RESET. A piece is in its hand, at its old place or at its new one, never in two of them.",
		"text": """
			arm cartesian
			use electric_gripper
			place FROM any 2 -1
			place TO any 2 1
			input RUN 1
			input RESET 2
			output OK 1
			output HELP 2
			num MOVED
			num SAVED
			home
			NEXT:
			on OK
			wait RUN
			pick FROM any
			put TO for 20s else NO_ROOM
			set MOVED = MOVED + 1
			go NEXT
			NO_ROOM:
			back
			on HELP
			pause 5s
			off HELP
			go NEXT
			RECOVER:
			home
			if HOLDS
			back
			set SAVED = SAVED + 1
			end
			go NEXT""",
		"tests": [["Brings back what it held", "FROM=copper_plate*3 RUN=1 wait=6 HELD?copper_plate power=0 wait=2 ARM?fault OK?0 power=1 RESET=1 RUN=0 RESET=0 wait=14 FROM?3 TO?0 HELD?0 SAVED?1 OK?1"],
			["Goes on after it", "FROM=copper_plate*3 RUN=1 wait=6 power=0 wait=2 power=1 RESET=1 RESET=0 wait=70 TO?3 FROM?0 lost?0"], ["Does not move by itself", "FROM=copper_plate RUN=1 wait=6 power=0 wait=2 power=1 wait=10 ARM?fault HELD?copper_plate"],
			["No room at the end", "TO.room=0 FROM=copper_plate RUN=1 wait=33 FROM?1 HELP?1"]]},
	"BP-110": {"name": "Integrated controller and robot production cell", "tier": 12, "family": "robots", "sort": "cell", "with": ["plc_cpu", "plc_inputs", "plc_outputs", "hmi_panel", "scara_robot", "sixaxis_robot", "assembly_station"], "purpose": "A whole cell: a controller that leads, an arm that builds, another that brings and stacks.",
		"use": ["Cooled regulators from parts to pallet", "The pattern for every cell after it"], "limits": "Stops after the piece it is working on. Every part is in a store, a hand, a machine or finished. After a restart of the world it goes on where it was.",
		"params": {"lot": [3, 1, 20, "Pieces in a lot"]},
		"text": """
			unit LINE plc
			in READY 1.1
			in DONE 1.2
			in STACKED 1.3
			out BUILD 2.1
			out TAKE 2.2
			key START "Start a lot"
			key HALT "Stop after this piece"
			num MADE
			bit RUN
			bit WAITS
			RUN set if START & READY
			MADE = 0 if rise(START) & !RUN
			RUN reset if HALT | MADE >= {lot}
			BUILD set if RUN & READY & !WAITS & !TAKE
			BUILD reset if !READY
			TAKE set if DONE
			WAITS set if DONE
			MADE = MADE + 1 if rise(STACKED)
			TAKE reset if STACKED
			WAITS reset if STACKED
			alarm SLOW if RUN & T_SLOW "A piece takes too long"
			T_SLOW on 120s if RUN & !STACKED
			show MADE "Made of this lot"
			lamp RUN "Works"
			unit STATION machine robot_assemble_cooled_regulator
			unit BUILDER robot
			arm scara
			use vacuum_gripper
			place PARTS any 1 -1
			place STATION assembly_station 1 1
			place RACK tool_rack 0 2
			input GO 1
			input GONE 2
			output READY 1
			output DONE 2
			home
			NEXT:
			on READY
			wait GO
			off READY
			change vacuum_gripper at RACK
			pick PARTS voltage_regulator x 2
			put STATION
			pick PARTS heat_sink
			put STATION
			pick PARTS thermal_pad
			put STATION
			change assembly_tool at RACK
			work STATION
			change vacuum_gripper at RACK
			on DONE
			wait GONE
			off DONE
			go NEXT
			unit STACKER robot
			arm sixaxis
			use electric_gripper
			place STATION assembly_station 1 -1
			place PALLET any 1 1
			input GO 1
			output STACKED 1
			home
			NEXT:
			wait GO
			pick STATION cooled_regulator
			put PALLET
			on STACKED
			wait !GO
			off STACKED
			go NEXT
			wire BUILDER.READY LINE.READY
			wire BUILDER.DONE LINE.DONE
			wire STACKER.STACKED LINE.STACKED
			wire LINE.BUILD BUILDER.GO
			wire LINE.TAKE STACKER.GO
			wire STACKER.STACKED BUILDER.GONE""",
		"tests": [["Makes a lot and stops", "RACK=assembly_tool PARTS.room=2000 PARTS=voltage_regulator*{lot*2}+heat_sink*{lot}+thermal_pad*{lot} wait=5 LINE.START^ wait={lot*45+30} PALLET?cooled_regulator*{lot} PARTS?0 LINE.MADE?{lot} LINE.RUN?0"],
			["Goes on after saving", "RACK=assembly_tool PARTS=voltage_regulator*2+heat_sink+thermal_pad wait=5 LINE.START^ wait=8 save wait=60 PALLET?cooled_regulator PARTS?0"],
			["Stops after the piece", "RACK=assembly_tool PARTS.room=2000 PARTS=voltage_regulator*8+heat_sink*4+thermal_pad*4 wait=5 LINE.START^ wait=8 LINE.HALT^ wait=70 PALLET?1 LINE.RUN?0"]]},
}
