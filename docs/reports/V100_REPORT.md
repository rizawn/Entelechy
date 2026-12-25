# 1.0.0 Genesis: what was done

**Class: built. Not GENESIS RELEASE VERIFIED.** Nobody has played it, the full run of all suites is open, no independent review has come in. The Founder decided on 2026-12-25 to build everything first and to review together on the main PC.

Branch `release/v1.0.0-genesis`, cut from `dev/v0.9.5-integration`. No new machine, part or recipe. Counts: `docs/qa/V100_INVENTORY.md`.

## New

- **BP-211 to BP-250**, 40 whole works. With them the book has 250 blueprints: 70 circuits, 180 plans.
- **A works is a text** (`SiteText`): what stands where, how it is set, what joins it, and its programs. It becomes the same plan a player draws from the world, costs the same and is built by the same rules. Nothing about a works is written into the game's code.
- **A trial of a whole works** (`SiteBench`): a world of its own, with ground, river or lake, run by the same simulation. It is saved and read again in the middle of many tests. It takes nothing from the player's world and leaves nothing in it.
- **In the game:** the bag and the design desk list the works, with ground, size, cost, what is missing and designs that are not finished. The desk tries them a little in every frame.
- **Building in rounds:** what the bag pays for is built, the rest later in the same place. Without this no survival player could build a works bigger than one bag.
- One stage more in the journal, Genesis, with 4 goals.

## Faults found and mended

| Fault | Since | How it was found | Now | Test |
|---|---|---|---|---|
| A direct current switch tied the other way round wrote volts below zero, and the world could not be read again | 0.6.0 | save test of BP-233 and others | written without a sign; older worlds with it are read | `test_a_switch_the_other_way_round` |
| A wire at ON of an oil pump or an air compressor was never read, and READY was put on the wrong post | 0.9.0 | BP-246, BP-247 | both work | `test_pump_compressor_and_press_listen` |
| END of a hydraulic press never came: it waited for more way than the piece leaves | 0.9.0 | BP-246 | END means: through the piece | same |
| BP-049, 052, 058, 061, 062 failed at some of their settings | 0.7.5 | every value of every setting | corrected | `sheet_test.gd` |
| A plan did not remember which design a machine tool, assembly bench or gauge works after, nor the memory module | 0.9.0 | BP-248, BP-249, BP-242 | remembered | `test_what_stands_is_what_was_written` |
| BP-035, 037, 054, 062 and 064 found no board by themselves: parts stood too close for that many wires, on a large board as well | 0.7.5 | writing the GitBook | tried again with more room between the parts | `test_crowded_boards_find_a_way` |
| The largest reinforced board, 200 by 140 steps, could never be laid by itself: the core took no more than 160 by 120 | 0.7.0 | the same | the core takes 200 by 140 | same |
| Three old tests expected things that later versions had changed on purpose | 0.8.0 | running them | corrected | `test_plans`, `test_era4_work`, `test_items` |

## Checks run on this server without a window

| Check | Result |
|---|---|
| BP-211 to BP-250, every test of each at the usual settings | 111 of 111 |
| BP-001 to BP-070, a board laid out by itself | 67 of 67; BP-031, 040 and 070 are modules and have no board |
| `test_v100_works` | 12 of 12 |
| `test_items` | 12 of 12, after two corrections of the test itself |
| `test_save` | 17 of 17 |
| `test_view` | 12 of 12 |
| `test_plans`, `test_era2_civil`, `test_era3_use`, `test_era4_work`, `test_v090_world`, `test_v095_whole` | 5, 12, 10, 6, 8, 3: all passed. Run before the last change to the boards |
| `test_audit`, part 1 of 5 | 3 of 3. Part 4 did not end within 110 s: no result |
| Native, Debug and Release build | 13 of 13 |
| GitBook | written without an error, 26820 links, none broken |
| **All suites together** | **NOT RUN** |

## Gates

| Gate | State |
|---|---|
| G0 preservation | committed, older branches untouched, the main tree untouched. Only on this PC: nothing was pushed |
| G1 architecture | done |
| G2 native | built again after the limit of the boards was raised, 13 of 13 |
| G3 content | every goal can be reached by the registries. Not played |
| G4 blueprint | 250 of 250 have passed their own tests at usual settings. BP-071 to BP-210 also at both ends of each setting; of BP-211 to BP-250 only some settings were changed |
| G5 conservation | tested in small lines. No long run |
| G6 water | by the tests of the works. Not played |
| G7 survival | NOT RUN |
| G8 save | in tests, without the exported game. Worlds of a player from the old PC NOT RUN |
| G9 performance | NOT RUN |
| G10 presentation | NOT RUN: nothing since 0.7.5 was looked at in a window |
| G11 review | pending, no finding came in |
| G12 release | exe made, NOT RUN. See the changelog and `docs/review/MAIN_PC_REVIEW.md` |

## Left out, to be decided

- Industrial Challenge and worlds with a chosen starting age. The directive names them and forbids inventing modes without approval.
- `LICENSE.txt` is on the old PC only.

## How to run it again

```
godot --headless --path entelechy -s res://tests/site_all.gd -- BP-213 BP-224@units=3
godot --headless --path entelechy -s res://tests/site_trace.gd -- BP-250 0
powershell -File scripts/server/run_tests.ps1 -Suite test_v100_works.gd
```
