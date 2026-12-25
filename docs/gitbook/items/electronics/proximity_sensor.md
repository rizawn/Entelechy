# Proximity sensor

Feels a piece on a belt or a car on a rail without touching it.

| | |
|---|---|
| Identifier | `proximity_sensor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Signal inductor](../components/signal_inductor.md), 2 [NPN transistor](../components/npn_transistor.md), 2 [Film capacitor](../components/film_capacitor.md), 1 [Copper tube](../materials/copper_tube.md) → 1 [Proximity sensor](../electronics/proximity_sensor.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Signal inductor](../components/signal_inductor.md), 2 [NPN transistor](../components/npn_transistor.md), 2 [Film capacitor](../components/film_capacitor.md), 1 [Copper tube](../materials/copper_tube.md) → 1 [Proximity sensor](../electronics/proximity_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Signal inductor](../components/signal_inductor.md), 2 [NPN transistor](../components/npn_transistor.md), 2 [Film capacitor](../components/film_capacitor.md), 1 [Copper tube](../materials/copper_tube.md) → 1 [Proximity sensor](../electronics/proximity_sensor.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, -, S |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.2 W |
| Resistance | 500.0 ohm |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

### Signal

- 1 V at S means nothing, 9 V the end of the scale, 0 V a sensor without current or with a cut cable.
- Scale: Piece, 0 to yes.
- Stands against a belt, crate or rail.
- Needs 8 V or more at + and -. A housing or a controller gives 10 V.

## Main uses

- Goes into: [Air pusher](../power/air_pusher.md), [Air gate](../power/air_gate.md), [Air pick unit](../power/air_gripper.md)

## Related

[Signal inductor](../components/signal_inductor.md), [NPN transistor](../components/npn_transistor.md), [Film capacitor](../components/film_capacitor.md), [Copper tube](../materials/copper_tube.md), [Air pusher](../power/air_pusher.md), [Air gate](../power/air_gate.md), [Air pick unit](../power/air_gripper.md)

[All electronics and computers](README.md)
