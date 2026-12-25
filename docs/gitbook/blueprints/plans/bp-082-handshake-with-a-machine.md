# BP-082 Handshake with a machine

One order, one start, one answer. An order is never done twice because a signal came twice.

| | |
|---|---|
| Identifier | `BP-082` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Input module](../../items/electronics/plc_inputs.md), [Output module](../../items/electronics/plc_outputs.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Orders to a robot or a press

## Limits

ORDER is a number that goes up with each new order. The machine answers DONE once for each. If READY or DONE does not come in time the order is kept and FAILED is raised; RETRY gives the same order again.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Has to be done within, seconds | 30 | 2 to 600 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in READY 1.1
in DONE 1.2
in RETRY 1.3
in REQUEST 1.4
out START 2.1
out BUSY 2.2
out FAILED 2.3
keep num ORDER
keep num FINISHED
num WAITING
ORDER = ORDER + 1 if rise(REQUEST) & ORDER - FINISHED < 9
WAITING = ORDER - FINISHED
sequence JOB if WAITING > 0 & READY & !FAILED reset if rise(RETRY)
step CALL do START, BUSY then WORK when !READY fail after 5s
step WORK do BUSY then CLOSE when rise(DONE) fail after 30s
step CLOSE then end when JOB.time > 0
FINISHED = FINISHED + 1 if rise(CLOSE)
FAILED set if JOB.fault
FAILED reset if rise(RETRY)
show ORDER "Orders"
show FINISHED "Done"
alarm LATE if FAILED "The machine does not answer"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One after the other**
  `READY=1 REQUEST^2 ORDER?2 START?1 READY=0 START?0 DONE^ wait=0.5 FINISHED?1 BUSY?0 READY=1 wait=0.3 START?1 READY=0 DONE^ wait=0.5 FINISHED?2 READY=1 wait=1 START?0`
- **An answer too many**
  `READY=1 DONE^3 FINISHED?0 REQUEST^ READY=0 DONE=1 wait=1 DONE=0 DONE^ wait=0.5 FINISHED?1`
- **No answer, once more**
  `READY=1 REQUEST^ READY=0 wait=31 FAILED?1 FINISHED?0 READY=1 RETRY^ wait=0.5 START?1 FAILED?0 READY=0 DONE^ wait=0.5 FINISHED?1`
- **Power cut while it works**
  `READY=1 REQUEST^ READY=0 off=2 FINISHED?0 READY=1 wait=0.5 START?1`

[All plans](README.md)
