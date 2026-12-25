# Seen in the running game | 0.5.0

Pictures by the script, looked at one by one. All 19 are in `docs/releases/v0.5.0/`, all from the survival world. Nothing is painted over. "Good" means that the picture shows what its name says; faults are named even then.

| Picture | What it shows | Looked at |
|---|---|---|
| `1_board` | Board of the electrical workstation, 6 components, 7 wires, main switch on | the circuit is there, but the parts are small, crowded in one corner and half hidden by the yellow dots of their posts; the lamp cannot be seen to glow |
| `1_dc_line` | Heavy DC motor running, 126 rpm, 92 V, 419 W, boilers behind it | good; a vessel in front covers the lower right |
| `2_alternator` | Three-phase alternator, 395 V, 50.7 Hz | good; a tank covers the lower right. "1 sources" in the panel is corrected in later pictures |
| `3_step_up` | Transformer from 361 to 2969 V, poles, earth rod | good; the panel covers the alternator |
| `3_mine_in_light` | Step-down transformer at the mine, 2969 to 359 V, pole, breaker, three floodlights | it is day, so their light cannot be seen; the numbers prove the current, not the picture |
| `4_motor_control` | Contactor pulled in, coil at 206 of 230 V | good; a chimney covers part of the middle, five lines of emergency stop on and off fill the corner |
| `4_automatic_pump` | Electric pump, 149 rpm, 1.24 l/s, stage "control" complete | good; the hoops of the big tank float, see below |
| `4_cabinet_board` | Control cabinet open, 4 components, 8 wires | as `1_board`: crowded at the upper edge, dots larger than the parts |
| `5_electric_line` | Drill, belt, crate, arm, furnace, arm, crate at the mine, 296 copper ore in the crate | good |
| `5_assembler` | Electric assembler with an arm and a crate on either side | good; it is waiting for material in this moment |
| `6_battery` | Battery rack charging, 19 %, 113 V, 13.4 A | good; a pole across the picture |
| `6_on_battery` | Works while the transfer switch stands on the battery, goal reached | the panel shows a breaker with 0.5 A; that the lamps run on the rack is proven by the test, not by the picture |
| `7_power_station` | Boiler, turbine, turbo alternator at 305.6 rpm, 420 V, main breaker, busbar | good; no load yet, 0 W |
| `7_hydro` | Two river turbines, gearbox, alternator, four floodlights lit, 741 W | good; a message about shifting a turning gearbox is there six times |
| `7_railway` | Track, buffer stop, two platforms, masts, train | the train is at the edge, half behind the panel; the goal list still says 0 of 100 beside the message that the goal is reached |
| `7_cab` | View from the cab: contact wire, track, mine | good as a view; the prompt still asks to put the locomotive on the rails, and the panel still describes a rail |
| `8_plan` | The second control cabinet, built from the plan, live at 24.4 V | good; the plan window itself is not in the picture |
| `8_statistics` | Factory page: what holds the plant back, 1819 W made, 1700 W used | good; long lines are cut off at the right |
| `9_after_loading` | The works in a new process, contactor pulled in, 214 V | good; several poles across the picture |

`visual_check.gd` compares every model for size, ground contact, materials, moving parts and icon: 695 of 695.

## Faults seen here and not repaired

- **Tank:** the two upper hoops of the industrial tank stand in the air above its wall (`4_automatic_pump`, `5_assembler`, `6_battery`, `9_after_loading` and others). Not checked whether the wall is cut open on purpose to show the water.
- **Boards:** the dots of the posts hide small components.
- **Cab:** prompt and panel do not change to the train while the player rides.
- **Goal list:** it can lag behind the message about the goal.
- **Panel:** the box of the graph is there but empty (`1_dc_line`, `2_alternator`, `7_hydro`).

None of them stops the game. The causes were not traced in the code.

Not judged by a person: taste, readability at arm's length, comfort of the camera and the cab, sound. All pictures outdoors are taken by day, so electric light in the dark was not seen. `3_step_up` shows the pool of light of the mine at the left edge.
