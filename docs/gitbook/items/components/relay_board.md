# Relay module

A signal at IN closes a contact for 10 A and 400 V. The first on a board works posts K1 of its housing, the next K2, up to K4.

| | |
|---|---|
| Identifier | `relay_board` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 33, Boards and chips |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Relay](../electrical/relay.md), 1 [NPN transistor](../components/npn_transistor.md), 1 [Signal diode](../components/signal_diode.md), 1 [Carbon resistor](../components/carbon_resistor.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Relay module](../components/relay_board.md) (needs a [Fine soldering iron](../tools/fine_soldering_iron.md) in the bag)
- Electronics assembler: 1 [Relay](../electrical/relay.md), 1 [NPN transistor](../components/npn_transistor.md), 1 [Signal diode](../components/signal_diode.md), 1 [Carbon resistor](../components/carbon_resistor.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Relay module](../components/relay_board.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Relay](../electrical/relay.md), 1 [NPN transistor](../components/npn_transistor.md), 1 [Signal diode](../components/signal_diode.md), 1 [Carbon resistor](../components/carbon_resistor.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Relay module](../components/relay_board.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | module |
| Pins | 1 IN, 2 GND, 3 VCC |
| Behaviour | A transistor, a diode and a relay in one. |
| Current, at most | 10 A |
| Voltage, at most | 15 V |

### What ends it

- More than 10 A
- More than 15 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Pump controller](../electronics/motor_controller.md), [Industrial controller](../electronics/industrial_controller.md), [Relay output module](../electronics/plc_relays.md)

## Related

[Relay](../electrical/relay.md), [NPN transistor](../components/npn_transistor.md), [Signal diode](../components/signal_diode.md), [Carbon resistor](../components/carbon_resistor.md), [Terminal block](../materials/terminal_block.md), [Pump controller](../electronics/motor_controller.md), [Industrial controller](../electronics/industrial_controller.md), [Relay output module](../electronics/plc_relays.md)

[All electronic components](README.md)
