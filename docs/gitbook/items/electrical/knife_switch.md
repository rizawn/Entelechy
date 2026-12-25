# Two-pole switch

Copper blades that separate both wires. For a line without much current on it.

| | |
|---|---|
| Identifier | `knife_switch` |
| Era | Era III, Electrical Revolution |
| Category | Switchgear |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Copper bar](../materials/copper_bar.md), 2 [Ceramic insulator](../materials/ceramic_insulator.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Two-pole switch](../electrical/knife_switch.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | L1, N1, L2, N2 |
| Current | direct and alternating |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Traction substation](../railway/traction_substation.md)

## Related

[Copper bar](../materials/copper_bar.md), [Ceramic insulator](../materials/ceramic_insulator.md), [Terminal block](../materials/terminal_block.md), [Traction substation](../railway/traction_substation.md)

[All electrical](README.md)
