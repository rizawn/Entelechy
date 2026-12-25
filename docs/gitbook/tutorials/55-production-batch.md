# Production by the batch

Blueprint: [BP-030](../blueprints/core/bp-030-batch-control.md). It lets a machine make so many pieces and then holds it.

**Build:** a **machine interface** against a machine that is fed by arms, for instance an electronics assembler that makes resistors.

| From | To |
|---|---|
| Interface DONE | EVENT |
| PRODUCTION_ENABLE | interface ENABLE |
| KEY1, KEY2, KEY3 | START, STOP, RESET |
| BATCH_COMPLETE | LAMP1 |

MACHINE_OK stays free, a resistor on the board holds it at "good". Let KEY1 to KEY3 spring back. The numbers of the screws are on [its page](../blueprints/core/bp-030-batch-control.md).

**Run it**

1. Interface on "Automatic". The machine is held, though it has material: nobody has pressed START.
2. START. It works. When the number is reached the lamp lights up and it is held again.
3. RESET, then START for the next batch. STOP halts in the middle, START goes on where it was.

**More than you asked for?** An assembler makes twelve resistors in one run, and what has begun is finished. It counts up to the number and stays there; what comes after is there but not counted. Ask for a number that is a whole number of runs.
