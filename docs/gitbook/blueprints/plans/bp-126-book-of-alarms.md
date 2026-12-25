# BP-126 Book of alarms

Every alarm of the works with its number, in the order they came: those that are there now, those nobody has seen, and the last twenty of all.

| | |
|---|---|
| Identifier | `BP-126` |
| Kind | Networks and control rooms: Program of a controller |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Memory module](../../items/materials/plc_memory.md), [Signal tower](../../items/electronics/signal_tower.md) |

## What it is good for

- A control room with more than one hall

## Limits

Twenty entries, then the oldest goes. ACK marks them as seen, it repairs nothing. The horn is quiet once all are seen.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node HALL 2
node YARD 3
node DOOR 4
bit HORN
keep list BOOK 20
num ACTIVE
num UNSEEN
alarm A101 if valid(HALL) & HALL.FIRE "101 Fire in the hall"
alarm A102 if valid(HALL) & HALL.JAM "102 A jam on the line"
alarm A201 if valid(YARD) & YARD.LOW "201 The yard is short of ore"
alarm A901 if !valid(HALL) "901 The hall does not answer"
alarm A902 if !valid(YARD) "902 The yard does not answer"
BOOK shift 101 if rise(A101)
BOOK shift 102 if rise(A102)
BOOK shift 201 if rise(A201)
BOOK shift 901 if rise(A901)
BOOK shift 902 if rise(A902)
ACTIVE = 0
ACTIVE = ACTIVE + 1 if A101
ACTIVE = ACTIVE + 1 if A102
ACTIVE = ACTIVE + 1 if A201
ACTIVE = ACTIVE + 1 if A901
ACTIVE = ACTIVE + 1 if A902
UNSEEN = 0
UNSEEN = UNSEEN + 1 if A101.new
UNSEEN = UNSEEN + 1 if A102.new
UNSEEN = UNSEEN + 1 if A201.new
UNSEEN = UNSEEN + 1 if A901.new
UNSEEN = UNSEEN + 1 if A902.new
HORN = UNSEEN > 0
DOOR.OUT1 = HORN
page "Alarms"
show ACTIVE "There now"
show UNSEEN "Not seen yet"
plot BOOK "The last twenty"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **In their order**
  `HALL.JAM=1 HALL.FIRE=1 BOOK.1?101 BOOK.2?102 ACTIVE?2 HORN?1`
- **Seen, still there**
  `HALL.JAM=1 ACK=1 ACK=0 UNSEEN?0 HORN?0 ACTIVE?1`
- **Gone, not seen**
  `HALL.JAM=1 HALL.JAM=0 ACTIVE?0 UNSEEN?1 HORN?1 ACK=1 ACK=0 HORN?0 BOOK.1?102`
- **A hall that is silent has no fire**
  `HALL.FIRE=1 ACK=1 ACK=0 HALL=~ A101?0 A901?1 BOOK.1?901`
- **The book stays**
  `HALL.JAM=1 off=5 BOOK.2?102 HORN?1`

[All plans](README.md)
