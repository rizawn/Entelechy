# Mechanical content catalogue

Written by `entelechy/tests/catalog.gd` from the game's registries. Do not edit by hand.

408 items in all: 205 materials, parts and tools, 133 machines, 70 construction pieces. 506 recipes: 313 by hand or at the workbench, 193 in machines.

Stage: when it opens in a survival world. Stages 1 to 7 are Era I, 8 to 13 are the phases A to F of Era 1.5, 14 to 21 are Era II.

## Raw (17)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Wood | 1 | gathered | world | A rough log. The start of nearly everything. |
| Branch | 1 | gathered | world | Springy green wood for handles and pegs. |
| Bark | 1 | gathered | world | Tough strips. Twisted into rope or stitched into belts. |
| Plant fibre | 1 | gathered | world | Cut from bushes. Twists into rope. |
| Stone | 1 | gathered | world | Quarried rock. |
| Ore | 1 | gathered | world | Rock with grains of native copper in it. Crush it first. |
| Coal | 1 | gathered | world | Burns long and hot. Lies open in dark patches. |
| Iron ore | 1 | gathered | world | Rusty red rock. Only a furnace gets the iron out. |
| Copper ore | 1 | gathered | world | Green veined rock, richer than common ore. Needs a furnace. |
| Clay | 1 | gathered | world | Soft grey earth. Fired it turns to brick. |
| Sand | 1 | gathered | world | Clean grains for heat-proof bricks and insulators. |
| Raw latex | 1 | gathered | world | Milky sap of the latex tree. |
| Limestone | 1 | gathered | world | Pale layered rock. Crushed and burnt it becomes cement, and it draws slag out of iron. |
| Tin ore | 1 | gathered | world | Dark heavy grains. A quarter of tin makes bronze of copper. |
| Silica sand | 1 | gathered | world | Almost pure quartz. For glass and for foundry moulds. |
| Fireclay | 1 | gathered | world | Clay that stays firm where others melt. Lines big furnaces. |
| Soil | 1 | gathered | world | What a shovel takes out of the ground. Click low ground with it to fill it up. |

## Materials (63)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Planks | 1 | 1 wood | Workbench, Sawmill, Industrial saw | Sawn boards. |
| Timber | 1 | 2 wood | Workbench, Sawmill | A squared beam that carries load. |
| Wooden rod | 1 | 1 timber | Workbench, Lathe | Turned round and straight. |
| Pegs | 1 | 1 branch | By hand, Lathe | Hold wooden joints together without metal. |
| Shingles | 2 | 1 planks | Sawmill | Thin split boards that shed rain. |
| Rope | 1 | 3 plant fibre | By hand | Twisted fibre. |
| Stone block | 1 | 3 stone | Workbench, Grindstone | Stone ground to flat faces. |
| Gravel | 1 | gathered | world | Crushed stone for bedding and paving. |
| Crushed ore | 1 | 1 ore | Crusher | Ore ground to grit. Sift it for copper, or use it as ballast. |
| Copper grit | 3 | 2 crushed ore | Sifter | Grains of native copper, soft enough to hammer cold. |
| Copper plate | 1 | 3 copper grit | Workbench, Trip hammer, Rolling mill | Hammered flat without any fire. |
| Copper rod | 1 | 4 copper strip | Workbench, Lathe | Turned from plate. |
| Fibre sheet | 8 | 2 plant fibre | Workbench | Pressed plant fibre to draw on. |
| Charcoal | 9 | 2 wood | Charcoal kiln | Wood with the water driven out. Burns hotter than it. |
| Ash | 1 | gathered | world | What a fire leaves behind. |
| Slag | 9 | 2 copper ore | Stone furnace, Blast furnace, Steel furnace, Industrial furnace | Glassy waste of a furnace. A crusher makes gravel of it. |
| Fired brick | 9 | 2 clay | Brick kiln, Industrial kiln | Stands heat that would crack stone. |
| Refractory brick | 9 | 2 clay, 1 sand | Brick kiln, Industrial kiln | Lines furnaces and boilers. |
| Refined copper | 9 | 2 copper ore | Stone furnace, Industrial furnace | Clean copper from the furnace. |
| Refined iron | 9 | 2 iron ore | Stone furnace, Industrial furnace | A forged bloom, ready to be shaped. |
| Iron plate | 9 | 1 refined iron | Workbench, Trip hammer, Rolling mill, Industrial press | For boilers, cylinders and presses. |
| Iron rod | 9 | 1 refined iron | Workbench, Lathe | For pistons, cranks and fasteners. |
| Copper strip | 10 | 1 copper plate | Workbench | A quarter of a plate, cut with shears. |
| Copper wire | 10 | 1 copper rod | Workbench, Wire mill | Bare wire drawn through a die. |
| Copper offcut | 1 | gathered | world | Scrap from cutting. Ten of them melt down to one refined copper. |
| Rubber gel | 10 | 2 raw latex | Workbench | Thickened latex. |
| Rubber sheet | 10 | 1 rubber gel | Workbench | Seals cold water and insulates wire. |
| Crushed limestone | 14 | 1 limestone | Crusher, Ore crusher | For the ball mill, and as flux in a blast furnace. |
| Limestone powder | 14 | 1 crushed limestone | Ball mill | Ground fine. Thickens grease and goes into the raw mix. |
| Raw cement mix | 14 | 3 crushed limestone, 1 clay | Ball mill | Limestone and clay, ground together. Burn it to clinker. |
| Clinker | 14 | 4 raw cement mix | Industrial kiln | Grey lumps from the kiln. Ground they are cement. |
| Cement powder | 14 | 1 cement sack | By hand, Ball mill | Sets hard with water, sand and gravel. |
| Cement sack | 14 | 4 cement powder, 1 fibre sheet | Mechanical assembler | Four measures of cement in one sack: a quarter of the room in a crate. |
| Fine sand | 14 | 1 sand | Sifter | Sifted sand for mortar. |
| Mortar | 14 | 1 cement powder, 2 fine sand, 1 bucket of water | By hand, Concrete mixer, Industrial concrete mixer | Holds bricks and blocks together. |
| Dry concrete mix | 15 | 1 cement powder, 2 sand, 3 gravel | Concrete mixer | Cement, sand and gravel, only the water is missing. |
| Wet concrete | 15 | 1 cement powder, 2 sand, 3 gravel, 1 bucket of water | By hand, Concrete mixer, Industrial concrete mixer | Pour it into formwork that is ready. One piece is a quarter of a cubic metre. |
| Rebar | 15 | 2 iron rod | Workbench, Rolling mill, Industrial saw | Ribbed bars that take the pull concrete cannot. |
| Concrete block | 15 | 1 wet concrete | Concrete block machine | Cast in a machine, laid with mortar. |
| Reinforced block | 15 | 2 wet concrete, 1 rebar mesh | Concrete block machine | A block around a piece of mesh. |
| Crushed iron ore | 16 | 1 iron ore | Crusher, Ore crusher | Melts faster than whole rock. Washing takes the stone out. |
| Iron concentrate | 16 | 3 crushed iron ore | Ore washer | Washed ore. Gives a third more iron. |
| Crushed copper ore | 16 | 1 copper ore | Crusher, Ore crusher | Ready for washing. |
| Copper concentrate | 16 | 3 crushed copper ore | Ore washer | Washed ore. Gives a third more copper. |
| Coke | 16 | 4 coal | Charcoal kiln, Industrial kiln | Coal baked without air. Hot enough for a blast furnace. |
| Coal tar | 16 | 4 coal | Charcoal kiln, Industrial kiln | Comes out of coal when it turns to coke. Base of grease and tough rubber. |
| Cast iron | 16 | 4 iron concentrate, 2 coke, 1 crushed limestone | Blast furnace | Runs into any mould. Hard and brittle. |
| Steel ingot | 16 | 3 cast iron, 1 crushed limestone | Steel furnace | Iron with just enough carbon. |
| Steel plate | 16 | 1 steel ingot | Rolling mill | Rolled thick, for boilers and beds. |
| Steel sheet | 16 | 1 steel plate | Rolling mill | Rolled thin, for casings, ducts and roofs. |
| Steel rod | 16 | 1 steel ingot | Rolling mill | Round bar for shafts, bolts and wire. |
| Steel girder | 16 | 2 steel ingot | Rolling mill | Rolled profile that carries halls. |
| Steel tube | 17 | 1 steel plate | Pipe former | For high pressure. |
| Steel wire | 17 | 1 steel rod | Wire mill | Drawn from rod. Strengthens belts. |
| Tin ingot | 16 | 2 tin ore | Stone furnace, Industrial furnace | Soft, white, melts easily. |
| Bronze ingot | 16 | 3 refined copper, 1 tin ingot | Stone furnace, Industrial furnace | Copper and tin. Slides on steel without seizing. |
| Copper tube | 17 | 1 copper plate | Pipe former | Leads heat better than anything else here. |
| Steel scrap | 16 | 1 steel rod | Lathe, Precision lathe, Milling machine, Drill press, Industrial saw | Chips and cut ends. Six of them melt down to two ingots. |
| Foundry sand | 16 | 3 silica sand, 1 clay | Workbench, Sifter | Silica bound with clay. Every casting needs a fresh mould. |
| Burnt moulding sand | 16 | 1 cast iron, 1 foundry sand | Foundry | A broken mould. A sifter wins half of the sand back. |
| Glass pane | 17 | 3 silica sand, 1 ash, 1 crushed limestone | Stone furnace | Silica, ash and lime, melted clear. |
| Grease | 17 | 1 coal tar, 1 limestone powder | Workbench | Coal tar thickened with lime. Bearings run on it. |
| Reinforced rubber | 17 | 2 rubber sheet, 2 steel wire | Workbench | Rubber on steel wire, for belts that pull. |

