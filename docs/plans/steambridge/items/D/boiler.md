# Small Boiler

| Field | Design contract |
|---|---|
| Proposed handle | `boiler` (map to actual saved ID; do not rename existing identifiers) |
| Unlock | D — Steam-powered mechanical transition |
| Category | Thermal |
| Change | new / planned, not implemented by this package |

## Acquisition and manufacturing
6 iron_plate + 4 refractory_brick + 2 metal_tube + 2 metal_seal + 1 fill_funnel + 1 iron_fastener_pack.

All quantities are provisional **game balance** values. Resolve human-readable existing names to the actual ItemDB/BuildingDB IDs and RecipeDB definitions. Reusable tools are required, not consumed, unless a recipe explicitly says otherwise. Resolve recipes against [item index](../../catalog/ITEM_INDEX.md), [workbench contract](../../systems/S04_WORKBENCH.md) and [progression contract](../../systems/S13_PROGRESSION.md).

## Gameplay and integration
Integrated firebox below, water chamber above, fuel/ash and water/steam ports; produces usable steam energy.

Visual layout: bottom fuel door/firebox and ash tray, upper water chamber, visible top fill funnel/hatch, water line inlet, separate steam outlet and gauge, service controls. Use fictional game model: heat energy added by fuel, liquid/steam mass balance, bounded vapor energy, loss and exhaust ledger. No real pressure vessel dimensions, temperature/pressure operating limits, construction or bypass guidance. Boiler has no shaft output; never converts fuel directly into electricity. Target shared usable steam-energy output ceiling 2.4 kW after losses, only when adequate fuel and water. Fuel rate and storage tuned by tests; represent pressure with normalized operating bands rather than real vessel specifications. Fill manually or via water line; block invalid liquid/steam ports. Dry or blocked conditions protectively stop, with actual UI reason.

## Presentation
Produce a recognizable icon from actual model or intentional illustrative asset. For a placeable object use metric game-cell dimensions, visible functional ports, collision/support, correct orientation and material family. For a held tool use camera-local grip and actual action events. For resources and components show meaningful physical shape rather than generic boxes. Reuse approved Forma / Godot asset pipeline, license manifest and existing art direction. No placeholder icon in final release.

## State, conservation and compatibility
Preserve stable ownership and actual inventory quantities; persist only relevant state (configuration, fill, progress, connection, unique metadata, or placement). Reject invalid or full destinations without deleting input. Legacy saves and existing recipes remain valid. Use actual native state when applicable; no decorative independent simulation.

## Acceptance test
Bounded fuel/energy/mass, relief and safe shutdown are fictional game controls; no real design specs.

Run the relevant normal-survival acquisition/placement/action and save/reload case, check real input/output and required energy, inspect runtime visuals, and record evidence. For upgrades compare against baseline. Mark unsupported capabilities explicitly; no claim of implementation based on this specification alone.
