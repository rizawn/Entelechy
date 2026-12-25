# Concrete pump

Presses wet concrete through a hose to a pouring boom, 4 pieces a second. Only concrete: water runs through it without use.

| | |
|---|---|
| Identifier | `concrete_pump` |
| Era | Era 1.5, Steambridge |
| Category | Logistics |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 2 [Industrial piston](../materials/industrial_piston.md), 2 [Cylinder casting](../materials/cylinder_casting.md), 4 [Steel plate](../materials/steel_plate.md) → 1 [Concrete pump](../logistics/concrete_pump.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side |
| Output ports | goods, taken by hoppers and arms |
| Energy | none |
| Buffer | 80 items |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 2200.0 W |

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

[Steel machine frame](../materials/steel_frame.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Industrial piston](../materials/industrial_piston.md), [Cylinder casting](../materials/cylinder_casting.md), [Steel plate](../materials/steel_plate.md)

[All logistics](README.md)
