# Universal Workbench

| Field | Design contract |
|---|---|
| Proposed handle | `workbench` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | A — Foundation repair and manual engineering |
| Category | Workbench |
| Change | upgrade / planned, not implemented by this package |

## Acquisition and manufacturing
Existing recipe unchanged.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Permanent physical workbench for all eras; tool slots, contextual manual operations, recipe grid.

Keep existing 3x3 grid and recipe book. E enters standing first-person close-up facing table, hands visible, tool rack and project tray. No forced overhead view; optional inspection orbit. Drag reusable tools from owned rack to central fixture, drag stock into fixture, perform contextual operations (shear, roll, draw, wind, press, assemble), see material preview, then confirm. Tool return, cancellation and exit recover workpiece exactly once. Workspace holds real inventory or explicit reservations, never both. Manual mini-crank uses same human energy budget, cannot simultaneously drive outside crank. One physical bench design remains usable until endgame; new era unlocks recipes/tools, not a replacement bench. Save project progress and tool occupancy.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
No upgrade tier required; tooling and knowledge unlock recipes; first-person interactions and conservation.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
