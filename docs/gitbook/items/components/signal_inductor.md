# Signal inductor

0.1 to 10 millihenry on a ferrite rod, 0.3 A. With a capacitor it makes a circuit that rings.

| | |
|---|---|
| Identifier | `signal_inductor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Ferrite core](../materials/ferrite_core.md), 1 [Magnet wire](../materials/magnet_wire.md), 2 [Component leads](../materials/component_lead.md) → 2 [Signal inductor](../components/signal_inductor.md) (needs a [Flush cutter](../tools/precision_cutter.md) in the bag)
- Electronics assembler: 1 [Ferrite core](../materials/ferrite_core.md), 1 [Magnet wire](../materials/magnet_wire.md), 2 [Component leads](../materials/component_lead.md) → 4 [Signal inductor](../components/signal_inductor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Ferrite core](../materials/ferrite_core.md), 1 [Magnet wire](../materials/magnet_wire.md), 2 [Component leads](../materials/component_lead.md) → 4 [Signal inductor](../components/signal_inductor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | coil |
| Pins | 1 1, 2 2 |
| Behaviour | Keeps its current: the volts across it are how fast that current changes. Switched off it kicks back. |
| Can be chosen | 100 µH, 1 mH, 10 mH |
| Current, at most | 300 mA |

### What ends it

- More than 300 mA
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Speed sensor](../electronics/speed_sensor.md), [Proximity sensor](../electronics/proximity_sensor.md)

## Related

[Ferrite core](../materials/ferrite_core.md), [Magnet wire](../materials/magnet_wire.md), [Component leads](../materials/component_lead.md), [Speed sensor](../electronics/speed_sensor.md), [Proximity sensor](../electronics/proximity_sensor.md)

[All electronic components](README.md)
