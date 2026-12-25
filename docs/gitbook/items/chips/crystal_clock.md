# Crystal clock

A clock that a quartz keeps to a thousandth.

| | |
|---|---|
| Identifier | `crystal_clock` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Washed quartz](../materials/washed_quartz.md), 2 [NPN transistor](../components/npn_transistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Crystal clock](../chips/crystal_clock.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Electronics assembler: 1 [Washed quartz](../materials/washed_quartz.md), 2 [NPN transistor](../components/npn_transistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Steel sheet](../materials/steel_sheet.md) → 2 [Crystal clock](../chips/crystal_clock.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Washed quartz](../materials/washed_quartz.md), 2 [NPN transistor](../components/npn_transistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Steel sheet](../materials/steel_sheet.md) → 2 [Crystal clock](../chips/crystal_clock.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 NC, 2 GND, 3 OUT, 4 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Can be chosen | 100.0 Hz, 200.0 Hz, 500.0 Hz, 1000.0 Hz |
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

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Serial interface](../components/serial_interface.md), [Frequency counter](../electronics/frequency_counter.md), [Logic analyzer](../electronics/logic_analyzer.md), [Motherboard](../electronics/motherboard.md)

## Related

[Washed quartz](../materials/washed_quartz.md), [NPN transistor](../components/npn_transistor.md), [Lead frame](../materials/lead_frame.md), [Steel sheet](../materials/steel_sheet.md), [Serial interface](../components/serial_interface.md), [Frequency counter](../electronics/frequency_counter.md), [Logic analyzer](../electronics/logic_analyzer.md), [Motherboard](../electronics/motherboard.md)

[All integrated circuits](README.md)