## Parts (77)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Gear blank | 1 | 2 planks | Workbench, Lathe | A wooden disc waiting for its teeth. |
| Wooden gear | 1 | 1 gear blank, 4 pegs | Workbench, Mechanical assembler, Steam assembler | A blank with pegs for teeth. |
| Large gear | 1 | 3 gear blank, 8 pegs | Workbench | Built up from segments for the heavy side of a mesh. |
| Bearing | 1 | 1 copper plate, 1 timber | Workbench | Copper bushing in a wooden block. Runs almost without friction. |
| Coupling | 1 | 1 timber, 1 rope | Workbench | Joins two shaft ends. |
| Copper nails | 1 | 1 copper plate | Workbench, Trip hammer | Hold where pegs would split the board. |
| Bracket | 4 | 1 copper plate | Trip hammer, Industrial press | Bent copper that stiffens a corner. |
| Blade | 3 | 1 copper plate | Grindstone | Copper edge, ground sharp. |
| Machine frame | 1 | 2 timber, 4 pegs | Workbench, Mechanical assembler, Steam assembler | Timber skid that machines are built on. |
| Belt | 1 | 1 rope, 2 bark | Workbench | Bark stitched on rope: for pulleys and conveyors. |
| Paddle | 1 | 1 planks, 1 pegs | Workbench | Board that a river pushes. |
| Ceramic insulator | 9 | 1 clay, 1 sand | Brick kiln, Industrial kiln | Keeps current where it belongs. |
| Iron gear | 9 | 1 iron plate, 1 iron rod | Workbench | Sixteen teeth that do not split. |
| Fastener pack | 9 | 1 iron rod | Workbench, Steam assembler | Bolts and rivets for one assembly. |
| Heat insulation | 9 | 2 plant fibre, 1 fired brick | Workbench | Fibre and brick dust around hot parts. |
| Heat-proof seal | 9 | 1 copper plate, 1 heat insulation | Workbench | Copper and insulation for steam joints. |
| Metal tube | 9 | 1 iron plate, 1 heat-proof seal | Workbench, Pipe former | Rolled iron with a sealed seam. |
| Cylinder | 9 | 2 metal tube, 1 iron rod, 1 heat-proof seal | Workbench | The chamber a piston runs in. |
| Piston | 9 | 1 iron plate, 1 iron rod, 1 heat-proof seal | Workbench | Steam pushes it back and forth. |
| Crankshaft | 9 | 2 iron rod, 1 iron gear, 1 bearing | Workbench | Turns back and forth into round and round. |
| Collection cup | 10 | 1 copper plate | Workbench | Hangs under a tree tap and holds eight pieces of latex. |
| Copper coil | 12 | 4 copper wire, 1 rubber sheet | Workbench, Steam assembler, Winding machine | Insulated wire wound on a core. |
| Magnetic core | 12 | 1 refined iron, 1 iron plate | Workbench | Iron shaped to carry a field. |
| Permanent magnet | 12 | 1 magnetic core, 1 iron rod | Workbench | A core that keeps its field. |
| Generator rotor | 12 | 1 copper coil, 1 iron rod, 1 bearing, 1 iron gear | Workbench | The turning half of a dynamo or motor. |
| Generator stator | 12 | 1 copper coil, 1 permanent magnet, 1 iron plate | Workbench | The standing half of a dynamo or motor. |
| Commutator | 12 | 1 copper plate, 1 ceramic insulator, 1 iron rod | Workbench | Keeps the current flowing one way. |
| Brushes | 12 | 1 charcoal, 1 copper plate, 1 bracket | Workbench | Charcoal contacts that ride on the commutator. |
| Terminal block | 12 | 1 copper rod, 1 ceramic insulator | Workbench | Where cable meets machine. |
| Water hose | 10 | 2 rubber sheet, 1 rope | Workbench | Hang it between two water ports up to 8 m apart. Full of water it carries over a rise. |
| Steam hose | 11 | 1 metal tube, 1 heat insulation, 1 heat-proof seal | Workbench | Lined hose for steam. Hang it between two steam ports. |
| Insulated cable | 10 | 2 copper wire, 1 rubber sheet | Workbench, Steam assembler | Hang it between two terminals: one piece a metre, out and back. |
| Assembler upgrade kit | 13 | 1 iron gear, 1 bearing, 1 iron plate, 1 fastener pack | Workbench | Click a mechanical assembler with it, and a steam crank in your bag, to convert it. |
| Port adapter | 8 | 1 planks, 1 bracket | Workbench | A loose docking lip. Machines grow their own beside a conveyor; a steel silo is bolted together with two of these. |
| Blueprint sheet | 8 | 2 fibre sheet | Workbench | Takes one plan of a factory, or the record of one experiment. |
| Rebar ties | 15 | 1 copper wire | Workbench, Wire mill | Soft wire that holds a cage together. |
| Rebar mesh | 15 | 2 rebar, 2 rebar ties | Workbench, Industrial assembler | A flat grid for slabs and blocks. |
| Rebar cage | 15 | 2 rebar, 4 rebar ties | Workbench, Industrial assembler | Set one into every cell of reinforced formwork before you pour. |
| Formwork panel | 15 | 2 planks, 2 iron nails | Workbench, Industrial assembler | Boards that hold wet concrete. You get them all back when it has cured. |
| Formwork corner | 15 | 1 timber, 2 iron nails | Workbench | Closes the corner of a formwork. Comes back after curing. |
| Formwork support | 15 | 1 timber, 1 iron rod | Workbench | Adjustable prop under beams and hanging floors. Comes back after curing. |
| Iron nails | 14 | 1 iron rod | Workbench, Fastener machine | For formwork and heavy timber. |
| Rivets | 16 | 1 steel rod | Trip hammer, Fastener machine | Set hot, never taken out: for boilers and beams. |
| Steel bolts | 16 | 1 steel rod | Lathe, Fastener machine | With nut and washer they hold what must come apart again. |
| Nuts | 19 | 1 steel rod | Fastener machine | Six flats and a thread. |
| Washers | 19 | 1 steel sheet | Fastener machine | Spread the force of a bolt. |
| Anchor bolt | 15 | 1 iron rod | Lathe, Fastener machine | Holds a machine down on its foundation. |
| Mounting plate | 16 | 1 steel plate | Trip hammer, Drill press | Four holes and an exact face. |
| Casting frame | 16 | 2 timber, 1 iron plate, 4 iron nails | Workbench | Two halves that hold moulding sand. A foundry needs one built in. |
| Gear casting | 16 | 1 cast iron, 1 foundry sand | Foundry | A rough wheel. Mill it to exact teeth. |
| Housing casting | 16 | 1 cast iron, 1 foundry sand | Foundry | Rough block for a bearing or valve. |
| Cylinder casting | 16 | 3 cast iron, 2 foundry sand | Foundry | Thick wall, to be bored out. |
| Machine casing | 19 | 3 steel sheet | Industrial press, Foundry | Cast shell that keeps oil in and hands out. |
| Flywheel rim | 16 | 5 cast iron, 2 foundry sand | Foundry | A heavy ring. |
| Machined gear | 16 | 1 gear casting | Lathe, Milling machine | Cut from solid steel. Standard quality. |
| Precision gear | 18 | 1 steel ingot | Milling machine | Milled teeth that mesh without play. |
| Bronze bushing | 18 | 1 bronze ingot | Precision lathe, Foundry | Sleeve a shaft turns in. |
| Bronze fitting | 16 | 1 bronze ingot, 1 foundry sand | Foundry | Union for pipes and valves. |
| Industrial bearing | 17 | 1 housing casting, 1 bronze bushing, 1 grease | Workbench, Industrial assembler | Bronze in an iron housing, greased. |
| Industrial seal | 17 | 1 reinforced rubber, 1 steel wire | Workbench | Rubber and steel, for shafts and pumps. |
| Thermal gasket | 17 | 2 copper strip, 1 heat insulation | Workbench | Copper around fibre: tight at red heat. |
| Industrial piston | 17 | 1 cast iron, 1 steel rod, 1 thermal gasket | Workbench | With rings that keep the steam on one side. |
| Connecting rod | 17 | 1 steel plate, 2 bronze bushing | Workbench | Between piston and crank. |
| Machine spindle | 18 | 1 steel rod | Precision lathe | Turned true. The heart of a machine tool. |
| Valve body | 18 | 1 bronze ingot | Precision lathe, Foundry | Housing and stem in one. |
| Pipe flange | 16 | 1 steel plate | Lathe, Drill press | Drilled ring that joins heavy pipe. |
| Steel machine frame | 17 | 2 steel girder, 2 steel bolts, 1 mounting plate | Workbench, Industrial assembler | Bolted girders that do not shake. |
| Governor | 18 | 2 machined gear, 1 bronze fitting, 2 steel rod | Workbench | Two swinging balls that close the steam when an engine runs away. |
| Turbine rotor | 18 | 4 steel sheet, 2 steel rod, 1 precision gear | Workbench | Rows of blades on one shaft. |
| Drill head | 20 | 1 steel ingot, 1 steel rod, 1 cutting tool | Workbench | Steel teeth for rock. |
| Cutting tool | 16 | 1 steel plate | Workbench, Industrial saw | Hardened edge for lathes, saws and mills. |
| Furnace lining | 16 | 4 refractory brick, 2 fireclay | Workbench | Fireclay shapes that keep the heat inside. |
| Insulation panel | 17 | 2 heat insulation, 1 iron plate | Workbench | Sheet and fibre around boilers and hot pipes. |
| Heavy coil | 18 | 8 copper wire, 2 rubber sheet | Workbench, Winding machine | Thick winding for kilowatts. |
| Industrial rotor | 18 | 2 heavy coil, 1 steel rod, 1 industrial bearing | Workbench, Industrial assembler | Turning half of a big dynamo or motor. |
| Industrial stator | 18 | 2 heavy coil, 4 steel sheet, 1 machine casing | Workbench | Standing half of a big dynamo or motor. |
| Reinforced cable | 18 | 8 copper wire, 1 reinforced rubber | Workbench | Heavy cable: an eighth of the loss of insulated cable. Reaches 16 m between utility poles. |

