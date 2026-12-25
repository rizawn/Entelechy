# Native tests | 0.6.0

Built and run on 2026-12-25 on the Core i7-1165G7 (MSVC, C17). Every program ends with exit code 0, in Debug and in Release.

| Program | Checks | Failed | Release | Debug | What it covers |
|---|---|---|---|---|---|
| test_analog | 974 | 0 | 3.5 s | 15.3 s | the analog solver against sums done by hand, 300 random circuits, 1111 parts at once |
| test_board | 6124 | 0 | 0.3 s | 0.6 s | gates that sit in an analog circuit, oscillators, power supplies, trouble |
| test_digital | 4033 | 0 | 0.3 s | 0.5 s | truth tables (708 rows), buses, memories, time, loops |
| test_computer | 23 640 | 0 | 0.2 s | 0.3 s | all 78 instructions, ports, interrupts, programs |
| test_route | 193 | 0 | 0.4 s | 0.6 s | copper on a board: 60 of 60 random boards of 6 chips and 30 nets routed whole, slowest 8 ms |
| test_circuit | 512 699 | 0 | 0.2 s | 0.6 s | power circuits |
| test_network | 160 | 0 | 0.4 s | 0.9 s | alternating current, transformers |
| test_mechanics | 5237 | 0 | 0.2 s | 0.1 s | shafts and gears |
| test_plant | 12 684 | 0 | 0.2 s | 0.1 s | steam, water, heat |
| test_train | 3009 | 0 | 0.2 s | 0.1 s | trains |

Two further entries of the test list run the linked core and the version check, which makes twelve.

**Speed in these programs, Release**

| What | Measured |
|---|---|
| 1000 lamps, 3001 branches, power circuit | 0.4 ms a solution |
| 101 / 501 / 1001 parts on one board, switching on | 1 / 7 / 10 ms, afterwards 0 to 1 ms for a tenth of a second at rest |
| Logic, 8000 gates | 181 ns an event |
| Processor | 10 000 000 clocks in 68 ms |

The times are of one run on a PC that was busy with other tests. They show the order of size, not a record.

**Not run:** address and undefined-behaviour sanitizers (not set up with MSVC here), a comparison with a professional circuit simulator (none is installed), a Linux build of this version.

**Two faults of the core were found after the first of these runs** and repaired: a supply with a limit of current could lead the analog solver astray (D-027), and a latch of two gates never came to rest after it was switched on (D-028). The figures above are from the run after both. Each has a test of its own in `test_analog` and `test_board`. Details: `docs/qa/DEFECT_LEDGER.md`.
