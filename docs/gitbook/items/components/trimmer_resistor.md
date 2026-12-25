# Variable resistor

Turn it while the circuit runs, 100 ohm to 100 kilohm. For timing and for finding the right value.

| | |
|---|---|
| Identifier | `trimmer_resistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Spring](../materials/steel_spring.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Variable resistor](../components/trimmer_resistor.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Spring](../materials/steel_spring.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Variable resistor](../components/trimmer_resistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Spring](../materials/steel_spring.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Variable resistor](../components/trimmer_resistor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | variable |
| Pins | 1 1, 2 2 |
| Behaviour | Volts across it are amperes times ohms. Everything it takes becomes heat. |
| Can be chosen | 100 Ω, 200 Ω, 500 Ω, 1 kΩ, 2 kΩ, 5 kΩ, 10 kΩ, 20 kΩ, 50 kΩ, 100 kΩ |
| Stands for good | 500 mW |

### What ends it

- More heat than 500 mW for a few seconds
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Used by hand, as described above.

## Related

[Resistor paste](../materials/resistor_paste.md), [Ceramic plate](../materials/ceramic_substrate.md), [Spring](../materials/steel_spring.md), [Lead frame](../materials/lead_frame.md)

[All electronic components](README.md)
