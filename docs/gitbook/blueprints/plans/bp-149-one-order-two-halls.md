# BP-149 One order, two halls

Splits an order between two halls by what each can do, and gives to the other what one cannot finish.

| | |
|---|---|
| Identifier | `BP-149` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Memory module](../../items/materials/plc_memory.md), [Control station](../../items/electronics/control_station.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Two presses in two halls

## Limits

Made is counted where it is made. If both halls stand, the order waits and says so.

## The plan

With its usual settings:

```
unit OFFICE plc 1
node ONE 2
node TWO 3
set AMOUNT 1..500 = 20 "Pieces"
key ORDER "Make them"
keep num WANTED
keep num MADE_1
keep num MADE_2
num OPEN
bit HERE_1
bit HERE_2
WANTED = WANTED + AMOUNT if rise(ORDER)
MADE_1 = ONE.N_MADE if valid(ONE)
MADE_2 = TWO.N_MADE if valid(TWO)
OPEN = max(WANTED - MADE_1 - MADE_2, 0)
HERE_1 = valid(ONE) & ONE.READY
HERE_2 = valid(TWO) & TWO.READY
num TO_1
num TO_2
TO_1 = 0
TO_2 = 0
TO_1 = OPEN if HERE_1 & !HERE_2
TO_2 = OPEN if HERE_2 & !HERE_1
TO_1 = (OPEN + 1) / 2 if HERE_1 & HERE_2
TO_2 = OPEN / 2 if HERE_1 & HERE_2
ONE.N_TARGET = MADE_1 + TO_1
TWO.N_TARGET = MADE_2 + TO_2
show OPEN "Still to make"
show MADE_1 "Made in the first hall"
show MADE_2 "Made in the second hall"
alarm NOBODY if OPEN > 0 & !HERE_1 & !HERE_2 "Neither hall can make it"
unit ONE plc 2
switch READY "Ready"
num N_TARGET
keep num N_MADE
TICK on 1s if READY & N_MADE < N_TARGET & !TICK
N_MADE = N_MADE + 1 if TICK
unit TWO plc 3
switch READY "Ready"
num N_TARGET
keep num N_MADE
TICK on 1s if READY & N_MADE < N_TARGET & !TICK
N_MADE = N_MADE + 1 if TICK

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Both**
  `ONE.READY=1 TWO.READY=1 wait=1 ORDER^ wait=18 OPEN?0 ONE.N_MADE?>8 TWO.N_MADE?>8`
- **One stops**
  `ONE.READY=1 TWO.READY=1 wait=1 ORDER^ wait=5 TWO.READY=0 wait=30 OPEN?0 ONE.N_MADE?>12`
- **One is cut off and comes back**
  `ONE.READY=1 TWO.READY=1 wait=1 ORDER^ wait=5 TWO.net=0 wait=8 TWO.net=1 wait=20 OPEN?0`
- **Nobody**
  `wait=1 ORDER^ wait=2 NOBODY?1 OPEN?20`

[All plans](README.md)
