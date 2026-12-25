# Electric melting furnace

Melts washed iron, copper, tin and bronze without a gram of coke. 12 kW: only for a real power station.

| | |
|---|---|
| Identifier | `electric_arc_furnace` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Industrial furnace](../thermal/industrial_furnace.md), 16 [Heating wire](../materials/heating_wire.md), 4 [Copper bar](../materials/copper_bar.md), 4 [Porcelain insulator](../materials/porcelain.md) → 1 [Electric melting furnace](../electrical/electric_arc_furnace.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | current, see below |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 12500.0 W |

### Recipes

- 4 [Iron concentrate](../materials/iron_concentrate.md) → 4 [Refined iron](../materials/refined_iron.md), 1 [Slag](../materials/slag.md) (180 kJ of fire, 3.2 runs a minute in a hot fire)
- 4 [Copper concentrate](../materials/copper_concentrate.md) → 4 [Refined copper](../materials/refined_copper.md), 1 [Slag](../materials/slag.md) (150 kJ of fire, 3.8 runs a minute in a hot fire)
- 6 [Tin ore](../resources/tin_ore.md) → 4 [Tin ingot](../materials/tin_ingot.md), 2 [Slag](../materials/slag.md) (120 kJ of fire, 4.8 runs a minute in a hot fire)
- 6 [Refined copper](../materials/refined_copper.md), 2 [Tin ingot](../materials/tin_ingot.md) → 8 [Bronze ingot](../materials/bronze_ingot.md) (140 kJ of fire, 4.1 runs a minute in a hot fire)
- 8 [Slag](../materials/slag.md), 1 [Coke](../materials/coke.md) → 1 [Lead ingot](../materials/lead_ingot.md), 6 [Gravel](../materials/gravel.md) (120 kJ of fire, 4.8 runs a minute in a hot fire)

### What its panel says, and what to do

- NO FUEL
- HEATING UP
- DAMPER CLOSED
- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Industrial furnace](../thermal/industrial_furnace.md), [Heating wire](../materials/heating_wire.md), [Copper bar](../materials/copper_bar.md), [Porcelain insulator](../materials/porcelain.md)

[All electrical](README.md)
