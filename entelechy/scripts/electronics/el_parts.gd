class_name ElParts
extends RefCounted
## The electronic components of Era IV and what each one is between its pins, in the terms of the native
## solver (core/include/genesis/analog.h). Components of Era III that fit are taken over as they are.
##
##   as       how it behaves, see model();   pins: names, in the order of its legs
##   sets     what the player can choose, unit: how that is written
##   w, a, v  watts, amperes, volts it stands. More for a while and it burns out
##   sign     its symbol in the drawing;  polar: which way round matters
##   scatter  how far a real one is from what is printed on it. The same place always gives the same part.

const R: int = 0 # kinds of the native solver
const C: int = 1
const L: int = 2
const SOURCE: int = 3
const DIODE: int = 5
const NPN: int = 6
const PNP: int = 7
const NMOS: int = 8
const PMOS: int = 9
const AMP: int = 10
const REG: int = 11
const TRAFO: int = 12
const OPEN: float = 1e9
const INNER: int = 100 # nodes inside a part count from here

const OHMS: Array = [10.0, 22.0, 47.0, 100.0, 220.0, 330.0, 470.0, 1000.0, 2200.0, 4700.0, 10000.0, 22000.0, 47000.0, 100000.0, 220000.0, 470000.0, 1000000.0]
const FINE: Array = [100.0, 200.0, 300.0, 499.0, 750.0, 1000.0, 1500.0, 2000.0, 3000.0, 4990.0, 7500.0, 10000.0, 15000.0, 20000.0, 30000.0, 49900.0, 75000.0, 100000.0, 200000.0, 499000.0]
const TWO: Array = ["1", "2"]
## What a part is set to when it comes out of the bag: the value that is needed most.
const USUAL: Dictionary = {"carbon_resistor": 7, "precision_resistor": 5, "power_resistor": 3, "trimmer_resistor": 6, "potentiometer": 5, "ceramic_capacitor": 3, "electrolytic_capacitor": 1, "zener_diode": 1}

