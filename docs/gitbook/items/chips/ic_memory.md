# Memory chip, 16 by 4

Sixteen places of four bits, each bit a latch. Writes while WE is high, forgets without current.

| | |
|---|---|
| Identifier | `ic_memory` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 33, Boards and chips |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 80 [NPN transistor](../components/npn_transistor.md), 40 [Carbon resistor](../components/carbon_resistor.md), 3 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Memory chip, 16 by 4](../chips/ic_memory.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 4 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Memory chip, 16 by 4](../chips/ic_memory.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 A0, 2 A1, 3 A2, 4 A3, 5 WE, 6 D0, 7 D1, 8 GND, 9 D2, 10 D3, 11 OE, 12 Q3, 13 Q2, 14 Q1, 15 Q0, 16 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

Inside: 180 gates.

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Sixteen numbers to keep: The four small switches choose one of sixteen places. Screws 1 to 4 are written there while screw 5 is high; screws 6 to 9 show what is kept.

## Main uses

- Goes into: [Design desk](../electronics/design_desk.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Design desk](../electronics/design_desk.md)

[All integrated circuits](README.md)