## Tools (48)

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
| Marking stick | 8 | 1 branch, 1 bark | Workbench | Draws on fibre sheets. It is not used up. |
| Bucket | 10 | 1 copper plate, 1 wooden rod, 1 rope | Workbench, By hand | Fill it at a lake or river: 10 litres. |
| Bucket, half full | 1 | gathered | world | Five litres of water. |
| Bucket of water | 1 | gathered | world | Ten litres of water. Pour it into a funnel, tank or boiler. |
| Priming bulb | 10 | 1 rubber sheet, 1 metal tube | Workbench | Click a hose end with it to fill the hose with water. |
| Crucible | 9 | 2 clay, 1 sand | Brick kiln | Holds glowing metal. A furnace needs one built in. |
| Casting mould | 9 | 2 clay, 1 stone block | Workbench | Gives gears and cylinders their shape. |
| Metal shears | 10 | 2 blade, 1 iron rod, 1 fastener pack | Workbench | Cut plate on the workbench. |
| Bench vice | 10 | 1 iron plate, 1 iron rod, 1 fastener pack | Workbench | Holds a piece still on the workbench. |
| Hand roller | 10 | 2 iron rod, 1 iron gear, 1 machine frame, 1 coupling | Workbench | Rolls strips into rods on the workbench. |
| Wire die | 10 | 1 iron plate, 1 blade | Workbench | A hard plate with a fine hole. |
| Wire drawer | 10 | 1 wire die, 1 machine frame, 1 iron gear, 1 coupling, 1 bearing | Workbench | Pulls rods through a die into wire. |
| Bench press | 10 | 1 iron plate, 1 iron rod, 1 machine frame, 1 coupling | Workbench | Presses rubber and plate flat. |
| Wire cutter | 10 | 2 blade, 1 copper rod | Workbench | Cuts wire and cable to length. |
| Wire stripper | 10 | 1 blade, 1 iron rod, 1 wooden rod | Workbench | Bares the ends of a cable. |
| Coil winder | 10 | 1 machine frame, 1 wooden rod, 1 coupling, 1 bearing | Workbench | Winds wire evenly on a core. |
| Insulation jig | 10 | 1 bench vice, 1 metal tube, 1 wooden rod | Workbench | Guides a wire into its rubber sleeve. |
| Wooden shovel | 14 | 1 planks, 1 branch, 2 pegs | By hand | Digs sand, clay and gravel, takes ground away a quarter metre at a time, and mixes concrete. |
| Iron shovel | 14 | 1 iron plate, 1 wooden rod, 1 pegs | Workbench | Digs twice as fast as wood. |
| Steel shovel | 16 | 1 steel plate, 1 wooden rod, 2 rivets | Workbench | Digs three times as fast as wood. |
| Iron hoe | 14 | 1 iron plate, 2 wooden rod | Workbench | Levels 3 by 3 cells of ground and clears bushes. |
| Steel hoe | 16 | 1 steel plate, 2 wooden rod, 2 rivets | Workbench | Levels 5 by 5 cells of ground and clears bushes at once. |
| Construction pickaxe | 16 | 2 steel rod, 1 steel plate, 1 wooden rod | Workbench | Steel. Breaks rock, ore and limestone six times as fast as bare hands. |
| Steel axe | 16 | 2 steel plate, 1 wooden rod | Workbench | Fells trees six times as fast as bare hands. |
| Masonry hammer | 14 | 2 iron rod, 1 wooden rod | Workbench | Splits bricks and blocks to size for walls. |
| Carpenter's hammer | 14 | 1 iron rod, 1 wooden rod | Workbench | Sets up formwork. |
| Trowel | 14 | 1 iron plate, 2 pegs | Workbench | Spreads mortar and smooths concrete walls, columns and stairs. |
| Concrete float | 15 | 2 planks, 2 iron nails | Workbench | Smooths poured slabs, so that they can start to cure. |
| Spirit level | 14 | 1 timber, 1 ceramic insulator, 1 copper strip | Workbench | Hold it: shows height and slope of the ground. In the bag it keeps the hoe on one height. |
| Measuring tape | 14 | 2 copper strip, 1 fibre sheet, 1 rubber sheet | Workbench | Hold it: click two points to measure. Also marks out concrete work. |
| Carpenter's saw | 16 | 1 steel plate, 1 timber, 2 rivets | Workbench | Steel teeth. Two planks from a log at the workbench, and formwork boards. |
| Mallet | 14 | 1 timber, 1 wooden rod | Workbench | Wood on wood: drives wedges without splitting them. |
| Wrench | 16 | 1 steel plate, 1 steel rod | Workbench | Bolts frames and machines together. |
| Adjustable wrench | 16 | 1 wrench, 1 machined gear, 1 steel rod | Workbench | Fits every flange, valve and pipe. |
| Rebar cutter | 15 | 2 iron rod, 2 blade, 1 fastener pack | Workbench | Long handles, short jaws: cuts bars to length for a mesh. |
| Rebar bender | 15 | 1 iron plate, 2 iron rod, 1 fastener pack | Workbench | Bends bars into a cage. |
| Construction bucket | 14 | 1 iron plate, 1 iron rod | Workbench | Mixes mortar, and doubles what you pour at one go. |
| Wheelbarrow | 15 | 4 planks, 1 timber, 1 gear blank, 1 iron rod, 4 iron nails | Workbench | Carry it along to pour 24 pieces of concrete at one go. |
| Survey markers | 14 | 4 branch, 1 rope | By hand | Four pegs and a line. Needed to mark out more than 25 cells. |
| Crowbar | 14 | 3 iron rod | Workbench | Takes formwork off, and breaks up concrete. |

## Power (8)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Hand crank | 1 | 3 wood, 1 stone | By hand | Power source: your arm. Hold the interact button on it. It slows down under load. |
| Waterwheel | 5 | 6 timber, 8 paddle, 1 coupling, 4 crushed ore | Workbench | Power source: the river. Stands on the bank with the wheel over flowing water. Slow but strong. |
| Steam crank | 11 | 1 machine frame, 1 cylinder, 1 piston, 1 crankshaft, 1 steam buffer, 1 iron gear, 1 steam valve | Workbench | Power source: steam pushes a piston, the piston turns the shaft. 200 W at best, from 1000 W of steam. |
| Small steam engine | 12 | 2 cylinder, 2 piston, 1 crankshaft, 1 flywheel, 1 steam buffer, 2 machine frame, 2 fastener pack | Workbench | Power source: two cylinders and a flywheel. 480 W at best, from a whole boiler's 2400 W. |
| Small motor | 12 | 1 generator rotor, 1 generator stator, 1 commutator, 1 brushes, 1 terminal block, 1 coupling | Workbench | Turns a shaft from 48 V. 45 W at best, from 60 W of current. |
| Industrial steam engine | 18 | 2 steel machine frame, 2 cylinder casting, 2 industrial piston, 2 connecting rod, 1 flywheel rim, 1 governor, 2 industrial bearing, 2 valve body | Workbench | 2400 W from 10 kW of steam. Its governor lets it idle on almost nothing. Needs a heavy foundation. |
| Steam turbine | 18 | 2 steel machine frame, 2 turbine rotor, 2 machine casing, 2 industrial bearing, 1 governor, 4 industrial seal, 2 valve body | Workbench | 4500 W at 300 rpm from 14 kW of steam. Fast and thrifty, and weak when it stands still. |
| Industrial motor | 18 | 1 industrial rotor, 1 industrial stator, 1 commutator, 1 brushes, 1 terminal block, 1 mounting plate | Workbench | 750 W at the shaft from 48 V. Sets a machine free from the line shaft. |

## Transmission (12)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Shaft | 1 | 2 wood | By hand, Mechanical assembler | Carries rotation to the next machine in line. |
| Gear pair | 2 | 4 wood, 2 stone | By hand | Half speed, double torque, reversed direction. Turned around it doubles the speed. |
| Gearbox | 3 | 1 machine frame, 3 wooden gear, 2 shaft | Workbench | Selectable ratio. It shifts only at a standstill, so put a clutch between it and the power source. |
| Shaft junction | 3 | 1 machine frame, 2 wooden gear | Workbench | Bevel gears join four shafts at one speed. Each branch takes the torque its own load needs. |
| Belt pulley | 3 | 1 gear blank, 1 shaft, 1 belt | Workbench | A belt links two parallel pulleys up to 8 m apart. It slips when overloaded. |
| Shaft on bearings | 4 | 1 shaft, 1 bearing | Workbench | A shaft in copper bushings. It drags six times less, which counts on long lines. |
| Reduction gears | 4 | 1 large gear, 1 wooden gear, 1 machine frame | Workbench | Quarter speed, four times the torque, reversed direction. Turned around it speeds a waterwheel up. |
| Custom transmission | 8 | 1 machine frame, 2 coupling | Workbench | An open frame. Fit the gears you choose: their teeth set the ratio. |
| Steel shaft | 18 | 1 steel rod, 1 industrial bearing | Workbench, Industrial assembler | Runs in greased bronze. Twelve times less drag than a wooden shaft. |
| Heavy reduction gears | 18 | 3 machined gear, 1 machine casing, 2 industrial bearing, 1 grease | Workbench | Eighth of the speed, eight times the torque, reversed. Turned around it speeds a wheel up. |
| Industrial gearbox | 18 | 4 precision gear, 1 machine casing, 2 industrial bearing, 2 grease | Workbench | The six ratios of a gearbox with half the drag. |
| Steel pulley | 18 | 1 machined gear, 1 steel rod, 2 reinforced rubber | Workbench, Industrial assembler | A reinforced belt between two of them pulls 600 N·m before it slips. |

