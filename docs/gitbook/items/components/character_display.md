# Character display

Two lines of sixteen signs. Each time STB rises it takes the sign at D0 to D7; 10 begins a new line, R clears it.

| | |
|---|---|
| Identifier | `character_display` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 2 [Clear glass](../materials/electronic_glass.md), 16 [Light-emitting diode](../components/led.md), 2 [Register chip, 8 bits](../chips/ic_register_8.md), 2 [Decoder chip](../chips/ic_decoder.md), 2 [Lead frame](../materials/lead_frame.md) → 1 [Character display](../components/character_display.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 2 [Clear glass](../materials/electronic_glass.md), 16 [Light-emitting diode](../components/led.md), 2 [Register chip, 8 bits](../chips/ic_register_8.md), 2 [Decoder chip](../chips/ic_decoder.md), 2 [Lead frame](../materials/lead_frame.md) → 2 [Character display](../components/character_display.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 2 [Clear glass](../materials/electronic_glass.md), 16 [Light-emitting diode](../components/led.md), 2 [Register chip, 8 bits](../chips/ic_register_8.md), 2 [Decoder chip](../chips/ic_decoder.md), 2 [Lead frame](../materials/lead_frame.md) → 2 [Character display](../components/character_display.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 D0, 2 D1, 3 D2, 4 D3, 5 D4, 6 D5, 7 D6, 8 GND, 9 D7, 10 STB, 11 R, 12 NC, 13 NC, 14 NC, 15 NC, 16 VCC |
| Supply | 3 to 18 V between VCC and GND |

### Inside

The game runs these gates, nothing else:

```
q0=DFF(D0,STB)  q1=DFF(D1,STB)  q2=DFF(D2,STB)  q3=DFF(D3,STB)  q4=DFF(D4,STB)  q5=DFF(D5,STB)
q6=DFF(D6,STB)  q7=DFF(D7,STB)  up=ONE()  turn=TFF(up,STB,R)  wipe=BUF(R)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Operator screen](../electronics/hmi_panel.md)

## Related

[Clear glass](../materials/electronic_glass.md), [Light-emitting diode](../components/led.md), [Register chip, 8 bits](../chips/ic_register_8.md), [Decoder chip](../chips/ic_decoder.md), [Lead frame](../materials/lead_frame.md), [Operator screen](../electronics/hmi_panel.md)

[All electronic components](README.md)
