# BP-120 A job is done once

One gives jobs, one does them. Every job has a number, and whatever gets lost on the way, no job is done twice and none is forgotten.

| | |
|---|---|
| Identifier | `BP-120` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Memory module](../../items/materials/plc_memory.md), [Data cable](../../items/electronics/data_cable.md) |

## What it is good for

- Under every other plan with jobs in it

## Limits

One job at a time. Both need a memory module: the numbers must outlast a loss of current.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds a job takes here | 3 | 1 to 60 |

## The plan

With its usual settings:

```
unit BOSS plc 1
node WORK 2
key ORDER "New job"
keep num JOB
num STATE
STATE = 0
STATE = 1 if JOB > 0 & WORK.N_ACK != JOB
STATE = 2 if JOB > 0 & WORK.N_ACK == JOB & WORK.N_DONE != JOB
STATE = 3 if JOB > 0 & WORK.N_DONE == JOB
JOB = JOB + 1 if rise(ORDER) & (STATE == 0 | STATE == 3)
WORK.N_JOB = JOB
show JOB "Job"
show STATE "0 none, 1 sent, 2 in work, 3 done"
LOST on 10s if STATE == 1
alarm NO_WORKER if LOST "Nobody takes the job"
unit WORK plc 2
num N_JOB
keep num N_ACK
keep num N_DONE
keep num PIECES
N_ACK = N_JOB if N_JOB > N_ACK & N_ACK == N_DONE
READY on 3s if N_ACK > N_DONE
PIECES = PIECES + 1 if READY
N_DONE = N_ACK if READY
show PIECES "Made"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Once through**
  `wait=1 ORDER^ wait=1 STATE?2 wait=3 wait=2 STATE?3 WORK.PIECES?1`
- **No second before the first is done**
  `wait=1 ORDER^ ORDER^ ORDER^ wait=3 wait=3 JOB?1 WORK.PIECES?1`
- **Lost words**
  `wait=1 WORK.lose=3 ORDER^ BOSS.lose=4 wait=3 wait=6 STATE?3 WORK.PIECES?1`
- **The current goes in the middle**
  `wait=1 ORDER^ wait=3 wait=2 WORK.PIECES?1 save wait=3 JOB?1 WORK.PIECES?1 STATE?3 ORDER^ wait=3 wait=3 WORK.PIECES?2`
- **Cut off, then back**
  `wait=1 WORK.net=0 ORDER^ wait=12 NO_WORKER?1 STATE?1 WORK.net=1 wait=3 wait=3 STATE?3 WORK.PIECES?1`

[All plans](README.md)
