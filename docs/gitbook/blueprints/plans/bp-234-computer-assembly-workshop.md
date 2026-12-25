# BP-234 Computer assembly workshop

Motherboards on one side, power supplies on the other, whole computers in the middle, and one beside them that shows what they can do.

| | |
|---|---|
| Identifier | `BP-234` |
| Kind | Whole works: Whole works |
| Required research | Stage 39, Board engineering |
| Works with | [Electronics assembler](../../items/manufacturing/electronics_assembler.md), [Component feeder](../../items/logistics/component_feeder.md), [Computer](../../items/electronics/computer.md), [Processor E8](../../items/electronics/processor_chip.md) |

## What it is good for

- Computers for control rooms and desks

## Limits

Chips are not put in here: a computer leaves with empty sockets. The one on the test stand has its own and adds two numbers when the current comes on.

## Building it

9 by 5 cells, 14 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Component feeder](../../items/logistics/component_feeder.md) | 3 |
| [Electronics assembler](../../items/manufacturing/electronics_assembler.md) | 3 |
| [Feeder hopper](../../items/logistics/hopper.md) | 2 |
| [Storage crate](../../items/logistics/crate.md) | 1 |
| [Gravity chute](../../items/logistics/chute.md) | 2 |
| [Computer](../../items/electronics/computer.md) | 1 |
| [Processor E8](../../items/electronics/processor_chip.md) | 1 |
| [Program memory chip](../../items/electronics/rom_chip.md) | 1 |
| [Data memory chip](../../items/electronics/ram_chip.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Three-core cable](../../items/materials/three_core_cable.md) | 14 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 2 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 2 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put component_feeder BOARD_PARTS 0 0
put electronics_assembler BOARDS 0 1 east recipe=assemble_motherboard
put hopper - 2 1 east
put electronics_assembler FINAL 3 1 east recipe=assemble_computer
put component_feeder CASES 4 0
put crate COMPUTERS 5 1
put component_feeder SUPPLY_PARTS 0 4
put electronics_assembler SUPPLIES 0 3 east recipe=assemble_computer_supply
put hopper - 2 3 east
put chute - 3 3 north
put chute - 3 2 north
put computer PC 7 1
fit PC processor_chip rom_chip ram_chip
program PC add
put busbar BUS 5 3
put lighting_transformer SMALL 7 3
cable three_core_cable BUS BOARDS
cable three_core_cable BUS FINAL
cable three_core_cable BUS SUPPLIES
cable reinforced_cable BUS "L1-L2" SMALL "400 V"
cable insulated_cable SMALL "230 V" PC
trial
site POWER BP-224 0 5
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Two computers out of parts**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 PC.screen?027+015=042 BOARD_PARTS=copper_clad_board*8+ic_socket*14+ic_decoder*4+ic_bus*4+crystal_clock*2+ceramic_capacitor*24 SUPPLY_PARTS=bench_transformer*2+power_diode*8+voltage_regulator*4+reservoir_capacitor*4+steel_sheet*4 CASES=computer_case*2+keyboard*2+screen_tube*2 wait=250 COMPUTERS?computer*2 BOARD_PARTS?0 SUPPLY_PARTS?0 CASES?0`
- **No screens, no computers**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 BOARD_PARTS=copper_clad_board*4+ic_socket*7+ic_decoder*2+ic_bus*2+crystal_clock*1+ceramic_capacitor*12 SUPPLY_PARTS=bench_transformer*1+power_diode*4+voltage_regulator*2+reservoir_capacitor*2+steel_sheet*2 CASES=computer_case*1+keyboard*1 wait=200 COMPUTERS?0 CASES=screen_tube*1 wait=60 COMPUTERS?computer*1`

[All plans](README.md)
