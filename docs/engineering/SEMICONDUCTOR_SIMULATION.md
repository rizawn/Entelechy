# Semiconductors

## From sand to a die

| Step | Machine | In | Out | Needs |
|---|---|---|---|---|
| Wash | ore washer | 3 silica sand | 2 washed quartz | 4 l of water |
| Grind | ball mill | 2 washed quartz | 2 quartz powder | 14 N·m |
| Melt | silicon furnace | 3 quartz powder, 2 coke | 2 industrial silicon | 120 kJ, 400 V |
| Clean | silicon furnace | 3 industrial silicon, 1 limestone powder | 2 refined silicon, slag | 90 kJ |
| Clean once more | crystal grower | 3 refined silicon | 2 electronic silicon | 100 kJ, 5 l |
| Pull | crystal grower | 4 electronic silicon, 1 quartz crucible | 1 silicon crystal | 160 kJ, 10 l |
| Saw | wafer saw | 1 crystal | 8 raw wafers | 6 l |
| Polish | wafer polisher | 2 raw wafers, 1 fine sand | 2 polished wafers | 3 l |
| Dope | process chamber | 2 polished wafers, donor and acceptor material | 2 junction or transistor wafers | 40 or 60 kJ, water |
| Part | die saw | 1 wafer | 16 junction dies or 12 transistor dies | |

Donor and acceptor materials are abstract goods made of ash, clay and limestone. Temperatures, gases, times and concentrations of real plants are left out on purpose: these recipes teach the order of the work, not how to do it.

A chisel at the workbench breaks a wafer as well and gives half the dies. That is how a first transistor is made without the whole line.

## What a junction does in the solver

| Part | Law |
|---|---|
| Diode, light-emitting diode, Zener diode | exponential junction at 27 °C with a resistance in series; a Zener diode opens backwards at its volts |
| NPN, PNP | Ebers and Moll: both junctions and a gain each way, resistance at the collector |
| N- and P-channel MOSFET | square law with a threshold, a gate that is a capacitor, the diode of its body |
| Photodiode | a diode with a current backwards that follows the light |

Above a high current an exponential turns into a plain resistance, so no number runs away.

**Left out:** junction capacitance, noise, change with temperature, breakdown from C to E, spread between two of the same kind (carbon resistors and electrolytic capacitors do have a spread).

## Burning

Every part knows what it stands: watts, amperes, volts. Above it, heat gathers: at twice the allowed load a part is gone after 2 seconds, at more sooner, and it cools at the same pace when the load ends. A burnt part stays on the board as an open gap and is worth nothing. The bench names it and says why.
