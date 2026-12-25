class_name StartersRobots
extends RefCounted
## The first programs of a robot. LEFT, RIGHT and FRONT are its own: a robot that is turned takes them along. See Starters.

const TOOL: Dictionary = {"cartesian": "electric_gripper", "scara": "vacuum_gripper", "gantry": "heavy_gripper", "fouraxis": "heavy_gripper", "sixaxis": "electric_gripper", "inspection": "vacuum_gripper"}
## The places that suit the reach of each.
const ALL_ROBOTS: Dictionary = {"cartesian_robot": {}, "scara_robot": {}, "palletizer_robot": {"side": 2, "far": 3}, "sixaxis_robot": {}, "gantry_robot": {"far": 3}, "inspection_robot": {"far": 1}}
const PLACES: Dictionary = {"near": [1, 0, 4, "Cells ahead of the places at its sides"], "side": [1, 1, 3, "Cells to the side"], "far": [2, 1, 4, "Cells ahead of the place in front"]}
## ... and those that go to rest after each piece.
const RESTS: Dictionary = {"near": [1, 0, 4, "Cells ahead of the places at its sides"], "side": [1, 1, 3, "Cells to the side"], "far": [2, 1, 4, "Cells ahead of the place in front"], "rest": [1, 0, 1, "After each piece", ["Stays there", "Goes home"]]}
const NEEDS: Array = ["Current: 230 V at L and N", "Its tool at the flange", "A crate, belt or machine at each of its places"]
const FAILS: String = "Nothing to take: it waits at rest. No room to put: it waits with the piece in its tool, and goes on when there is room. No current: it stands still, a gripper holds on, a vacuum gripper lets go after some seconds. After a longer cut it no longer knows where its joints are: press \"On after a fault\" and it finds out, and brings away what it still holds. A place out of reach is refused before it starts."

