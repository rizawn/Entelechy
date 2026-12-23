# Machine Port Adapter

| Field | Design contract |
|---|---|
| Proposed handle | `port_adapter` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | A — Foundation repair and manual engineering |
| Category | Connection |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
Optional reusable item: 1 planks + 1 bracket if physical adapter required; default automatic visual connector has no separate cost.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Short docking lip appears only when compatible conveyor sits at input/output port.

Default design is a connection-owned visual, not inventory item. If existing architecture requires a real adapter, founder-requested automatic behavior still applies: placement preview discloses material cost and commits it atomically, and removal recovers per policy. Prefer no separate cost to match direct docking. Connector must never act as an additional conveyor segment with invisible stored payload.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Default cosmetic adapter is not separately owned or a material buffer; no free standalone conveyor.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
