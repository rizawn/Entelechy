# BP-202 Additive housing job

A box with walls of your thickness for a board of your size.

| | |
|---|---|
| Identifier | `BP-202` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [Polymer printer](../../items/manufacturing/polymer_printer.md), [Printing wire](../../items/materials/print_wire.md), [Polymer casing](../../items/materials/polymer_casing.md) |

## What it is good for

- Housings for controllers and sensors

## Limits

After half a minute without current the plate is cold and the print comes loose: that piece is lost. Give a printer a battery, or print small.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Length, mm | 100 | 60 to 200 |
| Width, mm | 80 | 40 to 200 |
| Height, mm | 50 | 40 to 150 |
| Wall, mm | 3 | 2 to 8 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit P printer
wire
make housing polymer length=100 width=80 height=50 wall=3
print 60

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A box**
  `STOCK=print_wire*99 P.START^ wait=1900 OUT?1 P.GOOD?1`
- **Too long without current**
  `STOCK=print_wire*99 P.START^ wait=5 P.POWER=0 wait=40 P.POWER=1 wait=1 P.ALARM?6 P.RESET=1 BIN?misfit_part*1 OUT?0`
- **Saved in the middle**
  `STOCK=print_wire*99 P.START^ wait=20 save wait=1900 OUT?1`

[All plans](README.md)
