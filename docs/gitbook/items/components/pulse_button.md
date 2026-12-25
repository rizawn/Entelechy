# Pulse button

The clock for your finger: OUT rises once for each press, without the chatter of a bare contact.

| | |
|---|---|
| Identifier | `pulse_button` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Push button, closing](../electrical/push_button_no.md), 2 [NPN transistor](../components/npn_transistor.md), 2 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Pulse button](../components/pulse_button.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 1 [Push button, closing](../electrical/push_button_no.md), 2 [NPN transistor](../components/npn_transistor.md), 2 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Pulse button](../components/pulse_button.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Push button, closing](../electrical/push_button_no.md), 2 [NPN transistor](../components/npn_transistor.md), 2 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Pulse button](../components/pulse_button.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 GND, 2 NC, 3 OUT, 4 VCC |
| Supply | 3 to 18 V between VCC and GND |

### Inside

The game runs these gates, nothing else:

```
never=ZERO()  OUT=LATCH(never,never)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Used by hand, as described above.

## Related

[Push button, closing](../electrical/push_button_no.md), [NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Lead frame](../materials/lead_frame.md)

[All electronic components](README.md)
