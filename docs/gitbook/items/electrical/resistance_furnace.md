# Resistance furnace

Glowing wire instead of fire: no coal, no ash. Takes 4 kW of 400 V while it works.

| | |
|---|---|
| Identifier | `resistance_furnace` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Furnace lining](../materials/furnace_lining.md), 8 [Heating wire](../materials/heating_wire.md), 4 [Steel sheet](../materials/steel_sheet.md), 2 [Insulation panel](../materials/insulation_panel.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Resistance furnace](../electrical/resistance_furnace.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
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
| Rated power | 4200.0 W |

### Recipes

- 2 [Copper ore](../resources/copper_ore.md) → 1 [Refined copper](../materials/refined_copper.md), 1 [Slag](../materials/slag.md) (50 kJ of fire, 2.9 runs a minute in a hot fire)
- 2 [Iron ore](../resources/iron_ore.md) → 1 [Refined iron](../materials/refined_iron.md), 1 [Slag](../materials/slag.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)
- 10 [Copper offcut](../materials/wire_offcut.md) → 1 [Refined copper](../materials/refined_copper.md) (30 kJ of fire, 4.8 runs a minute in a hot fire)
- 2 [Tin ore](../resources/tin_ore.md) → 1 [Tin ingot](../materials/tin_ingot.md), 1 [Slag](../materials/slag.md) (40 kJ of fire, 3.6 runs a minute in a hot fire)
- 3 [Refined copper](../materials/refined_copper.md), 1 [Tin ingot](../materials/tin_ingot.md) → 4 [Bronze ingot](../materials/bronze_ingot.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)
- 3 [Silica sand](../resources/silica_sand.md), 1 [Ash](../materials/ash.md), 1 [Crushed limestone](../materials/crushed_limestone.md) → 3 [Glass pane](../materials/glass_pane.md) (70 kJ of fire, 2.1 runs a minute in a hot fire)
- 2 [Quartz powder](../materials/quartz_powder.md), 1 [Ash](../materials/ash.md) → 2 [Clear glass](../materials/electronic_glass.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)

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

[Furnace lining](../materials/furnace_lining.md), [Heating wire](../materials/heating_wire.md), [Steel sheet](../materials/steel_sheet.md), [Insulation panel](../materials/insulation_panel.md), [Terminal block](../materials/terminal_block.md)

[All electrical](README.md)
