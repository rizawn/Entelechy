# Materials | 0.7.0

Source: the recipe tables of the game, read by `test_era5_rules :: test_nothing_of_this_era_is_an_orphan`, which writes `user://book/materials.json`. The page on how they work is `docs/engineering/ADVANCED_MATERIALS_SYSTEM.md`.

**71 things belong to this era. Every one can be made, and every one goes into something, is placed, or sits on a board.** 42 of them are materials, listed here. The others are machines, devices and components: `V070_FULL_ITEM_AUDIT.md`.

All of it is play: closed machines, made-up steps, no amounts or temperatures that could be used outside the game.

## Polymer

| Material | Made at | Out of | Stage | Goes into |
|---|---|---|---|---|
| Polymer feedstock | Polymer processor | 1 coal tar, 1 charcoal | 36 | 1 recipe |
| Polymer pellets | Polymer processor | 2 polymer precursor | 36 | 4 recipes |
| Flexible polymer | Polymer processor | 2 polymer pellets, 1 rubber gel | 36 | 1 recipe |
| Rigid polymer | Polymer processor | 2 polymer pellets, 1 limestone powder | 36 | 4 recipes |
| Insulating polymer | Polymer processor | 2 polymer pellets, 1 ceramic powder | 36 | 2 recipes |
| Heat-proof polymer | Curing chamber | 2 polymer pellets, 1 glass fibre, 1 industrial resin | 36 | 2 recipes |
| Polymer sheet | Foil mill | 1 rigid polymer | 36 | 2 recipes |
| Polymer casing | Curing chamber | 2 rigid polymer | 36 | 7 recipes |

## Rubber and insulation

| Material | Made at | Out of | Stage | Goes into |
|---|---|---|---|---|
| Refined rubber | Polymer processor | 2 rubber gel, 1 ash | 36 | 3 recipes |
| Electrical rubber | Polymer processor | 2 refined rubber, 1 insulation polymer | 36 | 1 recipe |
| Reinforced insulation | Composite press | 1 electrical rubber, 1 glass cloth | 36 | 1 recipe |
| Cable jacket | Polymer processor | 1 flexible polymer | 36 | 8 recipes |
| Heat-proof cable jacket | Polymer processor | 1 heat polymer, 1 reinforced insulation | 36 | 1 recipe |
| Insulating sleeve | Electronics workbench | 1 cable jacket | 36 | 2 recipes |
| Insulating film | Foil mill | 1 insulation polymer | 36 | 5 recipes |
| Sealing gasket | Industrial press | 1 refined rubber | 36 | 2 recipes |

## Resin and coats

| Material | Made at | Out of | Stage | Goes into |
|---|---|---|---|---|
| Resin feedstock | Resin reactor | 1 coal tar, 1 varnish | 36 | 3 recipes |
| Industrial resin | Resin reactor | 2 resin precursor | 36 | 8 recipes |
| Board resin | Resin reactor | 2 industrial resin, 1 quartz powder | 36 | 2 recipes |
| Encapsulating resin | Resin reactor | 2 industrial resin, 1 ceramic powder | 36 | 5 recipes |
| Cured resin | Curing chamber | 1 industrial resin, 1 limestone powder | 36 | 4 recipes |
| Protective coating | Resin reactor | 1 industrial resin, 1 cleaning fluid | 36 | reinforced boards, heat-proof boards, metal core boards |
| Cleaning fluid | Resin reactor | 1 resin precursor, 1 ash | 36 | 2 recipes |

## Glass and ceramic

| Material | Made at | Out of | Stage | Goes into |
|---|---|---|---|---|
| Glass cloth | Fibre loom | 2 glass fibre | 36 | 4 recipes |
| Ceramic powder | Ball mill | 2 clay, 1 quartz powder | 36 | 4 recipes |
| Dense ceramic | Industrial kiln | 2 ceramic powder | 36 | 2 recipes |

## Boards

| Material | Made at | Out of | Stage | Goes into |
|---|---|---|---|---|
| Resin paper board | Composite press | 2 insulating paper, 1 industrial resin | 36 | 1 recipe |
| Reinforced board | Composite press | 3 glass cloth, 2 substrate resin | 36 | 1 recipe |
| Heat-proof board | Composite press | 1 glass cloth, 1 heat polymer, 1 dense ceramic | 36 | 1 recipe |
| Metal core board | Composite press | 2 heat plate, 1 insulating film, 1 thermal pad | 36 | 1 recipe |
| Copper-clad paper board | Composite press | 2 paper board, 1 fine copper foil | 36 | resin paper boards |
| Copper-clad reinforced board | Composite press | 1 reinforced substrate, 2 fine copper foil | 36 | 2 recipes, reinforced boards |
| Copper-clad heat-proof board | Composite press | 1 heat substrate, 2 fine copper foil | 36 | heat-proof boards |
| Copper-clad metal core board | Composite press | 1 metal substrate, 1 fine copper foil | 36 | metal core boards |

## Copper and solder

| Material | Made at | Out of | Stage | Goes into |
|---|---|---|---|---|
| Fine copper foil | Foil mill | 1 copper strip | 36 | 5 recipes |
| Refined tin | Solder works | 2 tin ingot, 1 charcoal | 36 | 4 recipes |
| Solder alloy | Solder works | 2 refined tin, 1 copper grit | 36 | 2 recipes |

## Heat and housing

| Material | Made at | Out of | Stage | Goes into |
|---|---|---|---|---|
| Thermal pad | Composite press | 1 refined rubber, 1 ceramic powder | 36 | 9 recipes |
| Heat sink blank | Industrial press | 1 copper bar | 36 | 2 recipes |
| Heat sink | Milling machine | 1 heat sink blank | 36 | 8 recipes |
| Sealed casing | Electronics workbench | 1 polymer casing, 1 sealing gasket | 38 | 9 recipes |
| Electronics enclosure | Electronics workbench | 2 sealed casing, 1 heat sink, 1 thermal pad | 39 | 2 recipes |

## Machines

| Asked for (033) | In the game |
|---|---|
| Polymer processor | polymer processor |
| Resin processing unit | resin reactor |
| Glass fibre processor | fibre loom |
| Composite laminator | composite press |
| Precision rolling, foil machine | foil mill, one machine for both |
| Solder processing | solder works |
| Curing chamber | curing chamber |
| Coating machine | a step of the board finisher; the coat comes from the resin reactor |
| Inspection station | the board tester of Era IV, and a step inside the industrial electronics assembler |

Two of the ten are not machines of their own: they would have had nothing to do that these do not already do.

## What was tested

- Every recipe runs in its machine and gives what it says: `test_items`, `test_audit`.
- No way round the recipes ends with more than it began with: `test_items :: test_no_way_round_the_recipes_makes_goods`.
- The kinds of board differ in what burns: the same two resistors both burn on fibreglass and resin paper, one lasts on a heat-proof board, both last on a metal core. `test_era5_rules :: test_what_a_board_is_made_of_decides_what_burns`.

## Open

- A factory that makes these materials by itself, out of what the player gathered, belongs to the survival play. It is not through yet: `V070_SURVIVAL_ACCEPTANCE.md`.
