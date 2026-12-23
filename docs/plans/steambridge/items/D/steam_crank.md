# Steam Crank

| Field | Design contract |
|---|---|
| Proposed handle | `steam_crank` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | D — Steam-powered mechanical transition |
| Category | Power |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
1 machine frame + 1 metal_cylinder + 1 piston_assembly + 1 crankshaft_assembly + 1 steam_buffer + 1 iron_gear + 1 steam_valve.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Compact 1x1 steam-to-shaft source, replacing manual crank without changing shaft port convention.

1x1 base-cell footprint, accessible top/side inspection hatch, small internal buffer, cylinder/piston and crank linkage, enclosed reduction gear, visible output shaft on existing hand-crank axis, steam inlet and exhaust. Steam expansion drives piston then crankshaft, not raw steam blowing at gears. Native source adapter consumes allocated steam energy and returns actual torque-speed curve. Target cap 200 W, subject to available steam and native load. Use a finite internal buffer without doubling network steam state. Test retrofit by removing hand crank and placing steam crank into same port alignment; no reset of downstream configuration or inventory.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Target ~200 W mechanical ceiling, steam-limited; auto drive when supplied, no hand input required.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
