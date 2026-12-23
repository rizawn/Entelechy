class_name EraThreeParts
extends RefCounted
## Small components of Era III. They are mounted on a board (electrical workstation, control cabinet)
## and wired post by post. `el` as in EraThree; size in board steps of 2 cm; sign: which symbol is drawn.

const PARTS: Dictionary = {
	"terminal_strip": {"name": "Terminal strip", "size": [5, 1], "sign": "strip", "desc": "Four posts to join wires on.", "el": {"type": "joint", "posts": ["1", "2", "3", "4"]}},
	"battery_cell": {"name": "Sealed cell", "size": [2, 2], "sign": "battery", "desc": "12 V, 40 kJ. Comes empty from the bench: charge it.", "el": {"type": "battery", "posts": ["+", "-"], "v": 12.0, "kj": 40.0, "amps": 8.0, "ohm": 0.1}},
	"hand_generator": {"name": "Hand generator", "size": [3, 3], "sign": "generator", "desc": "24 V, 40 W while you hold its crank.", "el": {"type": "dynamo", "posts": ["+", "-"], "v": 24.0, "w": 40.0, "rpm": 120.0, "eff": 0.85, "tough": true}},
	"bench_motor": {"name": "Bench motor", "size": [3, 2], "sign": "motor", "desc": "24 V, 20 W. Shows by its fan which way and how fast it turns.", "el": {"type": "dc_motor", "posts": ["+", "-"], "v": 24.0, "w": 20.0, "rpm": 600.0, "eff": 0.75}},
	"resistor_small": {"name": "Resistor 10 ohm", "size": [2, 1], "sign": "resistor", "desc": "Wire wound, 10 ohm, up to 60 W.", "el": {"type": "load", "posts": ["1", "2"], "ohm": 10.0, "v": 24.5}},
	"resistor_large": {"name": "Resistor 100 ohm", "size": [2, 1], "sign": "resistor", "desc": "Wire wound, 100 ohm, up to 100 W.", "el": {"type": "load", "posts": ["1", "2"], "ohm": 100.0, "v": 100.0}},
	"rheostat": {"name": "Rheostat", "size": [3, 2], "sign": "resistor", "desc": "A slider on bare wire: 5, 10, 20, 50 or 100 ohm. Click it to move the slider.", "el": {"type": "load", "posts": ["1", "2"], "ohm": 5.0, "steps": [5.0, 10.0, 20.0, 50.0, 100.0], "v": 60.0}},
	"inductor": {"name": "Choke", "size": [2, 2], "sign": "coil", "desc": "0.2 H on an iron core. Free for direct current, 63 ohm at 50 Hz.", "el": {"type": "coil", "posts": ["1", "2"], "ohm": 1.5, "henry": 0.2, "v": 230.0}},
	"capacitor": {"name": "Paper capacitor", "size": [2, 1], "sign": "capacitor", "desc": "20 microfarad. Blocks direct current, 159 ohm at 50 Hz.", "el": {"type": "capacitor", "posts": ["1", "2"], "farad": 0.00002, "v": 400.0}},
	"indicator_lamp": {"name": "Indicator lamp 24 V", "size": [1, 1], "sign": "lamp", "desc": "24 V, 5 W.", "el": {"type": "load", "posts": ["1", "2"], "v": 24.0, "w": 5.0}},
	"mains_indicator": {"name": "Indicator lamp 230 V", "size": [1, 1], "sign": "lamp", "desc": "230 V, 5 W.", "el": {"type": "load", "posts": ["1", "2"], "v": 230.0, "w": 5.0}},
	"buzzer": {"name": "Buzzer", "size": [1, 1], "sign": "buzzer", "desc": "24 V, 4 W.", "el": {"type": "load", "posts": ["1", "2"], "v": 24.0, "w": 4.0}},
	"solenoid": {"name": "Solenoid", "size": [2, 1], "sign": "magnet", "desc": "24 V, 10 W. Pulls its iron core in.", "el": {"type": "load", "posts": ["A1", "A2"], "v": 24.0, "w": 10.0}},
	"bench_transformer": {"name": "Bench transformer", "size": [3, 2], "sign": "transformer", "desc": "230 V to 24 V, 100 VA. Only for alternating current.", "el": {"type": "trafo", "posts": ["1U", "1V", "2U", "2V"], "ways": [["230 V", [0, 1]], ["24 V", [2, 3]]], "from": 230.0, "v": 24.0, "va": 100.0}},
	"toggle_switch": {"name": "Toggle switch", "size": [1, 1], "sign": "switch", "desc": "Closes and stays closed.", "el": {"type": "contact", "drive": "hand", "posts": ["1", "2"], "poles": [[0, 1, -1]]}},
	"selector_switch": {"name": "Selector", "size": [2, 1], "sign": "changeover", "desc": "Leads 11 to 14 or to 12.", "el": {"type": "contact", "drive": "hand", "posts": ["11", "14", "12"], "poles": [[0, 1, 2]]}},
	"push_button_no": {"name": "Push button, closing", "size": [1, 1], "sign": "push_no", "desc": "Closed while it is pressed.", "el": {"type": "contact", "drive": "push", "posts": ["13", "14"], "poles": [[0, 1, -1]]}},
	"push_button_nc": {"name": "Push button, opening", "size": [1, 1], "sign": "push_nc", "desc": "Open while it is pressed.", "el": {"type": "contact", "drive": "push", "posts": ["21", "22"], "poles": [[0, -1, 1]]}},
	"relay": {"name": "Relay", "size": [2, 2], "sign": "relay", "desc": "24 V coil, one changeover contact.", "el": {"type": "contact", "drive": "coil", "v": 24.0, "w": 2.0, "posts": ["A1", "A2", "11", "14", "12"], "coil": [0, 1], "poles": [[2, 3, 4]]}},
	"industrial_relay": {"name": "Industrial relay", "size": [3, 2], "sign": "relay", "desc": "24 V coil, four contacts: three close, one opens.", "el": {"type": "contact", "drive": "coil", "v": 24.0, "w": 4.0, "posts": ["A1", "A2", "13", "14", "23", "24", "33", "34", "41", "42"], "coil": [0, 1], "poles": [[2, 3, -1], [4, 5, -1], [6, 7, -1], [8, -1, 9]]}},
	"mains_relay": {"name": "Relay for 230 V", "size": [2, 2], "sign": "relay", "desc": "230 V coil, one changeover contact.", "el": {"type": "contact", "drive": "coil", "v": 230.0, "w": 3.0, "posts": ["A1", "A2", "11", "14", "12"], "coil": [0, 1], "poles": [[2, 3, 4]]}},
	"latching_relay": {"name": "Latching relay", "size": [3, 2], "sign": "latch", "desc": "One coil sets it, the other lets it go. It remembers without current.", "el": {"type": "contact", "drive": "coil", "v": 24.0, "w": 3.0, "posts": ["S1", "S2", "R1", "R2", "11", "14", "12"], "coil": [0, 1], "reset": [2, 3], "poles": [[4, 5, 6]]}},
	"time_relay": {"name": "Time relay", "size": [2, 2], "sign": "timer", "desc": "24 V coil. Works 2, 4, 6, 8 or 10 seconds after it gets current. Click it to set the time.", "el": {"type": "contact", "drive": "coil", "v": 24.0, "w": 3.0, "delay": 2.0, "sets": [2, 4, 6, 8, 10], "posts": ["A1", "A2", "15", "18", "16"], "coil": [0, 1], "poles": [[2, 3, 4]]}},
	"small_contactor": {"name": "Small contactor", "size": [3, 3], "sign": "contactor", "desc": "24 V coil, three contacts for 25 A and a small one to hold itself.", "el": {"type": "contact", "drive": "coil", "v": 24.0, "w": 6.0, "posts": ["L1", "L2", "L3", "T1", "T2", "T3", "A1", "A2", "13", "14"], "coil": [6, 7], "poles": [[0, 3, -1], [1, 4, -1], [2, 5, -1], [8, 9, -1]]}},
	"cartridge_fuse": {"name": "Cartridge fuse 5 A", "size": [2, 1], "sign": "fuse", "desc": "Opens above 5 A. Click it to put a new wire in.", "el": {"type": "contact", "drive": "trip", "amps": 5.0, "tau": 1.0, "posts": ["1", "2"], "poles": [[0, -1, 1]]}},
	"panel_breaker": {"name": "Panel breaker 10 A", "size": [2, 2], "sign": "breaker", "desc": "One pole. Opens above 10 A.", "el": {"type": "contact", "drive": "hand", "rest": true, "amps": 10.0, "tau": 5.0, "posts": ["1", "2"], "poles": [[0, 1, -1]]}},
	"panel_voltmeter": {"name": "Panel voltmeter", "size": [2, 2], "sign": "V", "desc": "Shows the volts between its posts.", "shows": "V", "el": {"type": "meter", "posts": ["+", "-"], "across": [0, 1]}},
	"panel_ammeter": {"name": "Panel ammeter", "size": [2, 2], "sign": "A", "desc": "Shows the amperes that pass through it.", "shows": "A", "el": {"type": "meter", "posts": ["+", "-"], "series": [[0, 1]]}},
}
