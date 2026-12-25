# BP-088 Reject station

What the reader does not know as good goes the other way.

| | |
|---|---|
| Identifier | `BP-088` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Item reader](../../items/electronics/item_reader.md), [Route gate](../../items/logistics/route_gate.md) |

## What it is good for

- Boards that did not pass
- Foreign pieces on a belt

## Limits

GOOD_CLASS is CLASS0 of an item reader set to the good piece. GOOD_ROUTE and BAD_ROUTE go to ROUTE0 and ROUTE1 of a gate. When the way for bad ones is full the piece waits: nothing bad ever goes on.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Alarm after so many bad ones in a row | 3 | 1 to 20 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in VALID 1.1
in GOOD_CLASS 1.2
in GOOD_ROOM 1.3
in BAD_ROOM 1.4
out GOOD_ROUTE 2.1
out BAD_ROUTE 2.2
out ALARM 2.3
keep num GOOD
keep num BAD
num ROW
LOOKED on 200ms if VALID
GOOD_ROUTE = LOOKED & GOOD_CLASS & GOOD_ROOM
BAD_ROUTE = LOOKED & !GOOD_CLASS & BAD_ROOM
GOOD = GOOD + 1 if rise(GOOD_ROUTE)
BAD = BAD + 1 if rise(BAD_ROUTE)
ROW = ROW + 1 if fall(BAD_ROUTE)
ROW = 0 if GOOD_ROUTE | ACK
ALARM = ROW >= 3
show GOOD "Good"
show BAD "Bad"
alarm FULL if LOOKED & !GOOD_CLASS & !BAD_ROOM "No room for bad pieces"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Good and bad**
  `GOOD_ROOM=1 BAD_ROOM=1 GOOD_CLASS=1 VALID=1 wait=2.5 GOOD_ROUTE?1 BAD_ROUTE?0 VALID=0 GOOD_CLASS=0 VALID=1 wait=2.5 BAD_ROUTE?1 GOOD_ROUTE?0 GOOD?1 BAD?1`
- **Bad way full**
  `GOOD_ROOM=1 BAD_ROOM=0 VALID=1 GOOD_CLASS=0 wait=3 BAD_ROUTE?0 GOOD_ROUTE?0 FULL?1`

[All plans](README.md)
