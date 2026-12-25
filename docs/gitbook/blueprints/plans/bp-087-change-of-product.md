# BP-087 Change of product

Before another product begins the line runs empty, so nothing gets mixed.

| | |
|---|---|
| Identifier | `BP-087` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Machine interface](../../items/electronics/machine_interface.md), [Proximity sensor](../../items/electronics/proximity_sensor.md), [Route gate](../../items/logistics/route_gate.md) |

## What it is good for

- One line for two kinds of plate

## Limits

The feed stops first, then the line runs on until it was empty for the time set. Only then does ACTIVE change. An order for the product that is running changes nothing.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Empty for, seconds | 4 | 1 to 60 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in WANT_B 1.1
in LINE_BUSY 1.2
in STOP 1.3
out FEED_A 2.1
out FEED_B 2.2
out LINE 2.3
out CHANGING 2.4
keep bit ACTIVE_B
EMPTY on 4s if !LINE_BUSY & CHANGING
CHANGING = WANT_B & !ACTIVE_B | !WANT_B & ACTIVE_B
ACTIVE_B set if EMPTY & WANT_B
ACTIVE_B reset if EMPTY & !WANT_B
FEED_A = !STOP & !ACTIVE_B & !CHANGING
FEED_B = !STOP & ACTIVE_B & !CHANGING
LINE = !STOP
lamp CHANGING "Runs empty"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Runs empty first**
  `LINE_BUSY=1 FEED_A?1 WANT_B=1 FEED_A?0 FEED_B?0 LINE?1 wait=6 FEED_B?0 LINE_BUSY=0 wait=5 FEED_B?1 FEED_A?0`
- **Changed its mind**
  `WANT_B=1 WANT_B=0 wait=0.3 FEED_A?1 CHANGING?0`
- **Power cut**
  `WANT_B=1 wait=5 FEED_B?1 off=1 wait=0.3 FEED_B?1`

[All plans](README.md)
