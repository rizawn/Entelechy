# Control rack

Four boards on one backplane. Line 1 to 12 joins the same screw of every board; any screw can be led to another line or to none. The relay modules of all boards share K1 to K4 in order.

| | |
|---|---|
| Identifier | `control_rack` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Electronics |
| Required research | Stage 41, Industrial control |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 2 [Electronics enclosure](../materials/electronics_enclosure.md), 1 [Backplane](../materials/backplane.md), 1 [Electronics housing](../electronics/electronics_housing.md), 1 [Cooled voltage regulator](../materials/cooled_regulator.md) → 1 [Control rack](../electronics/control_rack.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 2 [Electronics enclosure](../materials/electronics_enclosure.md), 1 [Backplane](../materials/backplane.md), 1 [Electronics housing](../electronics/electronics_housing.md), 1 [Cooled voltage regulator](../materials/cooled_regulator.md) → 1 [Control rack](../electronics/control_rack.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 2 [Electronics enclosure](../materials/electronics_enclosure.md), 1 [Backplane](../materials/backplane.md), 1 [Electronics housing](../electronics/electronics_housing.md), 1 [Cooled voltage regulator](../materials/cooled_regulator.md) → 1 [Control rack](../electronics/control_rack.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N, +, -, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, K1, K1', K2, K2', K3, K3', K4, K4' |
| Current | direct and alternating |
| Rated voltage | 24.0 V |
| Takes in | 60.0 V |
| Rated power | 120.0 W |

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

[Electronics enclosure](../materials/electronics_enclosure.md), [Backplane](../materials/backplane.md), [Electronics housing](../electronics/electronics_housing.md), [Cooled voltage regulator](../materials/cooled_regulator.md)

[All electronics and computers](README.md)