const PARTS: Dictionary = {
	# ---- resistors
	"carbon_resistor": {"name": "Carbon resistor", "as": "r", "pins": TWO, "sets": OHMS, "unit": "ohm", "w": 0.25, "scatter": 0.05, "sign": "resistor", "desc": "10 ohm to 1 megohm, 0.25 W, within 5 %. Limits a current or halves a voltage."},
	"precision_resistor": {"name": "Precision resistor", "as": "r", "pins": TWO, "sets": FINE, "unit": "ohm", "w": 0.25, "sign": "resistor", "desc": "Metal film, as exact as it says. For dividers in front of a converter and for the gain of an amplifier."},
	"power_resistor": {"name": "Power resistor", "as": "r", "pins": TWO, "sets": [1.0, 2.2, 4.7, 10.0, 22.0, 47.0, 100.0, 220.0], "unit": "ohm", "w": 10.0, "sign": "resistor", "desc": "Wire in a ceramic block, 10 W. Where a carbon resistor would burn."},
	"trimmer_resistor": {"name": "Variable resistor", "as": "r", "pins": TWO, "sets": [100.0, 200.0, 500.0, 1000.0, 2000.0, 5000.0, 10000.0, 20000.0, 50000.0, 100000.0], "unit": "ohm", "w": 0.5, "turns": true, "sign": "variable", "desc": "Turn it while the circuit runs, 100 ohm to 100 kilohm. For timing and for finding the right value."},
	"potentiometer": {"name": "Potentiometer 10 kilohm", "as": "pot", "pins": ["1", "W", "2"], "sets": [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0], "unit": "share", "ohm": 10000.0, "w": 0.5, "turns": true, "sign": "pot", "desc": "Its wiper W takes any share of the voltage between 1 and 2."},
	"thermistor": {"name": "Thermistor", "as": "ntc", "pins": TWO, "ohm": 10000.0, "w": 0.25, "sign": "thermistor", "desc": "10 kilohm at 25 degrees, less when it is hotter: 3.6 kilohm at 50, 0.7 at 100."},
	"photoresistor": {"name": "Photoresistor", "as": "ldr", "pins": TWO, "w": 0.1, "sign": "photoresistor", "desc": "A megohm in the dark, 1 kilohm in daylight."},
	# ---- capacitors
	"ceramic_capacitor": {"name": "Ceramic capacitor", "as": "c", "pins": TWO, "sets": [1e-10, 1e-9, 1e-8, 1e-7], "unit": "farad", "v": 50.0, "esr": 0.05, "sign": "capacitor", "desc": "100 picofarad to 100 nanofarad, 50 V. For quick things: put one beside every chip."},
	"film_capacitor": {"name": "Film capacitor", "as": "c", "pins": TWO, "sets": [1e-7, 2.2e-7, 4.7e-7, 1e-6, 2.2e-6], "unit": "farad", "v": 250.0, "esr": 0.02, "sign": "capacitor", "desc": "0.1 to 2.2 microfarad, 250 V, either way round. For timing that has to be right."},
	"electrolytic_capacitor": {"name": "Electrolytic capacitor", "as": "c", "pins": ["+", "-"], "sets": [1e-6, 1e-5, 4.7e-5, 1e-4, 4.7e-4, 1e-3], "unit": "farad", "v": 25.0, "esr": 0.1, "scatter": 0.1, "polar": true, "sign": "polar", "desc": "1 to 1000 microfarad, 25 V. Much in little room, but the plus has to be the plus: turned round it bursts."},
	"reservoir_capacitor": {"name": "Reservoir capacitor", "as": "c", "pins": ["+", "-"], "sets": [0.0047, 0.01, 0.047], "unit": "farad", "v": 40.0, "esr": 0.02, "polar": true, "sign": "polar", "desc": "4700 to 47,000 microfarad, 40 V. Smooths what comes out of a rectifier and carries a board over a short gap."},
	# ---- coils
	"signal_inductor": {"name": "Signal inductor", "as": "l", "pins": TWO, "sets": [1e-4, 1e-3, 1e-2], "unit": "henry", "ohm": 4.0, "a": 0.3, "sign": "coil", "desc": "0.1 to 10 millihenry on a ferrite rod, 0.3 A. With a capacitor it makes a circuit that rings."},
	"power_inductor": {"name": "Power inductor", "as": "l", "pins": TWO, "sets": [1e-3, 5e-3], "unit": "henry", "ohm": 0.05, "a": 6.0, "sign": "coil", "desc": "1 or 5 millihenry on a ferrite ring, 6 A. Keeps a switched current flowing."},
	"board_transformer": {"name": "Board transformer", "as": "trafo", "pins": ["1", "2", "3", "4"], "ratio": 0.5, "ohm": 0.6, "henry": 2.0, "a": 2.0, "sign": "transformer", "desc": "Two windings, 2 to 1: 24 V alternating between 1 and 2 give 12 V between 3 and 4. Up to 2 A."},
	# ---- diodes
	"signal_diode": {"name": "Signal diode", "as": "d", "pins": ["A", "K"], "is": 4e-9, "n": 1.9, "ohm": 0.6, "a": 0.2, "v": 100.0, "polar": true, "sign": "diode", "desc": "Lets current through from A to K, 0.2 A, and keeps about 0.65 V for itself."},
	"rectifier_diode": {"name": "Rectifier diode", "as": "d", "pins": ["A", "K"], "is": 1e-9, "n": 1.8, "ohm": 0.05, "a": 1.5, "v": 400.0, "polar": true, "sign": "diode", "desc": "1.5 A and 400 V. Four of them turn alternating into direct current."},
	"power_diode": {"name": "Power diode", "as": "d", "pins": ["A", "K"], "is": 1e-8, "n": 1.7, "ohm": 0.008, "a": 12.0, "v": 400.0, "polar": true, "sign": "diode", "desc": "12 A in a housing that is screwed to metal. For supplies and across the coils of motors and relays."},
	"zener_diode": {"name": "Zener diode", "as": "d", "pins": ["A", "K"], "sets": [3.3, 5.1, 6.2, 9.1, 12.0], "unit": "volt", "is": 1e-9, "n": 1.8, "ohm": 4.0, "w": 1.3, "polar": true, "sign": "zener", "desc": "Backwards it opens at the volts printed on it and holds them. 1.3 W, and it needs a resistor before it."},
	"led": {"name": "Light-emitting diode", "as": "led", "pins": ["A", "K"], "sets": [1.8, 2.0, 2.2], "unit": "colour", "a": 0.04, "v": 6.0, "polar": true, "sign": "led", "desc": "Red, yellow or green. Bright at 10 to 20 milliamperes: always with a resistor, 470 ohm at 9 V."},
	"photodiode": {"name": "Photodiode", "as": "pd", "pins": ["A", "K"], "is": 1e-9, "n": 1.8, "ohm": 5.0, "a": 0.05, "v": 50.0, "polar": true, "sign": "photodiode", "desc": "Backwards it lets through as much current as light falls on it, 1 milliampere in daylight. Quicker and straighter than a photoresistor."},
	# ---- transistors
	"npn_transistor": {"name": "NPN transistor", "as": "npn", "pins": ["B", "C", "E"], "is": 1e-14, "gain": 200.0, "ohm": 0.8, "a": 0.4, "w": 0.6, "v": 45.0, "sign": "npn", "desc": "A small current into B lets one 200 times as big flow from C to E. 0.4 A, 0.6 W."},
	"pnp_transistor": {"name": "PNP transistor", "as": "pnp", "pins": ["B", "C", "E"], "is": 1e-14, "gain": 180.0, "ohm": 0.8, "a": 0.4, "w": 0.6, "v": 45.0, "sign": "pnp", "desc": "The other way round: a small current out of B lets one flow from E to C. For switching the plus side."},
	"power_transistor": {"name": "Power transistor", "as": "npn", "pins": ["B", "C", "E"], "is": 1e-12, "gain": 50.0, "ohm": 0.04, "a": 10.0, "w": 40.0, "v": 80.0, "sign": "npn", "desc": "NPN for 10 A and 40 W on its plate, but it wants a fiftieth of that at its base."},
	"nmos_transistor": {"name": "N-channel MOSFET", "as": "nmos", "pins": ["G", "D", "S"], "volt": 1.8, "beta": 0.12, "farad": 5e-11, "a": 0.5, "w": 0.6, "v": 60.0, "sign": "nmos", "desc": "Volts at G, against S, open the way from D to S. The gate takes no current once it is charged. 0.5 A."},
	"pmos_transistor": {"name": "P-channel MOSFET", "as": "pmos", "pins": ["G", "D", "S"], "volt": 1.8, "beta": 0.08, "farad": 6e-11, "a": 0.4, "w": 0.6, "v": 60.0, "sign": "pmos", "desc": "Opens when G is below S. With an N-channel one it makes the gate that takes no current at rest."},
	"power_mosfet": {"name": "Power MOSFET", "as": "nmos", "pins": ["G", "D", "S"], "volt": 2.5, "beta": 12.0, "farad": 2e-9, "a": 20.0, "w": 60.0, "v": 100.0, "sign": "nmos", "desc": "N-channel, 20 A. At 10 V on its gate only a hundredth of an ohm is left. Switches motors for no current at all."},
	# ---- analog circuits in one housing
	"voltage_regulator": {"name": "Voltage regulator", "as": "reg", "pins": ["IN", "GND", "OUT"], "sets": [5.0, 9.0, 12.0], "unit": "volt", "a": 1.5, "w": 15.0, "v": 35.0, "sign": "regulator", "desc": "Holds 5, 9 or 12 V at OUT up to 1.5 A, as long as IN is 2 V higher. What is too much it turns into heat."},
	"operational_amplifier": {"name": "Operational amplifier", "as": "amp", "pins": ["OUT", "IN-", "IN+", "V-", "NC", "NC", "NC", "V+"], "a": 0.05, "w": 0.6, "v": 36.0, "sign": "amplifier", "desc": "Makes the difference between IN+ and IN- a hundred thousand times bigger. Two resistors tell it how much of that is wanted."},
	# ---- switches
	"dip_switch": {"name": "Switch row", "as": "dip", "pins": ["1", "2", "3", "4", "4'", "3'", "2'", "1'"], "a": 0.5, "sign": "dip", "desc": "Four small switches in one housing, each between its number and the one across."},
	"pulse_button": {"name": "Pulse button", "as": "chip", "chip": "pulse_button", "pins": ["GND", "NC", "OUT", "VCC"], "push": true, "sign": "chip", "desc": "The clock for your finger: OUT rises once for each press, without the chatter of a bare contact."},
	"signal_relay": {"name": "Signal relay 12 V", "as": "relay", "pins": ["A1", "11", "12", "14", "NC", "A2"], "v": 14.0, "coil": 12.0, "ohm": 300.0, "a": 2.0, "sign": "relay", "desc": "12 V, 40 milliamperes: one transistor can work it. Leads 11 to 14, at rest to 12, 2 A. Put a diode across its coil."},
	# ---- showing
	"led_array": {"name": "Lamp row", "as": "leds", "pins": ["1", "2", "3", "4", "GND", "8", "7", "6", "5", "NC"], "ohm": 680.0, "sign": "leds", "desc": "Eight red lamps with their resistors built in, for eight bits at a look."},
	"seven_segment": {"name": "Seven-segment display", "as": "leds", "pins": ["a", "b", "c", "d", "GND", "e", "f", "g"], "ohm": 470.0, "sign": "digit", "desc": "Seven strokes a to g with resistors built in. A display decoder drives it."},
	"binary_display": {"name": "Two-figure display", "as": "chip", "chip": "binary_display", "pins": ["D0", "D1", "D2", "D3", "GND", "D4", "D5", "D6", "D7", "VCC"], "sign": "chip", "desc": "Eight bits in, two figures from 00 to FF out. A line that floats shows as a dash."},
	"character_display": {"name": "Character display", "as": "chip", "chip": "character_display", "pins": ["D0", "D1", "D2", "D3", "D4", "D5", "D6", "GND", "D7", "STB", "R", "NC", "NC", "NC", "NC", "VCC"], "sign": "chip", "desc": "Two lines of sixteen signs. Each time STB rises it takes the sign at D0 to D7; 10 begins a new line, R clears it."},
	# ---- power in small housings
	"line_driver": {"name": "Driver, four ways", "as": "sink", "pins": ["1", "2", "3", "4", "GND", "4Y", "3Y", "2Y", "1Y", "V+"], "a": 1.0, "w": 2.0, "v": 50.0, "sign": "driver", "desc": "Four strong transistors: a chip's high at 1 pulls 1Y to GND with up to 1 A, for lamps, solenoids and relays. Tie V+ to the plus of the load: diodes lead its kick there."},
	"motor_bridge": {"name": "Motor bridge", "as": "bridge", "pins": ["IN1", "IN2", "GND", "OUT1", "OUT2", "VM", "NC", "VCC"], "a": 6.0, "w": 10.0, "v": 50.0, "sign": "driver", "desc": "Four power transistors in an H. IN1 high drives the motor one way, IN2 the other, both or none brake it. Switched quickly, the share of time sets the speed. 6 A."},
	"relay_board": {"name": "Relay module", "as": "module", "pins": ["IN", "GND", "VCC"], "v": 15.0, "ohm": 200.0, "a": 10.0, "sign": "module", "desc": "A signal at IN closes a contact for 10 A and 400 V. The first on a board works posts K1 of its housing, the next K2, up to K4."},
	"serial_interface": {"name": "Serial interface", "as": "chip", "chip": "serial_interface", "pins": ["SER", "GND", "NC", "VCC"], "sign": "chip", "desc": "Joins the controller whose SER leads to it to a data cable at the housing. Without it ports 12 and 13 stay silent."},
}
const COLOURS: Array = [["red", Color(1.0, 0.18, 0.12)], ["yellow", Color(1.0, 0.8, 0.2)], ["green", Color(0.3, 1.0, 0.35)]]

