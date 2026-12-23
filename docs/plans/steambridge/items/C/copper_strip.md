# Copper Strip

| Field | Design contract |
|---|---|
| Proposed handle | `copper_strip` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | C — Water, rubber and manual fabrication |
| Category | Material |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
1 copper plate -> 4 copper_strip via shears.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Narrow stock for forming and drawing.

Bench stock example: a virtual 100×100 cm plate becomes a 10×10 logical grid of 100 equal material units. Tool permits supported rectangular cuts; split 25+75, then split 75 etc. Track integer copper units, stock shape and thickness class, no floating point inventory creation. Ordinary full plates map to canonical stock lot; legacy plate items remain valid. For standard recipe convenience, 4 equal strips = 1 plate material equivalent. Wire drawing accepts formed rod, not the whole sheet. Allow scrap/offcuts to recombine/refine, never create material via UI resize. See S04.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Stock ledger: 4 strips equal 1 plate material equivalent, offcuts accounted.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
