# Circuits that are not in the book | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

If thirty blueprints work, that may be because the game knows them. These circuits it does not know. They went the whole way: drawing, rules, tests, revision, copper, a board, a housing with 24 V, keys and lamps or a tank.

| Asked for | Circuit | At work |
|---|---|---|
| An original combinational circuit | two times two bits, multiplied | 3 x 2 and 3 x 3 on the lamps of a panel |
| A composite module | a voter for two of three, used twice in a second drawing | tested on all 64 rows |
| A sequential circuit | a light that goes round red, green, amber out of two flip-flops | four steps by a key |
| A sensor interface of one's own | a window: low, right, high and broken | a level sensor on a tank |
| A changed industrial control | BP-024 with a night switch | fills a tank by day, waits at half at night |
| A board of several modules | gate keeper: window, voter, input conditioner, counter, relay driver | keys, tank, four lamps and a contact |

All in `tests/test_era5_custom.gd`. The tester (`SheetBench`), the solver and the machines are the ones that the book uses; there is no second way for official blueprints. A search of the scripts for the numbers BP-001 to BP-030 finds them in the book itself, in the goals and in two comments, and in nothing that simulates.

## Changing a blueprint

A copy from the book is a drawing like any other. The night switch above was made by changing its text; it passes the tests of the book as well as the new one. The book itself cannot be changed.
