# BP-119 Who may give orders

A machine that two places want to run. Who asks first has it for as long as he keeps asking; then it is the other's turn.

| | |
|---|---|
| Identifier | `BP-119` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Data cable](../../items/electronics/data_cable.md) |

## What it is good for

- A crane between two halls
- Control room and the panel at the machine

## Limits

The lease ends some seconds after the last word of its owner, so a dead controller blocks nobody. A command of someone else is not heard at all.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds a lease lasts without a word | 3 | 1 to 60 |

## The plan

With its usual settings:

```
unit MACHINE plc 1
node A 2
node B 3
num N_OWNER
num REFUSED
bit RUN
HELD_A off 3s if valid(A) & A.WANT & N_OWNER == 1
HELD_B off 3s if valid(B) & B.WANT & N_OWNER == 2
N_OWNER = 0 if N_OWNER == 1 & !HELD_A | N_OWNER == 2 & !HELD_B
N_OWNER = 1 if N_OWNER == 0 & valid(A) & A.WANT
N_OWNER = 2 if N_OWNER == 0 & valid(B) & B.WANT
RUN = N_OWNER == 1 & A.GO & valid(A) | N_OWNER == 2 & B.GO & valid(B)
REFUSED = REFUSED + 1 if rise(A.GO & N_OWNER != 1) | rise(B.GO & N_OWNER != 2)
show N_OWNER "Who has it"
lamp RUN "Runs"
unit A plc 2
node MACHINE 1
switch WANT "Ask for it"
switch GO "Run"
bit MINE
MINE = valid(MACHINE) & MACHINE.N_OWNER == 1
lamp MINE "It is ours"
unit B plc 3
node MACHINE 1
switch WANT "Ask for it"
switch GO "Run"
bit MINE
MINE = valid(MACHINE) & MACHINE.N_OWNER == 2
lamp MINE "It is ours"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **First come**
  `wait=1 A.WANT=1 wait=1 N_OWNER?1 A.MINE?1 B.WANT=1 B.GO=1 wait=2 N_OWNER?1 RUN?0 REFUSED?1 A.GO=1 wait=1 RUN?1`
- **Given back**
  `wait=1 A.WANT=1 wait=1 B.WANT=1 A.WANT=0 wait=3 wait=2 N_OWNER?2 B.MINE?1`
- **The owner dies**
  `wait=1 A.WANT=1 A.GO=1 wait=1 B.WANT=1 RUN?1 A.net=0 wait=3 RUN?0 wait=3 wait=1 N_OWNER?2`
- **Back too late**
  `wait=1 A.WANT=1 wait=1 B.WANT=1 A.net=0 wait=3 wait=4 A.net=1 wait=2 N_OWNER?2 A.MINE?0`

[All plans](README.md)
