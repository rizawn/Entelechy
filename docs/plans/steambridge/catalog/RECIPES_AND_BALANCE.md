# Recipes, resources and initial balancing

All numerical recipe quantities in this pack are proposed gameplay defaults, not implemented game data or real manufacturing instructions. The individual item files and ITEM_INDEX define proposed construction/acquisition recipes. Opus must reconcile them with actual IDs, existing recipe format, output quantities, work/load/energy, station and unlocking. Do not blindly import JSON. Existing names such as `stone block`, `wood`, `copper plate`, `machine frame` refer to baseline display names; proposed snake-case handles are not authoritative existing IDs. `->` means output; construction recipes without arrow produce one item. Tools may be required but reusable. Natural resources have acquisition rules instead of craft recipes. Byproducts are outputs of named process; state-only entry Water Bucket is not a new independent resource. Port Adapter generated visual is not counted as playable item by default.

## Bootstrapping without circular requirements
1. Existing raw wood/stone/ore -> current workbench, crusher/sifter/trip hammer/lathe and copper plate/rod. Existing mechanical progression stays intact.
2. Raw clay + stone -> brick kiln (no fired brick prerequisite), charcoal kiln, fire fuel. Clay/sand -> fired/refractory brick, ceramic. Gather exposed copper/iron/coal. Furnace -> refined iron/copper + slag. Form iron plate/rod, heat-rated components and tools. Early shears and roller require refined iron, but existing hand/lathe recipes bootstrap copper stock.
3. Bucket (legacy copper/wood/rope) fills first boiler without any pump. Tap tree using existing copper rod, cup collects latex. Prepare gel/sheet using bench press. Copper rod through manual drawing die -> wire; prepare insulation. Water-only hose/pipe/valves and pump are optional alternative to bucket, not prerequisite to first water supply.
4. Iron plate, refractory, metal tubes, seals, funnel -> boiler. Steam pipe + valve + buffer + piston/crank assembly -> steam crank. Run existing shaft line. Larger steam engine needs only prior components; no electric prerequisite.
5. Copper coil, abstract magnetic assembly, rotor/stator, brushes and commutator -> dynamo. Prototype permanent magnet via game abstraction research without requiring electricity first. Mechanical drive → pilot electrical generation. Cable/pole/terminal/switch/meter → consumers. Optional packaged converter reuses engine+dynamo, no hidden double source.
6. Steam crank + frame + mechanical parts -> steam assembler, steam inserter from piston/valve/metal. Feed prepared wire and rubber; automate permitted recipes. Do not require assembler to manufacture the first assembler.

## Key process recipes (proposed values)
| Input | Output | Station | Actual work requirement |
|---|---|---|---|
| 2 wood | 1 charcoal | charcoal kiln | heat + time; fuel accounted separately |
| 2 clay | 2 fired brick | brick kiln | heat + time |
| 2 clay + 1 sand | 2 refractory brick | brick kiln | heat + time |
| 1 clay + 1 sand | 2 ceramic insulator | kiln | heat + time |
| 2 copper ore | 1 refined copper + 1 slag | furnace | thermal process + fuel |
| 2 iron ore | 1 refined iron + 1 slag | furnace | abstract reduction/refining + fuel |
| 1 refined copper | 1 copper plate | bench forming / trip hammer | manual or shaft work |
| 1 refined iron | 1 iron plate OR 2 iron rods | forming / lathe | manual or shaft work |
| 1 copper plate | 4 copper strips | shears | manual cutting |
| 4 copper strips | 2 copper rods | roller/forming tool | manual work |
| 1 copper rod | 4 copper wire units | hand wire drawer | actual work / progress |
| 2 latex units | 1 rubber gel | bench preparation | fictional processing, no real chemistry |
| 1 rubber gel | 2 rubber sheets | bench press | manual work |
| 2 copper wire + 1 rubber sheet | 2 insulated cable units | insulation jig / steam assembler | manual or steam work |
| 4 copper wire + 1 rubber sheet | 1 copper coil | winding tool / supported assembler | actual work |
| 1 iron rod | 1 fastener pack | bench / supported assembler | actual work |
| 1 metal tube | 2 water pipe segments | bench | actual work |
| 1 metal tube + 1 heat insulation | 2 steam pipe segments | bench | actual work |

Define actual integer material equivalents for every new stock form; old inventory counts not retroactively altered. Copper: 1 plate=4 strips=2 rods=8 wire units for the **new standard forming path**. Legacy plate/rod recipes keep actual previous outputs; map any pre-existing alternative to documented process loss or different stock class, no profitable loop. Offcut recovery must be <= material originally consumed. Iron: 1 ingot equivalent=1 plate=2 rods for new path. Fuel/water/steam have independent mass and energy ledgers. Don't use item count alone as physical conservation when recipes change shapes.

## Balance protocol
Use actual simulation and existing work/load format. For all new processes, define input/output quantities, station, unlock phase, manual/shaft/thermal/steam/electrical demand, progress basis, byproducts and output capacity. Establish per-recipe work from playtests; avoid arbitrary machine count limit. Existing manual crank ~79 W peak; targets steam crank 200 W, large engine 480 W, small DC 320 W. Estimate useful machine count from measured demand and losses. Never tune source above energy budget just to get exactly five machines. Test normal survival progression for time-to-first-steam, manual wire workload, throughput and meaningful upgrade improvement. Document actual adjusted numbers in final registry report.
