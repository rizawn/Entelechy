# BP-112 Fieldbus actuator node

Opens a valve at the other end of a cable and looks whether it really went.

| | |
|---|---|
| Identifier | `BP-112` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Fieldbus node](../../items/electronics/bus_node.md), [Data cable](../../items/electronics/data_cable.md), [Solenoid valve](../../items/electrical/solenoid_valve.md), [Position sensor](../../items/electronics/position_sensor.md) |

## What it is good for

- Valves and contactors far from the controller

## Limits

The node drops its outputs when nobody has told it anything for two seconds. Being told the same twice changes nothing.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Tenths until the node lets go | 20 | 10 to 100 |

## The plan

With its usual settings:

```
unit HEAD plc 1
node IO 7
switch OPEN "Valve open"
bit DIFFERS
IO.OUT1 = OPEN
IO.N_WAIT = 20
DIFFERS = OPEN & !IO.IN1 | !OPEN & IO.IN1
LATE on 4s if DIFFERS & valid(IO)
lamp IO.IN1 "Open"
alarm STUCK if LATE "The valve does not go"
alarm GONE if !valid(IO) "The node does not answer"
unit IO bus 7

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Opens and says so**
  `wait=1 OPEN=1 wait=1 IO.OUT1?1 IO.IN1=1 wait=5 STUCK?0 OPEN=0 wait=1 IO.OUT1?0`
- **It is stuck**
  `wait=1 OPEN=1 wait=6 IO.OUT1?1 STUCK?1`
- **Lost words**
  `wait=1 OPEN=1 IO.lose=2 wait=2 IO.OUT1?1 IO.SAFE?0`
- **Nobody speaks: it lets go**
  `wait=1 OPEN=1 wait=1 IO.OUT1?1 HEAD.net=0 wait=4 IO.OUT1?0 IO.SAFE?1 GONE?1 HEAD.net=1 wait=2 IO.OUT1?1`

[All plans](README.md)
