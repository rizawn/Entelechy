# BP-145 The train leaves when it is worth it

Holds a train at the platform until enough is in it, or until it has waited long enough.

| | |
|---|---|
| Identifier | `BP-145` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Freight port](../../items/electronics/freight_port.md), [Railway platform](../../items/railway/rail_station.md), [Electric locomotive](../../items/railway/electric_locomotive.md) |

## What it is good for

- Ore that should not travel in ones and twos

## Limits

A train that carries nothing at all is not sent, however long it stands.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces that are worth a trip | 50 | 5 to 200 |
| Seconds it waits at most | 60 | 10 to 900 |

## The plan

With its usual settings:

```
unit OFFICE plc 1
node PORT 10
bit FULL
bit GO
FULL = PORT.N_CARGO >= 50 | PORT.TRAIN & PORT.N_ROOM == 0
PATIENCE on 60s if valid(PORT) & PORT.TRAIN
GO = valid(PORT) & PORT.TRAIN & (FULL | PATIENCE & PORT.N_CARGO > 0)
PORT.HOLD = !GO
PORT.GO = GO
PORT.N_MODE = 0
keep num SENT
SENT = SENT + 1 if fall(PORT.TRAIN) & valid(PORT)
show PORT.N_CARGO "In the train"
show SENT "Trains sent"
alarm NOTHING if PATIENCE & PORT.N_CARGO == 0 "A train waits and there is nothing for it"
unit MINE store 200
unit PORT port 10 MINE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Full enough**
  `MINE=iron_ore*200 wait=1 PORT.TRAIN=1 wait=30 PORT.TRAIN?0 PORT.wagon?>49 SENT?1`
- **Long enough**
  `MINE=iron_ore*4 wait=1 PORT.TRAIN=1 wait=5 PORT.TRAIN?1 wait=60 PORT.TRAIN?0 PORT.wagon?4`
- **Nothing there**
  `wait=1 PORT.TRAIN=1 wait=60 wait=5 PORT.TRAIN?1 NOTHING?1`

[All plans](README.md)
