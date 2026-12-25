# BP-115 Address book

Remembers which device stood at which address. Another one there, or two at once, is an alarm and not a wrong reading.

| | |
|---|---|
| Identifier | `BP-115` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Fieldbus node](../../items/electronics/bus_node.md), [Data cable](../../items/electronics/data_cable.md), [Memory module](../../items/materials/plc_memory.md) |

## What it is good for

- After work on the cables
- A hall with many nodes

## Limits

Three addresses here; write more of the same lines for more. LEARN takes what stands there now as right.

## The plan

With its usual settings:

```
unit HEAD plc 1
node A 5
node B 6
node C 7
keep list KNOWN 3
keep bit BAD_A
keep bit BAD_B
keep bit BAD_C
key LEARN "Take them as they are now"
num HERE
bit CONFLICT
KNOWN clear if rise(LEARN)
BAD_A reset if LEARN
BAD_B reset if LEARN
BAD_C reset if LEARN
KNOWN[1] = A.N_ID if valid(A) & KNOWN[1] == 0
KNOWN[2] = B.N_ID if valid(B) & KNOWN[2] == 0
KNOWN[3] = C.N_ID if valid(C) & KNOWN[3] == 0
BAD_A set if valid(A) & A.N_ID != KNOWN[1] & A.N_ID != 0 & !LEARN
BAD_B set if valid(B) & B.N_ID != KNOWN[2] & B.N_ID != 0 & !LEARN
BAD_C set if valid(C) & C.N_ID != KNOWN[3] & C.N_ID != 0 & !LEARN
CONFLICT = BAD_A | BAD_B | BAD_C
HERE = 0
HERE = HERE + 1 if valid(A)
HERE = HERE + 1 if valid(B)
HERE = HERE + 1 if valid(C)
show HERE "Devices that answer"
alarm WRONG if CONFLICT "A strange device at an address, or two at one"
unit A bus 5
unit B bus 6
unit C bus 7
unit TWIN bus 6

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **All known**
  `TWIN.net=0 wait=3 HERE?3 CONFLICT?0 KNOWN.1?>0`
- **Two at one address**
  `TWIN.net=0 wait=3 TWIN.net=1 wait=3 CONFLICT?1 BAD_B?1 BAD_A?0`
- **One was taken away**
  `TWIN.net=0 wait=3 C.net=0 wait=3 HERE?2 CONFLICT?0`
- **Changed and learnt**
  `TWIN.net=0 wait=3 B.net=0 wait=3 TWIN.net=1 wait=3 BAD_B?1 LEARN=1 LEARN=0 wait=2 CONFLICT?0 HERE?3`
- **It remembers**
  `TWIN.net=0 wait=3 save B.net=0 TWIN.net=1 wait=3 BAD_B?1`

[All plans](README.md)
