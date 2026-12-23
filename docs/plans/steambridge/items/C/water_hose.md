# Water Hose

| Field | Design contract |
|---|---|
| Proposed handle | `water_hose` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | C — Water, rubber and manual fabrication |
| Category | Fluid |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
2 rubber_sheet + 1 rope -> 2 segments at bench.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Flexible cold-water transport; priming state and endpoint elevation.

Implement gravity feed and siphon as separate modes. Siphon requires continuous filled path, submerged source inlet, discharge lower than source free surface, no air leak/break, valid finite receiving capacity. A raised arch does not give free uphill pumping. If outlet rises above source surface, stop. Prime from real water inventory, store line fill, recover or explicitly spill on removal. No real pipe sizing or pressure design. Compare equal elevations and downhill; test continuity after chunk unload.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Cannot carry steam; finite volume; air break stops siphon.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
