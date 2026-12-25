# Signal tower

Three lamps on a pole and a horn, each lit by a signal. To be seen across a hall.

| | |
|---|---|
| Identifier | `signal_tower` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Electronics |
| Required research | Stage 40, Logic systems |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Steel tube](../materials/steel_tube.md), 3 [Coloured lens](../materials/coloured_lens.md), 6 [Light-emitting diode](../components/led.md), 1 [Buzzer](../electrical/buzzer.md), 4 [NPN transistor](../components/npn_transistor.md) → 1 [Signal tower](../electronics/signal_tower.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Steel tube](../materials/steel_tube.md), 3 [Coloured lens](../materials/coloured_lens.md), 6 [Light-emitting diode](../components/led.md), 1 [Buzzer](../electrical/buzzer.md), 4 [NPN transistor](../components/npn_transistor.md) → 1 [Signal tower](../electronics/signal_tower.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Steel tube](../materials/steel_tube.md), 3 [Coloured lens](../materials/coloured_lens.md), 6 [Light-emitting diode](../components/led.md), 1 [Buzzer](../electrical/buzzer.md), 4 [NPN transistor](../components/npn_transistor.md) → 1 [Signal tower](../electronics/signal_tower.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, -, GREEN, YELLOW, RED, HORN |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.3 W |
| Resistance | 330.0 ohm |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steel tube](../materials/steel_tube.md), [Coloured lens](../materials/coloured_lens.md), [Light-emitting diode](../components/led.md), [Buzzer](../electrical/buzzer.md), [NPN transistor](../components/npn_transistor.md)

[All electronics and computers](README.md)
