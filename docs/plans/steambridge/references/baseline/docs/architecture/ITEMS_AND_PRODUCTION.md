# Items, recipes, inventory, buffers, logistics (v0.3.5)

**Registries.** `ItemDB` (materials, parts, tools, natural resources) and `BuildingDB` (machines, construction pieces) say what exists. `RecipeDB.RECIPES` is the only list of how things are made: `{in, out, at, needs, load, work, grid, key, vein}`. Bench, recipe book, machines, planner, stages and the content catalogue read it. Ids are saved in worlds: never rename or reuse one. A new item needs a registry line, a recipe, a model and an icon (`visuals/source/bake_icons.gd`); `test_items.gd` fails when it cannot be made from the wild.

**Inventory.** `Inventory.slots`: 36 entries, null or `[id, n]`; 0 to 8 are the hotbar. It is the only record of ownership. A carried pile (`InventoryPanel.carry`) and the crafting grid point at slots and own nothing. `InventoryPanel.transfer()` is the one place where items change hands in the panel. Crafting spends ingredients only when the result fits.

**Machine buffers.** `session.crushers[cell] = {state, recipe, done, in, out}` (the key name is historical). A run takes all inputs and gives all outputs in one instant and starts only when both are possible. 99 pieces per item; movers fill an input up to 20. The native core counts standard pieces of 4 revolutions; `work` says how many a run takes and `load` its torque. Changing the recipe hands the contents back.

**Logistics.** `Logistics.step()` moves whole pieces ten times a second in a fixed cell order. An item leaves one place only when the next has taken it. Movers: hopper, chute (3 in a row), conveyor and corner (shaft-driven), splitter, merger, sorter. A full target blocks back to the source.

**Construction.** `session.structures` is keyed `Vector3i(x, z, slot + 20 * storey)`. `BuildParts` owns slots, support, walking height and ray hits. Never renumber the slots.

**Drawing.** `Machines.pack()` joins the static meshes of each moving part once per kind. `MechSim._process` animates once per drawn frame and skips machines behind the camera or beyond 160 m. The simulation does not depend on either.

**Saves.** Format 3: slots, buffers per recipe, name, markers, waypoint. One file per world in `user://saves/`; the old `world.json` is one of them. Formats 1 and 2 are converted on load, the untouched file is kept as `<name>.json.v1-original` or `.v2-original`. A tenth hotbar entry moves into the inventory. Deleting a world puts its files into the recycle bin. Terrain is still recipe 3; older worlds keep theirs.
