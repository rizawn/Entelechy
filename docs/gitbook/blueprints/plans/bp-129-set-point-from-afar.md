# BP-129 Set point from afar

Someone in the control room wishes for another value. The machine takes it only within its limits and only when it is not run from beside it.

| | |
|---|---|
| Identifier | `BP-129` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Operator screen](../../items/electronics/hmi_panel.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Temperatures, speeds, levels of a hall far away

## Limits

The room sees TAKEN only when the machine really has the value. LOCAL at the machine always wins.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Least the machine takes | 100 | 0 to 400 |
| Most the machine takes | 800 | 500 to 900 |

## The plan

With its usual settings:

```
unit ROOM plc 1
node MILL 2
set WISH 0..1000 = 500 "Wish"
key SEND "Send it"
num N_NO
num N_WISH
num ANSWER
N_WISH = WISH if rise(SEND)
N_NO = N_NO + 1 if rise(SEND)
MILL.N_ASKED = N_WISH
MILL.N_NO = N_NO
ANSWER = 0
ANSWER = 1 if N_NO > 0 & MILL.N_SEEN != N_NO
ANSWER = MILL.N_SAID if N_NO > 0 & MILL.N_SEEN == N_NO
show ANSWER "1 on its way, 2 taken, 3 outside its limits, 4 run from beside it"
show MILL.N_TARGET "What the machine goes by"
unit MILL plc 2
switch LOCAL "Run from here"
num N_ASKED
num N_NO
num N_SEEN
num N_SAID
keep num N_TARGET = 300
bit NEW
NEW = N_NO != N_SEEN
N_SAID = 2 if NEW
N_SAID = 3 if NEW & (N_ASKED < 100 | N_ASKED > 800)
N_SAID = 4 if NEW & LOCAL
N_TARGET = N_ASKED if NEW & N_SAID == 2
N_SEEN = N_NO if NEW
show N_TARGET "Target"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Taken**
  `wait=1 WISH=200 SEND^ wait=2 ANSWER?2 MILL.N_TARGET?200`
- **Outside**
  `wait=1 WISH=850 SEND^ wait=2 ANSWER?3 MILL.N_TARGET?300`
- **Not from here**
  `wait=1 MILL.LOCAL=1 WISH=200 SEND^ wait=2 ANSWER?4 MILL.N_TARGET?300`
- **Lost on the way**
  `wait=1 WISH=200 MILL.net=0 SEND^ wait=3 ANSWER?1 MILL.net=1 wait=2 ANSWER?2 MILL.N_TARGET?200`

[All plans](README.md)
