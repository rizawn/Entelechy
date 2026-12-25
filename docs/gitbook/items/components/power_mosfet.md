# Power MOSFET

N-channel, 20 A. At 10 V on its gate only a hundredth of an ohm is left. Switches motors for no current at all.

| | |
|---|---|
| Identifier | `power_mosfet` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md), 1 [Quartz powder](../materials/quartz_powder.md) → 1 [Power MOSFET](../components/power_mosfet.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md), 1 [Quartz powder](../materials/quartz_powder.md) → 2 [Power MOSFET](../components/power_mosfet.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | nmos |
| Pins | 1 G, 2 D, 3 S |
| Behaviour | The volts at G against S set how well it conducts from D to S. Backwards it is a diode. |
| Stands for good | 60 W |
| Current, at most | 20 A |
| Voltage, at most | 100 V |

### What ends it

- More heat than 60 W for a few seconds
- More than 20 A
- More than 100 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Motor bridge](../components/motor_bridge.md), [Motor drive](../electronics/motor_drive.md), [Cooled power MOSFET](../materials/cooled_mosfet.md), [Servo drive](../materials/servo_drive.md), [Vehicle charger](../electronics/agv_charger.md)

## Related

[Transistor die](../materials/transistor_die.md), [Lead frame](../materials/lead_frame.md), [Bonding wire](../materials/bonding_wire.md), [Cooling plate](../materials/heat_plate.md), [Quartz powder](../materials/quartz_powder.md), [Motor bridge](../components/motor_bridge.md), [Motor drive](../electronics/motor_drive.md), [Cooled power MOSFET](../materials/cooled_mosfet.md), [Servo drive](../materials/servo_drive.md), [Vehicle charger](../electronics/agv_charger.md)

[All electronic components](README.md)
