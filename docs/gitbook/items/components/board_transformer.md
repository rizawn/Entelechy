# Board transformer

Two windings, 2 to 1: 24 V alternating between 1 and 2 give 12 V between 3 and 4. Up to 2 A.

| | |
|---|---|
| Identifier | `board_transformer` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Laminated core](../materials/laminated_core.md), 4 [Magnet wire](../materials/magnet_wire.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Board transformer](../components/board_transformer.md) (needs a [Coil winder](../tools/bench_winder.md) in the bag)
- Electronics assembler: 1 [Laminated core](../materials/laminated_core.md), 4 [Magnet wire](../materials/magnet_wire.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Board transformer](../components/board_transformer.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Laminated core](../materials/laminated_core.md), 4 [Magnet wire](../materials/magnet_wire.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Board transformer](../components/board_transformer.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | transformer |
| Pins | 1 1, 2 2, 3 3, 4 4 |
| Behaviour | Only a changing current gets across. Direct current makes it hot and brings nothing. |
| Current, at most | 2 A |

### What ends it

- More than 2 A
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Used by hand, as described above.

## Related

[Laminated core](../materials/laminated_core.md), [Magnet wire](../materials/magnet_wire.md), [Lead frame](../materials/lead_frame.md)

[All electronic components](README.md)
