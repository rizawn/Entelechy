# Process chamber

A closed glowing tube. Lets a trace of donor or acceptor material creep into a wafer: that makes its junctions.

| | |
|---|---|
| Identifier | `process_chamber` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Heating wire](../materials/heating_wire.md), 3 [Glass pane](../materials/glass_pane.md), 4 [Steel sheet](../materials/steel_sheet.md), 2 [Valve body](../materials/valve_body.md), 1 [Switch box](../materials/electrical_enclosure.md), 2 [Copper tube](../materials/copper_tube.md) → 1 [Process chamber](../thermal/process_chamber.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | water at the right, left; cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: none. Up to 1200 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms; 40 litres of water |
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

- 2 [Polished wafer](../materials/polished_wafer.md), 1 [Donor material](../materials/donor_material.md), 1 [Acceptor material](../materials/acceptor_material.md) → 2 [Junction wafer](../materials/junction_wafer.md) (2 litres of water a run, 40 kJ of fire, 1.8 runs a minute in a hot fire)
- 2 [Polished wafer](../materials/polished_wafer.md), 2 [Donor material](../materials/donor_material.md), 1 [Acceptor material](../materials/acceptor_material.md) → 2 [Transistor wafer](../materials/transistor_wafer.md) (3 litres of water a run, 60 kJ of fire, 1.2 runs a minute in a hot fire)
- 2 [Patterned wafer, logic](../materials/patterned_logic_wafer.md), 1 [Donor material](../materials/donor_material.md), 1 [Acceptor material](../materials/acceptor_material.md) → 2 [Logic wafer](../materials/logic_wafer.md) (3 litres of water a run, 60 kJ of fire, 1.2 runs a minute in a hot fire)
- 2 [Patterned wafer, memory](../materials/patterned_memory_wafer.md), 1 [Donor material](../materials/donor_material.md), 1 [Acceptor material](../materials/acceptor_material.md), 1 [Copper foil](../materials/copper_foil.md) → 2 [Memory wafer](../materials/memory_wafer.md) (4 litres of water a run, 80 kJ of fire, 0.9 runs a minute in a hot fire)
- 2 [Patterned wafer, processor](../materials/patterned_processor_wafer.md), 2 [Donor material](../materials/donor_material.md), 2 [Acceptor material](../materials/acceptor_material.md), 1 [Copper foil](../materials/copper_foil.md) → 2 [Processor wafer](../materials/processor_wafer.md) (6 litres of water a run, 100 kJ of fire, 0.7 runs a minute in a hot fire)

### What its panel says, and what to do

- NO FUEL
- HEATING UP
- DAMPER CLOSED
- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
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

[Heating wire](../materials/heating_wire.md), [Glass pane](../materials/glass_pane.md), [Steel sheet](../materials/steel_sheet.md), [Valve body](../materials/valve_body.md), [Switch box](../materials/electrical_enclosure.md), [Copper tube](../materials/copper_tube.md)

[All thermal](README.md)
