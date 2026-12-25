# Saves in 0.6.0

Format 7. New: breadboards with parts, wires and the memory of their chips; settings of the bench instruments; designs and chips of one's own; computers with their chips, both memories and the screen; controllers, their address, name and program; relays, sensors, logs of the monitoring station.

| Save | Format | Checked | Result |
|---|---|---|---|
| Every machine of 0.4.0 (`qa_world.json`) | 5 | in every run of the tests | every machine, part and item there; runs 20 s; saved in format 7; opens again; the old file is kept |
| Every machine of 0.5.0 (`qa_world_050.json`) | 6 | the same | the same |
| Every machine of 0.6.0 (`qa_world_060.json`) | 7 | opened, run, saved, opened again, three times | equal |
| World played from an empty map to the end of Era III with 0.5.0 | 6 | opened with 0.6.0 and played on through Era IV | goes on: see `V060_SURVIVAL_ACCEPTANCE.md` |
| Worlds played with 0.1.0 to 0.4.0 | 1 to 5 | **not run** | these files are on the first PC. The steps from format 1 and the old bags have tests of their own (`test_industry`, `test_items`), and 0.5.0 opened all of them on 2026-12-24 |

- The original is copied to `<name>.v6-original` before the first save in the new format.
- 0.5.0 cannot open worlds saved by 0.6.0. It says so and leaves the file alone.
- Damaged files: boards with impossible parts, chips without gates, programs that are no bytes, numbers without end and texts of 100 000 signs are refused or cut (`test_a_file_cannot_smuggle_electronics`, `test_saves_with_bad_designs`).
- No personal world was changed; there is none on this PC.

**Found while preparing this:** until 2026-12-25 Era IV wrote its worlds as format 6. A 0.5.0 would have opened them and lost every board, and no copy of the original would have been kept (D-023). The format was raised before anybody had such a world.