## Control (8)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Clutch | 4 | 2 gear blank, 1 coupling, 4 crushed ore | Workbench | Connects or separates two shafts while they turn. Slips above 250 N·m. |
| Flywheel | 4 | 2 gear blank, 4 stone, 6 crushed ore | Workbench | Stores energy in its spin and evens out load changes. It creates no power. |
| Brake | 4 | 1 gear blank, 1 timber, 2 crushed ore | Workbench | Clamps the shaft with up to 300 N·m when applied. |
| Mechanical load | 1 | 2 wood, 3 stone | By hand | Adds a steady 4 N·m of resistance, for testing a line. |
| Industrial clutch | 18 | 2 steel plate, 4 steel wire, 1 industrial bearing, 1 coupling | Workbench | Connects and separates shafts under full load, up to 1000 N·m. |
| Torque limiter | 18 | 1 steel plate, 4 steel wire, 1 steel rod, 1 steel bolts | Workbench | Slips above 120 N·m, so that one blocked machine does not stop the whole line. |
| Industrial flywheel | 18 | 2 flywheel rim, 1 steel rod, 2 industrial bearing | Workbench | Ten times the store of a wooden flywheel. Carries a press through its stroke. |
| Tachometer | 18 | 1 machined gear, 1 copper strip, 1 glass pane, 1 bronze bushing | Workbench | Sits in a shaft and shows its speed, torque and power on a dial. |

## Processing (39)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Workbench | 1 | 6 wood, 2 stone | By hand | Needed for tools, parts and machines. Click it to craft, press E to work on it with your tools. |
| Research desk | 8 | 2 timber, 2 planks, 1 copper plate, 4 pegs | Workbench | Write down what your machines have proved. That opens the next phase. |
| Charcoal kiln | 9 | 4 stone block, 2 clay, 1 timber | Workbench | Chars wood without letting it burn. Needs fuel of its own. |
| Brick kiln | 9 | 6 stone block, 3 clay, 1 copper plate | Workbench | Fires clay and sand into bricks, insulators and crucibles. Needs fuel. |
| Stone furnace | 9 | 4 stone block, 4 fired brick, 2 refractory brick | Workbench | Refines copper and iron ore. Needs fuel and one crucible built in. Slag is left over. |
| Steam assembler | 13 | 2 machine frame, 1 steam crank, 1 iron gear, 2 iron plate, 1 bracket | Workbench | Puts two materials together with steam: cable, coils, fasteners and more. Slow but steady. |
| Crusher | 1 | 4 wood, 6 stone, 2 ore | By hand | Grinds ore, or stone into gravel. Output leaves on the side away from the shaft. |
| Sawmill | 2 | 6 wood, 4 stone, 2 crushed ore | By hand | Saws wood into planks or timber, and planks into shingles. |
| Sifter | 3 | 1 machine frame, 1 wooden gear, 4 planks, 2 rope | Workbench | Shakes copper grains out of crushed ore. The rest is gravel. |
| Trip hammer | 4 | 2 machine frame, 1 wooden gear, 6 stone | Workbench | A cam lifts a heavy hammer and lets it fall: plates, nails and brackets from cold copper. |
| Grindstone | 3 | 1 machine frame, 1 shaft, 8 stone | Workbench | Grinds stone blocks flat and copper edges sharp. |
| Lathe | 4 | 2 machine frame, 1 wooden gear, 1 blade, 2 copper plate | Workbench | Turns rods, gear blanks and pegs. Makes twice as much of a timber as a workbench. |
| Rock drill | 7 | 2 machine frame, 2 wooden gear, 2 blade, 1 shaft | Workbench | Drills deep under a cleared rock or ore deposit. Slow, but it never tires. |
| Mechanical assembler | 7 | 2 machine frame, 1 large gear, 2 bearing, 4 bracket | Workbench | Cams and fingers put parts together: walls, frames, gears, crates, shafts, conveyors. |
| Ball mill | 14 | 2 machine frame, 4 iron plate, 2 iron gear, 2 bearing, 1 fastener pack | Workbench | A drum of iron balls. Grinds limestone and clay into raw mix, and clinker into cement. |
| Concrete mixer | 15 | 1 machine frame, 4 iron plate, 2 iron gear, 2 bearing, 1 water pipe | Workbench | Turns cement, sand, gravel and water into wet concrete. Pour water in or lead a pipe to its side. |
| Industrial concrete mixer | 19 | 1 steel machine frame, 4 steel plate, 2 machined gear, 2 industrial bearing, 1 industrial pump | Workbench | Double batches, 240 litres of its own water. Feed it by belt and let a belt carry the concrete to the site. |
| Concrete block machine | 15 | 1 machine frame, 2 iron plate, 2 iron rod, 1 iron gear, 1 casting mould | Workbench | Presses and cures concrete blocks and precast slabs. |
| Industrial kiln | 14 | 12 refractory brick, 8 fired brick, 4 iron plate, 2 heat insulation, 1 fastener pack | Workbench | Burns raw mix to clinker, and fires bricks, insulators and coke by the load. Four times the fire of a brick kiln. |
| Industrial furnace | 17 | 4 furnace lining, 8 fired brick, 4 steel plate, 2 insulation panel, 8 rivets | Workbench | Melts washed iron, copper, tin and bronze four at a time. Needs a reinforced foundation. |
| Blast furnace | 16 | 16 refractory brick, 6 furnace lining, 8 iron plate, 4 metal tube, 4 anchor bolt | Workbench | Ore, coke and limestone go in, cast iron and slag come out. Burns coke or charcoal only. Needs a heavy foundation. |
| Steel furnace | 16 | 12 refractory brick, 6 furnace lining, 8 cast iron, 4 anchor bolt | Workbench | Burns the carbon out of cast iron until steel is left. Also melts scrap. |
| Foundry | 16 | 8 fired brick, 2 furnace lining, 2 iron plate, 1 crucible | Workbench | Pours iron and bronze into sand moulds. Needs a casting frame built in and fresh foundry sand. |
| Ore crusher | 16 | 2 machine frame, 6 cast iron, 2 iron gear, 2 bearing, 2 anchor bolt | Workbench | Jaws for four pieces at a time. Wants the torque of an engine. |
| Ore washer | 16 | 1 machine frame, 3 iron plate, 1 iron gear, 2 water pipe | Workbench | Water carries the stone away and leaves the heavy ore. Uses four litres a run. |
| Rolling mill | 16 | 2 machine frame, 8 cast iron, 4 iron gear, 4 bearing, 4 anchor bolt | Workbench | Rolls hot ingots into plate, sheet, rod, rebar and girders. Heavy work: 35 N·m and more. |
| Industrial press | 19 | 2 steel machine frame, 6 cast iron, 1 flywheel rim, 1 connecting rod, 2 industrial bearing | Workbench | A flywheel and a crank press casings and brackets out of sheet in one stroke. |
| Precision lathe | 18 | 1 steel machine frame, 4 cast iron, 2 machined gear, 2 industrial bearing, 1 cutting tool | Workbench | Turns spindles, bushings and valves to a hair. |
| Milling machine | 18 | 1 steel machine frame, 1 machine spindle, 4 cast iron, 2 machined gear, 2 cutting tool | Workbench | Cuts gears. Machined gears from castings, precision gears from solid steel. |
| Drill press | 19 | 1 steel machine frame, 1 machine spindle, 1 machined gear, 1 cutting tool | Workbench | Drills flanges and mounting plates. |
| Industrial saw | 19 | 1 steel machine frame, 2 cutting tool, 1 industrial bearing, 1 machined gear | Workbench | Cuts plate and rebar, and logs with less waste. |
| Wire mill | 17 | 1 steel machine frame, 2 wire die, 2 machined gear, 2 industrial bearing | Workbench | Draws copper and steel through a row of dies. |
| Winding machine | 18 | 1 steel machine frame, 1 machine spindle, 2 machined gear, 1 coil winder | Workbench | Winds coils evenly, the thick ones too. |
| Pipe former | 17 | 1 steel machine frame, 2 machined gear, 2 industrial bearing, 3 cast iron | Workbench | Rolls plate into tube and closes the seam. |
| Fastener machine | 19 | 1 steel machine frame, 1 machined gear, 2 cutting tool, 1 industrial bearing | Workbench | Heads and threads bolts, nuts, rivets and nails. |
| Industrial assembler | 19 | 2 steel machine frame, 2 machine spindle, 4 precision gear, 4 industrial bearing, 1 machine casing | Workbench | Puts three kinds of parts together: bearings, frames, shafts, belts, cages and rotors. |
| Steam drill | 20 | 1 machine frame, 1 drill head, 1 cylinder casting, 1 industrial piston, 1 valve body | Workbench | Drills an open patch with steam alone, no shaft needed. Shows what the patch still holds. |
| Industrial drill | 20 | 2 steel machine frame, 2 drill head, 4 machined gear, 2 industrial bearing, 1 machine casing | Workbench | Two heads, four pieces a run. Its front cell has to reach the patch. |
| Quarry machine | 20 | 2 steel machine frame, 1 drill head, 4 cutting tool, 3 machined gear, 2 industrial bearing | Workbench | Breaks stone, limestone and gravel, six pieces a run. Not for ore. |

