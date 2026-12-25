# BP-017 Regulated supply

Makes a steady voltage out of a higher one, up to one and a half amperes.

| | |
|---|---|
| Identifier | `BP-017` |
| Kind | Electronic interfaces |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| OUTPUT | out | 1 |
| READY | out | 2 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Gives (`volts`) | 5 V | 5 V, 9 V, 12 V |

## Schematic

![Drawing of BP-017](img/bp-017.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
out OUTPUT@1
out READY@2
power_diode + a
ce#4 a -
reg#0 a OUTPUT
ce#1 OUTPUT -
cf#0 OUTPUT -
rp#8 OUTPUT s
rp#10 s -
r#7 + z
dz#0 - z
opamp READY z s
```

## Dependencies

Built of components alone, no other blueprint is inside.

## Component list

10 components, 10 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Power diode](../../items/components/power_diode.md) | 1 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Voltage regulator](../../items/components/voltage_regulator.md) | 1 |
| [Film capacitor](../../items/components/film_capacitor.md) | 1 |
| [Precision resistor](../../items/components/precision_resistor.md) | 2 |
| [Carbon resistor](../../items/components/carbon_resistor.md) | 1 |
| [Zener diode](../../items/components/zener_diode.md) | 1 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 1 |

## How it behaves

The supply has to be 3 V higher than what comes out. What is too much becomes heat: 15 W at most. It gives nothing that did not come in.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **No load**, 10 V, 2 looks, passed:
  `wait=0.5 OUTPUT?4.8..5.2V READY?1`
- **Half an ampere**, 10 V, 3 looks, passed:
  `load=OUTPUT:10 wait=0.5 OUTPUT?4.7..5.2V READY?1 burnt?0`
- **Supply too low**, 10 V, 2 looks, passed:
  `supply=5V load=OUTPUT:100 wait=1 OUTPUT?<4V READY?0`
- **Too much asked**, 10 V, 4 looks, passed:
  `load=OUTPUT:1 wait=1 OUTPUT?<3V READY?0 load=OUTPUT:100 wait=1 OUTPUT?4.8..5.2V burnt?0`
- **No supply**, 10 V, 1 look, passed:
  `load=OUTPUT:100 wait=0.5 off=2 supply=0V wait=2 OUTPUT?<0.2V`

## Making the board

Laid out by itself it takes a board of 36 by 24 steps, with 64 pieces of copper track and 1 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [Power diode](../../items/components/power_diode.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Voltage regulator](../../items/components/voltage_regulator.md), 1 [Film capacitor](../../items/components/film_capacitor.md), 2 [Precision resistor](../../items/components/precision_resistor.md), 1 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Zener diode](../../items/components/zener_diode.md), 1 [Operational amplifier](../../items/components/operational_amplifier.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead ; OUTPUT to screw 1, READY to screw 2 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Feeds chips and sensors from a rough supply
- A second voltage on a board

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
