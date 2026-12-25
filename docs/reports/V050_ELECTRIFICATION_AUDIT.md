# Machines on current | 0.5.0

Every machine with a motor of its own was given material and nothing but current: an engine, a three-phase alternator, cables, for the 230 V ones a lighting transformer. It had to turn out goods, and the watts had to add up. `test_every_electric_machine_makes_something`, 2026-12-24, all pass.

| Machine | Made | First piece after | Speed |
|---|---|---|---|
| Electric crusher | crushed iron ore | 10 s | 127 rpm |
| Electric ball mill | raw cement mix | 10 s | 176 rpm |
| Electric rolling mill | steel plate | 10 s | 132 rpm |
| Electric lathe | spindle | 15 s | 174 rpm |
| Electric milling machine | steel gear | 10 s | 174 rpm |
| Electric drill press | pipe flange | 10 s | 181 rpm |
| Electric press | casing | 10 s | 106 rpm |
| Electric saw | sawn plate | 10 s | 174 rpm |
| Electric wire drawing machine | steel wire | 10 s | 176 rpm |
| Electric coil winder | coil | 10 s | 183 rpm |
| Electric assembler | bearing | 10 s | 165 rpm |
| Electric concrete mixer | double batch | 15 s | 146 rpm |
| Electric pipe former | steel tube | 10 s | 173 rpm |
| Electric fastener machine | bolts | 5 s | 111 rpm |
| Electric ore washer | concentrate | 10 s | 183 rpm |

Time is read in steps of five seconds. Speed is read right after the piece.

| Other | Evidence |
|---|---|
| Electric mining drill | fits every deposit: `test_every_drill_on_every_deposit`. At work: survival run, phase 5 |
| Electric conveyor | pulls four belts beside it, 120 rpm, 94 W: `test_a_motor_drum_pulls_its_neighbours_along` |
| Electric inserter, resistance furnace | `test_electrified_machines_furnace_and_arm_work_on_current` |
| Three pumps | 22, 80 and 215 litres in 20 s: `test_big_pumps_lift_more_water` |
| Fan, forced cooler | a fifth more load for the neighbour; more condensate |
| Motor kits | older machine becomes the electric one in its place, content and recipe stay: `test_mending_and_motor_kits` |
| Steam and current side by side | the survival works runs on both; steam, shafts and belts of Era II are untouched (all older suites pass) |

Electric melting furnace, 12.5 kW: three runs in two minutes on three turbo alternators. On one alone the voltage sags to 197 V, it takes 3018 W and finishes nothing in that time: `test_the_melting_furnace_wants_a_power_station`.

One wattage a machine: it takes what its shaft needs, not a fixed amount. An idle motor takes a few watts and has a poor power factor.
