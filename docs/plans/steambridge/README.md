# Entelechy — Steambridge | Era 1.5

**Proposed release v0.3.6 · Mechanical → Thermal transition**

This is a production design package, not source code or a completed game update. It is written for Claude Opus and contains a master execution directive, authoritative design decisions, system contracts, a per-item catalogue, staged recipes, acceptance tests and copies of the supplied reference Markdown files. The current game baseline is the v0.3.5 release candidate reported in `references/baseline/docs/reports/V035_REPORT.md`.

## Cara pakai (Founder)
1. Ekstrak ZIP ke folder terpisah, misalnya `Entelechy/docs/plans/steambridge/` tanpa menimpa dokumen production lama.
2. Berikan folder hasil ekstrak ke Opus atau pastikan ia memiliki akses filesystem.
3. Copy isi [MASTER_PROMPT.md](MASTER_PROMPT.md) ke Claude Opus. Sesuaikan lokasi folder jika berbeda.
4. Opus wajib baca file yang dirujuk, periksa kode aktual, kemudian implementasi bertahap. Jangan menjalankan prompt v0.4.0 lama bersamaan.
5. Review [decisions/FOUNDER_DESIGN.md](decisions/FOUNDER_DESIGN.md), [catalog/ITEM_INDEX.md](catalog/ITEM_INDEX.md), dan [tests/ACCEPTANCE.md](tests/ACCEPTANCE.md) jika ingin mengubah scope atau angka balance.

## Reading order
| File | Purpose |
|---|---|
| [MASTER_PROMPT.md](MASTER_PROMPT.md) | One prompt for Opus; execution instructions and release gate |
| [decisions/FOUNDER_DESIGN.md](decisions/FOUNDER_DESIGN.md) | User requirements, reconciled choices, scope and era boundary |
| [decisions/BASELINE_AND_REFERENCES.md](decisions/BASELINE_AND_REFERENCES.md) | Source-grounded status, risks and reference adaptation |
| [systems/INDEX.md](systems/INDEX.md) | Read all system contracts in order |
| [catalog/ITEM_INDEX.md](catalog/ITEM_INDEX.md) | Full update item catalogue with individual files |
| [catalog/ITEMS.json](catalog/ITEMS.json) | Machine-readable design index (not import-ready game data) |
| [catalog/RECIPES_AND_BALANCE.md](catalog/RECIPES_AND_BALANCE.md) | Recipe, unit and bootstrap rules |
| [tests/ACCEPTANCE.md](tests/ACCEPTANCE.md) | Mandatory tests and definition of done |
| [production/EXECUTION_PLAN.md](production/EXECUTION_PLAN.md) | Ordered integration checkpoints |
| [production/FOUNDER_REPORT_TEMPLATE.md](production/FOUNDER_REPORT_TEMPLATE.md) | Honest delivery template |
| `references/` | Read-only source copies, including original automation docs; no screenshots included |

## Scope counts
129 item specifications (100 proposed additions or special entries, 29 existing-item upgrades), 13 system contracts, and 186 Markdown files including reference snapshots. The item entries are not final registry counts: Water Bucket is a state and Port Adapter is normally visual-only.

## Key decisions
- Era 1.5 is a transitional sub-era, not a replacement for the roadmap's full Era II Thermal Age (v0.4.0). Early DC is a limited demonstration at the end of the bridge, not the full Era III.
- Manual crank stays bounded. Steam crank is a shaft source; a steam engine plus dynamo is the electricity path.
- A siphon needs a primed continuous downhill path. A pumpjack-like water pump consumes mechanical work.
- Normal rubber hose is water-only. Steam pipe or fictional heat-rated reinforced conduit handles steam.
- One permanent universal workbench plus separate research workbench. Hand fabrication leads to a slow automated steam assembler and steam inserter.
- Every proposed value is a balance hypothesis, not real-world equipment specifications. Actual source code, runtime, tests, assets and hardware have not been inspected or executed by the author of this pack.
