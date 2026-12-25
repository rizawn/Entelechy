# High-capacity pump

15 litres a second, 30 m high: water for a whole power station.

| | |
|---|---|
| Identifier | `high_capacity_pump` |
| Era | Era III, Electrical Revolution |
| Category | Water |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Great three-phase motor](../electrical/great_motor.md), 2 [Industrial pump](../fluids/industrial_pump.md), 1 [Turbine rotor](../materials/turbine_rotor.md), 4 [Pipe flange](../materials/pipe_flange.md) → 1 [High-capacity pump](../electrical/high_capacity_pump.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 2 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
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
| Rated power | 7500.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 90 % |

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

[Great three-phase motor](../electrical/great_motor.md), [Industrial pump](../fluids/industrial_pump.md), [Turbine rotor](../materials/turbine_rotor.md), [Pipe flange](../materials/pipe_flange.md)

[All electrical](README.md)
