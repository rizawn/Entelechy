# Rotary converter

4 kW from 230 V alternating to 138 V direct: for battery racks and for trains.

| | |
|---|---|
| Identifier | `rotary_converter` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 27, Stored energy |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Induction motor](../electrical/induction_motor.md), 1 [Direct current generator](../electrical/dc_generator.md), 1 [Steel machine frame](../materials/steel_frame.md) → 1 [Rotary converter](../electrical/rotary_converter.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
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
| Rated voltage | 138.0 V |
| Takes in | 230.0 V |
| Rated power | 4000.0 W |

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

[Induction motor](../electrical/induction_motor.md), [Direct current generator](../electrical/dc_generator.md), [Steel machine frame](../materials/steel_frame.md)

[All electrical](README.md)
