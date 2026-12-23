# Small DC Motor

| Field | Design contract |
|---|---|
| Proposed handle | `small_motor` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | E — Pilot electrical generation |
| Category | Power |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
1 generator_rotor + 1 generator_stator + 1 commutator + 1 brush_assembly + 1 terminal_block + 1 coupling.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Convert pilot electricity to shaft power, reuse existing mechanical machines.

Use the existing authoritative item/recipe registry, supported ports and real interaction events. Display availability, cost, current state and failure reason in the existing UI. Do not introduce a second inventory or simulation authority.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Finite current/torque, efficiency 75% game assumption; no free motor-generator loop.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
