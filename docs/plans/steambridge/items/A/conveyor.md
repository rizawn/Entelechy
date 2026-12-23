# Low Profile Conveyor

| Field | Design contract |
|---|---|
| Proposed handle | `conveyor` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | A — Foundation repair and manual engineering |
| Category | Logistics |
| Change | upgrade / planned, not implemented by this package |

## Acquisition and manufacturing
Existing recipe unchanged; model refresh.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Existing powered conveyor redesigned to 0.5-cell maximum height; active port docking.

Existing baseline belt geometry is audited; target surface height <=0.5 base cell (suggest 0.30–0.40), low supports, no full-block bulky frame. Machine alone shows capped input/output sockets, no permanent mini-belt. Adjacent aligned compatible conveyor triggers short docking lip/rollers generated from port transform; lip appears/disappears on connect/remove and does not own items. Native/logistics port graph uses real source output buffer and destination capacity, no transfer on invalid alignment. Machine to belt to machine automatic flow, as well as inserter alternative. Preserve existing belt power; do not silently power belt from adjacent machine unless explicitly connected. See system spec S06.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
No raised full block; source machine actually hands off output.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
