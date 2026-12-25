# Soldering oven

Melts the solder of a whole board at once.

| | |
|---|---|
| Identifier | `reflow_oven` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 33, Boards and chips |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Heating wire](../materials/heating_wire.md), 4 [Steel sheet](../materials/steel_sheet.md), 2 [Insulation panel](../materials/insulation_panel.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Thermistor](../components/thermistor.md) → 1 [Soldering oven](../thermal/reflow_oven.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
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

[Heating wire](../materials/heating_wire.md), [Steel sheet](../materials/steel_sheet.md), [Insulation panel](../materials/insulation_panel.md), [Switch box](../materials/electrical_enclosure.md), [Thermistor](../components/thermistor.md)

[All thermal](README.md)
