# Magnetic steam valve

Steam passes while its coil has 24 V. With a pressure switch it governs an engine.

| | |
|---|---|
| Identifier | `steam_solenoid_valve` |
| Era | Era III, Electrical Revolution |
| Category | Steam |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steam valve](../thermal/steam_valve.md), 2 [Solenoid](../electrical/solenoid.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Magnetic steam valve](../electrical/steam_solenoid_valve.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, back; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | 2 kJ of steam |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | A1, A2 |
| Current | direct and alternating |
| Rated voltage | 24.0 V |
| Rated power | 20.0 W |

### What its panel says, and what to do

- WAITING FOR FLUID: no steam. Connect it to a steam line
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steam valve](../thermal/steam_valve.md), [Solenoid](../electrical/solenoid.md), [Terminal block](../materials/terminal_block.md)

[All electrical](README.md)
