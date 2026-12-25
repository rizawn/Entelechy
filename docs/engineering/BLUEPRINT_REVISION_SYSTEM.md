# Revisions

A draft may be anything. A revision was tested, and never changes.

## Closing

`SheetDesigns.freeze` closes a draft when the rules have no hard finding, there is at least one test, and all tests pass. The revision keeps its own copy of drawing, tests and result. A draft that did not change since the last one makes no new revision.

The number only grows. When 40 are kept, the oldest one that nobody uses makes room; when all are used, no new one can be closed and the page says so.

## Who uses which

- A **module** names its revision. Closing revision 4 of an adder changes nothing in a drawing that uses revision 3. The page offers to change over, and then that drawing has to pass its tests again.
- A **board** carries `from`, `rev` and `fp`. Its copper is its own.
- A **finished board** in a housing is an item of that board design. Nothing at the desk reaches it.

A revision in use cannot be deleted; `rev_used` finds other drawings and boards.

## When something below has changed

After loading, `settle` works out the fingerprint of every revision again. If a component or a blueprint inside it is not what it was, the revision is marked "old": it can be looked at, boards already made go on working, but no new board and no module is made of it before it is tested again.

## Side by side

`compare` lists what differs between two drawings: parts, joins, signals, tests, what they draw, how much room they take. Moving a part is no difference.

## A design that is missing

A save or a plan can name a board whose design is not there. The board then stays in its housing, does nothing and says so. Taking in a file with that very design brings it back (`Designs.lost`, `take`).
