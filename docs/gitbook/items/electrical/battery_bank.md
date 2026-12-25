# Battery bank

Sealed cells for 48 V, 1500 kJ. Gives when the line sags and takes when there is more than 51 V. Returns 85 % of what it took.

| | |
|---|---|
| Identifier | `battery_bank` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 27, Stored energy |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Sealed cell](../electrical/battery_cell.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Copper bar](../materials/copper_bar.md) → 1 [Battery bank](../electrical/battery_bank.md) (needs a [Crimping tool](../tools/crimping_tool.md) in the bag)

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
| Posts | +, - |
| Current | direct |
| Rated voltage | 48.0 V |
| Carries for good | 40.0 A |
| Stores | 1500.0 kJ |
| Resistance | 0.05 ohm |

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

[Sealed cell](../electrical/battery_cell.md), [Steel sheet](../materials/steel_sheet.md), [Copper bar](../materials/copper_bar.md)

[All electrical](README.md)
