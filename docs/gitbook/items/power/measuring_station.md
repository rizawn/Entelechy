# Measuring station

Feels every piece that comes from behind for two seconds. Good ones go on to the front, others to the right. Click it with a part to say which one is good.

| | |
|---|---|
| Identifier | `measuring_station` |
| Era | Era VII, Precision Engineering |
| Category | Own machines |
| Required research | Stage 61, Printed and measured |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Dense ceramic](../materials/dense_ceramic.md), 2 [Feed axis](../materials/feed_axis.md), 1 [Measuring probe](../materials/measuring_probe.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Measuring station](../power/measuring_station.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 4 [Dense ceramic](../materials/dense_ceramic.md), 2 [Feed axis](../materials/feed_axis.md), 1 [Measuring probe](../materials/measuring_probe.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Measuring station](../power/measuring_station.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 4 [Dense ceramic](../materials/dense_ceramic.md), 2 [Feed axis](../materials/feed_axis.md), 1 [Measuring probe](../materials/measuring_probe.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Measuring station](../power/measuring_station.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N, +, -, PASS, REJECT |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 500.0 W |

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

[Dense ceramic](../materials/dense_ceramic.md), [Feed axis](../materials/feed_axis.md), [Measuring probe](../materials/measuring_probe.md), [Processor board](../materials/core_board.md), [Switch box](../materials/electrical_enclosure.md)

[All power](README.md)
