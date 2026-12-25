# BP-083 Belt in zones

Four pieces of belt that only hand on when the next one is free: nothing ever pushes.

| | |
|---|---|
| Identifier | `BP-083` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Proximity sensor](../../items/electronics/proximity_sensor.md), [Machine interface](../../items/electronics/machine_interface.md), [Electric conveyor](../../items/electrical/electric_conveyor.md) |

## What it is good for

- A buffer before a slow machine

## Limits

A sensor at the end of each zone, a machine interface at each belt. A zone runs while it is empty or the one after it is free.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in PIECE0 1.1
in PIECE1 1.2
in PIECE2 1.3
in PIECE3 1.4
in NEXT_READY 1.5
in STOP 1.6
out RUN0 2.1
out RUN1 2.2
out RUN2 2.3
out RUN3 2.4
out FULL 2.5
RUN3 = !STOP & (!PIECE3 | NEXT_READY)
RUN2 = !STOP & (!PIECE2 | !PIECE3 & RUN3)
RUN1 = !STOP & (!PIECE1 | !PIECE2 & RUN2)
RUN0 = !STOP & (!PIECE0 | !PIECE1 & RUN1)
FULL = PIECE0 & PIECE1 & PIECE2 & PIECE3
lamp FULL "Full"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Fills from the end**
  `NEXT_READY=0 RUN0?1 RUN3?1 PIECE3=1 RUN3?0 RUN2?1 PIECE2=1 RUN2?0 PIECE1=1 RUN1?0 PIECE0=1 RUN0?0 FULL?1`
- **Moves up one by one**
  `PIECE0=1 PIECE1=1 PIECE2=1 PIECE3=1 NEXT_READY=1 RUN3?1 RUN2?0 PIECE3=0 RUN2?1 RUN1?0`
- **Stop**
  `STOP=1 RUN0?0 RUN1?0 RUN2?0 RUN3?0`

[All plans](README.md)
