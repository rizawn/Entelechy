# BP-188 Parametric lead screw

Turning becomes going: a pitch each turn, with the force and the way it has.

| | |
|---|---|
| Identifier | `BP-188` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Ball screw](../../items/materials/ball_screw.md), [Linear rail](../../items/materials/linear_rail.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Feed of a machine
- A gate that has to stay where it is

## Limits

A fine pitch pushes hard and slowly, a steep one the other way round. A long thin screw bends away before it breaks. The nut goes as far as the shorter of screw and guide lets it.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Diameter, mm | 20 | 8 to 60 |
| Pitch, mm | 5 | 1 to 20 |
| Length, mm | 600 | 100 to 2500 |
| Turns a minute | 300 | 10 to 1500 |

A thread is not steeper than it is thick.

So thin and long it would bend away.

Too short to go anywhere.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
screw SPINDLE steel diameter=20 pitch=5 length=600
guide RAIL steel length=600 class=2 carriage=60
shaft MOTOR steel diameter=20 length=100
coupling JOINT steel bore=20 other=20 rating=1
join MOTOR JOINT
join JOINT SPINDLE
join SPINDLE RAIL
turn MOTOR SPINDLE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A pitch each turn**
  `OK?1 MOTOR.RPM=300 SPINDLE.MMS?25~1`
- **It pushes**
  `MOTOR.NM=1 SPINDLE.PUSH?>50`
- **It has a way to go**
  `SPINDLE.TRAVEL?>0 SPINDLE.TRAVEL?<600`
- **Too steep**
  `SPINDLE.PITCH=21 SPINDLE.OK?0`
- **Bent away**
  `SPINDLE.LENGTH=3000 SPINDLE.N=400000 SPINDLE.SAFE?<1`

[All plans](README.md)
