# BP-201 Additive bracket job

Prints an angle, as full inside as it has to be.

| | |
|---|---|
| Identifier | `BP-201` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [Polymer printer](../../items/manufacturing/polymer_printer.md), [Printing wire](../../items/materials/print_wire.md) |

## What it is good for

- Light brackets
- The first piece, before a hundred are cut

## Limits

It takes the wire the drawing needs, no more and no less, and about two seconds for each cubic centimetre. Half full saves a third of the wire and bears less.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Width, mm | 60 | 40 to 200 |
| Height, mm | 50 | 40 to 200 |
| Thickness, mm | 6 | 3 to 20 |
| Full inside, % | 40 | 10 to 100 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit P printer
wire
make bracket polymer width=60 height=50 thickness=6 holes=2 hole=6 edge=12
print 40

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A bracket out of wire**
  `STOCK=print_wire*40 P.START^ wait=900 OUT?1 STOCK?<40 P.KJ?>5`
- **No wire: it does not begin**
  `P.START^ wait=5 P.ALARM?1 OUT?0`
- **A short failure does no harm**
  `STOCK=print_wire*40 P.START^ wait=5 P.POWER=0 wait=10 P.POWER=1 wait=900 OUT?1 P.GOOD?1`

[All plans](README.md)
