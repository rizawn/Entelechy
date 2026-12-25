# Signal diode

Lets current through from A to K, 0.2 A, and keeps about 0.65 V for itself.

| | |
|---|---|
| Identifier | `signal_diode` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Junction die](../materials/junction_die.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 4 [Signal diode](../components/signal_diode.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 4 [Junction die](../materials/junction_die.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 6 [Signal diode](../components/signal_diode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | diode |
| Pins | 1 A, 2 K |
| Behaviour | Current from A to K above its threshold, almost none back. The curve is exponential, as in a real one. |
| Current, at most | 200 mA |
| Voltage, at most | 100 V |
| Way round | matters |

### What ends it

- More than 200 mA
- More than 100 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- A chip works a relay: The coil takes more than a chip can give and kicks back when it is switched off: a transistor carries it, a diode catches the kick.

## Main uses

- Goes into: [Motor bridge](../components/motor_bridge.md), [Relay module](../components/relay_board.md), [Speed sensor](../electronics/speed_sensor.md), [Voltage sensor](../electronics/voltage_sensor.md)

## Related

[Junction die](../materials/junction_die.md), [Component leads](../materials/component_lead.md), [Clear glass](../materials/electronic_glass.md), [Motor bridge](../components/motor_bridge.md), [Relay module](../components/relay_board.md), [Speed sensor](../electronics/speed_sensor.md), [Voltage sensor](../electronics/voltage_sensor.md)

[All electronic components](README.md)