const ALL: Dictionary = {
	"ST-R1": {"name": "Right to front", "lang": "robot", "level": 1, "for": ALL_ROBOTS, "does": "Takes whatever lies at its right and puts it down in front, again and again.",
		"needs": NEEDS, "gives": ["Pieces from RIGHT lie at FRONT"], "fails": FAILS, "params": RESTS,
		"text": """
			arm $arm                    // the robot it is written for
			use $tool                   // the tool it begins with
			place RIGHT any {near} {side}     // cells ahead, cells to the right
			place FRONT any {far} 0
			RECOVER:                    // after a fault it goes on here
			home                        // finds out where its joints are
			if HOLDS                    // was it carrying something?
			put FRONT
			end
			NEXT:                       // the loop begins here
			pick RIGHT any              // waits until something lies there, goes and takes one
			put FRONT                   // goes there, waits for room, lets go
			?rest=1 home                // to rest, out of the way of others
			go NEXT                     // and again
			""",
		"tests": [["Eight go over", "RIGHT=$piece*8 wait=300 FRONT?$piece*8 RIGHT?0"], ["Nothing there, then something", "wait=20 FRONT?0 RIGHT=$piece*2 wait=80 FRONT?$piece*2"],
			["No room: it holds on", "FRONT.room=1 RIGHT=$piece*4 wait=100 FRONT?1 HELD?$piece RIGHT?2 FRONT.room=9 wait=120 FRONT?$piece*4 RIGHT?0"], ["Saved on the way", "RIGHT=$piece*5 wait=12 save wait=200 FRONT?$piece*5"]]},
	"ST-R2": {"name": "Left to front", "lang": "robot", "level": 1, "for": ALL_ROBOTS, "does": "The same from the other side: only the place it takes from has changed.",
		"needs": NEEDS, "gives": ["Pieces from LEFT lie at FRONT"], "fails": FAILS, "params": RESTS,
		"text": """
			arm $arm
			use $tool
			place LEFT any {near} {0-side}    // less than nothing to the right is left
			place FRONT any {far} 0
			num CARRIED                 // a number it keeps, others on the data cable can read it
			RECOVER:                    // after a fault it goes on here
			home                        // finds out where its joints are
			if HOLDS                    // was it carrying something?
			put FRONT
			end
			NEXT:
			pick LEFT any               // waits until something lies there, goes and takes one
			put FRONT                   // goes there, waits for room, lets go
			set CARRIED = CARRIED + 1
			?rest=1 home                // to rest, out of the way of others
			go NEXT
			""",
		"tests": [["Eight go over", "LEFT=$piece*8 wait=300 FRONT?$piece*8 LEFT?0 CARRIED?8"], ["No room: it holds on", "FRONT.room=1 LEFT=$piece*4 wait=100 FRONT?1 HELD?$piece LEFT?2 FRONT.room=9 wait=120 FRONT?$piece*4"],
			["The current goes", "LEFT=$piece*3 wait=8 ARM.power=0 wait=1.5 ARM.power=1 ARM.reset^ wait=200 FRONT?$piece*3"]]},
	"ST-R3": {"name": "Front to both sides in turn", "lang": "robot", "level": 2, "for": ALL_ROBOTS, "does": "Takes from in front and gives to the left and to the right in turn. When one side is full the other one gets it.",
		"needs": NEEDS, "gives": ["Half of the pieces lie LEFT, half RIGHT"], "fails": FAILS + " One side full: after two seconds the piece goes to the other side. Both full: it keeps the piece and tries again.", "params": PLACES,
		"text": """
			arm $arm
			use $tool
			place FRONT any {far} 0
			place LEFT any {near} {0-side}
			place RIGHT any {near} {side}
			num SIDE                    // 0: left is next, 1: right is next. It stays when the world is saved
			RECOVER:                    // after a fault it goes on here
			home                        // finds out where its joints are
			if HOLDS                    // was it carrying something?
			go SHARE
			end
			NEXT:
			pick FRONT any
			SHARE:
			if SIDE == 1
			go TO_RIGHT
			end
			TO_LEFT:
			put LEFT for 2s else TO_RIGHT     // no room for two seconds: try the other side
			set SIDE = 1
			go NEXT
			TO_RIGHT:
			put RIGHT for 2s else TO_LEFT
			set SIDE = 0
			go NEXT
			""",
		"tests": [["Twenty stay twenty", "FRONT=$piece*20 wait=330 LEFT?$piece*10 RIGHT?$piece*10 FRONT?0"], ["One side is full", "LEFT.room=2 FRONT=$piece*8 wait=200 LEFT?$piece*2 RIGHT?$piece*6"],
			["It knows whose turn it is", "FRONT=$piece*1 wait=30 LEFT?$piece*1 save FRONT=$piece*1 wait=30 RIGHT?$piece*1"], ["The current goes", "FRONT=$piece*4 wait=9 ARM.power=0 wait=1.5 ARM.power=1 ARM.reset^ wait=200 LEFT?$piece*2 RIGHT?$piece*2"], ["Both full", "LEFT.room=1 RIGHT.room=1 FRONT=$piece*4 wait=90 HELD?$piece FRONT?1 RIGHT.room=9 wait=60 RIGHT?$piece*3 FRONT?0"]]},
	"ST-R4": {"name": "A lot when it is told", "lang": "robot", "level": 3, "for": ALL_ROBOTS, "does": "Waits for RUN from a controller, carries a lot from right to front, then says DONE.",
		"needs": NEEDS + ["RUN of a controller at its post 1", "Its post DONE to an input of the controller"], "gives": ["A lot of pieces at FRONT", "DONE is on until RUN goes off"], "fails": FAILS + " A cut wire to RUN: it does not begin.",
		"params": {"lot": [5, 1, 200, "Pieces in a lot"], "near": [1, 0, 4, "Cells ahead of the places at its sides"], "side": [1, 1, 3, "Cells to the side"], "far": [2, 1, 4, "Cells ahead of the place in front"]},
		"text": """
			arm $arm
			use $tool
			place RIGHT any {near} {side}
			place FRONT any {far} 0
			input RUN 1                 // its posts: what others tell it
			output DONE 1               // and what it tells others
			RECOVER:                    // after a fault it goes on here
			home                        // finds out where its joints are
			if HOLDS                    // was it carrying something?
			put FRONT
			end
			NEXT:
			off DONE
			wait RUN
			repeat {lot}
			pick RIGHT any
			put FRONT
			end
			on DONE
			wait !RUN                   // so one order is one lot
			go NEXT
			""",
		"tests": [["One order, one lot", "RIGHT=$piece*{lot+2} FRONT.room=400 RUN=1 wait={lot*20+20} FRONT?{lot} DONE?1 RIGHT?2 RUN=0 wait=1 DONE?0"], ["No order", "RIGHT=$piece*3 wait=20 FRONT?0"]]},
}
