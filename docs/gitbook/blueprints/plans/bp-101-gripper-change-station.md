# BP-101 Gripper change station

Takes the right tool for each of two kinds of pieces and brings the other back.

| | |
|---|---|
| Identifier | `BP-101` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [Six-axis robot](../../items/electronics/sixaxis_robot.md), [Tool rack](../../items/logistics/tool_rack.md), [Electric gripper](../../items/tools/electric_gripper.md), [Vacuum gripper](../../items/tools/vacuum_gripper.md) |

## What it is good for

- One robot for plates and castings
- Cells that make more than one thing

## Limits

A tool is changed only with an empty hand and only if it lies in the rack; otherwise it stops with a fault. Each change costs about four seconds.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm sixaxis
place RACK tool_rack 0 -2
place SHEETS any 1 -1
place BLOCKS any 1 1
place OUT any 2 0
input WANT_SHEET 1
input WANT_BLOCK 2
output BUSY 1
num CHANGES
home
NEXT:
off BUSY
wait WANT_SHEET | WANT_BLOCK
on BUSY
if WANT_SHEET
change vacuum_gripper at RACK
pick SHEETS any for 10s else NEXT
else
change electric_gripper at RACK
pick BLOCKS any for 10s else NEXT
end
put OUT
set CHANGES = CHANGES + 1
go NEXT
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Changes between the two**
  `tool=electric_gripper RACK=vacuum_gripper SHEETS=steel_sheet BLOCKS=steel_ingot WANT_SHEET=1 wait=9 TOOL?vacuum_gripper RACK?electric_gripper WANT_SHEET=0 wait=8 OUT?steel_sheet WANT_BLOCK=1 wait=16 TOOL?electric_gripper OUT?steel_ingot`
- **No tool, no work**
  `RACK=0 WANT_SHEET=1 SHEETS=steel_sheet wait=10 ARM?fault SHEETS?1`

[All plans](README.md)
