# Hand Crank

| Field | Design contract |
|---|---|
| Proposed handle | `hand_crank` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | A — Foundation repair and manual engineering |
| Category | Power |
| Change | upgrade / planned, not implemented by this package |

## Acquisition and manufacturing
Existing recipe unchanged.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Manual shaft source; native load curve, physical hand contact, hold E to crank.

Current documentation: standstill torque 40 N·m, unloaded 75 RPM, peak 79 W. For a linear curve T=40(1−ω/ω0), peak at 37.5 RPM and 20 N·m = 78.54 W. Confirm current source_curve; do not change it merely to meet a machine count. Use actual native load and loss. Reproduce V035 crank+sawmill+assembler: 36.4 RPM, 9 timber/min and 3 walls/min; adding second assembler did not increase walls/min, gear pair gave 4 walls/min. These are historical observations, not new acceptance results. Display source capability and actual work delivered; gear reduction trades speed for torque. Release interaction and verify coast-down.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Verify 40 Nm at stall, 75 rpm unloaded, ~79 W peak if current code agrees; no drive when released.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
