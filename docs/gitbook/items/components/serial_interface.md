# Serial interface

Joins the controller whose SER leads to it to a data cable at the housing. Without it ports 12 and 13 stay silent.

| | |
|---|---|
| Identifier | `serial_interface` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 35, Control everywhere |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Shift register chip](../chips/ic_shift.md), 1 [Three-state buffer chip](../chips/ic_buffer.md), 1 [Crystal clock](../chips/crystal_clock.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Serial interface](../components/serial_interface.md) (needs a [Fine soldering iron](../tools/fine_soldering_iron.md) in the bag)
- Electronics assembler: 1 [Shift register chip](../chips/ic_shift.md), 1 [Three-state buffer chip](../chips/ic_buffer.md), 1 [Crystal clock](../chips/crystal_clock.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Serial interface](../components/serial_interface.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Shift register chip](../chips/ic_shift.md), 1 [Three-state buffer chip](../chips/ic_buffer.md), 1 [Crystal clock](../chips/crystal_clock.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Serial interface](../components/serial_interface.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 SER, 2 GND, 3 NC, 4 VCC |
| Supply | 3 to 18 V between VCC and GND |

### Inside

The game runs these gates, nothing else:

```
in=BUF(SER)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Sensor controller](../electronics/sensor_controller.md), [Pump controller](../electronics/motor_controller.md), [Industrial controller](../electronics/industrial_controller.md), [Monitoring station](../electronics/monitoring_station.md), [Data hub](../electronics/data_hub.md), [Controller processor](../electronics/plc_cpu.md), [Rack link](../electronics/plc_link.md), [Robot controller](../materials/robot_controller.md), [Network board](../materials/network_board.md)

## Related

[Shift register chip](../chips/ic_shift.md), [Three-state buffer chip](../chips/ic_buffer.md), [Crystal clock](../chips/crystal_clock.md), [Terminal block](../materials/terminal_block.md), [Sensor controller](../electronics/sensor_controller.md), [Pump controller](../electronics/motor_controller.md), [Industrial controller](../electronics/industrial_controller.md), [Monitoring station](../electronics/monitoring_station.md), [Data hub](../electronics/data_hub.md), [Controller processor](../electronics/plc_cpu.md) and 3 more

[All electronic components](README.md)