## Logistics (18)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Small crate | 2 | 2 planks, 2 pegs | Workbench | Holds 60 items. |
| Storage crate | 3 | 5 planks, 4 pegs | Workbench, Mechanical assembler, Steam assembler | Holds 200 items. Hoppers empty it, conveyors and chutes fill it. |
| Open bin | 4 | 2 timber, 4 planks | Workbench | Holds 400 pieces of one single item, open to see. |
| Reinforced crate | 7 | 4 timber, 8 planks, 12 copper nails | Workbench | Holds 600 items. |
| Feeder hopper | 6 | 3 planks, 2 pegs | Workbench | Takes items from the crate or machine behind it and drops them ahead. Needs no power. |
| Gravity chute | 6 | 2 planks | Workbench | Items slide ahead without power. At most 3 chutes in a row, then the slope runs out. |
| Conveyor | 6 | 1 planks, 1 wooden rod, 1 belt | Workbench, Mechanical assembler | Carries items ahead while a shaft from the side turns it. Conveyors in a row share the drive. |
| Conveyor corner | 6 | 2 planks, 2 wooden rod, 1 belt | Workbench | Leads a conveyor around a corner. The belt that feeds it also drives it and the next one. |
| Inclined conveyor | 8 | 2 conveyor, 1 timber, 1 coupling | Workbench | Carries items up one storey over three cells. The shaft turns it at the low end. |
| Steam inserter | 13 | 1 machine frame, 1 iron gear, 1 cylinder, 1 piston, 1 steam valve, 1 iron rod, 1 coupling | Workbench | An arm that takes one item two cells ahead and puts it beside or behind itself. Click it to turn the drop side. |
| Splitter | 7 | 3 planks, 1 wooden gear | Workbench | Deals items out in turn: ahead, right, left. Skips a side that is full. |
| Merger | 6 | 3 planks, 4 pegs | Workbench | Joins up to three lines into one and takes from each in turn. |
| Sorter | 7 | 3 planks, 1 wooden gear, 1 rope | Workbench | The chosen item goes ahead, everything else to the right. Click it with that item in hand. |
| Industrial conveyor | 20 | 1 steel sheet, 1 steel rod, 1 reinforced rubber | Workbench, Industrial assembler | Steel rollers and a strong belt: twice as fast as a conveyor at the same speed of its shaft. |
| Industrial corner | 20 | 2 steel sheet, 2 steel rod, 1 reinforced rubber | Workbench | Leads an industrial conveyor around a corner. |
| Bulk inserter | 20 | 1 steam inserter, 2 machined gear, 1 steel plate, 1 industrial seal | Workbench | A steam inserter that takes three pieces at a time. |
| Steel crate | 20 | 4 steel sheet, 2 steel rod, 4 rivets | Workbench | Holds 1200 items. |
| Silo | 20 | 6 steel plate, 4 steel sheet, 12 rivets, 2 port adapter | Workbench | Holds 4000 pieces of one single item: ore, coal, cement, sand. |

## Water (16)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Tree tap | 10 | 1 copper rod, 1 wooden rod | Workbench | Set it on a latex tree and hang a collection cup under it. The sap runs slowly while the tree lives. |
| Water intake | 10 | 1 metal tube, 1 bracket, 1 wooden rod | Workbench | Draws from a lake or river next to it. The water does not climb by itself: lead it down, or pump it. |
| Fill funnel | 10 | 1 copper plate, 1 metal tube | Workbench | Pour a bucket in here. It drains into the pipes, tank or boiler beside it. |
| Water tank | 10 | 3 planks, 2 copper plate, 1 heat-proof seal | Workbench | Holds 200 litres. Water leaves it only towards something lower. |
| Water pipe | 10 | 1 metal tube | Workbench | Leads cold water. Steam parts do not fit it. |
| Water junction | 10 | 2 water pipe, 1 heat-proof seal | Workbench | Joins water pipes from four sides. |
| Water valve | 10 | 1 water pipe, 1 iron rod, 1 heat-proof seal | Workbench | Opens and closes a water line. |
| Siphon shutoff | 10 | 1 metal tube, 1 heat-proof seal, 1 iron rod | Workbench | Ends a hose and closes it, so that a filled siphon stays filled. |
| Hand water pump | 10 | 1 cylinder, 1 piston, 1 iron rod, 1 heat-proof seal | Workbench | Hold the interact button to pump water from the back to the front, up to 8 m high. |
| Beam water pump | 10 | 1 hand water pump, 1 crankshaft, 2 timber, 1 coupling | Workbench | A rocking beam lifts water while a shaft turns it. The higher the lift, the more torque it takes. |
| Industrial tank | 17 | 6 steel plate, 12 rivets, 2 industrial seal, 1 pipe flange | Workbench | Holds 2000 litres. Put it high and it gives pressure by itself. |
| Industrial pump | 17 | 1 cylinder casting, 1 industrial piston, 1 connecting rod, 2 industrial seal, 1 industrial bearing | Workbench | Three litres a turn, up to 25 m high, from the back to the front. |
| Steam pump | 17 | 1 industrial pump, 1 cylinder casting, 1 industrial piston, 1 valve body | Workbench | Lifts water with steam alone: 0.6 litres a second, for 600 W of steam at 20 m. |
| Check valve | 17 | 1 valve body, 1 water pipe, 1 industrial seal | Workbench | Lets water pass to the front and never back. |
| Drain valve | 17 | 1 valve body, 1 water pipe | Workbench | Opens a water line onto the ground, to empty it. |
| Water meter | 17 | 1 water pipe, 1 machined gear, 1 glass pane | Workbench | Shows how full a line is, its height of pressure and how much passes. |

## Steam (18)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Small boiler | 11 | 6 iron plate, 4 refractory brick, 2 metal tube, 2 heat-proof seal, 1 fill funnel, 1 fastener pack | Workbench | Fire below, water above. Gives up to 2400 W of steam at the front. Pour water in with a bucket or lead it in. |
| Steam pipe | 11 | 1 metal tube, 1 heat insulation | Workbench | Insulated pipe for steam. Every metre loses a little heat. |
| Steam elbow | 11 | 1 steam pipe, 1 heat-proof seal | Workbench | Turns a steam line by a quarter. |
| Steam junction | 11 | 2 steam pipe, 1 heat-proof seal | Workbench | Splits a steam line. All branches share the same steam. |
| Steam valve | 11 | 1 steam pipe, 1 iron rod, 1 heat-proof seal | Workbench | Opens and closes a steam line. |
| Steam relief | 11 | 1 steam valve, 1 heat-proof seal | Workbench | Lets steam out by itself when the line reaches its limit. |
| Steam gauge | 11 | 1 copper plate, 1 metal tube, 1 heat-proof seal | Workbench | Shows how full the line is and how much steam passes. |
| Steam buffer | 11 | 2 iron plate, 1 cylinder, 2 heat-proof seal | Workbench | A small vessel that evens out a line. It stores steam and makes none. |
| Exhaust outlet | 11 | 1 steam pipe, 1 heat-proof seal | Workbench | Empties a steam line into the open air while it is open. |
| Industrial boiler | 17 | 8 steel plate, 6 steel tube, 4 furnace lining, 4 insulation panel, 4 thermal gasket, 16 rivets, 1 steam gauge, 1 steam relief | Workbench | Six small boilers in one: 14 400 W of steam. Water goes in at the side, steam leaves at the front. Needs a heavy foundation. |
| Steam main | 17 | 1 steel tube, 1 insulation panel, 1 pipe flange | Workbench | Wide insulated pipe. Carries six times as much as a steam pipe. |
| Steam main junction | 17 | 2 steam main, 1 valve body | Workbench | Branches or turns a steam main. |
| Isolation valve | 17 | 1 steam main, 1 valve body, 1 thermal gasket | Workbench | Shuts a steam main, so that a part of it can be worked on. |
| Steam accumulator | 17 | 6 steel plate, 4 insulation panel, 2 pipe flange, 12 rivets | Workbench | Stores 600 kJ for the moment when everything starts at once. It makes no steam. |
| Condenser | 17 | 6 copper tube, 3 steel sheet, 2 pipe flange, 2 thermal gasket | Workbench | Stands against an engine or turbine and turns its exhaust back into water, up to 6 kW, and 6 kW more for each radiator on it. |
| Radiator | 17 | 4 copper tube, 2 steel sheet | Workbench | Gives heat to the air. Put it against a condenser. |
| Heat exchanger | 17 | 6 copper tube, 2 steel plate, 2 thermal gasket, 2 pipe flange | Workbench | Put its back against a kiln or furnace: the heat that would be lost boils water into steam. The two never mix. |
| Pyrometer | 17 | 1 copper tube, 1 glass pane, 1 tin ingot | Workbench | Reads the temperature of the furnace, kiln or boiler it stands against. |

## Electric (14)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Small dynamo | 12 | 1 generator rotor, 1 generator stator, 1 commutator, 1 brushes, 1 terminal block, 1 machine frame | Workbench | Turns shaft power into 48 V, at most 320 W. It wants 120 rpm and gives back three quarters. |
| Steam-electric converter | 12 | 1 small steam engine, 1 small dynamo, 1 coupling, 1 steam valve | Workbench | Engine and dynamo on one bed. 320 W at best, from the same steam the two would take. |
| Small power pole | 12 | 1 timber, 2 ceramic insulator, 1 terminal block | Workbench | Holds cable up. A cable reaches 8 m from pole to pole. |
| Wall terminal | 12 | 1 terminal block, 1 bracket | Workbench | A branch point for cable inside a workshop. |
| Manual switch | 12 | 1 terminal block, 1 copper plate, 1 ceramic insulator | Workbench | Connects or separates the cables that end on it. |
| Pilot fuse | 12 | 1 copper wire, 1 ceramic insulator, 1 terminal block | Workbench | Separates its cables when more than 7 A pass. Click it to set it again. |
| Pilot power meter | 12 | 1 copper coil, 1 copper plate, 1 terminal block | Workbench | Shows what the source can give, what is asked for, what arrives and what the cables lose. |
| Workshop lamp | 12 | 1 copper wire, 1 ceramic insulator, 1 terminal block, 1 copper plate | Workbench | 20 W of warm light. |
| Industrial dynamo | 18 | 1 industrial rotor, 1 industrial stator, 1 steel machine frame, 2 commutator, 2 brushes, 2 terminal block | Workbench | 2400 W at 48 V and 120 rpm. Connect it with reinforced cable: thin cable would burn it all. |
| Utility pole | 18 | 2 timber, 4 ceramic insulator, 1 steel bolts, 1 terminal block | Workbench | Tall pole. Reinforced cable reaches 16 m between two of them. |
| Junction box | 18 | 1 steel sheet, 2 terminal block | Workbench | Closed branch point for heavy cable. |
| Disconnect switch | 18 | 1 steel sheet, 1 terminal block, 2 ceramic insulator, 1 steel rod | Workbench | Cuts a heavy line off, so that it can be worked on. |
| Circuit breaker | 18 | 1 steel sheet, 1 copper coil, 1 terminal block, 1 steel wire | Workbench | Opens by itself above 40 A. Click it to set it again. |
| Distribution panel | 18 | 2 steel sheet, 1 pilot power meter, 4 terminal block | Workbench | Shows supply, demand, delivery and losses of the whole net. |