## Components of Era III that can stand on a breadboard or a circuit board as well.
const OLDER: PackedStringArray = ["battery_cell", "bench_motor", "resistor_small", "resistor_large", "rheostat", "inductor", "capacitor", "indicator_lamp", "buzzer", "solenoid", "bench_transformer",
	"toggle_switch", "selector_switch", "push_button_no", "push_button_nc", "relay", "cartridge_fuse"]

static var _all: Dictionary = {}


## Everything that can stand on an electronic board: {id: entry}.
static func all() -> Dictionary:
	if _all.is_empty():
		_all = PARTS.merged(EraFiveItems.PARTS)
		for id: String in ElChips.INFO:
			_all[id] = ElChips.entry(id)
		for id: String in OLDER:
			_all[id] = _older(id)
	return _all


static func has(kind: String) -> bool:
	return all().has(kind) or Chips.has(kind)


static func of(kind: String) -> Dictionary:
	if not all().has(kind) and Chips.has(kind):
		_all[kind] = ElChips.custom(kind)
	return _all.get(kind, {})


static func forget(kind: String) -> void:
	_all.erase(kind)


static func pins(kind: String) -> Array:
	return of(kind).get("pins", [])


static func _older(id: String) -> Dictionary:
	var p: Dictionary = EraThreeParts.PARTS[id]
	var el: Dictionary = p["el"]
	var out: Dictionary = {"name": p["name"], "as": "three", "el": el, "pins": el["posts"], "sign": p["sign"], "desc": p["desc"], "polar": el["type"] in ["battery", "dc_motor"]}
	if el.has("steps"):
		out.merge({"sets": el["steps"], "unit": "ohm", "turns": true})
	return out


