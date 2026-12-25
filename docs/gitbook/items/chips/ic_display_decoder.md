# Display decoder chip

Four bits to the seven strokes of a figure, 0 to F.

| | |
|---|---|
| Identifier | `ic_display_decoder` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 24 [NPN transistor](../components/npn_transistor.md), 12 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Display decoder chip](../chips/ic_display_decoder.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 2 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Display decoder chip](../chips/ic_display_decoder.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 A, 2 B, 3 C, 4 D, 5 E, 6 a, 7 GND, 8 b, 9 c, 10 d, 11 e, 12 f, 13 g, 14 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

Inside: 34 gates.

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Counter with a figure: An adjustable clock, a decade counter, a decoder and seven strokes. Screw 1 starts it again from 0.
- Warmth in sixteen steps: A thermistor and a resistor share the supply, a converter makes a number of it, a figure shows it. The number falls when it gets warm.

## Main uses

- Goes into: [Two-figure display](../components/binary_display.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Two-figure display](../components/binary_display.md)

[All integrated circuits](README.md)
