# BP-197 CNC gear cutting job

From a bar to a finished gear: disc, bore, teeth.

| | |
|---|---|
| Identifier | `BP-197` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC mill](../../items/manufacturing/cnc_mill.md), [Gear cutter set](../../items/tools/gear_cutter.md), [Precision gear](../../items/materials/precision_gear.md) |

## What it is good for

- Gears of your own
- Precision gears without a milling machine

## Limits

The disc has to be exactly module times teeth and two, and the cutter of the same module. Each gap is one cut: many small teeth take longer than the material suggests.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Teeth | 24 | 14 to 60 |
| Module, mm | 2 | 1 to 5 |
| Bore, mm | 20 | 6 to 60 |
| Width, mm | 20 | 5 to 40 |

The bore leaves no ring below the teeth.

Too wide for its module.

The drill does not go that deep.

Too large for the drill and the table.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
bar steel 54 22
make gear steel teeth=24 module=2 width=20 bore=20
tool 1 end_mill
tool 2 twist_drill
tool 3 gear_cutter
clamp
T1
face 2
outline round 52 20
T2
hole 26 26 20 20
T3
teeth 24 2
release

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A gear**
  `STOCK=steel_stock*99 M.START^ wait=1900 OUT?1 M.GOOD?1`
- **The cutter is blunt**
  `STOCK=steel_stock*99 M.T3=900 M.START^ wait=1900 OUT?misfit_part*1`
- **Three tools, one after the other**
  `STOCK=steel_stock*99 M.START^ wait=3 M.TOOL?1 wait=1900 OUT?1`

[All plans](README.md)
