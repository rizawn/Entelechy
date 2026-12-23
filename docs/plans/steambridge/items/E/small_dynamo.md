# Small Dynamo

| Field | Design contract |
|---|---|
| Proposed handle | `small_dynamo` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | E — Pilot electrical generation |
| Category | Electrical source |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
1 generator_rotor + 1 generator_stator + 1 commutator + 1 brush_assembly + 1 terminal_block + 1 machine frame.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Mechanical input to bounded DC output; driven by steam engine or waterwheel.

Native pilot DC source linked to native shaft load. At 75% game conversion, 320 W delivered requires at least 426.7 W mechanical before cable losses; source cap is not guaranteed. Use one bounded DC bus with explicit supported topology, no unsupported source parallelization. Current/power limited and source torque reflects delivered energy. No battery, AC, full nodal circuit simulator or transistors in this milestone. Test disconnected output and stalled shaft.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Target 320 W max with adequate input, 75% conversion game assumption; native load reflected upstream.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
