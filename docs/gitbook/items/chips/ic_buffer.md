# Three-state buffer chip

Four gates that pass A on while E is high and let go of the line while it is low.

| | |
|---|---|
| Identifier | `ic_buffer` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 10 [NPN transistor](../components/npn_transistor.md), 5 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Three-state buffer chip](../chips/ic_buffer.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Three-state buffer chip](../chips/ic_buffer.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 1A, 2 1E, 3 1Y, 4 2A, 5 2E, 6 2Y, 7 GND, 8 3Y, 9 3A, 10 3E, 11 4Y, 12 4A, 13 4E, 14 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
1Y=TRI(1A,1E)  2Y=TRI(2A,2E)  3Y=TRI(3A,3E)  4Y=TRI(4A,4E)
```

### Truth table

| 1A | 1E | 1Y |
|---|---|---|
| 0 | 0 | ? |
| 0 | 1 | 0 |
| 1 | 0 | ? |
| 1 | 1 | 1 |

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Serial interface](../components/serial_interface.md), [Data hub](../electronics/data_hub.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Serial interface](../components/serial_interface.md), [Data hub](../electronics/data_hub.md)

[All integrated circuits](README.md)
