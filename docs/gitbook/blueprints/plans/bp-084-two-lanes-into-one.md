# BP-084 Two lanes into one

Lets pieces of up to three lanes onto one belt in turns.

| | |
|---|---|
| Identifier | `BP-084` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Proximity sensor](../../items/electronics/proximity_sensor.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Three furnaces onto one belt

## Limits

One lane is let go until its piece has left it. The others follow in turn, so no lane waits for ever; one with nothing to give is passed over. A lane whose piece does not move is skipped after the time set.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Skipped after, seconds | 5 | 2 to 60 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in LANE0 1.1
in LANE1 1.2
in LANE2 1.3
in ROOM 1.4
out GO0 2.1
out GO1 2.2
out GO2 2.3
out STUCK 2.4
num TURN
num NOW
num BEFORE
bit FREE
TOO_LONG on 5s if NOW > 0 & NOW == BEFORE & !TOO_LONG
BEFORE = NOW
NOW = 0 if TOO_LONG | NOW == 1 & !LANE0 | NOW == 2 & !LANE1 | NOW == 3 & !LANE2
FREE = NOW == 0 & ROOM
NOW = 1 if FREE & LANE0 & (TURN == 0 | TURN == 1 & !LANE1 & !LANE2 | TURN == 2 & !LANE2)
NOW = 2 if FREE & LANE1 & NOW == 0 & (TURN == 1 | TURN == 2 & !LANE2 & !LANE0 | TURN == 0 & !LANE0)
NOW = 3 if FREE & LANE2 & NOW == 0 & (TURN == 2 | TURN == 0 & !LANE0 & !LANE1 | TURN == 1 & !LANE1)
TURN = NOW mod 3 if NOW > 0
GO0 = NOW == 1
GO1 = NOW == 2
GO2 = NOW == 3
STUCK set if TOO_LONG
STUCK reset if ACK
lamp STUCK "A lane does not move"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **In turns**
  `ROOM=1 LANE0=1 LANE1=1 LANE2=1 GO0?1 GO1?0 LANE0=0 wait=0.3 GO1?1 LANE0=1 LANE1=0 wait=0.3 GO2?1 LANE2=0 wait=0.3 GO0?1`
- **No room**
  `ROOM=0 LANE1=1 GO1?0 ROOM=1 GO1?1`
- **One does not move**
  `ROOM=1 LANE0=1 LANE1=1 GO0?1 wait=6 GO1?1 STUCK?1`

[All plans](README.md)
