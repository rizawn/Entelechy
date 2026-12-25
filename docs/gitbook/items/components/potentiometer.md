# Potentiometer 10 kilohm

Its wiper W takes any share of the voltage between 1 and 2.

| | |
|---|---|
| Identifier | `potentiometer` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Potentiometer 10 kilohm](../components/potentiometer.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Potentiometer 10 kilohm](../components/potentiometer.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Potentiometer 10 kilohm](../components/potentiometer.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | pot |
| Pins | 1 1, 2 W, 3 2 |
| Behaviour | Two resistors in a row that share its track; the wiper stands between them. |
| Can be chosen | 0 %, 10 %, 20 %, 30 %, 40 %, 50 %, 60 %, 70 %, 80 %, 90 %, 100 % |
| Stands for good | 500 mW |

### What ends it

- More heat than 500 mW for a few seconds
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Adjustable clock](../chips/clock_module.md), [Function generator](../electronics/function_generator.md), [Level sensor](../electronics/level_sensor.md), [Position sensor](../electronics/position_sensor.md)

## Related

[Resistor paste](../materials/resistor_paste.md), [Ceramic plate](../materials/ceramic_substrate.md), [Steel rod](../materials/steel_rod.md), [Lead frame](../materials/lead_frame.md), [Adjustable clock](../chips/clock_module.md), [Function generator](../electronics/function_generator.md), [Level sensor](../electronics/level_sensor.md), [Position sensor](../electronics/position_sensor.md)

[All electronic components](README.md)
