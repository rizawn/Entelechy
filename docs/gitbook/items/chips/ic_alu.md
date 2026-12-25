# Arithmetic chip

Four bits: S = 0 add, 1 subtract (CI high), 2 and, 3 or, 4 xor, 5 not A, 6 shift A up, 7 pass B. Two side by side make eight bits.

| | |
|---|---|
| Identifier | `ic_alu` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 33, Boards and chips |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 60 [NPN transistor](../components/npn_transistor.md), 30 [Carbon resistor](../components/carbon_resistor.md), 3 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Arithmetic chip](../chips/ic_alu.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 3 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Arithmetic chip](../chips/ic_alu.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 A0, 2 A1, 3 A2, 4 A3, 5 B0, 6 B1, 7 B2, 8 B3, 9 S0, 10 GND, 11 S1, 12 S2, 13 CI, 14 F0, 15 F1, 16 F2, 17 F3, 18 CO, 19 Z, 20 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

Inside: 89 gates.

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Arithmetic unit: Screws 1 to 4 are A, 5 to 8 are B, the clip wires choose what is done. The lamps show the result.

## Main uses

- Used by hand, as described above.

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md)

[All integrated circuits](README.md)
