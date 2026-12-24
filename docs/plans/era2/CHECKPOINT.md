# Era II (v0.4.0) plan and checkpoint

Branch `dev/v0.4.0-industrial`, started from 0.3.6.1 (`b2a5481`). The full request is in `DIRECTIVE.md`.

## How it is built

- Content is data: `scripts/core/era_two.gd` (machines, building parts, stages) and `era_two_items.gd`
  (items, tools, patches, recipes) are merged into the existing registries. No second registry.
- Engineering maths stays in the C17 core: bigger boilers and fires are a scale in `plant.c`, new
  engines are new source kinds in `network.c`.
- Concrete: `scripts/build/concrete.gd` keeps construction sites until they are stripped, then they become
  ordinary building parts.
- Levelled ground is stored per grid corner in the session and only changes the height function.
- New patches are a second overlay with their own id range, so existing worlds keep every id.
- Reference pages, catalogues and audit tables are generated from the registries (`tests/catalog.gd`).

## Order

1. Civil engineering, 2. metallurgy, 3. heat and fluids, 4. power, 5. manufacturing, 6. mining and
logistics, 7. halls, roads, rail, 8. instruments and presets, 9. audit, 10. documents and release.

## Done, 2026-12-24

Released as a candidate: `docs/reports/V040_RELEASE_REPORT.md`. Put off: railway.
