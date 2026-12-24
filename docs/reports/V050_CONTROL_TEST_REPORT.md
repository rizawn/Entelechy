# Electromechanical control | 0.5.0

`tests/test_era3_control.gd` 9 of 9, `tests/test_era3_works.gd` 5 of 5, `tests/test_era3_use.gd` 8 of 8 on 2026-12-24.

| Test | Shows |
|---|---|
| relay that holds itself | start button, stop button |
| latching and time relay | remembers without current; works after its delay |
| automatic pump | a 200 l tank was full after 155 s, the pump stopped and started again by itself |
| overload relay and emergency stop | relay at 2.5 A opened after 1 s; contactor falls off |
| transfer switch, load shedder | second source, dropped branch, back again |
| solenoid valves, sensors | each switch at its set point, and lets go below it |
| electric machines, furnace, arm | work on current alone |
| fan, forced cooler | a fifth more load; more condensate |
| river turbine | 112 rpm, at most 1105 W |
| magnetic steam valve | keeps a pressure without a hand |
| by hand | cables to chosen posts, mending, motor kits, a board wired by clicks, plans with boards, broken files refused |

A block signal from a limit switch: `test_a_block_wired_from_a_limit_switch` in `tests/test_rail.gd`.
