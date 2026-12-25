# Power inductor

1 or 5 millihenry on a ferrite ring, 6 A. Keeps a switched current flowing.

| | |
|---|---|
| Identifier | `power_inductor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 2 [Ferrite core](../materials/ferrite_core.md), 3 [Magnet wire](../materials/magnet_wire.md), 2 [Component leads](../materials/component_lead.md) → 1 [Power inductor](../components/power_inductor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 2 [Ferrite core](../materials/ferrite_core.md), 3 [Magnet wire](../materials/magnet_wire.md), 2 [Component leads](../materials/component_lead.md) → 2 [Power inductor](../components/power_inductor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 2 [Ferrite core](../materials/ferrite_core.md), 3 [Magnet wire](../materials/magnet_wire.md), 2 [Component leads](../materials/component_lead.md) → 2 [Power inductor](../components/power_inductor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | coil |
| Pins | 1 1, 2 2 |
| Behaviour | Keeps its current: the volts across it are how fast that current changes. Switched off it kicks back. |
| Can be chosen | 1 mH, 5 mH |
| Current, at most | 6 A |

### What ends it

- More than 6 A
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Motor drive](../electronics/motor_drive.md)

## Related

[Ferrite core](../materials/ferrite_core.md), [Magnet wire](../materials/magnet_wire.md), [Component leads](../materials/component_lead.md), [Motor drive](../electronics/motor_drive.md)

[All electronic components](README.md)
