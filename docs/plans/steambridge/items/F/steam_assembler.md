# Steam Assembler V1

| Field | Design contract |
|---|---|
| Proposed handle | `steam_assembler` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | F — Steam automation and Era II entry |
| Category | Manufacturing |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
2 machine frame + 1 steam_crank + 1 iron_gear + 2 iron_plate + 1 bracket.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
2x2 early automated workbench, whitelisted simple transition recipes; multi-input buffers.

2x2 recommended, 1x1 only if ports and model remain readable. Input A and B separate or shared typed buffers, output on front, steam inlet/relevant exhaust. Same RecipeDB; whitelist cable, coil, fastener packs and supported mechanical assembly recipes by unlock. Copper wire + rubber sheet -> insulated cable; not raw ore and rubber alone. Use actual recipe completion conditions, finite buffers and reservation policy. V1 intentionally slower than future electric assemblers; target cycle 8–15 s for simple cable batch, adjust from actual steam and native work. No automatic unlocking of all workbench processes. Upgrade path preserves identity, rotation, recipe, connections and inventory or rejects safely; later electric V2 is planned only.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
No universal crafting or tool teleport; real steam allocation, progress and output.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
