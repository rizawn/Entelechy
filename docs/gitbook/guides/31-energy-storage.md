# Energy storage

**Status: available**, from stage 27. Sealed cells of a game: nothing here is a guide for real batteries.

| | Volts | Holds | Charged by |
|---|---|---|---|
| Sealed cell, on a board | 12 | 40 kJ | any 12 to 15 V source |
| Battery bank | 48 | 1500 kJ | battery charger, 55 V |
| Battery rack | 120 | 6000 kJ | rotary converter, 138 V |

A battery takes current while the line has more volts than it has, and gives when the line sags below. It returns about 85 % of what it took. New ones are empty.

**Backup:** a transfer switch feeds its load from the first source while that is alive, and from the second when it is not. Mains on the first pair, battery on the second. It never joins the two.

**Load shedder:** when the line stays below about 330 V for three seconds it lets its branch go, so that the rest keeps its voltage. When 360 V have held for a while it takes the branch back. `[T]` sets how long, so branches can come back one after the other.

**Other stores you already have:** a flywheel for seconds, a steam accumulator for minutes, a high water tank for hours. A battery is the only one that a lamp can use directly.

No chain of converters gives back more than it took. Charging a battery from itself through a converter only empties it.
