# Curing chamber

Even warmth for hours. Resin and polymer come out of it hard and in shape.

| | |
|---|---|
| Identifier | `curing_chamber` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 36, Materials engineering |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 5 [Heating wire](../materials/heating_wire.md), 6 [Steel sheet](../materials/steel_sheet.md), 2 [Insulation panel](../materials/insulation_panel.md), 1 [Thermistor](../components/thermistor.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Curing chamber](../thermal/curing_chamber.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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
| Rated power | 2100.0 W |

### Recipes

- 2 [Polymer pellets](../materials/polymer_pellets.md), 1 [Glass fibre](../materials/glass_fibre.md), 1 [Industrial resin](../materials/industrial_resin.md) → 3 [Heat-proof polymer](../materials/heat_polymer.md) (30 kJ of fire, 2.4 runs a minute in a hot fire)
- 2 [Rigid polymer](../materials/rigid_polymer.md) → 2 [Polymer casing](../materials/polymer_casing.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 1 [Industrial resin](../materials/industrial_resin.md), 1 [Limestone powder](../materials/limestone_powder.md) → 4 [Cured resin](../materials/cured_resin.md) (25 kJ of fire, 2.9 runs a minute in a hot fire)
- 1 [Encapsulating resin](../materials/encapsulation_resin.md), 1 [Lead frame](../materials/lead_frame.md) → 3 [Chip package](../materials/ic_package.md) (15 kJ of fire, 4.8 runs a minute in a hot fire)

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

[Heating wire](../materials/heating_wire.md), [Steel sheet](../materials/steel_sheet.md), [Insulation panel](../materials/insulation_panel.md), [Thermistor](../components/thermistor.md), [Switch box](../materials/electrical_enclosure.md)

[All thermal](README.md)
