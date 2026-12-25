# Power transistor

NPN for 10 A and 40 W on its plate, but it wants a fiftieth of that at its base.

| | |
|---|---|
| Identifier | `power_transistor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md) → 1 [Power transistor](../components/power_transistor.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Power transistor](../components/power_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | npn |
| Pins | 1 B, 2 C, 3 E |
| Behaviour | The current into B sets the current from C to E. Fully open it keeps about 0.1 V. |
| Stands for good | 40 W |
| Current, at most | 10 A |
| Voltage, at most | 80 V |

### What ends it

- More heat than 40 W for a few seconds
- More than 10 A
- More than 80 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Laboratory supply](../electronics/lab_supply.md), [Cooled power transistor](../materials/cooled_transistor.md)

## Related

[Transistor die](../materials/transistor_die.md), [Lead frame](../materials/lead_frame.md), [Bonding wire](../materials/bonding_wire.md), [Cooling plate](../materials/heat_plate.md), [Laboratory supply](../electronics/lab_supply.md), [Cooled power transistor](../materials/cooled_transistor.md)

[All electronic components](README.md)
