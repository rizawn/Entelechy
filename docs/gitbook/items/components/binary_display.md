# Two-figure display

Eight bits in, two figures from 00 to FF out. A line that floats shows as a dash.

| | |
|---|---|
| Identifier | `binary_display` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 2 [Seven-segment display](../components/seven_segment.md), 2 [Display decoder chip](../chips/ic_display_decoder.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Two-figure display](../components/binary_display.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 2 [Seven-segment display](../components/seven_segment.md), 2 [Display decoder chip](../chips/ic_display_decoder.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Two-figure display](../components/binary_display.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 2 [Seven-segment display](../components/seven_segment.md), 2 [Display decoder chip](../chips/ic_display_decoder.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Two-figure display](../components/binary_display.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 D0, 2 D1, 3 D2, 4 D3, 5 GND, 6 D4, 7 D5, 8 D6, 9 D7, 10 VCC |
| Supply | 3 to 18 V between VCC and GND |

### Inside

The game runs these gates, nothing else:

```
a=BUF(D0)  b=BUF(D1)  c=BUF(D2)  d=BUF(D3)  e=BUF(D4)  f=BUF(D5)  g=BUF(D6)  h=BUF(D7)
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

[Seven-segment display](../components/seven_segment.md), [Display decoder chip](../chips/ic_display_decoder.md), [Lead frame](../materials/lead_frame.md)

[All electronic components](README.md)
