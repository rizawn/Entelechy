# Power diode

12 A in a housing that is screwed to metal. For supplies and across the coils of motors and relays.

| | |
|---|---|
| Identifier | `power_diode` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Junction die](../materials/junction_die.md), 1 [Cooling plate](../materials/heat_plate.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 1 [Copper wire](../materials/copper_wire.md) → 2 [Power diode](../components/power_diode.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Junction die](../materials/junction_die.md), 1 [Cooling plate](../materials/heat_plate.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 1 [Copper wire](../materials/copper_wire.md) → 3 [Power diode](../components/power_diode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | diode |
| Pins | 1 A, 2 K |
| Behaviour | Current from A to K above its threshold, almost none back. The curve is exponential, as in a real one. |
| Current, at most | 12 A |
| Voltage, at most | 400 V |
| Way round | matters |

### What ends it

- More than 12 A
- More than 400 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Driver, four ways](../components/line_driver.md), [Laboratory supply](../electronics/lab_supply.md), [Computer supply](../electronics/computer_supply.md), [Motor drive](../electronics/motor_drive.md)

## Related

[Junction die](../materials/junction_die.md), [Cooling plate](../materials/heat_plate.md), [Ceramic insulator](../materials/ceramic_insulator.md), [Copper wire](../materials/copper_wire.md), [Driver, four ways](../components/line_driver.md), [Laboratory supply](../electronics/lab_supply.md), [Computer supply](../electronics/computer_supply.md), [Motor drive](../electronics/motor_drive.md)

[All electronic components](README.md)
