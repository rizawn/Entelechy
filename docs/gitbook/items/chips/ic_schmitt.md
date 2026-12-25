# Schmitt inverter chip

Six NOT gates that change over at two thirds and back at one third of the supply. Makes clean edges out of slow ones, and with a resistor and a capacitor a clock.

| | |
|---|---|
| Identifier | `ic_schmitt` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 8 [NPN transistor](../components/npn_transistor.md), 4 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Schmitt inverter chip](../chips/ic_schmitt.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Schmitt inverter chip](../chips/ic_schmitt.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 1A, 2 1Y, 3 2A, 4 2Y, 5 3A, 6 3Y, 7 GND, 8 4Y, 9 4A, 10 5Y, 11 5A, 12 6Y, 13 6A, 14 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
1Y=NOT(1A)  2Y=NOT(2A)  3Y=NOT(3A)  4Y=NOT(4A)  5Y=NOT(5A)  6Y=NOT(6A)
```

### Truth table

| 1A | 1Y |
|---|---|
| 0 | 1 |
| 1 | 0 |

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Clock from one gate: A Schmitt inverter that charges the capacitor at its own input can never rest.

## Main uses

- Goes into: [Input board](../materials/input_board.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Input board](../materials/input_board.md)

[All integrated circuits](README.md)
