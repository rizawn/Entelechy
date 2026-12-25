# Resin reactor

A closed kettle with a stirrer. Resin for boards, for coats and for what goes around a chip.

| | |
|---|---|
| Identifier | `resin_reactor` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 36, Materials engineering |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Steel plate](../materials/steel_plate.md), 4 [Heating wire](../materials/heating_wire.md), 2 [Valve body](../materials/valve_body.md), 1 [Induction motor](../electrical/induction_motor.md), 3 [Copper tube](../materials/copper_tube.md), 1 [Thermistor](../components/thermistor.md) → 1 [Resin reactor](../thermal/resin_reactor.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | water at the right, left; cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: none. Up to 1200 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms; 60 litres of water |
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

- 1 [Coal tar](../materials/coal_tar.md), 1 [Insulating varnish](../materials/varnish.md) → 3 [Resin feedstock](../materials/resin_precursor.md) (2 litres of water a run, 30 kJ of fire, 2.4 runs a minute in a hot fire)
- 2 [Resin feedstock](../materials/resin_precursor.md) → 3 [Industrial resin](../materials/industrial_resin.md) (2 litres of water a run, 30 kJ of fire, 2.4 runs a minute in a hot fire)
- 2 [Industrial resin](../materials/industrial_resin.md), 1 [Ceramic powder](../materials/ceramic_powder.md) → 6 [Encapsulating resin](../materials/encapsulation_resin.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Industrial resin](../materials/industrial_resin.md), 1 [Quartz powder](../materials/quartz_powder.md) → 4 [Board resin](../materials/substrate_resin.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 1 [Resin feedstock](../materials/resin_precursor.md), 1 [Ash](../materials/ash.md) → 6 [Cleaning fluid](../materials/cleaning_fluid.md) (4 litres of water a run, 15 kJ of fire, 4.8 runs a minute in a hot fire)
- 1 [Industrial resin](../materials/industrial_resin.md), 1 [Cleaning fluid](../materials/cleaning_fluid.md) → 6 [Protective coating](../materials/protective_coating.md) (15 kJ of fire, 4.8 runs a minute in a hot fire)
- 1 [Industrial resin](../materials/industrial_resin.md), 1 [Copper grit](../materials/copper_grit.md) → 12 [Green coat](../materials/solder_mask.md) (15 kJ of fire, 4.8 runs a minute in a hot fire)
- 1 [Industrial resin](../materials/industrial_resin.md), 1 [Charcoal](../materials/charcoal.md) → 12 [Track ink](../materials/etch_resist.md) (15 kJ of fire, 4.8 runs a minute in a hot fire)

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

[Steel plate](../materials/steel_plate.md), [Heating wire](../materials/heating_wire.md), [Valve body](../materials/valve_body.md), [Induction motor](../electrical/induction_motor.md), [Copper tube](../materials/copper_tube.md), [Thermistor](../components/thermistor.md)

[All thermal](README.md)
