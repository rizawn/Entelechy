# BP-206 Custom hydraulic press

Frame, pump, cylinder and controller in one: panels out of sheets, one after the other.

| | |
|---|---|
| Identifier | `BP-206` |
| Kind | Machines of your own: Machine of one's own |
| Required research | Stage 62, Machines of your own |
| Works with | [Machine assembly bench](../../items/manufacturing/machine_bench.md), [Machine stand](../../items/power/machine_stand.md), [Press frame](../../items/materials/press_frame.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Hydraulic cylinder](../../items/materials/hydraulic_cylinder.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- A press where there is no room for a hall of pipes

## Limits

It makes what its cylinder has the force for and nothing else. Without enough pressure the ram stands on the piece and the controller calls for help.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bore, mm | 125 | 80 to 200 |
| Pressure, bar | 160 | 60 to 190 |

Not enough force for a panel.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 60
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 160 bar
valve V P TANK A B idle
cylinder RAM A B 125 62 200 mm
wall RAM 150 mm
press TABLE RAM IN OUT pressed_panel
unit C plc
in GO 1.1
in PART 1.2
in HOME 1.3
in MET 1.4
in DONE 1.5
out PUMP 2.1
out DOWN 2.2
out UP 2.3
out STUCK 2.4
bit BUSY
BUSY set if GO & PART & HOME & !STUCK
BUSY reset if DONE | SLOW
SLOW on 60s if BUSY
PUMP = GO | !HOME
DOWN = BUSY & !DONE
UP = !BUSY & !HOME
STUCK set if SLOW
STUCK reset if !GO
wire STAND.IN1 C.GO
wire H.TABLE.PART C.PART
wire H.RAM.HOME C.HOME
wire H.RAM.MET C.MET
wire H.TABLE.DONE C.DONE
wire C.PUMP H.PUMP
wire C.DOWN H.V.A
wire C.UP H.V.B
wire C.BUSY STAND.OUT1
wire C.STUCK STAND.OUT2

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Three sheets, three panels**
  `IN=steel_sheet*3 STAND.IN1=1 wait=170 OUT?pressed_panel*3 IN?0 STAND.OUT2?0`
- **Nothing under it: it rests**
  `STAND.IN1=1 wait=10 H.RAM.HOME?1 STAND.OUT1?0`
- **Not enough pressure: it says so**
  `IN=steel_sheet H.RV.SET=20 STAND.IN1=1 wait=90 OUT?0 STAND.OUT2?1`
- **Saved in the stroke**
  `IN=steel_sheet STAND.IN1=1 wait=3 save wait=60 OUT?pressed_panel*1`

[All plans](README.md)
