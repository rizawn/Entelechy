# Power resistor

Wire in a ceramic block, 10 W. Where a carbon resistor would burn.

| | |
|---|---|
| Identifier | `power_resistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Heating wire](../materials/heating_wire.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 2 [Component leads](../materials/component_lead.md) → 2 [Power resistor](../components/power_resistor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 1 [Heating wire](../materials/heating_wire.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 2 [Component leads](../materials/component_lead.md) → 4 [Power resistor](../components/power_resistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Heating wire](../materials/heating_wire.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 2 [Component leads](../materials/component_lead.md) → 4 [Power resistor](../components/power_resistor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | resistor |
| Pins | 1 1, 2 2 |
| Behaviour | Volts across it are amperes times ohms. Everything it takes becomes heat. |
| Can be chosen | 1 Ω, 2.2 Ω, 4.7 Ω, 10 Ω, 22 Ω, 47 Ω, 100 Ω, 220 Ω |
| Stands for good | 10 W |

### What ends it

- More heat than 10 W for a few seconds
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Bridge rectifier with a regulator: Four diodes fold the alternating current of ~1 and ~2 over, a big capacitor fills the gaps, the regulator holds 9 V at screw 1.

## Main uses

- Used by hand, as described above.

## Related

[Heating wire](../materials/heating_wire.md), [Ceramic insulator](../materials/ceramic_insulator.md), [Component leads](../materials/component_lead.md)

[All electronic components](README.md)
