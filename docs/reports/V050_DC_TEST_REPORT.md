# Direct current | 0.5.0

`tests/test_era3_dc.gd`, 9 of 9 pass on 2026-12-24. Run in the game's own world with its own solver, headless.

| Test | Shows |
|---|---|
| ohm, series and parallel on a board | volts share in series, amperes add in parallel, watts add up |
| open circuit, short circuit | nothing flows in the first; the fuse opens in the second |
| motor with its wires swapped | turns the other way |
| generator, motor and load on 120 V | generator 237 W at 123.8 V and 152 rpm; motor 237 W at 123.7 V and 172 rpm |
| thin cable | loses more, burns on overload |
| batteries | give back less than they took |
| eight batteries in series | 96 V |
| breaker | opened after 5 s of overload, opens again while the fault is there |
| board in a save | parts, wires, switches and heat come back |

In survival play: lamp 5.3 W, voltmeter 24.7 V, ammeter 0.21 A on the bench. A heavy motor drove a wire mill from a 1500 W generator, at most 2317 W for a moment, 92 V under overload and with the reason in the panel.
