# Adjustable clock

A clock you turn, 0.5 to 200 Hz.

| | |
|---|---|
| Identifier | `clock_module` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Timer chip](../chips/ic_timer.md), 1 [Potentiometer 10 kilohm](../components/potentiometer.md), 1 [Film capacitor](../components/film_capacitor.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Adjustable clock](../chips/clock_module.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 1 [Timer chip](../chips/ic_timer.md), 1 [Potentiometer 10 kilohm](../components/potentiometer.md), 1 [Film capacitor](../components/film_capacitor.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Adjustable clock](../chips/clock_module.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Timer chip](../chips/ic_timer.md), 1 [Potentiometer 10 kilohm](../components/potentiometer.md), 1 [Film capacitor](../components/film_capacitor.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Adjustable clock](../chips/clock_module.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 NC, 2 GND, 3 OUT, 4 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Can be chosen | 0.5 Hz, 1.0 Hz, 2.0 Hz, 5.0 Hz, 10.0 Hz, 20.0 Hz, 50.0 Hz, 100.0 Hz, 200.0 Hz |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
OUT=BUF(osc)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Counter with a figure: An adjustable clock, a decade counter, a decoder and seven strokes. Screw 1 starts it again from 0.
- Running light: A shift register that is fed what is not yet there. Eight lamps fill and empty.

## Main uses

- Goes into: [Processor board](../materials/core_board.md)

## Related

[Timer chip](../chips/ic_timer.md), [Potentiometer 10 kilohm](../components/potentiometer.md), [Film capacitor](../components/film_capacitor.md), [Lead frame](../materials/lead_frame.md), [Processor board](../materials/core_board.md)

[All integrated circuits](README.md)
