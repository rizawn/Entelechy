# BP-203 Additive prototype jig

A plate with holes that shows where to drill, printed and then measured before anybody trusts it.

| | |
|---|---|
| Identifier | `BP-203` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [Polymer printer](../../items/manufacturing/polymer_printer.md), [Measuring station](../../items/power/measuring_station.md), [CNC mill](../../items/manufacturing/cnc_mill.md) |

## What it is good for

- Jigs for small runs

## Limits

It has the same holes as the part it is for; if the drawing of the jig changes, the station sends it back. Polymer wears: it is good for a hundred parts, not for ten thousand.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Width, mm | 120 | 60 to 200 |
| Height, mm | 80 | 60 to 200 |
| Hole, mm | 9 | 5 to 20 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit P printer
wire
make plate polymer width=120 height=80 thickness=8 holes=4 hole=9 edge=20
to TRAY
print 80
unit G gauge
make plate polymer width=120 height=80 thickness=8 holes=4 hole=9 edge=20
from TRAY
check

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Printed and found good**
  `STOCK=print_wire*40 G.START=1 P.START^ wait=900 OUT?1 G.PASS?1`
- **Something else on the table**
  `TRAY=copper_plate G.START=1 wait=10 BIN?copper_plate*1 OUT?0 G.REJECT?1`
- **The printer lost its zero**
  `STOCK=print_wire*40 P.ZERO=60 G.START=1 P.START^ wait=900 OUT?0 BIN?misfit_part*1`

[All plans](README.md)
