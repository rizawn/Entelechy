# BP-198 CNC tool change routine

Changes tools with a standing spindle, and calls for a new one before the old one breaks.

| | |
|---|---|
| Identifier | `BP-198` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC lathe](../../items/manufacturing/cnc_lathe.md), [Tool magazine](../../items/materials/tool_magazine.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Any job with more than one tool

## Limits

A tool is changed in two seconds. The controller counts wear by itself: it stops the next start when a tool is worn beyond its limit, not the cut that is running.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Worn, in thousandths | 600 | 100 to 900 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit L lathe
bar steel 42 57
make spacer steel diameter=40 bore=16 length=40
tool 1 turning_tool
tool 2 twist_drill
clamp
T1
face 1
turn 40 44
T2
drill 16 42
T1
cut 40
release
unit C plc
in GO 1.1
in WEAR1 3.1 analog
in WEAR2 3.2 analog
out START 2.1
out NEW_TOOL 2.2
in READY 1.2
NEW_TOOL = WEAR1 > 600 | WEAR2 > 600
START = GO & READY & !NEW_TOOL
wire C.START L.START
wire L.READY C.READY
wire L.T1 C.WEAR1
wire L.T2 C.WEAR2

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Two tools, one part**
  `STOCK=steel_stock*20 C.GO=1 wait=1 C.GO=0 wait=100 OUT?1 L.GOOD?1`
- **It stands while it changes**
  `STOCK=steel_stock*20 C.GO=1 wait=1.6 L.SPIN?0 wait=1 L.TOOL?1`
- **A worn one: it asks before it starts**
  `STOCK=steel_stock*20 L.T2=650 C.GO=1 wait=5 C.NEW_TOOL?1 L.RUN?0 L.T2=0 wait=1 C.NEW_TOOL?0 L.RUN?1`
- **The place is empty**
  `STOCK=steel_stock*20 L.T2=-1 C.GO=1 wait=60 L.ALARM?3 L.SPIN?0 OUT?0`

[All plans](README.md)
