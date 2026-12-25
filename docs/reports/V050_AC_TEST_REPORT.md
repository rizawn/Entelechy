# Alternating current | 0.5.0

`tests/test_era3_ac.gd`, 9 of 9 pass on 2026-12-24.

| Test | Shows |
|---|---|
| frequency follows the shaft | 150 rpm are 50 Hz, less speed is less frequency |
| induction motor | 153 rpm idle with power factor 0.02; 147 of 152 rpm and 0.77 under load |
| three phases | motor runs on three wires; with one missing it does not start and says so |
| mixed currents | refused with the reason |
| second alternator | joins only in step; then 780 W and 780 W |
| line at 3300 V | see the transformer report |
| 24 V and 230 V | control and lighting transformer under load |
| motor and generator set | direct from alternating current with loss |
| closed loop | runs down, no gain |

In survival play: three-phase motor 152 rpm, 395 V, 50.7 Hz; a rolling mill took up to 2681 W and pulled the engine down to 45.3 Hz.

A simplification to know: alternators that are joined count as in phase. There is no load angle and no loss of synchronism.