# ---------------------------------------------------------------- what the player sets

## What is written on it: "4.7 kilohm", "red", "10 microfarad".
static func label(kind: String, set_to: int) -> String:
	var e: Dictionary = of(kind)
	if not e.has("sets"):
		return ""
	var v: float = float(e["sets"][clampi(set_to, 0, (e["sets"] as Array).size() - 1)])
	match e["unit"]:
		"colour":
			return COLOURS[clampi(set_to, 0, 2)][0]
		"share":
			return "%d %%" % roundi(v * 100.0)
		"volt":
			return "%s V" % String.num(v, 1)
		"hertz":
			return "%s Hz" % String.num(v, 1)
	return figure(v, {"ohm": "Ω", "farad": "F", "henry": "H"}[e["unit"]])


## 4700 -> "4.7 kΩ", 0.0000001 -> "100 nF"
static func figure(v: float, unit: String) -> String:
	var size: float = absf(v)
	if size == 0.0:
		return "0 " + unit
	for step: Array in [[1e6, "M"], [1e3, "k"], [1.0, ""], [1e-3, "m"], [1e-6, "µ"], [1e-9, "n"], [1e-12, "p"]]:
		if size >= step[0] * 0.9995:
			var x: float = v / float(step[0])
			return "%s %s%s" % [String.num(x, 0 if is_equal_approx(x, roundf(x)) or absf(x) >= 99.95 else 1 if absf(x) >= 9.995 else 2), step[1], unit]
	return "%s p%s" % [String.num(v * 1e12, 3), unit]


