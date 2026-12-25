# NPN transistor

A small current into B lets one 200 times as big flow from C to E. 0.4 A, 0.6 W.

| | |
|---|---|
| Identifier | `npn_transistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [NPN transistor](../components/npn_transistor.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md) → 6 [NPN transistor](../components/npn_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | npn |
| Pins | 1 B, 2 C, 3 E |
| Behaviour | The current into B sets the current from C to E. Fully open it keeps about 0.1 V. |
| Stands for good | 600 mW |
| Current, at most | 400 mA |
| Voltage, at most | 45 V |

### What ends it

- More heat than 600 mW for a few seconds
- More than 400 mA
- More than 45 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- First transistor: The switch carries a fraction of a milliampere, the lamp takes fifty times as much. The transistor stands between them.
- One transistor amplifies: The divider sets the base to 1.6 V, the emitter follows and sets the current. What the generator adds comes out at the collector four and a half times as big and upside down.
- Two transistors blink: Each switches the other off through a capacitor and is switched off by it a little later. The oldest oscillator there is.
- NOT from one transistor: High at screw 1 pulls screw 2 down. That is all a computer is made of.

## Main uses

- Goes into: [Crystal clock](../chips/crystal_clock.md), [Pulse button](../components/pulse_button.md), [Driver, four ways](../components/line_driver.md), [Relay module](../components/relay_board.md), [Logic probe](../tools/logic_probe.md), [Oscilloscope](../electronics/oscilloscope.md), [Function generator](../electronics/function_generator.md), [Frequency counter](../electronics/frequency_counter.md), [Electronics assembler](../manufacturing/electronics_assembler.md), [Board printer](../manufacturing/pcb_printer.md), [Board drill](../manufacturing/pcb_drill.md), [Component placer](../manufacturing/component_placer.md), [Die bonder](../manufacturing/die_bonder.md), [Proximity sensor](../electronics/proximity_sensor.md) and 32 more

## Related

[Transistor die](../materials/transistor_die.md), [Lead frame](../materials/lead_frame.md), [Bonding wire](../materials/bonding_wire.md), [Moulding resin](../materials/moulding_resin.md), [Crystal clock](../chips/crystal_clock.md), [Pulse button](../components/pulse_button.md), [Driver, four ways](../components/line_driver.md), [Relay module](../components/relay_board.md), [Logic probe](../tools/logic_probe.md), [Oscilloscope](../electronics/oscilloscope.md) and 40 more

[All electronic components](README.md)
