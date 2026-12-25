# Forced cooler

A radiator with a pump and a fan. Against a condenser it takes away 24 kW, four times a plain radiator.

| | |
|---|---|
| Identifier | `cooling_tower` |
| Era | Era III, Electrical Revolution |
| Category | Steam |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Ventilation fan](../electrical/ventilation_fan.md), 1 [Electric pump](../electrical/electric_pump.md), 2 [Radiator](../thermal/radiator.md) → 1 [Forced cooler](../electrical/cooling_tower.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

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

[Ventilation fan](../electrical/ventilation_fan.md), [Electric pump](../electrical/electric_pump.md), [Radiator](../thermal/radiator.md)

[All electrical](README.md)
