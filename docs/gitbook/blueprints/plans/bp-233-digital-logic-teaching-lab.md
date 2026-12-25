# BP-233 Digital logic teaching lab

A half adder and a memory of one bit with switches and meters, a desk to draw on, and an empty housing for what you try yourself.

| | |
|---|---|
| Identifier | `BP-233` |
| Kind | Whole works: Whole works |
| Required research | Stage 37, Logic from one gate |
| Works with | [Electronics housing](../../items/electronics/electronics_housing.md), [Selector switch](../../items/electrical/selector_station.md), [Voltmeter](../../items/electrical/voltmeter.md), [Design desk](../../items/electronics/design_desk.md), [Electronics workbench](../../items/electronics/electronics_workbench.md) |

## What it is good for

- Learning what a gate does
- Trying a circuit before a board is made of it

## Limits

A switch up is high, down is low, ten volts on the meter are a one. Take a board out, put a breadboard in and wire your own. Four cells carry it when the mains are gone.

## Building it

11 by 6 cells, 16 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

Some machines work after designs of your own library: BP-006 Half adder, BP-011 Set-reset latch. The desk takes them over; prove and release them before you build.

| Piece | Number |
|---|---|
| [Electronics workbench](../../items/electronics/electronics_workbench.md) | 1 |
| [Design desk](../../items/electronics/design_desk.md) | 1 |
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 25 |
| [Battery charger](../../items/electrical/battery_charger.md) | 1 |
| [Battery bank](../../items/electrical/battery_bank.md) | 1 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |
| [Electronics housing](../../items/electronics/electronics_housing.md) | 3 |
| [Control wire](../../items/materials/control_wire.md) | 18 |
| [Selector switch](../../items/electrical/selector_station.md) | 4 |
| [Voltmeter](../../items/electrical/voltmeter.md) | 3 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put electronics_workbench BENCH 0 0
put design_desk DESK 3 0
put line_breaker MAINS 0 2 on=on
put battery_charger CHARGER 2 2
put battery_bank CELLS 4 2
put wall_terminal BAR 6 2
cable insulated_cable MAINS load DESK
cable insulated_cable MAINS load CHARGER "230 V in"
cable insulated_cable CHARGER "55 V out" CELLS
cable insulated_cable CELLS BAR
put electronics_housing ADDER 8 1
put electronics_housing LATCH 8 4
put electronics_housing OWN 6 4
cable insulated_cable BAR ADDER
cable insulated_cable BAR LATCH
cable insulated_cable BAR OWN
circuit ADDER BP-006
circuit LATCH BP-011
put selector_station A 9 0 on=off
put selector_station B 9 1 on=off
put voltmeter SUM 10 0
put voltmeter CARRY 10 1
put selector_station SET 9 4 on=off
put selector_station RESET 9 5 on=off
put voltmeter Q 10 4
cable control_wire ADDER "1" A "11"
cable control_wire ADDER "+" A "14"
cable control_wire ADDER "-" A "12"
cable control_wire ADDER "2" B "11"
cable control_wire ADDER "+" B "14"
cable control_wire ADDER "-" B "12"
cable insulated_cable ADDER "3 and -" SUM
cable insulated_cable ADDER "4 and -" CARRY
cable control_wire LATCH "1" SET "11"
cable control_wire LATCH "+" SET "14"
cable control_wire LATCH "-" SET "12"
cable control_wire LATCH "2" RESET "11"
cable control_wire LATCH "+" RESET "14"
cable control_wire LATCH "-" RESET "12"
cable insulated_cable LATCH "3 and -" Q

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One and one is two**
  `CELLS.charge=60 wait=3 SUM.volts?<1 CARRY.volts?<1 A.on=1 wait=2 SUM.volts?>7 CARRY.volts?<1 B.on=1 wait=2 SUM.volts?<1 CARRY.volts?>7 A.on=0 wait=2 SUM.volts?>7`
- **It remembers**
  `CELLS.charge=60 wait=3 RESET.on=1 wait=1 RESET.on=0 wait=1 Q.volts?<1 SET.on=1 wait=1 SET.on=0 wait=5 Q.volts?>7 save wait=1 RESET.on=1 wait=1 Q.volts?<1`

[All plans](README.md)
