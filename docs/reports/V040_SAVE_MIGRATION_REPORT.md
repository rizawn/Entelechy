# Saves in 0.4.0

Format 5. New: concrete sites, changed ground, the second layer of patches, cells and sides of the new machines, counters of the new goals.

Copies of real saves were opened, run for ten seconds, saved and opened again (`build/v035/oldsave.gd`, headless).

| Save | Format | Machines | Parts | Items | Run, saved, opened again | Original |
|---|---|---|---|---|---|---|
| 0.1.0, a line | 1 | 5 of 5 | 0 | equal | equal | kept |
| 0.1.0, played | 1 | 6 of 6 | 0 | equal | equal | kept |
| 0.2.0 | 1 | 5 of 5 | 0 | equal | equal | kept |
| a personal world, copy | 2 | 6 of 6 | 0 | equal | equal | kept |
| 0.3.0 career | 2 | 23 of 23 | 20 of 20 | equal | equal | kept |
| 0.3.5 career | 3 | 42 of 42 | 35 of 35 | equal | equal | kept |
| 0.3.6 Era 1.5 | 4 | 133 of 133 | 55 of 55 | equal | equal | kept |

For the 0.3.6 world the script counts more after loading than it finds in the bags and crates of the file, because it does not know fuel in fires, latex in cups, built-in crucibles and gears, hoses and cables. Those are exactly the differences: coal 23, latex 16, crucible 1, cup 2, gears 4, hoses 12, cables 33.

- The original is copied to `<name>.v<format>-original` before the first save in the new format.
- Older worlds keep their terrain and every id. The new patches lie in a second layer, only where the player has not been.
- 0.3.6 cannot open worlds saved by 0.4.0. It says so and leaves the file alone.
- No personal world was changed; only copies were opened.
