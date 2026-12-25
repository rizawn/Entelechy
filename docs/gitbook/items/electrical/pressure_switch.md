# Pressure switch

Stands against a boiler or steam line. 11-14 closes at its pressure. [T] sets it.

| | |
|---|---|
| Identifier | `pressure_switch` |
| Era | Era III, Electrical Revolution |
| Category | Automation |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Contact set](../materials/contact_tip.md), 1 [Industrial seal](../materials/industrial_seal.md), 2 [Spring](../materials/steel_spring.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Pressure switch](../electrical/pressure_switch.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | 11, 14, 12 |
| Current | direct and alternating |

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

[Contact set](../materials/contact_tip.md), [Industrial seal](../materials/industrial_seal.md), [Spring](../materials/steel_spring.md), [Terminal block](../materials/terminal_block.md)

[All electrical](README.md)
