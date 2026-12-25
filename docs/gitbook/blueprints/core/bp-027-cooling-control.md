# BP-027 Cooling control

Runs a cooling pump when it gets warm and a fan as well when that is not enough.

| | |
|---|---|
| Identifier | `BP-027` |
| Kind | Factory intelligence |
| Required research | Stage 41, Industrial control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| TEMPERATURE | in | 1 |
| COOLANT_LEVEL | in | 2 |
| ENABLE | in | 3 |
| PUMP_REQUEST | out | 4 |
| FAN_REQUEST | out | 5 |
| WARNING | out | 6 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pump stops below, tenths (`off`) | 2 | 1 to 7 |
| Pump starts above, tenths (`on`) | 4 | 2 to 8 |
| Fan starts above, tenths (`fan`) | 6 | 3 to 9 |

The pump has to stop below the point where it starts.

The fan has to start above the pump.

## Schematic

![Drawing of BP-027](img/bp-027.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in TEMPERATURE@1
in COOLANT_LEVEL@2
in ENABLE@3
out PUMP_REQUEST@4
out FAN_REQUEST@5
out WARNING@6
BP-018(low=2,high=4,mode=1) TEMPERATURE ENABLE warm tv . .
BP-018(low=4,high=6,mode=1) TEMPERATURE ENABLE FAN_REQUEST . . .
BP-018(low=1,high=2,mode=1) COOLANT_LEVEL ENABLE wet cv . .
BP-003(n=2,make=3) warm wet PUMP_REQUEST
BP-002(make=3) wet dry
BP-003(n=2,make=3) warm dry short
BP-003(n=2,make=3) tv cv both
BP-002(make=3) both lost
BP-004(n=2,make=3) short lost w
BP-003(n=2,make=3) w ENABLE WARNING
BP-020(kind=1) PUMP_REQUEST
BP-020(kind=1) FAN_REQUEST
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

58 components, 105 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 11 |
| [Precision resistor](../../items/components/precision_resistor.md) | 18 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 6 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 9 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 3 |
| [Relay module](../../items/components/relay_board.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [NAND chip](../../items/chips/ic_nand.md) | 3 |

## How it behaves

The pump runs only while there is coolant. Warm without coolant raises WARNING.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Warmer and cooler**, 10 V, 10 looks, passed:
  `ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE=5% wait=0.5 PUMP_REQUEST?0 FAN_REQUEST?0 WARNING?0 TEMPERATURE=45% wait=0.2 PUMP_REQUEST?1 K1?1 TEMPERATURE=65% wait=0.2 FAN_REQUEST?1 K2?1 TEMPERATURE=35% wait=0.2 FAN_REQUEST?0 PUMP_REQUEST?1 TEMPERATURE=15% wait=0.2 PUMP_REQUEST?0`
- **No coolant**, 10 V, 5 looks, passed:
  `ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE=45% wait=0.5 PUMP_REQUEST?1 COOLANT_LEVEL=3% wait=0.2 PUMP_REQUEST?0 WARNING?1 COOLANT_LEVEL=90% wait=0.2 PUMP_REQUEST?1 WARNING?0`
- **Sensor cut off**, 10 V, 2 looks, passed:
  `ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE=45% wait=0.5 TEMPERATURE=~ wait=0.2 PUMP_REQUEST?0 WARNING?1`
- **After a power cut**, 10 V, 1 look, passed:
  `ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE=45% wait=0.5 off=1 ENABLE=1 COOLANT_LEVEL=90% TEMPERATURE=45% wait=0.5 PUMP_REQUEST?1`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 758 pieces of copper track and 63 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 3 [Solder paste](../../items/materials/solder_paste.md), 11 [Carbon resistor](../../items/components/carbon_resistor.md), 18 [Precision resistor](../../items/components/precision_resistor.md), 6 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 9 [Operational amplifier](../../items/components/operational_amplifier.md), 3 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 2 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [OR chip](../../items/chips/ic_or.md), 3 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead TEMPERATURE to screw 1, COOLANT_LEVEL to screw 2, ENABLE to screw 3; PUMP_REQUEST to screw 4, FAN_REQUEST to screw 5, WARNING to screw 6 can be read there. Its relay modules switch K1 to K2: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Cooling water for a hall of silicon furnaces
- A fan at K2 beside the pump at K1

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
