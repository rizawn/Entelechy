# Precision resistor

Metal film, as exact as it says. For dividers in front of a converter and for the gain of an amplifier.

| | |
|---|---|
| Identifier | `precision_resistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 4 [Component leads](../materials/component_lead.md), 1 [Tin foil](../materials/tin_foil.md) → 4 [Precision resistor](../components/precision_resistor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 4 [Component leads](../materials/component_lead.md), 1 [Tin foil](../materials/tin_foil.md) → 8 [Precision resistor](../components/precision_resistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 4 [Component leads](../materials/component_lead.md), 1 [Tin foil](../materials/tin_foil.md) → 8 [Precision resistor](../components/precision_resistor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | resistor |
| Pins | 1 1, 2 2 |
| Behaviour | Volts across it are amperes times ohms. Everything it takes becomes heat. |
| Can be chosen | 100 Ω, 200 Ω, 300 Ω, 499 Ω, 750 Ω, 1 kΩ, 1.5 kΩ, 2 kΩ, 3 kΩ, 4.99 kΩ, 7.5 kΩ, 10 kΩ, 15 kΩ, 20 kΩ, 30 kΩ, 49.9 kΩ, 75 kΩ, 100 kΩ, 200 kΩ, 499 kΩ |
| Stands for good | 250 mW |

### What ends it

- More heat than 250 mW for a few seconds
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Two resistors halve a voltage: Screw 1 shows half the supply. What you take from it has to be small against what flows through both.
- Amplifier for a sensor: An operational amplifier with two resistors: ten times what stands at screw 1 appears at screw 2, and the sensor does not notice.
- Warmth in sixteen steps: A thermistor and a resistor share the supply, a converter makes a number of it, a figure shows it. The number falls when it gets warm.

## Main uses

- Goes into: [Digital multimeter](../electronics/digital_multimeter.md), [Component tester](../electronics/component_tester.md), [Temperature sensor](../electronics/temperature_sensor.md), [Light sensor](../electronics/light_sensor.md), [Pressure sensor](../electronics/pressure_sensor.md), [Voltage sensor](../electronics/voltage_sensor.md), [Converter board](../materials/converter_board.md)

## Related

[Resistor paste](../materials/resistor_paste.md), [Ceramic plate](../materials/ceramic_substrate.md), [Component leads](../materials/component_lead.md), [Tin foil](../materials/tin_foil.md), [Digital multimeter](../electronics/digital_multimeter.md), [Component tester](../electronics/component_tester.md), [Temperature sensor](../electronics/temperature_sensor.md), [Light sensor](../electronics/light_sensor.md), [Pressure sensor](../electronics/pressure_sensor.md), [Voltage sensor](../electronics/voltage_sensor.md) and 1 more

[All electronic components](README.md)
