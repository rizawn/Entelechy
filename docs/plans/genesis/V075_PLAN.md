# 0.7.5: plan

A plan. Nothing of it is written, and nothing of it will be before 0.7.0 is released. What is asked for is in `directives/V075.md` and `catalog/BLUEPRINT_CATALOG.md`.

## What the engine can do already

A blueprint is data: a text of parts, settings, limits and tests in a book. The solver, copper router, orders, saves and pages do not know which circuits are official. So most of the forty are entries in a new book, `blueprints_works.gd`, and tests at real machines.

Limits to design for: 12 screws and 4 relay contacts to a housing, 100 parts, 160 on a reinforced board, boards in a rack share a backplane. What has more signals is a module or a rack of two boards.

## What each one stands on

"Ready" means that the sensors and devices it needs are in the game. "Missing" names what has to be made for it.

| Blueprints | Built from | In the world | State |
|---|---|---|---|
| 031 arithmetic unit, 032 subtractor, 033 priority encoder, 034 signed comparator | BP-005, 007, 008, 009 | modules; checked against every pair or 256 of them | ready |
| 035 configurable AND/OR plane | dip switches, BP-003, 004 | two different functions out of the same board | ready |
| 036 shift register | BP-012, 009 | tells what went past the last places of a belt | ready |
| 037 address decoder | BP-008, 010 | chooses one of several boards in a rack | ready |
| 038 RAM, 039 ROM | chip `ic_memory`; ROM as a plane like 035 | recipe numbers for each kind of piece | ready; how much the chip holds decides the size |
| 040 instruction decoder | ROM or gates | for the real instructions of the E8, `docs/engineering/INSTRUCTION_SET_REFERENCE.md` | ready; one group of instructions to a board, because there are 78 |
| 041 timer, 042 pulse, 043 sequence, 044 stages, 045 scheduler, 046 priority | BP-011, 012, 014, 015, 018 | machine interface | ready |
| 047 interlock, 049 stall, 050 starter | BP-011, 021, 023 | speed and current sensor, contactor | ready |
| 048 two belts at one speed | BP-018, 022 | motor drive takes a speed, speed sensor | ready for machines behind a motor drive; others refuse |
| 051 three tanks, 052 valve, 053 flow, 054 cooling branches, 056 feed water | BP-018, 024, 025, 027 | level, flow, position and heat sensor, solenoid valve | ready |
| 055 condenser | BP-018 | condenser of Era II, heat and flow | to be checked: whether a sensor reads the condenser |
| 057 fuel feed | BP-018 | fuel arrives by inserter; an interface holds a belt or arm | to be checked: whether the arm can be held |
| 058 generator | BP-018, 022 | a steam engine has a governor set by hand | **missing:** a governor that takes a signal |
| 059 battery, 060 load shedding, 061 backup, 062 energy | BP-014, 018, 023, 037 | charger, contactor, transfer switch, voltage and current sensor | ready; 062 counts pulses made from volts times amperes |
| 063 storage, 064 material request, 065 lines, 066 queue | BP-008, 013, 014 | level sensor at a crate, machine interface, item reader | ready; 064 and 066 need a memory of what is on its way |
| 067 occupied track | BP-011 | proximity sensor feels a car on a rail | ready |
| 068 rail signal | 067 | a rail signal shows clear only while it has its 24 V, so a relay contact of a board works it, and without current or board it stands at danger | ready |
| 069 cargo | 067, BP-030 | an arm loads a wagon that stands | to be checked: whether the arm can be held |
| 070 hub | BP-016, 018 | signal tower, monitoring station | ready |

So one device is certain, a governor with a wire, and up to three more after a look. More than that is not planned: a new thing needs a use that nothing else has.

## Library

Asked for beyond what is there: families besides levels, search by sensor, device and use, shopping list to the production queue, where a design is built in. Families and search come first, because seventy entries without them are a heap.

## Order of work

1. A second look at 0.7.0: two circuits nobody drew before, one official one changed, bill of parts through all levels.
2. One vertical slice: BP-041 timer, from the text to a board that runs a machine.
3. Logic 031 to 040, time 041 to 046.
4. Motors and water 047 to 057, the devices they need.
5. Energy 058 to 062, making 063 to 066, railway and hub 067 to 070.
6. Library, pages, pictures.
7. Survival play, full runs, performance, export, report.
