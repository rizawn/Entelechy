class_name ElExamples
extends RefCounted
## Circuits to learn from. Each is a list of parts and what their legs are tied to; lay() puts it on a
## breadboard the way a player would. The tests run every one of them.
##
## parts: [kind, setting, "net net net"] in the order of the legs; "." leaves a leg free.
## Nets: "+" and "-" are the screws of the supply, "1" to "12" the signal screws, "~1" "~2" the
## transformer and GEN the generator of a workbench; any other word is a net inside.

const SCREWS: PackedStringArray = ["+", "-", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "~1", "~2", "GEN"]
const HOUSING: int = 14 # screws of a housing; the last three only a workbench has

const ALL: Dictionary = {
	"led": {"name": "A lamp that does not burn out", "board": "breadboard_small", "text": "9 V, a resistor and a light-emitting diode. Without the resistor the diode takes all the supply gives and dies. 470 ohm leave 15 milliamperes.",
		"parts": [["carbon_resistor", 6, "+ a"], ["led", 0, "a -"]]},
	"switch": {"name": "First transistor", "board": "breadboard_small", "text": "The switch carries a fraction of a milliampere, the lamp takes fifty times as much. The transistor stands between them.",
		"parts": [["toggle_switch", 0, "+ s"], ["carbon_resistor", 11, "s b"], ["npn_transistor", 0, "b c -"], ["carbon_resistor", 6, "+ a"], ["led", 2, "a c"]]},
	"divider": {"name": "Two resistors halve a voltage", "board": "breadboard_small", "text": "Screw 1 shows half the supply. What you take from it has to be small against what flows through both.",
		"parts": [["precision_resistor", 11, "+ 1"], ["precision_resistor", 11, "1 -"]]},
	"delay": {"name": "A capacitor takes its time", "board": "breadboard_small", "text": "100 microfarad over 10 kilohm: one second to two thirds. Switch it on and watch screw 1 on the oscilloscope.",
		"parts": [["toggle_switch", 0, "+ s"], ["carbon_resistor", 10, "s 1"], ["electrolytic_capacitor", 3, "1 -"], ["carbon_resistor", 13, "1 -"]]},
	"rectifier": {"name": "Bridge rectifier with a regulator", "board": "breadboard", "text": "Four diodes fold the alternating current of ~1 and ~2 over, a big capacitor fills the gaps, the regulator holds 9 V at screw 1.",
		"parts": [["rectifier_diode", 0, "~1 r"], ["rectifier_diode", 0, "~2 r"], ["rectifier_diode", 0, "- ~1"], ["rectifier_diode", 0, "- ~2"], ["electrolytic_capacitor", 5, "r -"], ["electrolytic_capacitor", 5, "r -"],
			["voltage_regulator", 1, "r - 1"], ["film_capacitor", 0, "1 -"], ["power_resistor", 6, "1 -"]]},
	"zener": {"name": "A Zener diode holds 5 V", "board": "breadboard_small", "text": "The resistor drops what is too much, the diode takes what the load leaves. Good for a few milliamperes.",
		"parts": [["carbon_resistor", 4, "+ 1"], ["zener_diode", 1, "- 1"], ["carbon_resistor", 10, "1 -"]]},
	"amplifier": {"name": "One transistor amplifies", "board": "breadboard", "text": "The divider sets the base to 1.6 V, the emitter follows and sets the current. What the generator adds comes out at the collector four and a half times as big and upside down.",
		"parts": [["film_capacitor", 4, "GEN b"], ["carbon_resistor", 12, "+ b"], ["carbon_resistor", 10, "b -"], ["npn_transistor", 0, "b 1 e"], ["carbon_resistor", 9, "+ 1"], ["carbon_resistor", 7, "e -"]]},
	"sensor_amplifier": {"name": "Amplifier for a sensor", "board": "breadboard", "text": "An operational amplifier with two resistors: ten times what stands at screw 1 appears at screw 2, and the sensor does not notice.",
		"parts": [["operational_amplifier", 0, "2 n 1 - . . . +"], ["precision_resistor", 18, "2 n"], ["precision_resistor", 11, "n g"], ["precision_resistor", 5, "g -"], ["precision_resistor", 0, "g -"]]},
	"blinker": {"name": "Two transistors blink", "board": "breadboard", "text": "Each switches the other off through a capacitor and is switched off by it a little later. The oldest oscillator there is.",
		"parts": [["npn_transistor", 0, "b1 c1 -"], ["npn_transistor", 0, "b2 c2 -"], ["carbon_resistor", 6, "+ a1"], ["led", 0, "a1 c1"], ["carbon_resistor", 6, "+ a2"], ["led", 2, "a2 c2"],
			["carbon_resistor", 13, "+ b1"], ["carbon_resistor", 13, "+ b2"], ["electrolytic_capacitor", 1, "c1 b2"], ["electrolytic_capacitor", 1, "c2 b1"]]},
	"timer": {"name": "Clock from a timer chip", "board": "breadboard", "text": "The capacitor fills over both resistors and empties over one. The chip turns round at one and at two thirds of the supply: 1.4 / ((Ra + 2 Rb) C) times a second.",
		"parts": [["ic_timer", 0, "- c 1 + . c d +"], ["carbon_resistor", 10, "+ d"], ["carbon_resistor", 12, "d c"], ["electrolytic_capacitor", 1, "c -"], ["carbon_resistor", 6, "1 a"], ["led", 1, "a -"]]},
	"rc_clock": {"name": "Clock from one gate", "board": "breadboard_small", "text": "A Schmitt inverter that charges the capacitor at its own input can never rest.",
		"parts": [["ic_schmitt", 0, "c 1 - . - . - . - . - . - +"], ["carbon_resistor", 13, "1 c"], ["electrolytic_capacitor", 0, "c -"]]},
	"not_gate": {"name": "NOT from one transistor", "board": "breadboard_small", "text": "High at screw 1 pulls screw 2 down. That is all a computer is made of.",
		"parts": [["carbon_resistor", 10, "1 b"], ["npn_transistor", 0, "b 2 -"], ["carbon_resistor", 7, "+ 2"]]},
	"nand_gate": {"name": "NAND from two transistors", "board": "breadboard_small", "text": "Both have to conduct before the output goes down.",
		"parts": [["carbon_resistor", 10, "1 b1"], ["carbon_resistor", 10, "2 b2"], ["npn_transistor", 0, "b1 3 m"], ["npn_transistor", 0, "b2 m -"], ["carbon_resistor", 7, "+ 3"]]},
	"cmos_not": {"name": "NOT that takes nothing at rest", "board": "breadboard_small", "text": "One MOSFET for up and one for down. While nothing changes no current flows: this is how the chips are built inside.",
		"parts": [["pmos_transistor", 0, "1 2 +"], ["nmos_transistor", 0, "1 2 -"], ["carbon_resistor", 16, "1 -"]]},
	"half_adder": {"name": "Half adder", "board": "breadboard", "text": "Adds screws 1 and 2: the sum at 3, the carry at 4.",
		"parts": [["ic_xor", 0, "1 2 3 - - . - . - - . - - +"], ["ic_and", 0, "1 2 4 - - . - . - - . - - +"]]},
	"full_adder": {"name": "Full adder", "board": "breadboard", "text": "Adds screws 1, 2 and 3. Two half adders and an OR: sum at 4, carry at 5. Four of these make an adder chip.",
		"parts": [["ic_xor", 0, "1 2 x x 3 4 - . - - . - - +"], ["ic_and", 0, "1 2 g x 3 p - . - - . - - +"], ["ic_or", 0, "g p 5 - - . - . - - . - - +"]]},
	"adder_4": {"name": "Four-bit adder", "board": "breadboard", "text": "Screws 1 to 4 and 5 to 8 are two numbers, 9 to 12 their sum.",
		"parts": [["ic_adder", 0, "1 5 2 6 3 7 - - . 4 8 9 10 11 12 +"]]},
	"counter": {"name": "Counter with a figure", "board": "breadboard_large", "text": "An adjustable clock, a decade counter, a decoder and seven strokes. Screw 1 starts it again from 0.",
		"parts": [["clock_module", 2, ". - k +"], ["ic_decade", 0, "k 1 + q0 - q1 q2 q3 . +"], ["carbon_resistor", 13, "1 -"], ["ic_display_decoder", 0, "q0 q1 q2 q3 + a - b c d e f g +"], ["seven_segment", 0, "a b c d - e f g"]]},
	"register": {"name": "Register of four bits", "board": "breadboard", "text": "Screws 1 to 4 are taken over when screw 5 rises, and stay at 6 to 9.",
		"parts": [["ic_register", 0, "1 2 3 4 5 + - - + 9 8 7 6 +"]]},
	"shifter": {"name": "Running light", "board": "breadboard_large", "text": "A shift register that is fed what is not yet there. Eight lamps fill and empty.",
		"parts": [["clock_module", 3, ". - c +"], ["ic_shift", 0, "n c 1 + a b - d e f g h k +"], ["ic_inverter", 0, "k n - . - . - . - . - . - +"], ["led_array", 0, "a b d e - k h g f ."], ["carbon_resistor", 13, "1 -"]]},
	"alu": {"name": "Arithmetic unit", "board": "breadboard", "text": "Screws 1 to 4 are A, 5 to 8 are B, the clip wires choose what is done. The lamps show the result.",
		"parts": [["ic_alu", 0, "1 2 3 4 5 6 7 8 s0 - s1 s2 s0 9 10 11 12 co z +"], ["dip_switch", 0, "+ + + . . s2 s1 s0"], ["carbon_resistor", 10, "s0 -"], ["carbon_resistor", 10, "s1 -"], ["carbon_resistor", 10, "s2 -"], ["led", 2, "l1 -"], ["carbon_resistor", 6, "co l1"], ["led", 0, "l2 -"], ["carbon_resistor", 6, "z l2"]]},
	"memory": {"name": "Sixteen numbers to keep", "board": "breadboard", "text": "The four small switches choose one of sixteen places. Screws 1 to 4 are written there while screw 5 is high; screws 6 to 9 show what is kept.",
		"parts": [["ic_memory", 0, "a0 a1 a2 a3 5 1 2 - 3 4 + 9 8 7 6 +"], ["dip_switch", 0, "+ + + + a3 a2 a1 a0"], ["carbon_resistor", 10, "a0 -"], ["carbon_resistor", 10, "a1 -"], ["carbon_resistor", 10, "a2 -"], ["carbon_resistor", 10, "a3 -"]]},
	"thermometer": {"name": "Warmth in sixteen steps", "board": "breadboard_large", "text": "A thermistor and a resistor share the supply, a converter makes a number of it, a figure shows it. The number falls when it gets warm.",
		"parts": [["thermistor", 0, "+ 1"], ["precision_resistor", 11, "1 -"], ["ic_adc", 0, "1 . . - q0 q1 q2 q3 . +"], ["ic_display_decoder", 0, "q0 q1 q2 q3 + a - b c d e f g +"], ["seven_segment", 0, "a b c d - e f g"]]},
	"relay_driver": {"name": "A chip works a relay", "board": "breadboard", "text": "The coil takes more than a chip can give and kicks back when it is switched off: a transistor carries it, a diode catches the kick.",
		"parts": [["carbon_resistor", 8, "1 b"], ["npn_transistor", 0, "b c -"], ["signal_relay", 0, "+ + . 2 . c"], ["signal_diode", 0, "c +"], ["carbon_resistor", 10, "2 -"]]},
	"motor_control": {"name": "Motor, both ways", "board": "breadboard", "text": "Screw 1 turns the motor one way, screw 2 the other. The supply has to give an ampere.",
		"parts": [["motor_bridge", 0, "1 2 - m1 m2 + . +"], ["bench_motor", 0, "m1 m2"]]},
	"controller": {"name": "First controller", "board": "breadboard", "text": "A microcontroller blinks on P0 and turns the lamp at P6 up and down. Click it to read its program.", "program": "blink",
		"parts": [["microcontroller", 0, "- a . . . . . - b . . . . . . +"], ["carbon_resistor", 6, "a l1"], ["led", 0, "l1 -"], ["carbon_resistor", 6, "b l2"], ["led", 2, "l2 -"]]},
}


