# Motor bridge

Four power transistors in an H. IN1 high drives the motor one way, IN2 the other, both or none brake it. Switched quickly, the share of time sets the speed. 6 A.

| | |
|---|---|
| Identifier | `motor_bridge` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 33, Boards and chips |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 4 [Power MOSFET](../components/power_mosfet.md), 4 [Signal diode](../components/signal_diode.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 1 [Motor bridge](../components/motor_bridge.md) (needs a [Fine soldering iron](../tools/fine_soldering_iron.md) in the bag)
- Electronics assembler: 4 [Power MOSFET](../components/power_mosfet.md), 4 [Signal diode](../components/signal_diode.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Motor bridge](../components/motor_bridge.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 4 [Power MOSFET](../components/power_mosfet.md), 4 [Signal diode](../components/signal_diode.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Motor bridge](../components/motor_bridge.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | driver |
| Pins | 1 IN1, 2 IN2, 3 GND, 4 OUT1, 5 OUT2, 6 VM, 7 NC, 8 VCC |
| Behaviour | Four transistors around the motor. |
| Stands for good | 10 W |
| Current, at most | 6 A |
| Voltage, at most | 50 V |

### What ends it

- More heat than 10 W for a few seconds
- More than 6 A
- More than 50 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Motor, both ways: Screw 1 turns the motor one way, screw 2 the other. The supply has to give an ampere.

## Main uses

- Used by hand, as described above.

## Related

[Power MOSFET](../components/power_mosfet.md), [Signal diode](../components/signal_diode.md), [Lead frame](../materials/lead_frame.md), [Cooling plate](../materials/heat_plate.md)

[All electronic components](README.md)
