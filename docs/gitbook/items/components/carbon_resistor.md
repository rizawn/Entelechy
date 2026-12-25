# Carbon resistor

10 ohm to 1 megohm, 0.25 W, within 5 %. Limits a current or halves a voltage.

| | |
|---|---|
| Identifier | `carbon_resistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 8 [Component leads](../materials/component_lead.md) → 8 [Carbon resistor](../components/carbon_resistor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 8 [Component leads](../materials/component_lead.md) → 12 [Carbon resistor](../components/carbon_resistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 8 [Component leads](../materials/component_lead.md) → 12 [Carbon resistor](../components/carbon_resistor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | resistor |
| Pins | 1 1, 2 2 |
| Behaviour | Volts across it are amperes times ohms. Everything it takes becomes heat. |
| Can be chosen | 10 Ω, 22 Ω, 47 Ω, 100 Ω, 220 Ω, 330 Ω, 470 Ω, 1 kΩ, 2.2 kΩ, 4.7 kΩ, 10 kΩ, 22 kΩ, 47 kΩ, 100 kΩ, 220 kΩ, 470 kΩ, 1 MΩ |
| Stands for good | 250 mW |
| Spread | a real one is up to 5 % off what is printed on it |

### What ends it

- More heat than 250 mW for a few seconds
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- A lamp that does not burn out: 9 V, a resistor and a light-emitting diode. Without the resistor the diode takes all the supply gives and dies. 470 ohm leave 15 milliamperes.
- First transistor: The switch carries a fraction of a milliampere, the lamp takes fifty times as much. The transistor stands between them.
- A capacitor takes its time: 100 microfarad over 10 kilohm: one second to two thirds. Switch it on and watch screw 1 on the oscilloscope.
- A Zener diode holds 5 V: The resistor drops what is too much, the diode takes what the load leaves. Good for a few milliamperes.

## Main uses

- Goes into: [Pulse button](../components/pulse_button.md), [Lamp row](../components/led_array.md), [Seven-segment display](../components/seven_segment.md), [Relay module](../components/relay_board.md), [Logic probe](../tools/logic_probe.md), [Inverter chip](../chips/ic_inverter.md), [Schmitt inverter chip](../chips/ic_schmitt.md), [AND chip](../chips/ic_and.md), [OR chip](../chips/ic_or.md), [NAND chip](../chips/ic_nand.md), [NOR chip](../chips/ic_nor.md), [XOR chip](../chips/ic_xor.md), [XNOR chip](../chips/ic_xnor.md), [Three-state buffer chip](../chips/ic_buffer.md) and 21 more

## Related

[Resistor paste](../materials/resistor_paste.md), [Ceramic plate](../materials/ceramic_substrate.md), [Component leads](../materials/component_lead.md), [Pulse button](../components/pulse_button.md), [Lamp row](../components/led_array.md), [Seven-segment display](../components/seven_segment.md), [Relay module](../components/relay_board.md), [Logic probe](../tools/logic_probe.md), [Inverter chip](../chips/ic_inverter.md), [Schmitt inverter chip](../chips/ic_schmitt.md) and 28 more

[All electronic components](README.md)
