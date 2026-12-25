# Modular controllers

**Status: built, not yet played by a person**, from stage 45.

**A row of modules is a machine.** Put a supply, a processor and then its modules side by side, all facing the same way. The first module after the processor is slot 1, the next slot 2. They need no cables between them.

| Module | Gives the program |
|---|---|
| inputs | on and off, `1.1` is slot 1, channel 1 |
| outputs | a 10 V signal; end the cable on "+, - and 1" |
| relays | a contact K1 that carries current of its own |
| analog in, analog out | 1 to 9 V as 0 to 100 %, or 0 to 10 V |
| counter | counts pulses, also short ones |
| link | a second row |
| panel | keys, switches, numbers, lamps and alarms in front of you |

**A program is rungs.** `PUMP = (START | PUMP) & !STOP` is one. Click the processor, page Control: the text on one side, the ladder on the other, and it lights up as it runs. All words of the language: [The languages of plans](../blueprints/plans/languages.md).

**One coil, one rung.** The last one would win, so the reader refuses two. For more reasons to switch use `set` and `reset`.

**What survives a loss of current** is written `keep`, and only with a memory module in the processor. Everything else begins at its first value.

**Try before you wire.** At the design desk every program runs against its tests, without a single part. Good ones to begin with: [BP-071](../blueprints/plans/bp-071-digital-input-rack.md) to [BP-080](../blueprints/plans/bp-080-by-hand-or-by-itself.md).
