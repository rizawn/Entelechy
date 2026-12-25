# Blueprints: settings

Written by `entelechy/tests/gitbook.gd` from the library of the game. Do not edit by hand.

Every setting, its limits, and how many drawings come out when each is turned through by itself. `entelechy/tests/sheet_test.gd -- all` tests them all.

| Id | Setting | Usual | Least | Most | What it is |
|---|---|---|---|---|---|
| BP-001 | `make` | MOSFETs | MOSFETs | a NAND chip | Made of |
| BP-002 | `make` | NAND chips | MOSFETs | chips of their own | Made of |
| BP-003 | `n` | 2 | 2 | 6 | Inputs |
| BP-003 | `make` | NAND chips | MOSFETs | chips of their own | Made of |
| BP-004 | `n` | 2 | 2 | 6 | Inputs |
| BP-004 | `make` | NAND chips | MOSFETs | chips of their own | Made of |
| BP-005 | `make` | NAND chips | MOSFETs | chips of their own | Made of |
| BP-006 | `make` | NAND chips | MOSFETs | chips of their own | Made of |
| BP-007 | `n` | 1 | 1 | 8 | Bits |
| BP-007 | `make` | NAND chips | NAND chips | adder chips | Made of |
| BP-008 | `n` | 4 | 1 | 8 | Bits |
| BP-008 | `make` | chips of their own | NAND chips | comparator chips | Made of |
| BP-009 | `n` | 1 | 1 | 8 | Channels |
| BP-009 | `make` | NAND chips | MOSFETs | selector chips | Made of |
| BP-010 | `make` | NAND chips | NAND chips | a decoder chip | Made of |
| BP-011 | `wins` | both outputs high | both outputs high | RESET wins | Both inputs high |
| BP-011 | `make` | NAND chips | MOSFETs | NAND chips | Made of |
| BP-012 | `make` | NAND chips | NAND chips | a flip-flop chip | Made of |
| BP-013 | `n` | 4 | 1 | 8 | Bits |
| BP-013 | `make` | flip-flop chips | NAND chips | a register chip | Made of |
| BP-014 | `n` | 4 | 1 | 8 | Bits |
| BP-014 | `make` | chips of their own | NAND chips | counter chips | Made of |
| BP-015 | `n` | 3 | 1 | 8 | Halvings |
| BP-015 | `make` | chips of their own | NAND chips | counter chips | Made of |
| BP-016 | `slow` | 25 ms | 1 ms | 25 ms | Waits |
| BP-016 | `valid` | yes | no | yes | Watches the level |
| BP-017 | `volts` | 5 V | 5 V | 12 V | Gives |
| BP-018 | `low` | 3 | 1 | 8 | Lower limit, tenths of the scale |
| BP-018 | `high` | 8 | 2 | 9 | Upper limit, tenths of the scale |
| BP-018 | `mode` | below the lower limit | below the lower limit | above the upper limit | Switches on |
| BP-019 | `rate` | 10 times a second | every 2 s | 200 times a second | Reads |
| BP-020 | `kind` | a relay on the board | a relay on the board | a relay module, posts K | Works |
| BP-021 | `pause` | 0.1 s | 0.1 s | 5 s | Rest between |
| BP-021 | `relays` | signals only | signals only | K1 forward, K2 back | Contacts |
| BP-022 | `pace` | 33 | 72 | 33 | Pulses a second |
| BP-023 | `volts` | 5 | 1 | 9 | Least voltage, tenths of the scale |
| BP-023 | `amps` | 8 | 2 | 9 | Most current, tenths of the scale |
| BP-023 | `delay` | 1 s | 0.1 s | 1 s | Waits |
| BP-024 | `low` | 3 | 1 | 8 | Starts at, tenths of the tank |
| BP-024 | `high` | 8 | 2 | 9 | Stops at, tenths of the tank |
| BP-025 | `least` | 2 | 1 | 7 | Least in the source, tenths |
| BP-025 | `low` | 3 | 1 | 8 | Starts at, tenths of the second tank |
| BP-025 | `high` | 8 | 2 | 9 | Stops at, tenths of the second tank |
| BP-025 | `flow` | none | none | watched | Flow sensor |
| BP-026 | `low` | 5 | 2 | 8 | Feeds water at, tenths |
| BP-026 | `high` | 8 | 3 | 9 | Stops feeding at, tenths |
| BP-026 | `press` | 6 | 1 | 7 | Burns below this pressure, tenths |
| BP-026 | `hot` | 9 | 3 | 9 | Too hot at, tenths of the scale |
| BP-027 | `off` | 2 | 1 | 7 | Pump stops below, tenths |
| BP-027 | `on` | 4 | 2 | 8 | Pump starts above, tenths |
| BP-027 | `fan` | 6 | 3 | 9 | Fan starts above, tenths |
| BP-028 | `wait` | 5 s | 1 s | 50 s | Waits |
| BP-029 | `rest` | to 3 | nowhere | to 3 | Other things go |
| BP-030 | `target` | 8 | 0 | 255 | Pieces wanted |
| BP-030 | `n` | 4 | 4 | 8 | Bits of the count |
| BP-030 | `show` | no | no | yes | Display on the board |

242 drawings in all.
