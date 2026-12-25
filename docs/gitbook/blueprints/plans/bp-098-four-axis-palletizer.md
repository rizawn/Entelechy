# BP-098 Four-axis palletizer

Stacks what a belt brings onto two pallets in turn, in rows and layers.

| | |
|---|---|
| Identifier | `BP-098` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [Four-axis robot](../../items/electronics/palletizer_robot.md), [Heavy gripper](../../items/tools/heavy_gripper.md), [Pallet](../../items/logistics/pallet.md) |

## What it is good for

- The end of every line
- Loading for the railway

## Limits

80 kg with its load, 3 m around, tool always down. FULL1 or FULL2 stays on until somebody took the pallet's pieces away and pressed TAKEN.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces in a row | 4 | 1 to 10 |
| Rows in a layer | 2 | 1 to 8 |
| Layers | 2 | 1 to 4 |

A pallet holds 160 pieces.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm fouraxis
use heavy_gripper
place BELT belt 2 0
place PALLET1 pallet 0 -2
place PALLET2 pallet 0 2
input RUN 1
input TAKEN 2
output FULL1 1
output FULL2 2
num DONE1
num DONE2
home
NEXT:
repeat 16
wait RUN
pick BELT any
put PALLET1
set DONE1 = DONE1 + 1
end
on FULL1
repeat 16
wait RUN
pick BELT any
put PALLET2
set DONE2 = DONE2 + 1
end
on FULL2
wait TAKEN
off FULL1
off FULL2
set DONE1 = 0
set DONE2 = 0
go NEXT
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Fills the first pallet**
  `PALLET1.room=200 BELT.room=9999 BELT.is=belt BELT=cement_sack*17 RUN=1 wait=202 PALLET1?16 FULL1?1 FULL2?0`
- **Then the second, and waits**
  `PALLET1.room=200 PALLET2.room=200 BELT.room=9999 BELT.is=belt BELT=cement_sack*37 RUN=1 wait=404 PALLET2?16 FULL2?1 BELT?5 TAKEN=1 wait=1 FULL1?0`

[All plans](README.md)
