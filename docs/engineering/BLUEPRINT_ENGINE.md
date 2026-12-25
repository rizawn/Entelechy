# Blueprint engine

A blueprint is a drawing written as text, with settings, tests and a few words. `BlueprintBook` reads it; from there on it is a drawing like any other.

```
"BP-005": name, tier, stage, purpose, use, limits,
  params   make: transistors / NAND chips / its own chip
  rule     what settings do not go together, and why
  caps     how far a setting may go with another one
  make     the text of the drawing, with ?setting=value, @loops and {sums}
  tests    name, table or steps, volts
```

## What happens to a setting

1. `BlueprintBook.values` puts every setting into its bounds; unknown ones are dropped.
2. `rule` says no in words when two settings do not go together.
3. `SheetText.read` fills in the text: lines for other settings fall away, loops are written out, sums are worked out.
4. The result is an ordinary drawing. It is kept while the game runs, so asking twice costs nothing.

Nothing in the text can do more than place parts and join nets. The sums know whole numbers, `+ - * / %`, comparisons and names of settings, no functions.

## Using one

- **Look:** the library shows drawing, settings, bill, tests and what it is good for.
- **Take a copy:** a draft of one's own, with the tests. From then on it has nothing to do with the book.
- **As a module:** `m:BP-005` with settings. A blueprint has no revisions; a new version of the game that changes one makes revisions that contain it "old" (see [BLUEPRINT_REVISION_SYSTEM](BLUEPRINT_REVISION_SYSTEM.md)).

## No privilege

`EraFiveGoals.proves` compares signals and tests. A player who draws an XOR in a way the book does not know has proved an XOR.

## Speed

The largest blueprint, BP-024 to BP-030, is checked with all tests in 40 to 210 ms and laid out as a board in under 300 ms on the server of the project. Figures in `docs/reports/V070_PERFORMANCE_REPORT.md`.