## The example as a breadboard design; {} when it does not fit.
static func lay(id: String) -> Dictionary:
	var x: Dictionary = ALL[id]
	var d: Dictionary = build(x["parts"], x["board"])
	for p: Dictionary in d.get("parts", []):
		if p["k"] == "microcontroller" and x.has("program"):
			p["text"] = ProgramBook.ALL[x["program"]]["text"]
			p["cpu"] = compiled(p["text"])
	return d


## A processor payload with this program in it.
static func compiled(text: String) -> Dictionary:
	var cpu: Processor = Processor.new(1024, 128)
	cpu.burn(Assembler.build(text, 1024)["bytes"])
	return cpu.to_payload()


static func build(list: Array, board: String) -> Dictionary:
	var d: Dictionary = Bread.fresh(board)
	var strip: int = SCREWS.size()
	var first: Dictionary = {} # net -> a hole of it
	var rails: bool = Bread.BOARDS[board]["rails"]
	if rails:
		first["+"] = Bread.hole(0, 1)
		first["-"] = Bread.hole(1, 1)
		_wire(d, first["+"], Bread.hole(Bread.STRIP, 0), 0)
		_wire(d, first["-"], Bread.hole(Bread.STRIP, 1), 1)
	for row: Array in list:
		var p: Dictionary = Bread.room_for(d, row[0], strip)
		if p.is_empty():
			return {}
		p["set"] = row[1]
		d["parts"].append(p)
		var legs: PackedInt32Array = Bread.legs(p)
		var names: PackedStringArray = String(row[2]).split(" ")
		for i in legs.size():
			var net: String = names[i]
			if net == ".":
				continue
			if not first.has(net) and SCREWS.has(net):
				first[net] = Bread.hole(Bread.STRIP, SCREWS.find(net))
			if first.has(net):
				var used: Dictionary = Bread.taken(d)
				var from: int = Bread.free_on(d, used, Bread.metal(d, legs[i]))
				var to: int = first[net] if first[net] / Bread.WIDE == Bread.STRIP else Bread.free_on(d, used, Bread.metal(d, first[net]))
				if from < 0 or to < 0:
					return {}
				if Bread.metal(d, from) != Bread.metal(d, to):
					_wire(d, from, to, 0 if net == "+" else 1 if net == "-" else 2 + absi(hash(net)) % 5)
			if not first.has(net) or (not SCREWS.has(net) and first[net] != legs[i]):
				first[net] = legs[i] # the next one starts here, so that no row fills up
	return d


static func _wire(d: Dictionary, a: int, b: int, colour: int) -> void:
	d["wires"].append([a, b, colour])
