# Operational amplifier

Makes the difference between IN+ and IN- a hundred thousand times bigger. Two resistors tell it how much of that is wanted.

| | |
|---|---|
| Identifier | `operational_amplifier` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 8 [Transistor die](../materials/transistor_die.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Operational amplifier](../components/operational_amplifier.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 8 [Transistor die](../materials/transistor_die.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [Operational amplifier](../components/operational_amplifier.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 8 [Transistor die](../materials/transistor_die.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [Operational amplifier](../components/operational_amplifier.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | amplifier |
| Pins | 1 OUT, 2 IN-, 3 IN+, 4 V-, 5 NC, 6 NC, 7 NC, 8 V+ |
| Behaviour | Its output moves until both inputs are the same, as far as its supply lets it. Without a resistor back to IN- it only knows full up and full down. |
| Stands for good | 600 mW |
| Current, at most | 50 mA |
| Voltage, at most | 36 V |

### What ends it

- More heat than 600 mW for a few seconds
- More than 50 mA
- More than 36 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Amplifier for a sensor: An operational amplifier with two resistors: ten times what stands at screw 1 appears at screw 2, and the sensor does not notice.

## Main uses

- Goes into: [Digital multimeter](../electronics/digital_multimeter.md), [Oscilloscope](../electronics/oscilloscope.md), [Function generator](../electronics/function_generator.md), [Component tester](../electronics/component_tester.md), [Pattern projector](../manufacturing/pattern_projector.md), [Temperature sensor](../electronics/temperature_sensor.md), [Pressure sensor](../electronics/pressure_sensor.md), [Speed sensor](../electronics/speed_sensor.md), [Current sensor](../electronics/current_sensor.md), [Voltage sensor](../electronics/voltage_sensor.md), [Flow sensor](../electronics/flow_sensor.md), [Governor drive](../electronics/governor_drive.md), [Converter board](../materials/converter_board.md), [Load sensor](../electronics/load_sensor.md) and 3 more

## Related

[Transistor die](../materials/transistor_die.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Bonding wire](../materials/bonding_wire.md), [Moulding resin](../materials/moulding_resin.md), [Digital multimeter](../electronics/digital_multimeter.md), [Oscilloscope](../electronics/oscilloscope.md), [Function generator](../electronics/function_generator.md), [Component tester](../electronics/component_tester.md), [Pattern projector](../manufacturing/pattern_projector.md) and 12 more

[All electronic components](README.md)
