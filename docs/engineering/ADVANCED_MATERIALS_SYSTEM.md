# Materials of Era V

`scripts/core/era_five_items.gd`, `era_five_recipes.gd`. All of it is play: closed machines, made-up steps, no substances, amounts or temperatures anyone could work with outside the game.

Every material has a use, and most replace a step that was done by hand or with waste in Era IV.

| Family | Machine | Leads to |
|---|---|---|
| Polymer: precursor, pellets, soft, stiff, insulating, heat-proof | polymer processor, curing chamber | casings, sheets, cable jackets, sleeves |
| Rubber: refined, electrical, reinforced insulation | polymer processor, composite press | heat-proof cable, gaskets |
| Resin: precursor, industrial, substrate, encapsulation, cured | resin reactor, curing chamber | boards, chip packages, coats, solder mask, etch resist |
| Fibre: glass fibre, glass cloth | fibre loom | boards, reinforced insulation |
| Ceramic: powder, dense ceramic | ball mill, industrial kiln | substrates, heat-proof polymer and boards |
| Copper: fine foil | foil mill | clad boards |
| Solder: refined tin, alloy, wire, paste | solder works | soldering, by hand and by machine |
| Heat: thermal pad, heat sink blank, heat sink | press, foil mill, workbench | cooled transistors, MOSFETs, regulators |

## Kinds of board

They differ in what the solver sees, not only in name (`EraFive.STUFFS`).

| Board | Layers | Largest size, steps | Parts stand | Coat |
|---|---|---|---|---|
| Resin paper | 1 | 64 by 44 | 0.8 times the heat | solder mask |
| Fibreglass | 2 | 150 by 110 | 1.0 | solder mask |
| Reinforced | 2 | 200 by 140, 160 parts | 1.1 | protective coating |
| Heat-proof | 2 | 150 by 110 | 1.6 | protective coating |
| Metal core | 1 | 110 by 76 | 3.0 | protective coating |

"Parts stand" multiplies the watts a part may turn into heat before it burns. A circuit that burns on one board can live on another.

## Two machines that were asked for and are not separate

- **Coating** is a step of the board finisher and of the resin reactor, which makes the coat.
- **Inspection** is the board tester of Era IV, and a step inside the industrial electronics assembler.

A machine of its own for either would have had nothing to do that these do not already do.

## Balance of matter

No way round the recipes ends with more than it began with: `test_items :: test_no_way_round_the_recipes_makes_goods` gives everything the cheapest price in things that were gathered, and the prices come to rest. Current, warmth and water of each machine are counted as in the eras before.
