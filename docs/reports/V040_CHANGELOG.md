# Changelog of 0.4.0

The list for players is the first entry of [CHANGELOG.md](../../CHANGELOG.md). Below is what a developer has to know.

- Save format 5. `SaveManager` converts 1 to 4 and keeps the original. New fields: concrete sites, changed ground, counters of goals.
- `BuildingDB`, `ItemDB`, `RecipeDB` and `Quests` merge `era_two*.gd`. New fields of a machine: `like`, `covers`, `pipe_sides`, `base`, `bears`, `reach`.
- New files: `scripts/build/concrete.gd`, `site_views.gd`, `waste_heat.gd`, `scripts/interaction/site_use.gd`, `ground_use.gd`.
- Core: three new sources in `network.h` (industrial engine, turbine, industrial motor); `plant_boiler_step` and `plant_fire_step` take a scale, so bigger boilers and furnaces use the same law. Callers of these two calls must pass it.
- Models: `visuals/source/era2_*.forma`, baked by `bake_forma.py`; icons by `bake_icons.gd`; every file listed in `visuals/PROVENANCE.json`.
- Tests: suites `era2_*`, `audit*`, `plant_case.gd` as shared stand; play script `era2_check.gd`; generators `gitbook.gd`, `audit_report.gd`.
- No id of an older version was changed or removed.
