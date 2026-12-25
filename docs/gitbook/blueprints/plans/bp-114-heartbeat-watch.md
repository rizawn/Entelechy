# BP-114 Heartbeat watch

Knows who is there, who is gone, and who answers but has stopped thinking.

| | |
|---|---|
| Identifier | `BP-114` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Data cable](../../items/electronics/data_cable.md), [Control station](../../items/electronics/control_station.md) |

## What it is good for

- The first page of every control room

## Limits

A controller that was stopped by hand does not answer at all. STALE means it answers and its count stands still.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds without a beat | 3 | 2 to 30 |

## The plan

With its usual settings:

```
unit WATCH plc 1
node PUMP 2
node MILL 3
num WAS_P
num WAS_M
num ONLINE
bit STALE_P
bit STALE_M
STILL_P on 3s if PUMP.N_BEAT == WAS_P
STILL_M on 3s if MILL.N_BEAT == WAS_M
WAS_P = PUMP.N_BEAT
WAS_M = MILL.N_BEAT
STALE_P = valid(PUMP) & STILL_P
STALE_M = valid(MILL) & STILL_M
ONLINE = 0
ONLINE = ONLINE + 1 if valid(PUMP) & !STILL_P
ONLINE = ONLINE + 1 if valid(MILL) & !STILL_M
show ONLINE "Controllers at work"
alarm PUMP_GONE if !valid(PUMP) "The pump house does not answer"
alarm MILL_GONE if !valid(MILL) "The mill does not answer"
alarm PUMP_HANGS if STALE_P "The pump house answers, but it stands still"
alarm MILL_HANGS if STALE_M "The mill answers, but it stands still"
unit PUMP plc 2
num N_BEAT
switch HANG "Hold the beat, to try the watch"
N_BEAT = N_BEAT + 1 if rise(SECOND) & !HANG
unit MILL plc 3
num N_BEAT
switch HANG "Hold the beat, to try the watch"
N_BEAT = N_BEAT + 1 if rise(SECOND) & !HANG

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Both are there**
  `wait=6 ONLINE?2 PUMP_GONE?0 MILL_HANGS?0`
- **One is gone**
  `wait=5 PUMP.net=0 wait=4 ONLINE?1 PUMP_GONE?1 PUMP_HANGS?0 PUMP.net=1 wait=3 ONLINE?2 PUMP_GONE?0`
- **One hangs**
  `wait=5 MILL.HANG=1 wait=3 wait=3 ONLINE?1 MILL_HANGS?1 MILL_GONE?0`
- **Late is not gone**
  `wait=5 PUMP.lose=2 wait=1 ONLINE?2`

[All plans](README.md)
