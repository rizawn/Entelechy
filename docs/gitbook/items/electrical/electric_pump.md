# Electric pump

1.2 litres a second, 12 m high, on 230 V.

| | |
|---|---|
| Identifier | `electric_pump` |
| Era | Era III, Electrical Revolution |
| Category | Water |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Induction motor](../electrical/induction_motor.md), 2 [Bronze fitting](../materials/bronze_fitting.md), 2 [Industrial seal](../materials/industrial_seal.md), 1 [Housing casting](../materials/housing_casting.md) → 1 [Electric pump](../electrical/electric_pump.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | water at the front, back; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 250.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 80 % |

### What its panel says, and what to do

- NEEDS WATER: lead water to its side or pour a bucket in
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Forced cooler](../electrical/cooling_tower.md)

## Related

[Induction motor](../electrical/induction_motor.md), [Bronze fitting](../materials/bronze_fitting.md), [Industrial seal](../materials/industrial_seal.md), [Housing casting](../materials/housing_casting.md), [Forced cooler](../electrical/cooling_tower.md)

[All electrical](README.md)
