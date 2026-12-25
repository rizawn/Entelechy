class_name ElChips
extends RefCounted
## Names and texts of the packaged circuits. What is in them stands in Chips.

const IDLE_V: float = 5.0

## id: [name, what it is for]
const INFO: Dictionary = {
	"ic_inverter": ["Inverter chip", "Six NOT gates: Y is high when A is low."],
	"ic_schmitt": ["Schmitt inverter chip", "Six NOT gates that change over at two thirds and back at one third of the supply. Makes clean edges out of slow ones, and with a resistor and a capacitor a clock."],
	"ic_and": ["AND chip", "Four AND gates: Y is high when both are."],
	"ic_or": ["OR chip", "Four OR gates: Y is high when one or both are."],
	"ic_nand": ["NAND chip", "Four NAND gates: Y is low only when both are high. Every other gate can be built from these."],
	"ic_nor": ["NOR chip", "Four NOR gates: Y is high only when both are low. Two of them crossed remember one bit."],
	"ic_xor": ["XOR chip", "Four XOR gates: Y is high when A and B differ. The sum of two bits."],
	"ic_xnor": ["XNOR chip", "Four XNOR gates: Y is high when A and B are the same."],
	"ic_buffer": ["Three-state buffer chip", "Four gates that pass A on while E is high and let go of the line while it is low."],
	"ic_mux": ["Selector chip", "Four times two to one: Y follows A while S is low and B while S is high. E has to be high."],
	"ic_decoder": ["Decoder chip", "Three bits choose one of eight outputs. E as the data input makes it a distributor."],
	"ic_encoder": ["Encoder chip", "The number of the highest input that is high, in three bits. ANY tells whether there is one."],
	"ic_display_decoder": ["Display decoder chip", "Four bits to the seven strokes of a figure, 0 to F."],
	"ic_adder": ["Adder chip", "Two numbers of four bits and a carry. CO leads to CI of the next one."],
	"ic_comparator": ["Comparator chip", "Tells whether four bits A are less than B, equal or greater."],
	"ic_alu": ["Arithmetic chip", "Four bits: S = 0 add, 1 subtract (CI high), 2 and, 3 or, 4 xor, 5 not A, 6 shift A up, 7 pass B. Two side by side make eight bits."],
	"ic_latch": ["Latch chip", "Two set-reset latches and two that follow D while E is high and hold it while E is low."],
	"ic_flipflop": ["D flip-flop chip", "Two memories that take D at the moment C rises. N back to D halves a clock."],
	"ic_jk": ["JK flip-flop chip", "At the edge J sets, K resets, both turn it round, none keep it."],
	"ic_register": ["Register chip, 4 bits", "Takes D at the edge while LD is high and shows it while OE is high."],
	"ic_register_8": ["Register chip, 8 bits", "Eight bits with one clock. Its outputs let go of the bus while OE is low."],
	"ic_counter": ["Counter chip", "0 to 15, or from where LD puts it. CO is high at 15: lead it to EN of the next. With LD it is a program counter."],
	"ic_decade": ["Decade counter chip", "0 to 9. CO is high at 9."],
	"ic_shift": ["Shift register chip", "Eight bits that move one place at each edge while E is high."],
	"ic_memory": ["Memory chip, 16 by 4", "Sixteen places of four bits, each bit a latch. Writes while WE is high, forgets without current."],
	"ic_bus": ["Bus chip", "Eight lines, both ways: from A to B while DIR is high. E low separates both sides."],
	"ic_clock_buffer": ["Clock distributor chip", "One clock in, five strong ones out at the same moment."],
	"ic_timer": ["Timer chip", "Sets OUT when TR falls below a third of the supply, resets it when TH rises above two thirds; DIS empties the capacitor. A delay, a pulse or a clock, as you wire it."],
	"ic_adc": ["Converter chip, analog to digital", "Fifteen comparators: IN as a share of the supply in sixteenths, at once. 0 at nothing, 15 from 94 % on."],
	"ic_dac": ["Converter chip, digital to analog", "Eight bits as a share of the supply in 256ths, over 10 kilohm. An amplifier behind it carries a load."],
	"crystal_clock": ["Crystal clock", "A clock that a quartz keeps to a thousandth."],
	"clock_module": ["Adjustable clock", "A clock you turn, 0.5 to 200 Hz."],
	"microcontroller": ["Microcontroller", "A whole E8 in one housing: 1024 bytes of program, 128 of data, eight pins that go both ways, four that measure. Programmed at a terminal."],
}
## J per change of an output at 5 V, siemens at rest: old, hungry and slow. By what is inside.
const HUNGRY: Dictionary = {"microcontroller": 0.004, "ic_memory": 0.002, "ic_alu": 0.0015, "character_display": 0.004, "binary_display": 0.006}
const HZ: Array = [0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 50.0, 100.0, 200.0]


static func entry(id: String) -> Dictionary:
	var out: Dictionary = {"name": INFO[id][0], "as": "chip", "chip": id, "pins": Array(Chips.pins_of(id)), "sign": "chip", "desc": INFO[id][1], "v": Chips.MOST, "a": 0.05}
	if id in ["crystal_clock", "clock_module"]:
		out.merge({"sets": [100.0, 200.0, 500.0, 1000.0] if id == "crystal_clock" else HZ, "unit": "hertz", "turns": id == "clock_module"})
	if id == "ic_dac":
		out["ladder"] = true
	return out


## A chip a player designed.
static func custom(id: String) -> Dictionary:
	return {"name": Designs.title(id), "as": "chip", "chip": id, "pins": Array(Chips.pins_of(id)), "sign": "chip", "desc": "A chip of your own.", "v": Chips.MOST, "a": 0.05}


## Siemens it takes at rest.
static func idle(id: String) -> float:
	return HUNGRY.get(id, 0.0001 + 0.000005 * (Chips.spec(id)["gates"] as Array).size())
