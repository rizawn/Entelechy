# Switch row

Four small switches in one housing, each between its number and the one across.

| | |
|---|---|
| Identifier | `dip_switch` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 31, The laboratory |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 4 [Contact set](../materials/contact_tip.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Switch row](../components/dip_switch.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 4 [Contact set](../materials/contact_tip.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [Switch row](../components/dip_switch.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 4 [Contact set](../materials/contact_tip.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [Switch row](../components/dip_switch.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | dip |
| Pins | 1 1, 2 2, 3 3, 4 4, 5 4', 6 3', 7 2', 8 1' |
| Behaviour | Four contacts. |
| Current, at most | 500 mA |

### What ends it

- More than 500 mA
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Arithmetic unit: Screws 1 to 4 are A, 5 to 8 are B, the clip wires choose what is done. The lamps show the result.
- Sixteen numbers to keep: The four small switches choose one of sixteen places. Screws 1 to 4 are written there while screw 5 is high; screws 6 to 9 show what is kept.

## Main uses

- Goes into: [Component tester](../electronics/component_tester.md)

## Related

[Contact set](../materials/contact_tip.md), [Lead frame](../materials/lead_frame.md), [Moulding resin](../materials/moulding_resin.md), [Component tester](../electronics/component_tester.md)

[All electronic components](README.md)
