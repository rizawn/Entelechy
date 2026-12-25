# BP-094 Panel for a machine

Everything about one machine on a screen: what it does, what is wrong, and four keys.

| | |
|---|---|
| Identifier | `BP-094` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Operator screen](../../items/electronics/hmi_panel.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Beside every press and furnace

## Limits

What is asked for goes through the rules of the program; the panel by itself moves nothing. Is the panel off, the machine goes on as it was told. SET_BATCH outside its limits is not taken.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in RUNNING 1.1
in M_FAULT 1.2
in INPUT 1.3
in SPACE 1.4
in DONE 1.5
out ENABLE 2.1
out HOLD 2.2
key GO "Start"
key HALT "Stop"
switch BATCH_ON "Stop after a batch"
set SET_BATCH 1..500 = 20 "Pieces in a batch"
bit ON
keep num MADE
num BATCH
num STATE
MADE = MADE + 1 if rise(DONE)
BATCH = BATCH + 1 if rise(DONE)
BATCH = 0 if rise(GO) & !ON
ON = (GO | ON) & !HALT & !M_FAULT & !(BATCH_ON & BATCH >= SET_BATCH)
ENABLE = ON
HOLD = !ON
STATE = 0
STATE = 1 if ON & RUNNING
STATE = 2 if ON & !INPUT
STATE = 3 if ON & !SPACE
STATE = 4 if M_FAULT
show STATE "0 off, 1 runs, 2 no material, 3 full, 4 fault"
show MADE "Made"
show BATCH "In this batch"
lamp RUNNING "Runs"
alarm BROKEN if M_FAULT "The machine reports a fault"
alarm EMPTY if ON & !INPUT "No material"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Start and stop**
  `INPUT=1 SPACE=1 GO^ ENABLE?1 RUNNING=1 STATE?1 HALT^ ENABLE?0 HOLD?1 STATE?0`
- **A batch**
  `INPUT=1 SPACE=1 SET_BATCH=3 BATCH_ON=1 GO^ DONE^3 ENABLE?0 BATCH?3 GO^ ENABLE?1 BATCH?0`
- **Wrong number**
  `SET_BATCH=9999 SET_BATCH?500`
- **What is wrong**
  `INPUT=0 SPACE=1 GO^ STATE?2 EMPTY?1 M_FAULT=1 STATE?4 ENABLE?0`

[All plans](README.md)
