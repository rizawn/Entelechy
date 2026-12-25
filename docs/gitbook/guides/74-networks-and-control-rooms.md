# Networks and control rooms

**Status: built, not yet played by a person**, from stage 52.

**One cable, many voices.** Controllers with different addresses on one data cable read and write each other's registers: numbers and bits whose names begin with `N_`. `node MILL 7` in a program makes `MILL.N_SPEED` known.

**It takes time.** Everybody waits for their turn. More stations, longer rounds. `valid(MILL)` is false when a station has not answered for a while. Use it, or a program goes on with an old number.

**Fieldbus nodes** are inputs and outputs far from their controller. **Control stations** run programs without any module, **wall displays** show the pages of a program.

**Ask, check, answer.** The controller beside the machine decides. The control room wishes, and gets an answer: taken, outside the limits, or run from beside it. [BP-245](../blueprints/plans/bp-245-scada-utility-control-room.md) does that with a real pump, [BP-129](../blueprints/plans/bp-129-set-point-from-afar.md) is its pattern.

Nothing in the game reaches a network outside of it.
