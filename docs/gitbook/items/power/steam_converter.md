# Steam-electric converter

Engine and dynamo on one bed. 320 W at best, from the same steam the two would take.

| | |
|---|---|
| Identifier | `steam_converter` |
| Era | Era 1.5, Steambridge |
| Category | Electric |
| Required research | Stage 12, Phase E: Pilot current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Small steam engine](../power/steam_engine.md), 1 [Small dynamo](../power/small_dynamo.md), 1 [Coupling](../materials/coupling.md), 1 [Steam valve](../thermal/steam_valve.md) → 1 [Steam-electric converter](../power/steam_converter.md)

## Machine

| | |
|---|---|
| Dimensions | 3 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, right, left, back; cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | 16 kJ of steam |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | direct and alternating |
| Rated voltage | 48.0 V |
| Rated power | 320.0 W |

### What its panel says, and what to do

- NO STEAM: connect it to a steam line
- NO CURRENT
- LIVE
- OVERLOAD: the voltage drops for everyone
- TWO SOURCES: only one dynamo may feed a group of cables

## Main uses

- Placed in the world.

## Related

[Small steam engine](../power/steam_engine.md), [Small dynamo](../power/small_dynamo.md), [Coupling](../materials/coupling.md), [Steam valve](../thermal/steam_valve.md)

[All power](README.md)
