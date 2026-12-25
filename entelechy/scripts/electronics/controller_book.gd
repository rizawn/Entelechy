class_name ControllerBook
extends RefCounted
## What stands at the sixteen ports of a microcontroller and of a computer, how the controllers that come ready made
## are wired, and programs to begin with (ProgramBook).

const HZ: float = 20000.0 # clock of a microcontroller

const PORTS: Dictionary = {
	0: "Pins P0 to P7, one bit each. IN reads them, OUT sets those that are outputs",
	1: "OUT: which pins are outputs, one bit each. After switching on all are inputs",
	2: "IN: volts at A0, 0 to 255 for nothing to the full supply", 3: "IN: A1", 4: "IN: A2", 5: "IN: A3",
	6: "OUT: pulses at P6, share of the time it is high, 0 off to 255", 7: "OUT: the same at P7",
	8: "OUT: which pins ask for an interrupt when they rise",
	12: "IN: next byte from the data cable, 0 when there is none. OUT: send a byte",
	13: "IN: how many bytes wait. OUT: the address to send to, 0 for all",
	14: "IN: hundredths of a second, going round at 256. OUT: ask for an interrupt every so many, 0 never",
	15: "OUT: write a sign to whoever looks at the terminal. IN: the next key, 0 when none",
}
## The controllers with a board built in: which pin stands at each of the posts 1 to 12, which pins work the relays
## K1 and on, and the program they leave the works with.
const OWN: Dictionary = {
	"sensor": {"posts": ["A0", "A1", "A2", "A3", "P0", "P1", "P2", "P3", "P4", "P5", "P6", "P7"], "relays": [], "program": "report"},
	"motor": {"posts": ["A0", "A1", "P1", "P2", "P3", "P4", "P6", "P7", "P5", "", "", ""], "relays": ["P0"], "program": "tank"},
	"industrial": {"posts": ["A0", "A1", "A2", "A3", "P4", "P5", "P6", "P7", "", "", "", ""], "relays": ["P0", "P1", "P2", "P3"], "program": "factory"},
}


## "1 A0   2 A1 ..." for the plate of a controller.
static func wiring(own: String) -> String:
	var out: PackedStringArray = []
	for i in 12:
		if OWN[own]["posts"][i] != "":
			out.append("%d %s" % [i + 1, OWN[own]["posts"][i]])
	for k in (OWN[own]["relays"] as Array).size():
		out.append("K%d %s" % [k + 1, OWN[own]["relays"][k]])
	return "   ".join(out)