## The value of this one part: what is printed on it, and what it really is.
static func value(kind: String, p: Dictionary, nth: int = 0) -> float:
	var e: Dictionary = of(kind)
	var v: float = float(e["sets"][clampi(int(p.get("set", 0)), 0, (e["sets"] as Array).size() - 1)]) if e.has("sets") else float(e.get("ohm", 0.0))
	return v * (1.0 + float(e.get("scatter", 0.0)) * ((hash(kind + str(nth)) % 2001) / 1000.0 - 1.0))


# ---------------------------------------------------------------- what it is to the solver

## [[native kind, [pins], [values]]] of a part as it stands now. Pins from INNER on are nodes of its own.
## env: temp in degrees, light 0 to 1.
static func model(kind: String, p: Dictionary, nth: int, env: Dictionary) -> Array:
	var e: Dictionary = of(kind)
	if p.get("burnt", false):
		return [[R, [0, 1], [OPEN]]] if (e["pins"] as Array).size() > 1 else []
	match e["as"]:
		"r":
			return [[R, [0, 1], [value(kind, p, nth)]]]
		"pot":
			var x: float = value(kind, p)
			return [[R, [0, 1], [maxf(e["ohm"] * x, 5.0)]], [R, [1, 2], [maxf(e["ohm"] * (1.0 - x), 5.0)]]]
		"ntc":
			return [[R, [0, 1], [ntc(env.get("temp", 20.0))]]]
		"ldr":
			return [[R, [0, 1], [1e6 / (1.0 + 999.0 * clampf(env.get("light", 0.0), 0.0, 1.0))]]]
		"c":
			return [[C, [0, 1], [value(kind, p, nth), e["esr"]]]]
		"l":
			return [[L, [0, 1], [value(kind, p, nth), e["ohm"]]]]
		"trafo":
			return [[TRAFO, [0, 1, 2, 3], [e["ratio"], e["ohm"]]], [L, [0, 1], [e["henry"], 3.0]]]
		"d":
			return [[DIODE, [0, 1], [e["is"], e["n"], e["ohm"], value(kind, p) if e.has("sets") else e["v"], 0.0]]]
		"led":
			return [_led(0, 1, value(kind, p), 8.0)]
		"pd":
			return [[DIODE, [0, 1], [e["is"], e["n"], e["ohm"], e["v"], 1e-3 * clampf(env.get("light", 0.0), 0.0, 1.0)]]]
		"npn", "pnp":
			return [[NPN if e["as"] == "npn" else PNP, [0, 1, 2], [e["is"], e["gain"], 4.0, e["ohm"]]]]
		"nmos", "pmos": # its body is a diode the other way round
			var n: bool = e["as"] == "nmos"
			return [[NMOS if n else PMOS, [0, 1, 2], [e["volt"], e["beta"], 0.01, e["farad"]]], [DIODE, [2, 1] if n else [1, 2], [1e-9, 1.6, 0.05, 0.0, 0.0]]]
		"reg":
			return [[REG, [0, 1, 2], [value(kind, p), 1.6, 0.05, e["a"], 0.005]], [DIODE, [2, 0], [1e-9, 1.8, 0.1, 0.0, 0.0]]]
		"amp":
			return [[AMP, [2, 1, 0, 7, 3], [1e5, 75.0, 0.016]], [R, [7, 3], [18000.0]], [R, [1, 2], [2e6]]]
		"dip":
			var on: int = int(p.get("bits", 0))
			return range(4).map(func(i: int) -> Array: return [R, [i, 7 - i], [0.05 if on >> i & 1 else OPEN]])
		"relay":
			return [[R, [0, 5], [e["ohm"]]], [R, [1, 3], [0.05 if p.get("in", false) else OPEN]], [R, [1, 2], [OPEN if p.get("in", false) else 0.05]]]
		"leds":
			var names: Array = e["pins"]
			var ground: int = names.find("GND")
			return range(names.size()).filter(func(i: int) -> bool: return not names[i] in ["GND", "NC"]).map(func(i: int) -> Array: return _led(i, ground, 1.8, e["ohm"]))
		"sink":
			var out: Array = []
			for i in 4: # gate over a divider, so that a floating input stays off
				out.append_array([[R, [i, INNER + i], [1000.0]], [R, [INNER + i, 4], [100000.0]], [NMOS, [INNER + i, 8 - i, 4], [1.5, 3.0, 0.01, 2e-10]], [DIODE, [8 - i, 9], [1e-9, 1.7, 0.1, 0.0, 0.0]]])
			return out
		"bridge":
			var out: Array = [[R, [7, 2], [3000.0]], [R, [0, 2], [100000.0]], [R, [1, 2], [100000.0]]]
			for i in 2:
				var on: bool = p.get("way%d" % i, false)
				out.append_array([[R, [5, 3 + i], [0.06 if on else OPEN]], [R, [3 + i, 2], [OPEN if on else 0.06]]])
			return out
		"module":
			return [[R, [0, 1], [10000.0]], [R, [2, 1], [e["ohm"] if p.get("in", false) else 5000.0]]]
		"chip":
			return []
		"three":
			return _three(e["el"], p)
	push_error("ElParts: nothing known about %s" % kind)
	return []


