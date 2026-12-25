# Battery rack

Sealed cells for 120 V, 6000 kJ. Carries a workshop through the time a boiler needs.

| | |
|---|---|
| Identifier | `battery_rack` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 27, Stored energy |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 10 [Sealed cell](../electrical/battery_cell.md), 1 [Steel machine frame](../materials/steel_frame.md), 2 [Copper bar](../materials/copper_bar.md) → 1 [Battery rack](../electrical/battery_rack.md) (needs a [Crimping tool](../tools/crimping_tool.md) in the bag)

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
| Posts | +, - |
| Current | direct |
| Rated voltage | 120.0 V |
| Carries for good | 60.0 A |
| Stores | 6000.0 kJ |
| Resistance | 0.06 ohm |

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

[Sealed cell](../electrical/battery_cell.md), [Steel machine frame](../materials/steel_frame.md), [Copper bar](../materials/copper_bar.md)

[All electrical](README.md)
