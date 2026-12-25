# Light-emitting diode

Red, yellow or green. Bright at 10 to 20 milliamperes: always with a resistor, 470 ohm at 9 V.

| | |
|---|---|
| Identifier | `led` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Junction die](../materials/junction_die.md), 1 [Acceptor material](../materials/acceptor_material.md), 4 [Component leads](../materials/component_lead.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [Light-emitting diode](../components/led.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Junction die](../materials/junction_die.md), 1 [Acceptor material](../materials/acceptor_material.md), 4 [Component leads](../materials/component_lead.md), 1 [Moulding resin](../materials/moulding_resin.md) → 6 [Light-emitting diode](../components/led.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | led |
| Pins | 1 A, 2 K |
| Behaviour | A diode that turns the current through it into light. Its volts hardly change, so a resistor has to set the current. |
| Can be chosen | red, yellow, green |
| Current, at most | 40 mA |
| Voltage, at most | 6 V |
| Way round | matters |

### What ends it

- More than 40 mA
- More than 6 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- A lamp that does not burn out: 9 V, a resistor and a light-emitting diode. Without the resistor the diode takes all the supply gives and dies. 470 ohm leave 15 milliamperes.
- First transistor: The switch carries a fraction of a milliampere, the lamp takes fifty times as much. The transistor stands between them.
- Two transistors blink: Each switches the other off through a capacitor and is switched off by it a little later. The oldest oscillator there is.
- Clock from a timer chip: The capacitor fills over both resistors and empties over one. The chip turns round at one and at two thirds of the supply: 1.4 / ((Ra + 2 Rb) C) times a second.

## Main uses

- Goes into: [Lamp row](../components/led_array.md), [Seven-segment display](../components/seven_segment.md), [Character display](../components/character_display.md), [Logic probe](../tools/logic_probe.md), [Digital multimeter](../electronics/digital_multimeter.md), [Frequency counter](../electronics/frequency_counter.md), [Component tester](../electronics/component_tester.md), [Flow sensor](../electronics/flow_sensor.md), [Machine interface](../electronics/machine_interface.md), [Item reader](../electronics/item_reader.md), [Operator panel](../electronics/operator_panel.md), [Signal tower](../electronics/signal_tower.md), [Light coupler](../materials/isolator_chip.md), [Position encoder](../materials/position_encoder.md) and 2 more

## Related

[Junction die](../materials/junction_die.md), [Acceptor material](../materials/acceptor_material.md), [Component leads](../materials/component_lead.md), [Moulding resin](../materials/moulding_resin.md), [Lamp row](../components/led_array.md), [Seven-segment display](../components/seven_segment.md), [Character display](../components/character_display.md), [Logic probe](../tools/logic_probe.md), [Digital multimeter](../electronics/digital_multimeter.md), [Frequency counter](../electronics/frequency_counter.md) and 10 more

[All electronic components](README.md)
