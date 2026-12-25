# Seen in the running game | 0.6.0

Pictures by the script `entelechy/tests/era4_pictures.gd`, looked at one by one. All 12 are in `docs/releases/v0.6.0/`, all from the world the survival play ended with, on a Core i7-1165G7 with Iris Xe, Vulkan, preset Laptop, 1280x720. Nothing is painted over. Faults are named even where the picture is good.

| Picture | What it shows | Looked at |
|---|---|---|
| `1_silicon` | Crystal grower on its foundation, 366 V, 50.4 Hz; behind it workbench, computer, station, furnaces | good; the panel covers the machines at the right |
| `1_wafers` | Wafer saw, polisher at 151 rpm, die saw on one busbar | good |
| `2_workbench` | Electronics workbench with breadboard, instruments on the shelf, 210 V, 1.2 W | good |
| `2_breadboard` | The page of the workbench: memory circuit with 6 parts and 30 wires, 9.00 V, 18.4 mA | the wires cross so densely that single ones are hard to follow; there is a drawing beside it for that. |
| `3_boards_line` | Board drill at 181 rpm, printer, placer, oven, finisher around their busbar | good |
| `3_board_at_work` | Electronics housing with the player's board 1, 21.9 V, WORKS | good; the lamp it flashes is above the edge of the picture |
| `4_computer` | Computer on its desk, 85 W, halted at the end of its program | good |
| `4_program` | Its program with the words in colour, registers, memory, terminal: `1+..+10=055`, 117 instructions | good |
| `5_monitoring` | Monitoring station: boiler level 35 %, pressure 97 %, 176 °C, the same on its left screen | good; one crate and an arm stand close in front of it |
| `5_pump_by_program` | The pump at rest beside the full tank, float switch, sensor, distribution board | good since the wall of the tank was repaired, see below |
| `6_resistor_line` | Crate, arm, assembler, arm, crate, twice: the second one is the copy from the plan | good; both wait for material in this moment |
| `6_electronics_works` | The whole electronics works from above, power station and foundry behind it | good |

Every model of the game is compared by `visual_check.gd` for size, ground contact, materials, moving parts and icon, and the pages of the laboratory are worked by `lab_check.gd` with real clicks: figures in `V060_TEST_REPORT.md`.

## Faults seen here

- **Tank:** the upper hoops of the industrial tank stood in the air, because half of its wall was in the ground. Known since 0.5.0, repaired in this version (D-035). The picture was taken again.
- **Meter:** a sentence instead of a figure ran out of the display. Repaired (D-034), the picture was taken again.
- **Goal of the corner:** after the last stage it says "Every stage is done", on a world that goes on in 0.7.0. True for this version.

Not judged by a person: taste, readability at arm's length, sound, how it feels to lay thirty wires. All pictures are taken by day.
