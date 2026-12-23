# Steam Inserter V1

| Field | Design contract |
|---|---|
| Proposed handle | `steam_inserter` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | F — Steam automation and Era II entry |
| Category | Logistics |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
1 machine frame + 1 iron_gear + 1 metal_cylinder + 1 piston_assembly + 1 steam_valve + 1 iron_rod + 1 coupling.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
1x1 articulated gripper; pickup exactly up to two cells in front, configurable drop offsets.

Base 1x1; yaw orientation N/E/S/W. Pickup offset local (0,+2) by default, optionally (0,+1) for close targets. Drop assign from valid offsets: back, left, right and supported rear diagonals within reach, never pickup cell. UI shows ghost cells and actual target port. One payload in gripper, phase idle/reach/grip/rotate/place/return. Reserve destination capacity or safely hold payload until available; item changes owner once at grip and once at release. If power drops, hold state without duplication; resume when steam returns. If removed, recover held item exactly once to valid storage or dropped object. Animate arm from actual phase; no instant teleport. V1 default 1 item/cycle, ~3 s target unloaded, underpowered slower/stalled. Steam allocated directly, no imaginary robotic electronics.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Direct steam drive or shaft via explicitly selected variant; bounded power, one held item, no teleport.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
