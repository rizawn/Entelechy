# Seven-segment display

Seven strokes a to g with resistors built in. A display decoder drives it.

| | |
|---|---|
| Identifier | `seven_segment` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 7 [Light-emitting diode](../components/led.md), 7 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 1 [Seven-segment display](../components/seven_segment.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 7 [Light-emitting diode](../components/led.md), 7 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Seven-segment display](../components/seven_segment.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 7 [Light-emitting diode](../components/led.md), 7 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Seven-segment display](../components/seven_segment.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | digit |
| Pins | 1 a, 2 b, 3 c, 4 d, 5 GND, 6 e, 7 f, 8 g |
| Behaviour | Diodes with resistors built in, all against GND. |

### What ends it

- Nothing on a board of this era.

### Example circuits in the library of the bench

- Counter with a figure: An adjustable clock, a decade counter, a decoder and seven strokes. Screw 1 starts it again from 0.
- Warmth in sixteen steps: A thermistor and a resistor share the supply, a converter makes a number of it, a figure shows it. The number falls when it gets warm.

## Main uses

- Goes into: [Two-figure display](../components/binary_display.md)

## Related

[Light-emitting diode](../components/led.md), [Carbon resistor](../components/carbon_resistor.md), [Lead frame](../materials/lead_frame.md), [Moulding resin](../materials/moulding_resin.md), [Two-figure display](../components/binary_display.md)

[All electronic components](README.md)
