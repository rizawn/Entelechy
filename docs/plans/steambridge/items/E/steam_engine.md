# Small Steam Engine

| Field | Design contract |
|---|---|
| Proposed handle | `steam_engine` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | E — Pilot electrical generation |
| Category | Power |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
2 metal_cylinder + 2 piston_assembly + 1 crankshaft_assembly + 1 flywheel + 1 steam_buffer + 2 machine frame + 2 iron_fastener_pack.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Larger visible piston/crank engine, scalable source for factory or dynamo.

Suggested 2x2 footprint, exposed piston, connecting rod, flywheel and supported shaft output; steam inlet and exhaust. Use native source curve based on allocated steam energy, bounded startup torque, actual angular speed; power = torque × angular velocity. At rated available steam 2.4 kW and chosen 20% game conversion ceiling, no more than 480 W shaft work. Separate governor/load response from arbitrary RPM animation. Can drive assembler, pump or standalone dynamo. No pressure vessel fabrication details.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Target ~480 W shaft ceiling from allocated steam; physical linkage synced, no duplicated source.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
