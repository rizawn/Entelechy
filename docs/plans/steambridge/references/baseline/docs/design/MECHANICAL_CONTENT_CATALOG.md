# Mechanical content catalogue

Written by `entelechy/tests/catalog.gd` from the game's registries. Do not edit by hand.

98 items in all: 37 materials, parts and tools, 33 machines, 28 construction pieces. 109 recipes: 86 by hand or at the workbench, 23 in machines.

Stage: when it opens in a survival world. All of it belongs to Era I.

## Raw (6)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Wood | 1 | gathered | world | A rough log. The start of nearly everything. |
| Branch | 1 | gathered | world | Springy green wood for handles and pegs. |
| Bark | 1 | gathered | world | Tough strips. Twisted into rope or stitched into belts. |
| Plant fibre | 1 | gathered | world | Cut from bushes. Twists into rope. |
| Stone | 1 | gathered | world | Quarried rock. |
| Ore | 1 | gathered | world | Rock with grains of native copper in it. Crush it first. |

## Materials (12)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Planks | 1 | 1 wood | Workbench, Sawmill | Sawn boards. |
| Timber | 1 | 2 wood | Workbench, Sawmill | A squared beam that carries load. |
| Wooden rod | 1 | 1 timber | Workbench, Lathe | Turned round and straight. |
| Pegs | 1 | 1 branch | By hand, Lathe | Hold wooden joints together without metal. |
| Shingles | 2 | 1 planks | Sawmill | Thin split boards that shed rain. |
| Rope | 1 | 3 plant fibre | By hand | Twisted fibre. |
| Stone block | 1 | 3 stone | Workbench, Grindstone | Stone ground to flat faces. |
| Gravel | 1 | 1 stone | Crusher, Sifter | Crushed stone for bedding and paving. |
| Crushed ore | 1 | 1 ore | Crusher | Ore ground to grit. Sift it for copper, or use it as ballast. |
| Copper grit | 3 | 2 crushed ore | Sifter | Grains of native copper, soft enough to hammer cold. |
| Copper plate | 1 | 3 copper grit | Workbench, Trip hammer | Hammered flat without any fire. |
| Copper rod | 4 | 1 copper plate | Lathe | Turned from plate. |

## Parts (11)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Gear blank | 1 | 2 planks | Workbench, Lathe | A wooden disc waiting for its teeth. |
| Wooden gear | 1 | 1 gear blank, 4 pegs | Workbench, Mechanical assembler | A blank with pegs for teeth. |
| Large gear | 1 | 3 gear blank, 8 pegs | Workbench | Built up from segments for the heavy side of a mesh. |
| Bearing | 1 | 1 copper plate, 1 timber | Workbench | Copper bushing in a wooden block. Runs almost without friction. |
| Coupling | 1 | 1 timber, 1 rope | Workbench | Joins two shaft ends. |
| Copper nails | 1 | 1 copper plate | Workbench, Trip hammer | Hold where pegs would split the board. |
| Bracket | 4 | 1 copper plate | Trip hammer | Bent copper that stiffens a corner. |
| Blade | 3 | 1 copper plate | Grindstone | Copper edge, ground sharp. |
| Machine frame | 1 | 2 timber, 4 pegs | Workbench, Mechanical assembler | Timber skid that machines are built on. |
| Belt | 1 | 1 rope, 2 bark | Workbench | Bark stitched on rope: for pulleys and conveyors. |
| Paddle | 1 | 1 planks, 1 pegs | Workbench | Board that a river pushes. |

## Tools (8)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Stone axe | 1 | 2 stone, 1 branch, 1 plant fibre | By hand | Fells trees twice as fast as bare hands. |
| Stone pickaxe | 1 | 2 stone, 1 branch, 1 plant fibre | By hand | Breaks rock and ore twice as fast as bare hands. |
| Copper axe | 1 | 2 blade, 1 wooden rod, 1 rope | Workbench | Fells trees three times as fast as bare hands. |
| Copper pickaxe | 1 | 3 blade, 1 wooden rod, 1 rope | Workbench | Breaks rock and ore three times as fast as bare hands. |
| Sickle | 1 | 1 stone, 1 branch | By hand | Cuts bushes twice as fast as bare hands. |
| Hand saw | 1 | 2 stone, 2 branch, 1 rope | Workbench | Saws planks and timber at a workbench. A sawmill gives twice as much. |
| Chisel | 1 | 1 stone, 1 branch, 1 rope | Workbench | Dresses stone blocks at a workbench. A grinder wastes less. |
| Stone hammer | 1 | 3 stone, 1 branch, 1 rope | Workbench | Beats copper at a workbench. A trip hammer wastes less. |

## Power (2)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Hand crank | 1 | 3 wood, 1 stone | By hand | Power source: your arm. Hold the interact button on it. It slows down under load. |
| Waterwheel | 5 | 6 timber, 8 paddle, 1 coupling, 4 crushed ore | Workbench | Power source: the river. Stands on the bank with the wheel over flowing water. Slow but strong. |

