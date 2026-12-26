# Water, energy and goods in 1.0.1

Scripted, in the real simulation. Nothing here was played by a person. The older audits stay valid and their tests run in every full run: [water](../qa/WATER_SYSTEM_AUDIT.md), [steam](../qa/STEAM_SYSTEM_AUDIT.md), [current](../qa/ELECTRICAL_SYSTEM_AUDIT.md), [shafts](../qa/MECHANICAL_SYSTEM_AUDIT.md).

## Water and energy

| Question | Expected | Found | Evidence | Result |
|---|---|---|---|---|
| Lake, wheel, pump, pipe, tank, boiler, engine, mill; 15 minutes, nobody carries water | the mill works, the water book closes | 196.8 l drawn, 2.8 l boiled, tank 200 l, engine 229 rpm, 200 ore crushed | `test_lake_to_mill_without_anyone_carrying_water` | PASS |
| Industrial works at the lake, 10 minutes | the same, and the energy book within 500 J | 107.0 l drawn, 3.8 l boiled, engine 237 rpm | `test_industrial_works_at_the_lake` | PASS |
| One coal in the small works, then none | runs on what is stored, then stands for good | 900 kJ of fuel: 55 rpm after three minutes, stands after 7 minutes; 423 kJ went through the engine, 236 kJ stay in warm water and embers; five minutes later still nothing moves | `test_without_fuel_the_works_run_down` (new) | PASS |
| One small boiler with too many users | never more than it makes, 2400 W | 2346 W taken by two cranks, engine, assembler and arm | `test_one_boiler_never_gives_more_than_it_makes` | PASS |
| Condenser | returns less than was boiled | 1.83 l boiled, 1.49 l won back | `test_condensed_water_goes_back_into_the_boiler` | PASS |
| Hose and siphon, buckets, funnel, hand pump, valves, tap, intake at river and lake | in every position and direction | | `test_audit_water.gd`, `test_steam.gd` | PASS |
| Motor and generator that feed each other | run down | | `test_no_machine_feeds_itself`, `test_a_motor_cannot_feed_its_own_dynamo` | PASS |
| New machines without energy | nothing moves, nothing is dug or poured | | `test_without_energy_nothing_moves`, `test_a_pump_needs_hose_current_and_concrete` | PASS |

The spin of a flywheel, hot water and steam in a boiler are stores, not sources. They are in the energy book.

## Goods

| Question | Evidence | Result |
|---|---|---|
| A drill takes out of the ground what it puts into its tray, to the piece; two drills on one field share the store; the last pieces too | `test_layers_are_taken_from_the_top_and_never_more_than_there_is`, `test_two_drills_share_one_store` | PASS |
| A full belt or crate stops the drill, no piece is lost | `test_a_full_store_stops_everything_and_room_starts_it_again` | PASS |
| Belts, splitters, mergers, arms: as many pieces after as before, also across a save | `test_saving_a_running_factory_keeps_every_piece`, `test_belts.gd` | PASS |
| Random building, 4 times 700 steps, with saves between: items, water and energy add up | `test_random_building_seed_1` to `_4` | PASS |
| Wet concrete is in a store, on its way or in the formwork, never in two; a floor is finished only when all of it is there | `test_from_the_mixer_to_the_floor`, `test_a_hopper_fills_what_is_in_reach` | PASS |
| Levelled ground gives nothing a second time | `test_a_charge_levels_and_a_second_one_finds_nothing`, `test_excavators_level_and_stop` | PASS |
| Digging changes no store of ore | `test_a_charge_levels_and_a_second_one_finds_nothing` compares every field around it before and after | PASS |
| A controller cannot give goods or energy, only hold and set machines | read in the code: the languages have no word for it, robots carry through the same bag and tray functions as arms | PASS by reading |

Not modelled, as before: friction in pipes, water hammer, freezing, wet concrete that sets in a store.
