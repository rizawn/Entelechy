# BP-055 Condenser control

Runs the forced cooler of a condenser while there is steam and pumps the water that was won back away.

| | |
|---|---|
| Identifier | `BP-055` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| STEAM | in | 1 |
| WATER | in | 2 |
| COOLER_RUNS | in | 3 |
| ENABLE | in | 4 |
| COOLER | out | 5 |
| RETURN | out | 6 |
| FAULT | out | 7 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Cools above this pressure, tenths (`steam`) | 2 | 1 to 8 |
| Return stops below, tenths (`low`) | 2 | 1 to 7 |
| Return starts above, tenths (`high`) | 6 | 2 to 8 |

Return has to stop below the level where it starts.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in STEAM@1
in WATER@2
in COOLER_RUNS@3
in ENABLE@4
out COOLER@5
out RETURN@6
out FAULT@7
r#13 COOLER_RUNS -
BP-018(low=1,high=2,mode=1) STEAM ENABLE COOLER sv . .
BP-018(low=2,high=6,mode=1) WATER ENABLE RETURN wv . .
rp#5 + f
rp#10 f -
opamp brim f WATER
and RETURN brim stays
not COOLER_RUNS quiet
and COOLER quiet mute
r#14 mute t
ce#1 t -
d t mute
schmitt t t1
schmitt t1 long
r#13 stays u
ce#2 u -
d u stays
schmitt u u1
schmitt u1 full
nand sv wv lost
BP-004(n=3,make=3) long full lost bad
and bad ENABLE FAULT
BP-020(kind=1) COOLER
BP-020(kind=1) RETURN
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

53 components, 93 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 11 |
| [Precision resistor](../../items/components/precision_resistor.md) | 14 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 4 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 7 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 4 |
| [Signal diode](../../items/components/signal_diode.md) | 2 |
| [Relay module](../../items/components/relay_board.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [NAND chip](../../items/chips/ic_nand.md) | 3 |

## How it behaves

Forced cooler at K1, return pump at K2. FAULT: the cooler gets no current for two seconds although it should run, or the condenser stays full for five seconds although the return pump is asked for. A condenser has no temperature to measure: how much water stands in it tells how it does.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Steam comes and goes**, 10 V, 10 looks, passed:
  `ENABLE=1 STEAM=1% WATER=5% wait=0.5 COOLER?0 RETURN?0 STEAM=95% COOLER_RUNS=1 wait=0.3 COOLER?1 K1?1 WATER=65% wait=0.2 RETURN?1 K2?1 WATER=25% wait=0.2 RETURN?1 WATER=2% wait=0.2 RETURN?0 STEAM=1% wait=0.2 COOLER?0 FAULT?0`
- **The cooler fails**, 10 V, 3 looks, passed:
  `ENABLE=1 STEAM=95% WATER=5% COOLER_RUNS=1 wait=3 FAULT?0 COOLER_RUNS=0 wait=1 FAULT?0 wait=3 FAULT?1`
- **The return is blocked**, 10 V, 4 looks, passed:
  `ENABLE=1 STEAM=95% WATER=100% COOLER_RUNS=1 wait=3 RETURN?1 FAULT?0 wait=5 FAULT?1 WATER=50% wait=0.2 FAULT?0`
- **Sensor cut off**, 10 V, 2 looks, passed:
  `ENABLE=1 STEAM=95% WATER=50% COOLER_RUNS=1 wait=0.5 STEAM=~ wait=0.2 COOLER?0 FAULT?1`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 657 pieces of copper track and 37 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 3 [Solder paste](../../items/materials/solder_paste.md), 11 [Carbon resistor](../../items/components/carbon_resistor.md), 14 [Precision resistor](../../items/components/precision_resistor.md), 4 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 7 [Operational amplifier](../../items/components/operational_amplifier.md), 4 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 2 [Signal diode](../../items/components/signal_diode.md), 2 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [OR chip](../../items/chips/ic_or.md), 3 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead STEAM to screw 1, WATER to screw 2, COOLER_RUNS to screw 3, ENABLE to screw 4; COOLER to screw 5, RETURN to screw 6, FAULT to screw 7 can be read there. Its relay modules switch K1 to K2: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Water of a big engine back into its boiler
- Saves the current of the cooler while the engine stands

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
