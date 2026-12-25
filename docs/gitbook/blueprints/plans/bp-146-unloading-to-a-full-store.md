# BP-146 Unloading to a full store

Empties a train into the store and holds it while the store has no room, so no half-full train goes back.

| | |
|---|---|
| Identifier | `BP-146` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Freight port](../../items/electronics/freight_port.md), [Railway platform](../../items/railway/rail_station.md), [Rack link](../../items/electronics/plc_link.md) |

## What it is good for

- The other end of BP-145

## Limits

Is the train wanted elsewhere, give MOST_WAIT a value: then it leaves with the rest and says so.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds it waits for room at most | 120 | 10 to 3000 |

## The plan

With its usual settings:

```
unit OFFICE plc 1
node PORT 10
bit EMPTY
bit GO
EMPTY = PORT.TRAIN & PORT.N_CARGO == 0
PATIENCE on 120s if valid(PORT) & PORT.TRAIN & PORT.N_FREE == 0
GO = valid(PORT) & PORT.TRAIN & (EMPTY | PATIENCE)
PORT.N_MODE = 1
PORT.HOLD = !GO
PORT.GO = GO
keep num BROUGHT_BACK
BROUGHT_BACK = BROUGHT_BACK + 1 if rise(PATIENCE)
show PORT.N_CARGO "Still in the train"
show PORT.N_FREE "Room in the store"
alarm WAITS if PORT.TRAIN & PORT.N_FREE == 0 "The train waits for room"
alarm UNFINISHED if BROUGHT_BACK > 0 "A train left with something in it"
unit STORE store 60
unit PORT port 10 STORE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Empty, then off**
  `PORT.wagon=iron_ore*30 wait=2 PORT.TRAIN=1 wait=8 PORT.TRAIN?0 STORE?iron_ore*30 PORT.wagon?0`
- **No room**
  `PORT.wagon=iron_ore*90 wait=2 PORT.TRAIN=1 wait=9 STORE?iron_ore*60 PORT.TRAIN?1 WAITS?1 STORE=0 wait=6 PORT.TRAIN?0 STORE?iron_ore*30`
- **It cannot wait for ever**
  `PORT.wagon=iron_ore*90 wait=2 PORT.TRAIN=1 wait=120 wait=9 PORT.TRAIN?0 PORT.wagon?iron_ore*30 UNFINISHED?1`

[All plans](README.md)