## Transmission (7)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Shaft | 1 | 2 wood | By hand, Mechanical assembler | Carries rotation to the next machine in line. |
| Gear pair | 2 | 4 wood, 2 stone | By hand | Half speed, double torque, reversed direction. Turned around it doubles the speed. |
| Gearbox | 3 | 1 machine frame, 3 wooden gear, 2 shaft | Workbench | Selectable ratio. It shifts only at a standstill, so put a clutch between it and the power source. |
| Shaft junction | 3 | 1 machine frame, 2 wooden gear | Workbench | Bevel gears join four shafts at one speed. Each branch takes the torque its own load needs. |
| Belt pulley | 3 | 1 gear blank, 1 shaft, 1 belt | Workbench | A belt links two parallel pulleys up to 8 m apart. It slips when overloaded. |
| Shaft on bearings | 4 | 1 shaft, 1 bearing | Workbench | A shaft in copper bushings. It drags six times less, which counts on long lines. |
| Reduction gears | 4 | 1 large gear, 1 wooden gear, 1 machine frame | Workbench | Quarter speed, four times the torque, reversed direction. Turned around it speeds a waterwheel up. |

## Control (4)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Clutch | 4 | 2 gear blank, 1 coupling, 4 crushed ore | Workbench | Connects or separates two shafts while they turn. Slips above 250 N·m. |
| Flywheel | 4 | 2 gear blank, 4 stone, 6 crushed ore | Workbench | Stores energy in its spin and evens out load changes. It creates no power. |
| Brake | 4 | 1 gear blank, 1 timber, 2 crushed ore | Workbench | Clamps the shaft with up to 300 N·m when applied. |
| Mechanical load | 1 | 2 wood, 3 stone | By hand | Adds a steady 4 N·m of resistance, for testing a line. |

## Processing (9)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Workbench | 1 | 6 wood, 2 stone | By hand | Needed for tools, parts and machines. Click it, or craft while you stand next to it. |
| Crusher | 1 | 4 wood, 6 stone, 2 ore | By hand | Grinds ore, or stone into gravel. Output leaves on the side away from the shaft. |
| Sawmill | 2 | 6 wood, 4 stone, 2 crushed ore | By hand | Saws wood into planks or timber, and planks into shingles. |
| Sifter | 3 | 1 machine frame, 1 wooden gear, 4 planks, 2 rope | Workbench | Shakes copper grains out of crushed ore. The rest is gravel. |
| Trip hammer | 4 | 2 machine frame, 1 wooden gear, 6 stone | Workbench | A cam lifts a heavy hammer and lets it fall: plates, nails and brackets from cold copper. |
| Grindstone | 3 | 1 machine frame, 1 shaft, 8 stone | Workbench | Grinds stone blocks flat and copper edges sharp. |
| Lathe | 4 | 2 machine frame, 1 wooden gear, 1 blade, 2 copper plate | Workbench | Turns rods, gear blanks and pegs. Makes twice as much of a timber as a workbench. |
| Rock drill | 7 | 2 machine frame, 2 wooden gear, 2 blade, 1 shaft | Workbench | Drills deep under a cleared rock or ore deposit. Slow, but it never tires. |
| Mechanical assembler | 7 | 2 machine frame, 1 large gear, 2 bearing, 4 bracket | Workbench | Cams and fingers put parts together: walls, frames, gears, crates, shafts, conveyors. |

## Logistics (11)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Small crate | 2 | 2 planks, 2 pegs | Workbench | Holds 60 items. |
| Storage crate | 3 | 5 planks, 4 pegs | Workbench, Mechanical assembler | Holds 200 items. Hoppers empty it, conveyors and chutes fill it. |
| Open bin | 4 | 2 timber, 4 planks | Workbench | Holds 400 pieces of one single item, open to see. |
| Reinforced crate | 7 | 4 timber, 8 planks, 12 copper nails | Workbench | Holds 600 items. |
| Feeder hopper | 6 | 3 planks, 2 pegs | Workbench | Takes items from the crate or machine behind it and drops them ahead. Needs no power. |
| Gravity chute | 6 | 2 planks | Workbench | Items slide ahead without power. At most 3 chutes in a row, then the slope runs out. |
| Conveyor | 6 | 1 planks, 1 wooden rod, 1 belt | Workbench, Mechanical assembler | Carries items ahead while a shaft from the side turns it. Conveyors in a row share the drive. |
| Conveyor corner | 6 | 2 planks, 2 wooden rod, 1 belt | Workbench | Leads a conveyor around a corner. The belt that feeds it also drives it and the next one. |
| Splitter | 7 | 3 planks, 1 wooden gear | Workbench | Deals items out in turn: ahead, right, left. Skips a side that is full. |
| Merger | 6 | 3 planks, 4 pegs | Workbench | Joins up to three lines into one and takes from each in turn. |
| Sorter | 7 | 3 planks, 1 wooden gear, 1 rope | Workbench | The chosen item goes ahead, everything else to the right. Click it with that item in hand. |

