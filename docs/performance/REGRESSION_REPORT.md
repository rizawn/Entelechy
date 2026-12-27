# Regression

| Check | Result |
|---|---|
| Whole suite on the code of the export (`f234642`; later commits changed only documents) | 585 passed, 0 failed, 82 of 82 parts clean, 838 s |
| Checksum of the state after 4800 ticks, 3 worlds, against 1.0.1 | identical |
| Exported exe, played world of 517 machines: play, save, close, start, compare | 0 failed; boards, programs, train, water, steam, batteries as saved |
| Exported exe, steam works of 1000 machines with material | 0 failed; 970 runs of the crushers in 41 s, 1000 in 42 s after the restart |
| World saved by the exe of 1.0.2, opened in 1.0.1 | opens and runs |
| Pictures of both versions side by side, preset Laptop | the same but for shadow edges, glow and farther trees |
| Half an hour without a pause, 517 machines | nothing grew, nothing slowed down, see FACTORY_STRESS_TEST.md |

New tests: the preset of the first start, a setting an old file does not know, the line of frame times, the map (rests the world, same deposits on the thread), the Factory list, the stage of the player. No expected result of an older test was changed.

## Found on the way

- A thread of my own for loading pictures crashed the game at its end. Replaced before anything was exported.
- Trees seen from above lost their shape on Laptop and Performance. Put back.
- The first 300 frames after a works of 100 machines is set up hold a few slower frames (99 % at 38 instead of 33 ms). From the second 300 on 1.0.2 is ahead: 26 against 33 ms.
- "era 3, 500 machines" seemed hardly better at first. Two more pairs showed 34 to 27 ms, with better slowest frames.
- The measuring scripts print "resources still in use" when they end, in 1.0.1 as in 1.0.2. The exported game does not.

## Not done

- No person has played this version.
- No independent review: SENTINEL did not take part.
- RTX 5060, AMD and other Intel units, a real 1440p or 4K screen: not tested.
