# P-channel MOSFET

Opens when G is below S. With an N-channel one it makes the gate that takes no current at rest.

| | |
|---|---|
| Identifier | `pmos_transistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md), 1 [Quartz powder](../materials/quartz_powder.md), 1 [Acceptor material](../materials/acceptor_material.md) → 4 [P-channel MOSFET](../components/pmos_transistor.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md), 1 [Quartz powder](../materials/quartz_powder.md), 1 [Acceptor material](../materials/acceptor_material.md) → 6 [P-channel MOSFET](../components/pmos_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | pmos |
| Pins | 1 G, 2 D, 3 S |
| Behaviour | Opens when G is below S. Backwards it is a diode. |
| Stands for good | 600 mW |
| Current, at most | 400 mA |
| Voltage, at most | 60 V |

### What ends it

- More heat than 600 mW for a few seconds
- More than 400 mA
- More than 60 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- NOT that takes nothing at rest: One MOSFET for up and one for down. While nothing changes no current flows: this is how the chips are built inside.

## Main uses

- Used by hand, as described above.

## Related

[Transistor die](../materials/transistor_die.md), [Lead frame](../materials/lead_frame.md), [Bonding wire](../materials/bonding_wire.md), [Moulding resin](../materials/moulding_resin.md), [Quartz powder](../materials/quartz_powder.md), [Acceptor material](../materials/acceptor_material.md)

[All electronic components](README.md)
