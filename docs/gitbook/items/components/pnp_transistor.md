# PNP transistor

The other way round: a small current out of B lets one flow from E to C. For switching the plus side.

| | |
|---|---|
| Identifier | `pnp_transistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md), 1 [Acceptor material](../materials/acceptor_material.md) → 4 [PNP transistor](../components/pnp_transistor.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md), 1 [Acceptor material](../materials/acceptor_material.md) → 6 [PNP transistor](../components/pnp_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | pnp |
| Pins | 1 B, 2 C, 3 E |
| Behaviour | The current out of B sets the current from E to C. |
| Stands for good | 600 mW |
| Current, at most | 400 mA |
| Voltage, at most | 45 V |

### What ends it

- More heat than 600 mW for a few seconds
- More than 400 mA
- More than 45 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Used by hand, as described above.

## Related

[Transistor die](../materials/transistor_die.md), [Lead frame](../materials/lead_frame.md), [Bonding wire](../materials/bonding_wire.md), [Moulding resin](../materials/moulding_resin.md), [Acceptor material](../materials/acceptor_material.md)

[All electronic components](README.md)