## Concrete (17)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Concrete foundation | 15 | 2 wet concrete | Cast on the spot, with a measuring tape | Level base for machines of class 1. Poured in one piece up to 20 by 20 cells. |
| Reinforced foundation | 15 | 2 wet concrete, 1 rebar cage | Cast on the spot, with a measuring tape | With a rebar cage in every cell. Carries furnaces and presses, class 2. |
| Heavy machine foundation | 15 | 4 wet concrete, 1 rebar cage | Cast on the spot, with a measuring tape | A metre of reinforced concrete. Carries blast furnaces, big boilers and engines, class 3. |
| Concrete floor | 15 | 1 wet concrete | Cast on the spot, with a measuring tape | A slab for level ground or the storey above. On upper floors it carries machines without a mount. |
| Loading platform | 15 | 4 wet concrete | Cast on the spot, with a measuring tape | Stands a metre above the ground, for loading and for dry stores. |
| Concrete road | 15 | 1 wet concrete | Cast on the spot, with a measuring tape | You walk 60 % faster on it. Needs level ground. |
| Drainage channel | 15 | 1 wet concrete | Cast on the spot, with a measuring tape | An open channel. Pour a bucket into it, and drain valves beside it stay tidy. |
| Concrete wall | 15 | 3 wet concrete | Cast on the spot, with a measuring tape | A smooth solid wall, up to 20 cells in one pour. |
| Low concrete wall | 15 | 1 wet concrete | Cast on the spot, with a measuring tape | Waist-high wall. |
| Retaining wall | 15 | 4 wet concrete, 1 rebar cage | Cast on the spot, with a measuring tape | Thick, reinforced and sloped at the foot, for the edge of raised ground. |
| Concrete corner | 15 | 1 wet concrete | Cast on the spot, with a measuring tape | Closes the corner between two concrete walls and carries what is above. |
| Concrete column | 15 | 1 wet concrete | Cast on the spot, with a measuring tape | Column on a cell corner. Carries beams, floors and roofs. |
| Reinforced column | 15 | 2 wet concrete, 1 rebar cage | Cast on the spot, with a measuring tape | Holds a floor up to three cells away in every direction. |
| Concrete beam | 15 | 1 wet concrete, 1 rebar cage | Cast on the spot, with a measuring tape | Beam at ceiling height, between columns or walls. |
| Concrete stairs | 15 | 2 wet concrete | Cast on the spot, with a measuring tape | Three in a row climb one storey. |
| Concrete ramp | 15 | 2 wet concrete | Cast on the spot, with a measuring tape | Five in a row climb one storey. |
| Precast slab | 15 | 1 wet concrete, 1 rebar mesh | Concrete block machine | Cast in a machine, laid in one go: no formwork and no waiting. |

## Structure (15)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Foundation | 1 | 2 stone | By hand | Level stone base. Evens out ground that is too rough for machines. |
| Plank floor | 2 | 1 planks | By hand | Wooden floor for level ground, and for the storeys above. |
| Paving | 1 | 2 gravel, 1 stone | By hand | Stone slabs on gravel for yards and paths. |
| Post | 1 | 1 wood | By hand | Timber post on a cell corner. Carries beams, floors and roofs. |
| Stone pillar | 3 | 1 stone block | By hand | Pillar on a cell corner. Carries beams, floors and roofs. |
| Beam | 2 | 1 wood | By hand | Timber beam at roof height. Needs a post, wall or beam next to it. |
| Corner brace | 2 | 1 wood, 2 pegs | By hand | Diagonal timber between a post and a beam. |
| Machine floor mount | 8 | 2 timber, 2 bracket | By hand | Spreads the weight of a machine on an upper floor. Shaft machines and boilers need one there. |
| Brick column | 14 | 2 fired brick, 1 mortar | By hand | Column on a cell corner. Carries beams, floors and roofs. |
| Chimney section | 14 | 4 refractory brick, 1 mortar | By hand | A stack above a furnace hall. Put one on each storey's roof level. |
| Steel grating | 21 | 1 steel sheet, 1 steel rod | By hand | Walkways and platforms between storeys. Carries machines without a mount. |
| Steel beam | 21 | 1 steel girder, 1 steel bolts | By hand | Girder at ceiling height. |
| Steel column | 21 | 1 steel girder, 1 anchor bolt | By hand | Holds a floor up to four cells away in every direction. |
| Steel brace | 21 | 1 steel rod, 1 steel bolts | By hand | Diagonal between a column and a beam. |
| Gravel road | 14 | 2 gravel, 1 soil | By hand | Compacted gravel. You walk 30 % faster on it. |

## Walls (19)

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
| Gable wall | 8 | 3 planks, 1 timber | By hand | A wall with a slanted top that closes the end of a sloped roof. |
| Block wall | 15 | 3 concrete block, 1 mortar | By hand | Concrete blocks in mortar. |
| Reinforced block wall | 15 | 3 reinforced block, 1 mortar | By hand | Blocks with mesh, for tall halls. |
| Brick wall | 14 | 3 fired brick, 1 mortar | By hand | Fired bricks in mortar. |
| Low brick wall | 14 | 2 fired brick, 1 mortar | By hand | Waist-high bricks. |
| Brick window | 14 | 2 fired brick, 1 mortar, 1 timber | By hand | A brick wall with an arched opening for light. |
| Refractory wall | 14 | 3 refractory brick, 1 mortar | By hand | Pale fire-proof bricks for the walls around furnaces. |
| Steel railing | 21 | 1 steel rod | By hand | Guard for platforms and stairs. |
| Corrugated wall | 21 | 2 steel sheet, 1 steel bolts | By hand | Ribbed sheet for factory halls. |
| Factory window | 21 | 1 steel sheet, 2 glass pane, 1 steel bolts | By hand | Small panes in a steel frame. |

## Roof (6)

| Item | Stage | Made from | Where | What for |
|---|---|---|---|---|
| Roof | 2 | 2 planks | By hand | Flat boards over a cell. Needs a post, wall, beam or roof next to it. |
| Sloped roof | 3 | 4 shingles, 1 timber | By hand | Shingles that rise ahead. The next one behind it continues the slope. |
| Roof corner | 3 | 3 shingles, 1 timber | By hand | Joins two slopes at a corner. |
| Roof ridge | 3 | 2 shingles, 1 timber | By hand | Closes the top where two slopes meet. |
| Factory roof | 21 | 1 steel sheet, 1 steel bolts | By hand | Ribbed sheet over a cell. Needs a column, wall, beam or roof next to it. |
| Glass roof | 21 | 2 glass pane, 1 steel rod, 1 steel bolts | By hand | Lets daylight into a hall. |

## Access (13)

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
| Brick doorway | 14 | 3 fired brick, 1 mortar, 1 timber | By hand | An arch to walk through. |
| Steel stairs | 21 | 2 steel sheet, 1 steel rod, 1 steel bolts | By hand | Three in a row climb one storey. |
| Steel ramp | 21 | 1 steel sheet, 1 steel girder, 1 steel bolts | By hand | Five in a row climb one storey. |
| Steel door | 21 | 2 steel sheet, 1 steel rod, 1 steel bolts | By hand | Click it to open and close. |
| Steel gate | 21 | 3 steel rod, 1 steel bolts | By hand | Barred gate for yards. Click it. |

## Recipes of the machines

