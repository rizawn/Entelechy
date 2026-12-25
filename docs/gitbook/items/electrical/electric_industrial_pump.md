# Industrial electric pump

5 litres a second, 25 m high, on 400 V.

| | |
|---|---|
| Identifier | `electric_industrial_pump` |
| Era | Era III, Electrical Revolution |
| Category | Water |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Three-phase motor](../electrical/three_phase_motor.md), 1 [Industrial pump](../fluids/industrial_pump.md), 2 [Pipe flange](../materials/pipe_flange.md) → 1 [Industrial electric pump](../electrical/electric_industrial_pump.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | water at the front, back; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 2200.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 87 % |

### What its panel says, and what to do

- NEEDS WATER: lead water to its side or pour a bucket in
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Three-phase motor](../electrical/three_phase_motor.md), [Industrial pump](../fluids/industrial_pump.md), [Pipe flange](../materials/pipe_flange.md)

[All electrical](README.md)
