# Driver, four ways

Four strong transistors: a chip's high at 1 pulls 1Y to GND with up to 1 A, for lamps, solenoids and relays. Tie V+ to the plus of the load: diodes lead its kick there.

| | |
|---|---|
| Identifier | `line_driver` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 33, Boards and chips |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 4 [NPN transistor](../components/npn_transistor.md), 1 [Power diode](../components/power_diode.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 1 [Driver, four ways](../components/line_driver.md) (needs a [Fine soldering iron](../tools/fine_soldering_iron.md) in the bag)
- Electronics assembler: 4 [NPN transistor](../components/npn_transistor.md), 1 [Power diode](../components/power_diode.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Driver, four ways](../components/line_driver.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 4 [NPN transistor](../components/npn_transistor.md), 1 [Power diode](../components/power_diode.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Driver, four ways](../components/line_driver.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | driver |
| Pins | 1 1, 2 2, 3 3, 4 4, 5 GND, 6 4Y, 7 3Y, 8 2Y, 9 1Y, 10 V+ |
| Behaviour | Transistors that pull their outputs down, with a diode each towards V+. |
| Stands for good | 2 W |
| Current, at most | 1 A |
| Voltage, at most | 50 V |

### What ends it

- More heat than 2 W for a few seconds
- More than 1 A
- More than 50 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Used by hand, as described above.

## Related

[NPN transistor](../components/npn_transistor.md), [Power diode](../components/power_diode.md), [Lead frame](../materials/lead_frame.md), [Cooling plate](../materials/heat_plate.md)

[All electronic components](README.md)