## Structure (7)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Foundation | 1 | 2 stone | By hand | Level stone base. Evens out ground that is too rough for machines. |
| Plank floor | 2 | 1 planks | By hand | Wooden floor for level ground, and for the storeys above. |
| Paving | 1 | 2 gravel, 1 stone | By hand | Stone slabs on gravel for yards and paths. |
| Post | 1 | 1 wood | By hand | Timber post on a cell corner. Carries beams, floors and roofs. |
| Stone pillar | 3 | 1 stone block | By hand | Pillar on a cell corner. Carries beams, floors and roofs. |
| Beam | 2 | 1 wood | By hand | Timber beam at roof height. Needs a post, wall or beam next to it. |
| Corner brace | 2 | 1 wood, 2 pegs | By hand | Diagonal timber between a post and a beam. |

## Walls (9)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Wall | 2 | 2 planks | By hand, Mechanical assembler | Closes one side of a cell. You cannot walk through it. |
| Log wall | 1 | 3 wood | By hand | Rough round logs. Needs no saw. |
| Stone wall | 3 | 3 stone block, 1 gravel | By hand | Dressed blocks for a solid workshop. |
| Half wall | 2 | 1 planks, 1 pegs | By hand | Waist-high boards. You can look over it. |
| Low stone wall | 3 | 2 stone block | By hand | Waist-high blocks. |
| Window | 3 | 2 planks, 2 pegs | By hand | A wall with an opening for light. |
| Stone window | 3 | 2 stone block, 1 timber | By hand | A stone wall with an opening for light. |
| Railing | 2 | 1 planks | By hand | Waist-high guard on one side of a cell. |
| Fence | 1 | 3 branch, 1 pegs | By hand | Woven branches around a yard. |

## Roof (4)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Roof | 2 | 2 planks | By hand | Flat boards over a cell. Needs a post, wall, beam or roof next to it. |
| Sloped roof | 3 | 4 shingles, 1 timber | By hand | Shingles that rise ahead. The next one behind it continues the slope. |
| Roof corner | 3 | 3 shingles, 1 timber | By hand | Joins two slopes at a corner. |
| Roof ridge | 3 | 2 shingles, 1 timber | By hand | Closes the top where two slopes meet. |

## Access (8)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Doorway | 2 | 2 planks | By hand | A framed opening on one side of a cell. |
| Stone doorway | 3 | 3 stone block, 1 timber | By hand | A stone frame around an opening. |
| Door | 3 | 3 planks, 4 pegs | By hand | Click it to open and close. |
| Gate | 1 | 4 branch, 1 rope | By hand | A fence that opens. Click it. |
| Stairs | 2 | 3 planks, 4 pegs | By hand | Three in a row climb one storey. |
| Stone stairs | 3 | 4 stone block | By hand | Three in a row climb one storey. |
| Ramp | 2 | 2 planks, 1 wood | By hand | Five in a row climb one storey. |
| Gravel ramp | 1 | 4 gravel, 2 stone | By hand | Five in a row climb one storey. |

## Recipes of the machines

| Machine | Makes | From | Torque | Turns of the shaft |
|---|---|---|---|---|
| Crusher | 1 crushed ore | 1 ore | 11.0 N·m | 4 |
| Crusher | 2 gravel | 1 stone | 14.0 N·m | 4 |
| Sawmill | 2 planks | 1 wood | 13.0 N·m | 4 |
| Sawmill | 1 timber, 1 bark | 1 wood | 10.0 N·m | 4 |
| Sawmill | 3 shingles | 1 planks | 8.0 N·m | 4 |
| Sifter | 1 copper grit, 1 gravel | 2 crushed ore | 5.0 N·m | 4 |
| Trip hammer | 1 copper plate | 2 copper grit | 18.0 N·m | 8 |
| Trip hammer | 6 copper nails | 1 copper rod | 9.0 N·m | 4 |
| Trip hammer | 2 bracket | 1 copper plate | 12.0 N·m | 4 |
| Grindstone | 1 stone block | 2 stone | 12.0 N·m | 8 |
| Grindstone | 1 blade | 1 copper plate | 7.0 N·m | 4 |
| Lathe | 2 copper rod | 1 copper plate | 9.0 N·m | 4 |
| Lathe | 4 wooden rod | 1 timber | 6.0 N·m | 4 |
| Lathe | 1 gear blank | 1 planks | 6.0 N·m | 4 |
| Lathe | 6 pegs | 1 wooden rod | 4.0 N·m | 4 |
| Mechanical assembler | 1 wall | 1 timber, 2 pegs | 8.0 N·m | 12 |
| Mechanical assembler | 1 machine frame | 2 timber, 2 copper nails | 9.0 N·m | 12 |
| Mechanical assembler | 1 wooden gear | 1 gear blank, 3 pegs | 7.0 N·m | 12 |
| Mechanical assembler | 1 storage crate | 4 planks, 4 copper nails | 9.0 N·m | 12 |
| Mechanical assembler | 2 shaft | 1 wooden rod, 1 coupling | 7.0 N·m | 12 |
| Mechanical assembler | 2 conveyor | 1 planks, 1 wooden rod, 1 belt | 10.0 N·m | 12 |
| Rock drill | 1 ore | the ground (ore) | 15.0 N·m | 28 |
| Rock drill | 1 stone | the ground (rock) | 13.0 N·m | 20 |
