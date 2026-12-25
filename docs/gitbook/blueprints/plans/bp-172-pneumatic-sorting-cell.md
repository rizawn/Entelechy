# BP-172 Pneumatic sorting cell

Sends the chosen kind to the right and everything else to the left, and moves the gate only when nothing passes.

| | |
|---|---|
| Identifier | `BP-172` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air gate](../../items/power/air_gate.md), [Air valve](../../items/power/air_valve.md), [Item reader](../../items/electronics/item_reader.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Two kinds on one belt

## Limits

The kind is known by the reader before the gate. While the gate is on its way nothing passes it, so nothing goes to the wrong side; without air it stays where it was and the belt has to wait.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 7 bar 2.2 kW
vessel T P 50 l
gauge G P
valve V P AIR A B spring
cylinder ROD A B 32 12 200 mm
gate D ROD BELT LEFT RIGHT
unit READER store 1
unit PLC plc
in BAR 1.1 analog
in MINE 1.2
in HOME 1.3
in END 1.4
switch ON "On"
out AIR_ON 2.1
out OVER 2.2
out PASS 2.3
AIR_ON = ON
OVER = MINE & ON
PASS = ON & BAR > 40% & (MINE & END | !MINE & HOME)
STUCK on 5s if ON & BAR > 40% & !PASS
alarm GATE if STUCK "The gate does not move"
wire A.G PLC.BAR
wire READER.ANY PLC.MINE
wire A.ROD.HOME PLC.HOME
wire A.ROD.END PLC.END
wire PLC.AIR_ON A.C
wire PLC.OVER A.V.A
wire PLC.PASS A.D

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The others go left**
  `BELT=copper_plate*3 ON=1 A.T.BAR=6 wait=10 LEFT?copper_plate*3 RIGHT?0`
- **Mine go right**
  `READER=iron_ore BELT=iron_ore*3 ON=1 A.T.BAR=6 wait=10 RIGHT?iron_ore*3 LEFT?0`
- **One after the other**
  `BELT=copper_plate*2 ON=1 A.T.BAR=6 wait=10 LEFT?2 READER=iron_ore BELT=iron_ore*2 wait=5 RIGHT?iron_ore*2 LEFT?copper_plate*2`
- **No air: nothing passes**
  `BELT=copper_plate*3 wait=10 LEFT?0 RIGHT?0 BELT?3`

[All plans](README.md)
