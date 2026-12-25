# Ventilation fan

Blows on what stands beside it. Motors and cables there carry a fifth more before they burn.

| | |
|---|---|
| Identifier | `ventilation_fan` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Cage rotor](../materials/cage_rotor.md), 1 [Wound stator](../materials/wound_stator.md), 3 [Steel sheet](../materials/steel_sheet.md) → 1 [Ventilation fan](../electrical/ventilation_fan.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 150.0 W |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Forced cooler](../electrical/cooling_tower.md)

## Related

[Cage rotor](../materials/cage_rotor.md), [Wound stator](../materials/wound_stator.md), [Steel sheet](../materials/steel_sheet.md), [Forced cooler](../electrical/cooling_tower.md)

[All electrical](README.md)
