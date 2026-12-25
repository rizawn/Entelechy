# BP-113 Remote rack

Keys at one end of the hall, the motor at the other, the thinking in between. When either end is lost the motor stands and stays off.

| | |
|---|---|
| Identifier | `BP-113` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Fieldbus node](../../items/electronics/bus_node.md), [Data hub](../../items/electronics/data_hub.md), [Push buttons](../../items/electrical/push_button_station.md), [Contactor](../../items/electrical/contactor.md) |

## What it is good for

- Long conveyors
- A machine with two places to stand

## Limits

After a break somebody has to press START again. The keys are looked at a few times a second: hold them for half a second.

## The plan

With its usual settings:

```
unit HEAD plc 1
node DESK 7
node HALL 8
bit RUN
bit ALL_HERE
ALL_HERE = valid(DESK) & valid(HALL) & DESK.OK2
RUN = (DESK.IN1 | RUN) & DESK.IN2 & ALL_HERE & !HALL.IN1
HALL.OUT1 = RUN
DESK.OUT1 = HALL.IN2
lamp RUN "Runs"
alarm BROKEN if !ALL_HERE "An end of the line does not answer"
alarm HOT if HALL.IN1 "The motor protection has let go"
unit DESK bus 7
unit HALL bus 8

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Start and stop**
  `DESK.IN2=1 wait=2 DESK.IN1=1 wait=1 DESK.IN1=0% wait=1 HALL.OUT1?1 HALL.IN2=1 wait=1 DESK.OUT1?1 DESK.IN2=0% wait=1 HALL.OUT1?0`
- **The desk is lost**
  `DESK.IN2=1 wait=2 DESK.IN1=1 wait=1 DESK.IN1=0% wait=1 HALL.OUT1?1 DESK.net=0 wait=3 HALL.OUT1?0 BROKEN?1 DESK.net=1 wait=3 HALL.OUT1?0`
- **The hall is lost**
  `DESK.IN2=1 wait=2 DESK.IN1=1 wait=1 DESK.IN1=0% wait=1 HALL.net=0 wait=4 RUN?0 HALL.OUT1?0`
- **The stop wire is cut**
  `DESK.IN2=1 wait=2 DESK.IN1=1 wait=1 DESK.IN1=0% DESK.IN2=~ wait=1 RUN?0`

[All plans](README.md)