static func ntc(temp: float) -> float:
	return 10000.0 * exp(3950.0 * (1.0 / (maxf(temp, -40.0) + 273.15) - 1.0 / 298.15))


## A lamp whose current starts near `volts`: 10 mA there, with `ohm` in line.
static func _led(a: int, k: int, volts: float, ohm: float) -> Array:
	return [DIODE, [a, k], [0.01 * exp(-volts / (2.0 * 0.02585)), 2.0, ohm, 0.0, 0.0]]


## Parts of Era III in the terms of this solver.
static func _three(el: Dictionary, p: Dictionary) -> Array:
	match el["type"]:
		"load":
			var ohm: float = float(el["steps"][clampi(int(p.get("set", 0)), 0, (el["steps"] as Array).size() - 1)]) if el.has("steps") else float(el["ohm"]) if el.has("ohm") else el["v"] * el["v"] / el["w"]
			return [[R, [0, 1], [ohm]]]
		"coil":
			return [[L, [0, 1], [el["henry"], el["ohm"]]]]
		"capacitor":
			return [[C, [0, 1], [el["farad"], 0.1]]]
		"battery":
			return [[SOURCE, [0, 1], [el["v"] if float(p.get("charge", 0.0)) > 1.0 else 0.0, el["ohm"]]]]
		"dc_motor": # what it makes itself while it turns stands against the supply
			return [[SOURCE, [0, 1], [float(p.get("speed", 0.0)) * el["v"] * 0.85, el["v"] * el["v"] * 0.15 / el["w"]]]]
		"trafo":
			return [[TRAFO, [0, 1, 2, 3], [el["v"] / el["from"], 0.3]], [L, [0, 1], [10.0, 20.0]]]
		"contact":
			var out: Array = []
			if el.has("coil"):
				out.append([R, el["coil"], [el["v"] * el["v"] / el["w"]]])
			var on: bool = p.get("in", false) if el["drive"] == "coil" else p.get("burnt", false) if el["drive"] == "trip" else p.get("on", false) or float(p.get("push", 0.0)) > 0.0
			for pole: Array in el["poles"]:
				for way in [1, 2]:
					if pole[way] >= 0:
						out.append([R, [pole[0], pole[way]], [0.02 if on == (way == 1) else OPEN]])
			return out
	return []
