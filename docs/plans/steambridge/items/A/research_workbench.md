# Research Workbench

| Field | Design contract |
|---|---|
| Proposed handle | `research_workbench` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | A — Foundation repair and manual engineering |
| Category | Research |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
2 timber + 2 planks + 1 copper plate + 4 pegs.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Separate physical research desk; verify real experiment milestones.

Physical desk with papers, samples, measurement tools and experiment log. Separate from universal workbench. Research conditions are events verified by simulation: benchmark manual load, refine metal, move water, produce steam, sustain shaft power, produce wire, generate pilot electricity and automate a recipe. Discoveries not arbitrary experience or item-only paywalls. A limited research sample may be consumed if documented; no infinite grinding. Existing seven stages preserved and add transition milestones. Completion persists and unlocks actual implemented recipes only.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Not a crafting replacement; no free unlock from placing desk.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
