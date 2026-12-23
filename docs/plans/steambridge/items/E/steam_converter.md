# Steam-Electric Converter

| Field | Design contract |
|---|---|
| Proposed handle | `steam_converter` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | E — Pilot electrical generation |
| Category | Electrical source |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
1 steam_engine + 1 small_dynamo + 1 coupling + 1 steam_valve.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Compact packaged steam engine + dynamo, same underlying two-stage conversion.

Suggested 2x2 package with visual steam expansion chamber, mechanical coupling, dynamo and terminals. Internally compose the same steam_engine and small_dynamo simulation behaviors, do not register a second shaft source or count an extra engine. Steam budget 2.4 kW -> <=480 W shaft -> <=360 W electrical at 75% conversion, then 320 W source ceiling; account unused/lost energy. 4 × 60 W or 5 × 50 W sample loads fit before losses, but actual number depends on demand and cable loss. Overload sheds/limits or stalls coherently. No full Electrical Age grid; use bounded fictional DC pilot.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Not direct steam-to-electron magic; no double counting standalone parts; 320 W shared cap.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
