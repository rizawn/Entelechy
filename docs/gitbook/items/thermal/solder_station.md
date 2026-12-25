# Solder works

Cleans tin, alloys it and makes wire and paste of it, without lead.

| | |
|---|---|
| Identifier | `solder_station` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 36, Materials engineering |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Steel sheet](../materials/steel_sheet.md), 3 [Heating wire](../materials/heating_wire.md), 1 [Crucible](../tools/crucible.md), 1 [Thermistor](../components/thermistor.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Solder works](../thermal/solder_station.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: none. Up to 1200 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 1500.0 W |

### Recipes

- 2 [Tin ingot](../materials/tin_ingot.md), 1 [Charcoal](../materials/charcoal.md) → 2 [Refined tin](../materials/refined_tin.md), 1 [Slag](../materials/slag.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Refined tin](../materials/refined_tin.md), 1 [Copper grit](../materials/copper_grit.md) → 3 [Solder alloy](../materials/solder_alloy.md) (15 kJ of fire, 4.8 runs a minute in a hot fire)
- 1 [Solder alloy](../materials/solder_alloy.md), 1 [Flux](../materials/flux.md) → 16 [Solder wire](../materials/solder_wire.md) (10 kJ of fire, 7.2 runs a minute in a hot fire)
- 1 [Solder alloy](../materials/solder_alloy.md), 1 [Flux](../materials/flux.md), 1 [Cleaning fluid](../materials/cleaning_fluid.md) → 18 [Solder paste](../materials/solder_paste.md) (10 kJ of fire, 7.2 runs a minute in a hot fire)
- 1 [Resin feedstock](../materials/resin_precursor.md) → 8 [Flux](../materials/flux.md) (8 kJ of fire, 9.0 runs a minute in a hot fire)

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

[Steel sheet](../materials/steel_sheet.md), [Heating wire](../materials/heating_wire.md), [Crucible](../tools/crucible.md), [Thermistor](../components/thermistor.md), [Switch box](../materials/electrical_enclosure.md)

[All thermal](README.md)
