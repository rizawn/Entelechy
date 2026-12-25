# Microcontroller

A whole E8 in one housing: 1024 bytes of program, 128 of data, eight pins that go both ways, four that measure. Programmed at a terminal.

| | |
|---|---|
| Identifier | `microcontroller` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 35, Control everywhere |
| Workstation | Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Packaging press: 1 [Mounted processor die](../materials/mounted_processor_die.md), 1 [Mounted memory die](../materials/mounted_memory_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Microcontroller](../chips/microcontroller.md) (18.0 N·m, 5.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 RST, 2 P0, 3 P1, 4 P2, 5 P3, 6 P4, 7 P5, 8 GND, 9 P6, 10 P7, 11 A0, 12 A1, 13 A2, 14 A3, 15 SER, 16 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

Inside: 34 gates.

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- First controller: A microcontroller blinks on P0 and turns the lamp at P6 up and down. Click it to read its program.

## Main uses

- Goes into: [Sensor controller](../electronics/sensor_controller.md), [Pump controller](../electronics/motor_controller.md), [Industrial controller](../electronics/industrial_controller.md), [Monitoring station](../electronics/monitoring_station.md), [Industrial electronics assembler](../manufacturing/industrial_electronics_assembler.md), [Processor board](../materials/core_board.md), [Servo drive](../materials/servo_drive.md), [Teach pendant](../materials/teach_pendant.md), [Network board](../materials/network_board.md), [Vehicle charger](../electronics/agv_charger.md)

## Related

[Mounted processor die](../materials/mounted_processor_die.md), [Mounted memory die](../materials/mounted_memory_die.md), [Chip package](../materials/ic_package.md), [Sensor controller](../electronics/sensor_controller.md), [Pump controller](../electronics/motor_controller.md), [Industrial controller](../electronics/industrial_controller.md), [Monitoring station](../electronics/monitoring_station.md), [Industrial electronics assembler](../manufacturing/industrial_electronics_assembler.md), [Processor board](../materials/core_board.md), [Servo drive](../materials/servo_drive.md) and 3 more

[All integrated circuits](README.md)
