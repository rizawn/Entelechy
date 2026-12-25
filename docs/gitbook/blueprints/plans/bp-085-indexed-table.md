# BP-085 Indexed table

Turns a round table by one place, locks it, and only then lets anybody work.

| | |
|---|---|
| Identifier | `BP-085` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Indexing table](../../items/electronics/indexing_table.md), [Input module](../../items/electronics/plc_inputs.md), [Output module](../../items/electronics/plc_outputs.md) |

## What it is good for

- A round table with four fixtures

## Limits

MOVE and LOCK go to the table, AT_PLACE and LOCKED come from it. ALL_CLEAR is high while nobody reaches in. A table that does not arrive in time stops the lot.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Has to arrive within, seconds | 8 | 2 to 60 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in INDEX 1.1
in AT_PLACE 1.2
in LOCKED 1.3
in ALL_CLEAR 1.4
out MOVE 2.1
out LOCK 2.2
out WORK 2.3
keep num PLACE
sequence TURN if rise(INDEX) & ALL_CLEAR reset if ACK
step OPEN then ROLL when !LOCKED fail after 3s
step ROLL do MOVE then SHUT when !AT_PLACE fail after 3s
step SHUT then HOLD when AT_PLACE fail after 8s
step HOLD then end when LOCKED fail after 3s
LOCK = TURN == 0 & !TURN.fault | HOLD
PLACE = (PLACE + 1) mod 4 if fall(HOLD) & !TURN.fault
WORK = TURN == 0 & LOCKED & AT_PLACE & !TURN.fault
alarm JAM if TURN.fault "The table did not arrive"
show PLACE "Place"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One place on**
  `AT_PLACE=1 LOCKED=1 ALL_CLEAR=1 WORK?1 INDEX^ WORK?0 LOCK?0 LOCKED=0 MOVE?1 AT_PLACE=0 MOVE?0 AT_PLACE=1 LOCK?1 WORK?0 LOCKED=1 wait=0.3 WORK?1 PLACE?1`
- **Somebody reaches in**
  `AT_PLACE=1 LOCKED=1 ALL_CLEAR=0 INDEX^ WORK?1 LOCK?1`
- **Does not arrive**
  `AT_PLACE=1 LOCKED=1 ALL_CLEAR=1 INDEX^ LOCKED=0 AT_PLACE=0 wait=9 JAM?1 WORK?0 PLACE?0`

[All plans](README.md)
