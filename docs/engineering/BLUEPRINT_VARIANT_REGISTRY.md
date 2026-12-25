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
| BP-032 | `n` | 1 | 1 | 8 | Bits |
| BP-032 | `make` | NAND chips | NAND chips | chips of their own | Made of |
| BP-033 | `first` | REQUEST3 | REQUEST3 | REQUEST0 | Comes first |
| BP-033 | `make` | chips of their own | NAND chips | chips of their own | Made of |
| BP-034 | `n` | 4 | 2 | 8 | Bits |
| BP-035 | `t0` | 5 | 0 | 63 | Term 0 |
| BP-035 | `t1` | 17 | 0 | 63 | Term 1 |
| BP-035 | `t2` | 20 | 0 | 63 | Term 2 |
| BP-035 | `t3` | 21 | 0 | 63 | Term 3 |
| BP-035 | `o0` | 7 | 0 | 15 | Terms of Y0, one bit each |
| BP-035 | `o1` | 8 | 0 | 15 | Terms of Y1, one bit each |
| BP-036 | `n` | 4 | 2 | 8 | Places |
| BP-036 | `load` | no | no | yes, by MODE | Takes whole numbers |
| BP-036 | `make` | flip-flop chips | NAND chips | flip-flop chips | Made of |
| BP-037 | `a0` | 0 | 0 | 15 | First of range 0 |
| BP-037 | `b0` | 3 | 0 | 15 | Last of range 0 |
| BP-037 | `a1` | 4 | 0 | 15 | First of range 1 |
| BP-037 | `b1` | 7 | 0 | 15 | Last of range 1 |
| BP-037 | `a2` | 8 | 0 | 15 | First of range 2 |
| BP-037 | `b2` | 11 | 0 | 15 | Last of range 2 |
| BP-037 | `a3` | 12 | 0 | 15 | First of range 3 |
| BP-037 | `b3` | 13 | 0 | 15 | Last of range 3 |
| BP-039 | `w0` | 3 | 0 | 15 | Number 0 |
| BP-039 | `w1` | 1 | 0 | 15 | Number 1 |
| BP-039 | `w2` | 4 | 0 | 15 | Number 2 |
| BP-039 | `w3` | 12 | 0 | 15 | Number 3 |
| BP-039 | `w4` | 5 | 0 | 15 | Number 4 |
| BP-039 | `w5` | 9 | 0 | 15 | Number 5 |
| BP-039 | `w6` | 2 | 0 | 15 | Number 6 |
| BP-039 | `w7` | 6 | 0 | 15 | Number 7 |
| BP-041 | `set` | 5 | 1 | 255 | Time |
| BP-041 | `unit` | 1 s | 0.1 s | 20 s | Counts in |
| BP-041 | `again` | is ignored | is ignored | begins anew | START while it runs |
| BP-042 | `width` | 1 s | 0.1 s | 100 s | Length |
| BP-042 | `again` | is ignored | is ignored | makes it longer | A trigger during the pulse |
| BP-043 | `n` | 4 | 2 | 8 | Steps |
| BP-043 | `round` | stops | stops | begins again | After the last |
| BP-043 | `limit` | 5 s | no limit | 52 s | Longest step |
| BP-044 | `round` | begins again | stops | begins again | After the third |
| BP-045 | `every` | 10 | 2 | 255 | Every so many |
| BP-045 | `unit` | 1 s | 1 s | 10 s | Counts in |
| BP-045 | `length` | 1 s | 0.1 s | 100 s | Runs for |
| BP-046 | `way` | in turns | in turns | fixed ranks | Order |
| BP-046 | `limit` | no limit | no limit | 52 s | Longest |
| BP-048 | `band` | 6 % | 3 % | 13 % | In step within |
| BP-049 | `slow` | 1 | 1 | 8 | Stands below, tenths of the scale |
| BP-049 | `heavy` | 6 | 2 | 9 | Draws much above, tenths of the scale |
| BP-049 | `grace` | 5 s | 0.1 s | 11 s | Time to start |
| BP-050 | `answer` | 5 s | not at all | 5 s | Waits for the motor |
| BP-051 | `least` | 2 | 1 | 7 | Least in the source, tenths |
| BP-051 | `low` | 3 | 1 | 8 | Fills below, tenths |
| BP-051 | `high` | 8 | 2 | 9 | Full at, tenths |
| BP-051 | `way` | in turns | in turns | by rank | Order |
| BP-052 | `full` | 9 | 2 | 9 | Closes at, tenths of the tank |
| BP-053 | `least` | 2 | 1 | 7 | Counts as flowing above, tenths of the scale |
| BP-053 | `wait` | 5 s | 0.1 s | 11 s | Waits |
| BP-054 | `off` | 3 | 1 | 8 | Cool enough below, tenths |
| BP-054 | `on` | 5 | 2 | 9 | Too warm above, tenths |
| BP-054 | `most` | 2 | 1 | 3 | Branches at once |
| BP-055 | `steam` | 2 | 1 | 8 | Cools above this pressure, tenths |
| BP-055 | `low` | 2 | 1 | 7 | Return stops below, tenths |
| BP-055 | `high` | 6 | 2 | 8 | Return starts above, tenths |
| BP-056 | `low` | 5 | 2 | 8 | Feeds below, tenths |
| BP-056 | `high` | 8 | 3 | 9 | Stops at, tenths |
| BP-057 | `least` | 1 | 1 | 5 | Fuel is short below, tenths of the store |
| BP-057 | `wait` | 52 s | 5 s | 110 s | A piece has to come within |
| BP-058 | `speed` | 5 | 1 | 8 | Speed, tenths of the scale of the sensor |
| BP-058 | `heavy` | 8 | 2 | 9 | Load is high above, tenths |
| BP-059 | `low` | 4 | 1 | 8 | Charges below, tenths |
| BP-059 | `high` | 9 | 2 | 9 | Full at, tenths |
| BP-059 | `least` | 3 | 1 | 8 | Least voltage of the source, tenths |
| BP-059 | `most` | 6 | 2 | 9 | Highest voltage, tenths |
| BP-059 | `amps` | 8 | 2 | 9 | Most current, tenths |
| BP-060 | `high` | 8 | 2 | 9 | Switches off above, tenths of the scale |
| BP-060 | `low` | 5 | 1 | 8 | Brings back below, tenths |
| BP-060 | `pace` | 2 s | 2 s | 8 s | One comes back every |
| BP-061 | `good` | 4 | 2 | 8 | Good above, tenths of the scale |
| BP-061 | `bad` | 3 | 1 | 7 | Bad below, tenths |
| BP-062 | `budget` | 40 | 1 | 63 | Alarm at |
| BP-062 | `slow` | all of them | all of them | every fourth | Counts |
| BP-063 | `low` | 4 | 1 | 8 | Fills below, tenths |
| BP-063 | `high` | 8 | 2 | 9 | Full at, tenths |
| BP-063 | `least` | 2 | 1 | 7 | Reserve, tenths |
| BP-063 | `both` | both go on | both go on | giving waits | Wanted at once |
| BP-064 | `target` | 8 | 1 | 15 | Lots wanted |
| BP-064 | `pace` | 0.5 s | 0.5 s | 4 s | One request every |
| BP-069 | `target` | 40 | 1 | 255 | Pieces for a wagon |
| BP-070 | `low` | 3 | 1 | 8 | Lower limit, tenths |
| BP-070 | `high` | 8 | 2 | 9 | Upper limit, tenths |
| BP-070 | `m0` | when low | when low | when high | Channel 0 warns |
| BP-070 | `m1` | when low | when low | when high | Channel 1 warns |
| BP-070 | `m2` | when high | when low | when high | Channel 2 warns |
| BP-070 | `m3` | when high | when low | when high | Channel 3 warns |

1891 drawings in all.
