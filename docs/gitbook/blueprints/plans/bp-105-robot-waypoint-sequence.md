# BP-105 Robot waypoint sequence

Goes along a row of taught points, straight or the quick way, as often as told.

| | |
|---|---|
| Identifier | `BP-105` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [Six-axis robot](../../items/electronics/sixaxis_robot.md), [Teach pendant](../../items/materials/teach_pendant.md) |

## What it is good for

- Carrying something around a corner
- Showing what an arm can reach

## Limits

Between two points it goes the shortest way for its joints; "line" goes straight but slower. A point it cannot reach is refused when the program is loaded.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Rounds | 3 | 1 to 99 |
| The last part of the way | straight | the quick way, straight |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm sixaxis
point P1 1.4 -1 1.5
point P2 1.6 0 1.7 tilt 45
point P3 1.4 1 1.5
point P4 1.2 0 1.2
input RUN 1
output AT_END 1
num ROUNDS
home
wait RUN
repeat 3
move P1
move P2
move P3
set ROUNDS = ROUNDS + 1
end
home
on AT_END
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Goes round and comes home**
  `RUN=1 wait=56 ROUNDS?3 AT_END?1 ARM?done`
- **Waits to be told**
  `wait=10 ROUNDS?0 ARM?works`

[All plans](README.md)
