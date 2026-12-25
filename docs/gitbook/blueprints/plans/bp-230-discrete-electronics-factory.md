# BP-230 Discrete electronics factory

Two lines side by side: rectifier diodes on the one, NPN transistors on the other, both from polished wafers.

| | |
|---|---|
| Identifier | `BP-230` |
| Kind | Whole works: Whole works |
| Required research | Stage 39, Board engineering |
| Works with | [Process chamber](../../items/thermal/process_chamber.md), [Die saw](../../items/manufacturing/die_saw.md), [Packaging press](../../items/manufacturing/packaging_press.md), [Component feeder](../../items/logistics/component_feeder.md) |

## What it is good for

- Parts for power supplies and switches
- Set the presses to another diode or transistor

## Limits

Fill the drawers with doping material, leads, frames, wire and resin. Each line has its own transformer.

## Building it

11 by 5 cells, 70 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Foundation](../../items/construction/foundation.md) | 45 |
| [Storage crate](../../items/logistics/crate.md) | 4 |
| [Feeder hopper](../../items/logistics/hopper.md) | 6 |
| [Process chamber](../../items/thermal/process_chamber.md) | 2 |
| [Component feeder](../../items/logistics/component_feeder.md) | 4 |
| [Die saw](../../items/manufacturing/die_saw.md) | 2 |
| [Packaging press](../../items/manufacturing/packaging_press.md) | 2 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 4 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 2 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 30 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill foundation 0 0 8 4
put crate WAFERS1 0 1
put hopper - 1 1 east
put process_chamber CHAMBER1 2 1 east recipe=junction_wafer
put component_feeder DOPE1 2 0
put hopper - 3 1 east
put die_saw SAW1 4 1 east recipe=junction_die
put hopper - 5 1 east
put packaging_press PRESS1 6 1 east recipe=press_rectifier_diode
put component_feeder PARTS1 6 0
put crate DIODES 7 1
put crate WAFERS2 0 3
put hopper - 1 3 east
put process_chamber CHAMBER2 2 3 east recipe=transistor_wafer
put component_feeder DOPE2 2 4
put hopper - 3 3 east
put die_saw SAW2 4 3 east recipe=transistor_die
put hopper - 5 3 east
put packaging_press PRESS2 6 3 east recipe=press_npn_transistor
put component_feeder PARTS2 6 4
put crate TRANSISTORS 7 3
put water_tank TANK 2 2
put fill_funnel FUNNEL 1 2
put busbar BUS 10 2
put lighting_transformer T1 9 1
put lighting_transformer T2 9 3
cable reinforced_cable BUS "L1-L2" T1 "400 V"
cable reinforced_cable BUS "L2-L3" T2 "400 V"
cable insulated_cable T1 "230 V" CHAMBER1
cable insulated_cable T1 "230 V" SAW1
cable insulated_cable T1 "230 V" PRESS1
cable insulated_cable T2 "230 V" CHAMBER2
cable insulated_cable T2 "230 V" SAW2
cable insulated_cable T2 "230 V" PRESS2
trial
site POWER BP-224 0 8 units=2
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Diodes and transistors**
  `POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*20 POWER:BOILER2.water=120 TANK.water=200 WAFERS1=polished_wafer*2 WAFERS2=polished_wafer*2 DOPE1=donor_material*1+acceptor_material*1 DOPE2=donor_material*2+acceptor_material*1 PARTS1=component_lead*16+moulding_resin*4 PARTS2=lead_frame*3+bonding_wire*3+moulding_resin*3 wait=500 DIODES?rectifier_diode*24 TRANSISTORS?npn_transistor*18`
- **The current goes in the middle**
  `POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*20 POWER:BOILER2.water=120 TANK.water=200 WAFERS1=polished_wafer*2 WAFERS2=polished_wafer*2 DOPE1=donor_material*1+acceptor_material*1 DOPE2=donor_material*2+acceptor_material*1 PARTS1=component_lead*16+moulding_resin*4 PARTS2=lead_frame*3+bonding_wire*3+moulding_resin*3 wait=300 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=350 DIODES?rectifier_diode*24 TRANSISTORS?npn_transistor*18`

[All plans](README.md)
