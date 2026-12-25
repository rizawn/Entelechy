# Saves in 0.5.0

Format 6. New: posts of a cable end, boards with their parts and wires, switch positions, heat of windings and cables, charge of batteries, trains.

Copies of real saves were opened in 0.5.0, run for ten seconds, saved and opened again (headless, 2026-12-24).

| Save | Format | Machines | Parts | Items | Run, saved, opened again | Original |
|---|---|---|---|---|---|---|
| 0.1.0, a line | 1 | 5 of 5 | 0 | equal | equal | kept |
| 0.1.0, played | 1 | 6 of 6 | 0 | equal | equal | kept |
| 0.2.0 | 1 | 5 of 5 | 0 | equal | equal | kept |
| a personal world, copy | 2 | 6 of 6 | 0 | equal | equal | kept |
| 0.3.0 career | 2 | 23 of 23 | 20 of 20 | equal | equal | kept |
| 0.3.5 career | 3 | 42 of 42 | 35 of 35 | equal | equal | kept |
| 0.3.6 Era 1.5 | 4 | 133 of 133 | 55 of 55 | equal | equal | kept |
| 0.4.0 Era II | 5 | 189 of 189 | 149 of 149 | equal | equal | kept |

For the last two the script counts more after loading than it finds in the bags and crates of the file, because it does not know fuel in fires, latex in cups, built-in crucibles and gears, hoses and cables.

- The original is copied to `<name>.v<format>-original` before the first save in the new format.
- Older 48 V cables have no posts in the file. They join the first pair at both ends, which is what they did.
- 0.4.0 cannot open worlds saved by 0.5.0. It says so and leaves the file alone.
- `test_a_world_of_the_last_version_moves_on` repeats the step from 0.4.0 in every run of the tests, with a world that holds every machine of that version.
- Broken files are refused: boards with impossible wires, trains off the track (`test_a_board_from_a_broken_file_is_refused`, `test_trains_survive_a_save_and_bad_ones_are_refused`).
- No personal world was changed; only copies were opened.
