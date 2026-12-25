# Battery charger

A motor and a small dynamo in one housing: 230 V alternating in, 55 V direct out. Fills a battery bank without boiling it.

| | |
|---|---|
| Identifier | `battery_charger` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 27, Stored energy |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Induction motor](../electrical/induction_motor.md), 1 [Small dynamo](../power/small_dynamo.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Battery charger](../electrical/battery_charger.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | L, N, +, - |
| Current | alternating in, direct out |
| Rated voltage | 55.0 V |
| Takes in | 230.0 V |
| Rated power | 1000.0 W |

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

[Induction motor](../electrical/induction_motor.md), [Small dynamo](../power/small_dynamo.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
