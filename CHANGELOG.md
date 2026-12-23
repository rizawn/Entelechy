# 0.3.5 | 2026-12-23
- Hotbar and inventory: nine slots, 27 more behind I or Tab, pictures for all 98 items, drag, split, swap, shift-click, search and sort.
- Crafting: 2x2 by hand, 3x3 at a workbench, a recipe book that lays recipes out, 109 recipes.
- Content: 37 materials, parts and tools, 33 machines, 28 construction pieces.
- Machines: sifter, trip hammer, grindstone, lathe, rock drill and mechanical assembler; machines with a choice of recipe; bearings and reduction gears.
- Transport: conveyor corner, splitter, merger, sorter, four sizes of storage.
- Building: stairs and ramps, four storeys, stone and log walls, doors, windows, gates, sloped roofs; placing in lines, copying, taking back.
- Factory page with measured rates and causes, production planner, technology tree with seven stages.
- Worlds: as many as you like, with names. World map with markers and a waypoint.
- First person: the chosen item is in the hand. Bushes can be cut.
- Speed: 1000 machine components in view run at over 70 FPS instead of about 30 on the test PC.
- Keys: Tab now opens the inventory, V changes the camera.
- Saves: format 3. Worlds of 0.1.0, 0.2.0 and 0.3.0 are converted and the original file is kept. 0.3.0 cannot open worlds saved by 0.3.5.

# 0.3.0 | 2026-12-23
- Inventory: the mouse pointer is free while it is open. Tabs for building, items, crates and the journal; drag machines onto ten hotbar slots.
- Roadmap: six stages with goals open new machines. The tracker is on screen, J opens the journal with the eras to come.
- Mechanics: a new native network simulation with inertia, friction, losses, stall and slip. Branches, several loads and any number of separate lines.
- Power: rivers and a waterwheel. Transmission: gearbox, junction, belt pulleys. Control: clutch, brake, flywheel.
- Production: sawmill, storage crate, hopper, chute, conveyor. A line can run by itself from river to storage.
- Workshop: foundation, floor, wall, doorway, railing, post, beam, roof.
- Inspector: asked and delivered torque, power, limits of the source, reason for standing still, live graph. N shows the power lines.
- World: new worlds have rivers (recipe 3). Worlds from 0.1.0 and 0.2.0 keep their terrain and have none. The square forest edge seen from the air is gone.
- Saves: format 2. Older saves are converted on load and the original is kept. 0.2.0 cannot open worlds saved by 0.3.0.

# 0.2.0 | 2026-12-23
- World: photo-based ground, rock, trees, bushes, grass, ore and sky; mountains and lakes (world recipe 2); forests and land drawn to the horizon.
- Machines: all five models rebuilt with bearings, bolts, bracing and stone footings. Ports, sizes, axes and simulation are unchanged.
- First person: gloved hands with axe, pickaxe and hammer; the hand rides on the real crank grip; crouch, jump, footsteps, optional camera motion.
- Camera: zoom from 0.12 m to 60 km, Home / C returns to the player.
- Sound: tools, steps, falling trees, wind and birds; machines are heard only while they turn.
- Settings: Low, Medium, High, Ultra and Custom graphics, field of view, sound levels, window options.
- Saves from 0.1.0 load and keep their original terrain. Worlds saved by 0.2.0 cannot be opened by 0.1.0 with the same terrain.

# Genesis Foundation 0.1.0 | Windows x64 internal prototype
Extract both files together. Start Entelechy.exe. Keep mechanical_bridge.dll alongside it.
New Game supports Survival and Creative. Gather wood, stone and ore with left click. Craft with I. Place 1, 2, 3, 2, 5 in a straight line facing the same way. Feed the crusher, hold F over the crank for eight seconds and collect the output. Tab switches view, F5 saves, Continue resumes the single slot.
Includes streamed terrain, procedural resources, five original machines, deterministic native processing and save recovery. Internal use only pending asset license selection. See KNOWN_ISSUES.md.


## RC1 | 2026-12-22 (supersedes earlier status)
Genesis Foundation RC1, 22 December 2026. Streamed procedural world, Survival and Creative, native machinery, processing, backup recovery and camera persistence. Fixed double notifications, stale exit confirmation, overlapping panels, full-output ore loss and native error handling.
