# BP-118 Two ways to one motor

Two nodes at two cables hold the same contactor. The second takes over when the first is silent, and never both at once.

| | |
|---|---|
| Identifier | `BP-118` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Fieldbus node](../../items/electronics/bus_node.md), [Data hub](../../items/electronics/data_hub.md), [Contactor](../../items/electrical/contactor.md) |

## What it is good for

- Pumps that must not stand because of a cable

## Limits

It takes about three seconds to change over: first the silent node has to have let go by itself. It goes back after ten good seconds.

## The plan

With its usual settings:

```
unit HEAD plc 1
node MAIN 7
node SPARE 8
switch RUN "Motor"
bit ON_SPARE
num LINK
GONE on 1s if !valid(MAIN)
STEADY on 10s if valid(MAIN)
ON_SPARE set if GONE & valid(SPARE)
ON_SPARE reset if STEADY
LET on 1s if !ON_SPARE & valid(MAIN)
MAIN.OUT1 = RUN & LET
SPARE.OUT1 = RUN & ON_SPARE & !valid(MAIN) | RUN & ON_SPARE & !LET
LINK = 0
LINK = 1 if valid(MAIN) & !ON_SPARE
LINK = 2 if valid(SPARE) & ON_SPARE
show LINK "Cable in use, 0 for none"
alarm ONE_LEFT if !valid(MAIN) | !valid(SPARE) "Only one cable is left"
alarm NONE if LINK == 0 "Nobody reaches the motor"
unit MAIN bus 7
unit SPARE bus 8

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The first**
  `RUN=1 wait=3 MAIN.OUT1?1 SPARE.OUT1?0 LINK?1`
- **It takes over**
  `RUN=1 wait=3 MAIN.net=0 wait=6 MAIN.OUT1?0 SPARE.OUT1?1 LINK?2 ONE_LEFT?1`
- **And back**
  `RUN=1 wait=3 MAIN.net=0 wait=6 MAIN.net=1 wait=5 SPARE.OUT1?1 MAIN.OUT1?0 wait=9 MAIN.OUT1?1 SPARE.OUT1?0`
- **Both gone**
  `RUN=1 wait=3 MAIN.net=0 SPARE.net=0 wait=5 LINK?0 NONE?1 MAIN.OUT1?0 SPARE.OUT1?0`

[All plans](README.md)