| Machine | Makes | From | Work |
|---|---|---|---|
| Crusher | 1 crushed ore | 1 ore | 11.0 N·m, 4 turns of the shaft |
| Crusher | 2 gravel | 1 stone | 14.0 N·m, 4 turns of the shaft |
| Sawmill | 2 planks | 1 wood | 13.0 N·m, 4 turns of the shaft |
| Sawmill | 1 timber, 1 bark | 1 wood | 10.0 N·m, 4 turns of the shaft |
| Sawmill | 3 shingles | 1 planks | 8.0 N·m, 4 turns of the shaft |
| Sifter | 1 copper grit, 1 gravel | 2 crushed ore | 5.0 N·m, 4 turns of the shaft |
| Trip hammer | 1 copper plate | 2 copper grit | 18.0 N·m, 8 turns of the shaft |
| Trip hammer | 6 copper nails | 1 copper rod | 9.0 N·m, 4 turns of the shaft |
| Trip hammer | 2 bracket | 1 copper plate | 12.0 N·m, 4 turns of the shaft |
| Grindstone | 1 stone block | 2 stone | 12.0 N·m, 8 turns of the shaft |
| Grindstone | 1 blade | 1 copper plate | 7.0 N·m, 4 turns of the shaft |
| Lathe | 2 copper rod | 1 copper plate | 9.0 N·m, 4 turns of the shaft |
| Lathe | 4 wooden rod | 1 timber | 6.0 N·m, 4 turns of the shaft |
| Lathe | 1 gear blank | 1 planks | 6.0 N·m, 4 turns of the shaft |
| Lathe | 6 pegs | 1 wooden rod | 4.0 N·m, 4 turns of the shaft |
| Mechanical assembler | 1 wall | 1 timber, 2 pegs | 8.0 N·m, 12 turns of the shaft |
| Mechanical assembler | 1 machine frame | 2 timber, 2 copper nails | 9.0 N·m, 12 turns of the shaft |
| Mechanical assembler | 1 wooden gear | 1 gear blank, 3 pegs | 7.0 N·m, 12 turns of the shaft |
| Mechanical assembler | 1 storage crate | 4 planks, 4 copper nails | 9.0 N·m, 12 turns of the shaft |
| Mechanical assembler | 2 shaft | 1 wooden rod, 1 coupling | 7.0 N·m, 12 turns of the shaft |
| Mechanical assembler | 2 conveyor | 1 planks, 1 wooden rod, 1 belt | 10.0 N·m, 12 turns of the shaft |
| Rock drill | 1 ore | the ground (ore) | 15.0 N·m, 28 turns of the shaft |
| Rock drill | 1 stone | the ground (rock) | 13.0 N·m, 20 turns of the shaft |
| Crusher | 1 gravel | 1 slag | 9.0 N·m, 4 turns of the shaft |
| Trip hammer | 1 copper plate | 1 refined copper | 14.0 N·m, 8 turns of the shaft |
| Trip hammer | 1 iron plate | 1 refined iron | 20.0 N·m, 8 turns of the shaft |
| Lathe | 2 iron rod | 1 refined iron | 10.0 N·m, 8 turns of the shaft |
| Rock drill | 2 coal | the ground (coal) | 11.0 N·m, 40 turns of the shaft |
| Rock drill | 2 iron ore | the ground (iron_ore) | 15.0 N·m, 56 turns of the shaft |
| Rock drill | 2 copper ore | the ground (copper_ore) | 14.0 N·m, 56 turns of the shaft |
| Rock drill | 2 clay | the ground (clay) | 7.0 N·m, 32 turns of the shaft |
| Rock drill | 2 sand | the ground (sand) | 6.0 N·m, 32 turns of the shaft |
| Steam assembler | 2 insulated cable | 2 copper wire, 1 rubber sheet | steam, 400 W |
| Steam assembler | 1 copper coil | 4 copper wire, 1 rubber sheet | steam, 400 W |
| Steam assembler | 1 fastener pack | 1 iron rod | steam, 400 W |
| Steam assembler | 1 machine frame | 2 timber, 2 copper nails | steam, 400 W |
| Steam assembler | 1 wooden gear | 1 gear blank, 3 pegs | steam, 400 W |
| Steam assembler | 1 storage crate | 4 planks, 4 copper nails | steam, 400 W |
| Charcoal kiln | 1 charcoal | 2 wood | 40 kJ of fire |
| Brick kiln | 2 fired brick | 2 clay | 40 kJ of fire |
| Brick kiln | 2 refractory brick | 2 clay, 1 sand | 50 kJ of fire |
| Brick kiln | 2 ceramic insulator | 1 clay, 1 sand | 40 kJ of fire |
| Brick kiln | 1 crucible | 2 clay, 1 sand | 60 kJ of fire |
| Stone furnace | 1 refined copper, 1 slag | 2 copper ore | 50 kJ of fire |
| Stone furnace | 1 refined iron, 1 slag | 2 iron ore | 60 kJ of fire |
| Stone furnace | 1 refined copper | 10 copper offcut | 30 kJ of fire |
| Crusher | 2 crushed limestone | 1 limestone | 13.0 N·m, 4 turns of the shaft |
| Crusher | 1 crushed iron ore | 1 iron ore | 16.0 N·m, 4 turns of the shaft |
| Crusher | 1 crushed copper ore | 1 copper ore | 14.0 N·m, 4 turns of the shaft |
| Sifter | 1 fine sand | 1 sand | 4.0 N·m, 4 turns of the shaft |
| Sifter | 1 foundry sand, 1 gravel | 2 burnt moulding sand | 5.0 N·m, 4 turns of the shaft |
| Ball mill | 4 raw cement mix | 3 crushed limestone, 1 clay | 18.0 N·m, 12 turns of the shaft |
| Ball mill | 2 cement powder | 2 clinker | 22.0 N·m, 8 turns of the shaft |
| Ball mill | 2 cement powder | 1 clinker, 2 slag | 22.0 N·m, 12 turns of the shaft |
| Ball mill | 1 limestone powder | 1 crushed limestone | 16.0 N·m, 4 turns of the shaft |
| Concrete mixer | 6 wet concrete | 1 cement powder, 2 sand, 3 gravel | 16.0 N·m, 16 turns of the shaft |
| Concrete mixer | 6 mortar | 1 cement powder, 2 fine sand | 10.0 N·m, 12 turns of the shaft |
| Concrete mixer | 6 dry concrete mix | 1 cement powder, 2 sand, 3 gravel | 14.0 N·m, 12 turns of the shaft |
| Industrial concrete mixer | 12 wet concrete | 2 cement powder, 4 sand, 6 gravel | 45.0 N·m, 16 turns of the shaft |
| Industrial concrete mixer | 12 mortar | 2 cement powder, 4 fine sand | 30.0 N·m, 12 turns of the shaft |
| Concrete block machine | 2 concrete block | 1 wet concrete | 12.0 N·m, 12 turns of the shaft |
| Concrete block machine | 4 reinforced block | 2 wet concrete, 1 rebar mesh | 14.0 N·m, 16 turns of the shaft |
| Concrete block machine | 1 precast slab | 1 wet concrete, 1 rebar mesh | 14.0 N·m, 20 turns of the shaft |
| Mechanical assembler | 1 cement sack | 4 cement powder, 1 fibre sheet | 5.0 N·m, 4 turns of the shaft |
| Ore crusher | 4 crushed iron ore | 4 iron ore | 60.0 N·m, 8 turns of the shaft |
| Ore crusher | 4 crushed copper ore | 4 copper ore | 55.0 N·m, 8 turns of the shaft |
| Ore crusher | 8 crushed limestone | 4 limestone | 50.0 N·m, 8 turns of the shaft |
| Ore crusher | 8 gravel | 4 stone | 55.0 N·m, 8 turns of the shaft |
| Ore washer | 2 iron concentrate, 1 gravel | 3 crushed iron ore | 10.0 N·m, 8 turns of the shaft |
| Ore washer | 2 copper concentrate, 1 gravel | 3 crushed copper ore | 10.0 N·m, 8 turns of the shaft |
| Rolling mill | 1 steel plate | 1 steel ingot | 45.0 N·m, 8 turns of the shaft |
| Rolling mill | 2 steel sheet | 1 steel plate | 40.0 N·m, 8 turns of the shaft |
| Rolling mill | 2 steel rod | 1 steel ingot | 35.0 N·m, 8 turns of the shaft |
| Rolling mill | 1 steel girder | 2 steel ingot | 55.0 N·m, 12 turns of the shaft |
| Rolling mill | 4 rebar | 1 steel ingot | 35.0 N·m, 8 turns of the shaft |
| Rolling mill | 1 iron plate | 1 refined iron | 30.0 N·m, 4 turns of the shaft |
| Rolling mill | 1 copper plate | 1 refined copper | 20.0 N·m, 4 turns of the shaft |
| Trip hammer | 2 mounting plate | 1 steel plate | 18.0 N·m, 8 turns of the shaft |
| Trip hammer | 8 rivets | 1 steel rod | 14.0 N·m, 4 turns of the shaft |
| Lathe | 2 anchor bolt | 1 iron rod | 9.0 N·m, 4 turns of the shaft |
| Lathe | 2 steel bolts, 1 steel scrap | 1 steel rod | 14.0 N·m, 8 turns of the shaft |
| Lathe | 1 pipe flange, 1 steel scrap | 1 steel plate | 14.0 N·m, 8 turns of the shaft |
| Lathe | 1 machined gear, 1 steel scrap | 1 gear casting | 14.0 N·m, 20 turns of the shaft |
| Precision lathe | 1 machine spindle, 1 steel scrap | 1 steel rod | 30.0 N·m, 16 turns of the shaft |
| Precision lathe | 1 valve body | 1 bronze ingot | 20.0 N·m, 12 turns of the shaft |
| Precision lathe | 3 bronze bushing | 1 bronze ingot | 18.0 N·m, 8 turns of the shaft |
| Milling machine | 1 machined gear, 1 steel scrap | 1 gear casting | 32.0 N·m, 8 turns of the shaft |
| Milling machine | 1 precision gear, 1 steel scrap | 1 steel ingot | 38.0 N·m, 16 turns of the shaft |
| Drill press | 2 pipe flange, 1 steel scrap | 1 steel plate | 26.0 N·m, 8 turns of the shaft |
| Drill press | 3 mounting plate | 1 steel plate | 24.0 N·m, 8 turns of the shaft |
| Industrial press | 1 machine casing | 3 steel sheet | 70.0 N·m, 8 turns of the shaft |
| Industrial press | 8 bracket | 1 steel sheet | 50.0 N·m, 4 turns of the shaft |
| Industrial press | 2 iron plate | 2 refined iron | 55.0 N·m, 4 turns of the shaft |
| Industrial saw | 4 cutting tool, 1 steel scrap | 1 steel plate | 28.0 N·m, 8 turns of the shaft |
| Industrial saw | 5 rebar | 1 steel plate | 24.0 N·m, 8 turns of the shaft |
| Industrial saw | 5 planks | 2 wood | 26.0 N·m, 4 turns of the shaft |
| Wire mill | 4 steel wire | 1 steel rod | 28.0 N·m, 8 turns of the shaft |
| Wire mill | 5 copper wire | 1 copper rod | 18.0 N·m, 4 turns of the shaft |
| Wire mill | 12 rebar ties | 1 steel wire | 14.0 N·m, 4 turns of the shaft |
| Winding machine | 1 copper coil | 4 copper wire, 1 rubber sheet | 14.0 N·m, 8 turns of the shaft |
| Winding machine | 1 heavy coil | 8 copper wire, 2 rubber sheet | 20.0 N·m, 12 turns of the shaft |
| Pipe former | 1 steel tube | 1 steel plate | 32.0 N·m, 8 turns of the shaft |
| Pipe former | 1 copper tube | 1 copper plate | 18.0 N·m, 4 turns of the shaft |
| Pipe former | 1 metal tube | 1 iron plate | 24.0 N·m, 4 turns of the shaft |
| Fastener machine | 4 steel bolts | 1 steel rod, 2 nuts, 2 washers | 20.0 N·m, 4 turns of the shaft |
| Fastener machine | 8 nuts | 1 steel rod | 20.0 N·m, 4 turns of the shaft |
| Fastener machine | 16 washers | 1 steel sheet | 16.0 N·m, 4 turns of the shaft |
| Fastener machine | 12 rivets | 1 steel rod | 18.0 N·m, 4 turns of the shaft |
| Fastener machine | 12 iron nails | 1 iron rod | 14.0 N·m, 4 turns of the shaft |
| Fastener machine | 4 anchor bolt | 1 steel rod | 20.0 N·m, 4 turns of the shaft |
| Industrial assembler | 1 industrial bearing | 1 housing casting, 1 bronze bushing, 1 grease | 40.0 N·m, 8 turns of the shaft |
| Industrial assembler | 1 steel machine frame | 2 steel girder, 2 steel bolts, 1 mounting plate | 45.0 N·m, 12 turns of the shaft |
| Industrial assembler | 2 steel shaft | 1 steel rod, 1 industrial bearing | 40.0 N·m, 8 turns of the shaft |
| Industrial assembler | 3 industrial conveyor | 1 steel sheet, 1 steel rod, 1 reinforced rubber | 40.0 N·m, 8 turns of the shaft |
| Industrial assembler | 1 rebar cage | 2 rebar, 4 rebar ties | 30.0 N·m, 4 turns of the shaft |
| Industrial assembler | 1 rebar mesh | 2 rebar, 2 rebar ties | 30.0 N·m, 4 turns of the shaft |
| Industrial assembler | 1 steel pulley | 1 machined gear, 1 steel rod, 2 reinforced rubber | 40.0 N·m, 12 turns of the shaft |
| Industrial assembler | 1 industrial rotor | 2 heavy coil, 1 steel rod, 1 industrial bearing | 45.0 N·m, 16 turns of the shaft |
| Industrial assembler | 3 formwork panel | 2 planks, 2 iron nails | 30.0 N·m, 4 turns of the shaft |
| Rock drill | 2 limestone | the ground (limestone) | 13.0 N·m, 48 turns of the shaft |
| Rock drill | 2 gravel | the ground (gravel_patch) | 7.0 N·m, 32 turns of the shaft |
| Rock drill | 2 tin ore | the ground (tin_ore) | 14.0 N·m, 56 turns of the shaft |
| Rock drill | 2 silica sand | the ground (silica) | 6.0 N·m, 32 turns of the shaft |
| Rock drill | 2 fireclay | the ground (fireclay) | 8.0 N·m, 32 turns of the shaft |
| Industrial kiln | 3 clinker | 4 raw cement mix | 120 kJ of fire |
| Industrial kiln | 6 fired brick | 6 clay | 100 kJ of fire |
| Industrial kiln | 6 refractory brick | 4 fireclay, 1 silica sand | 120 kJ of fire |
| Industrial kiln | 6 ceramic insulator | 3 clay, 1 silica sand | 100 kJ of fire |
| Charcoal kiln | 3 coke, 1 coal tar | 4 coal | 60 kJ of fire |
| Industrial kiln | 10 coke, 3 coal tar | 12 coal | 150 kJ of fire |
| Blast furnace | 4 cast iron, 2 slag | 4 iron concentrate, 2 coke, 1 crushed limestone | 200 kJ of fire |
| Blast furnace | 4 cast iron, 4 slag | 6 crushed iron ore, 2 coke, 2 crushed limestone | 240 kJ of fire |
| Steel furnace | 3 steel ingot, 1 slag | 3 cast iron, 1 crushed limestone | 260 kJ of fire |
| Steel furnace | 3 steel ingot | 3 refined iron, 1 coke | 300 kJ of fire |
| Steel furnace | 2 steel ingot, 1 slag | 6 steel scrap | 160 kJ of fire |
| Stone furnace | 1 tin ingot, 1 slag | 2 tin ore | 40 kJ of fire |
| Stone furnace | 4 bronze ingot | 3 refined copper, 1 tin ingot | 60 kJ of fire |
| Industrial furnace | 4 refined iron, 1 slag | 4 iron concentrate | 180 kJ of fire |
| Industrial furnace | 4 refined copper, 1 slag | 4 copper concentrate | 150 kJ of fire |
| Industrial furnace | 4 tin ingot, 2 slag | 6 tin ore | 120 kJ of fire |
| Industrial furnace | 8 bronze ingot | 6 refined copper, 2 tin ingot | 140 kJ of fire |
| Stone furnace | 3 glass pane | 3 silica sand, 1 ash, 1 crushed limestone | 70 kJ of fire |
| Foundry | 1 gear casting, 1 burnt moulding sand | 1 cast iron, 1 foundry sand | 60 kJ of fire |
| Foundry | 2 housing casting, 1 burnt moulding sand | 1 cast iron, 1 foundry sand | 60 kJ of fire |
| Foundry | 1 cylinder casting, 2 burnt moulding sand | 3 cast iron, 2 foundry sand | 90 kJ of fire |
| Foundry | 1 machine casing, 2 burnt moulding sand | 3 cast iron, 2 foundry sand | 90 kJ of fire |
| Foundry | 1 flywheel rim, 2 burnt moulding sand | 5 cast iron, 2 foundry sand | 120 kJ of fire |
| Foundry | 2 bronze bushing, 1 burnt moulding sand | 1 bronze ingot, 1 foundry sand | 40 kJ of fire |
| Foundry | 2 bronze fitting, 1 burnt moulding sand | 1 bronze ingot, 1 foundry sand | 40 kJ of fire |
| Foundry | 1 valve body, 1 burnt moulding sand | 2 bronze ingot, 1 foundry sand | 50 kJ of fire |
| site | 1 concrete foundation | 2 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 reinforced foundation | 2 wet concrete, 1 rebar cage | cast on the spot, 5 to 180 s of curing |
| site | 1 heavy machine foundation | 4 wet concrete, 1 rebar cage | cast on the spot, 5 to 180 s of curing |
| site | 1 concrete floor | 1 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 loading platform | 4 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 concrete road | 1 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 drainage channel | 1 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 concrete wall | 3 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 low concrete wall | 1 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 retaining wall | 4 wet concrete, 1 rebar cage | cast on the spot, 5 to 180 s of curing |
| site | 1 concrete corner | 1 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 concrete column | 1 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 reinforced column | 2 wet concrete, 1 rebar cage | cast on the spot, 5 to 180 s of curing |
| site | 1 concrete beam | 1 wet concrete, 1 rebar cage | cast on the spot, 5 to 180 s of curing |
| site | 1 concrete stairs | 2 wet concrete | cast on the spot, 5 to 180 s of curing |
| site | 1 concrete ramp | 2 wet concrete | cast on the spot, 5 to 180 s of curing |
| Steam drill | 1 ore | the ground (ore) | 15.0 N·m, 12 turns of the shaft |
| Industrial drill | 2 ore | the ground (ore) | 60.0 N·m, 12 turns of the shaft |
| Steam drill | 1 stone | the ground (rock) | 13.0 N·m, 8 turns of the shaft |
| Industrial drill | 2 stone | the ground (rock) | 52.0 N·m, 8 turns of the shaft |
| Quarry machine | 3 stone | the ground (rock) | 52.0 N·m, 8 turns of the shaft |
| Steam drill | 2 coal | the ground (coal) | 11.0 N·m, 20 turns of the shaft |
| Industrial drill | 4 coal | the ground (coal) | 44.0 N·m, 20 turns of the shaft |
| Steam drill | 2 iron ore | the ground (iron_ore) | 15.0 N·m, 28 turns of the shaft |
| Industrial drill | 4 iron ore | the ground (iron_ore) | 60.0 N·m, 28 turns of the shaft |
| Steam drill | 2 copper ore | the ground (copper_ore) | 14.0 N·m, 28 turns of the shaft |
| Industrial drill | 4 copper ore | the ground (copper_ore) | 56.0 N·m, 28 turns of the shaft |
| Steam drill | 2 clay | the ground (clay) | 7.0 N·m, 16 turns of the shaft |
| Industrial drill | 4 clay | the ground (clay) | 28.0 N·m, 16 turns of the shaft |
| Steam drill | 2 sand | the ground (sand) | 6.0 N·m, 16 turns of the shaft |
| Industrial drill | 4 sand | the ground (sand) | 24.0 N·m, 16 turns of the shaft |
| Steam drill | 2 limestone | the ground (limestone) | 13.0 N·m, 24 turns of the shaft |
| Industrial drill | 4 limestone | the ground (limestone) | 52.0 N·m, 24 turns of the shaft |
| Quarry machine | 6 limestone | the ground (limestone) | 52.0 N·m, 24 turns of the shaft |
| Steam drill | 2 gravel | the ground (gravel_patch) | 7.0 N·m, 16 turns of the shaft |
| Industrial drill | 4 gravel | the ground (gravel_patch) | 28.0 N·m, 16 turns of the shaft |
| Quarry machine | 6 gravel | the ground (gravel_patch) | 28.0 N·m, 16 turns of the shaft |
| Steam drill | 2 tin ore | the ground (tin_ore) | 14.0 N·m, 28 turns of the shaft |
| Industrial drill | 4 tin ore | the ground (tin_ore) | 56.0 N·m, 28 turns of the shaft |
| Steam drill | 2 silica sand | the ground (silica) | 6.0 N·m, 16 turns of the shaft |
| Industrial drill | 4 silica sand | the ground (silica) | 24.0 N·m, 16 turns of the shaft |
| Steam drill | 2 fireclay | the ground (fireclay) | 8.0 N·m, 16 turns of the shaft |
| Industrial drill | 4 fireclay | the ground (fireclay) | 32.0 N·m, 16 turns of the shaft |
