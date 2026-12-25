# BP-103 Robot homing routine

Finds its home slowly before anything else, and tells the others when it knows where it is.

| | |
|---|---|
| Identifier | `BP-103` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [Cartesian robot](../../items/electronics/cartesian_robot.md) |

## What it is good for

- The beginning of every program
- After each loss of current

## Limits

Without a home nothing else is allowed to move. When the home switch does not answer for ten seconds it stops with a fault. Looking for home goes at a third of the speed.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Times it checks its home again | 3 | 1 to 50 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm cartesian
point CORNER1 0.6 -1.4 1.4
point CORNER2 2.4 1.4 1.4
input RUN 1
output KNOWS 1
num CHECKS
off KNOWS
home
on KNOWS
wait RUN
repeat 3
move CORNER1
move CORNER2
home
set CHECKS = CHECKS + 1
end
stop
RECOVER:
off KNOWS
home
on KNOWS
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Finds home and says so**
  `wait=10 KNOWS?1 HOMED?1 RUN=1 wait=47 CHECKS?3 ARM?done`
- **Moves nowhere without a home switch**
  `power=0 wait=1 home=0 power=1 reset^ wait=12 ARM?fault KNOWS?0`
- **Forgets where it is without current**
  `wait=10 KNOWS?1 power=0 wait=2 HOMED?0 KNOWS?0 power=1 reset^ wait=10 HOMED?1 KNOWS?1`

[All plans](README.md)
