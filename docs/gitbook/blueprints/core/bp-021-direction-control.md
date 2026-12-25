# BP-021 Direction control

Forward or back, never both, and a rest between them.

| | |
|---|---|
| Identifier | `BP-021` |
| Kind | Industrial control |
| Required research | Stage 41, Industrial control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| FORWARD | in | 1 |
| REVERSE | in | 2 |
| ENABLE | in | 3 |
| STOP | in | 4 |
| FORWARD_DRIVER | out | 5 |
| REVERSE_DRIVER | out | 6 |
| FAULT | out | 7 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Rest between (`pause`) | 0.1 s | 0.1 s, 1 s, 5 s |
| Contacts (`relays`) | signals only | signals only, K1 forward, K2 back |

## Schematic

![Drawing of BP-021](img/bp-021.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in FORWARD@1
in REVERSE@2
in ENABLE@3
in STOP@4
out FORWARD_DRIVER@5
out REVERSE_DRIVER@6
out FAULT@7
r#13 FORWARD -
r#13 REVERSE -
r#13 ENABLE -
r#13 STOP -
BP-002(make=3) STOP ns
BP-003(n=2,make=3) ENABLE ns go
BP-002(make=3) FORWARD nf
BP-002(make=3) REVERSE nr
BP-003(n=3,make=3) FORWARD nr go f
BP-003(n=3,make=3) REVERSE nf go v
r#13 f a
d a f
ce#0 a -
schmitt a a1
schmitt a1 a2
r#13 v b
d b v
ce#0 b -
schmitt b b1
schmitt b1 b2
BP-002(make=3) FORWARD_DRIVER ff
BP-002(make=3) REVERSE_DRIVER vv
BP-003(n=3,make=3) f a2 vv FORWARD_DRIVER
BP-003(n=3,make=3) v b2 ff REVERSE_DRIVER
BP-003(n=2,make=3) FORWARD REVERSE FAULT
```

## Dependencies

Built with: [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md).

## Component list

15 components, 32 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 6 |
| [Signal diode](../../items/components/signal_diode.md) | 2 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 3 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |

## How it behaves

Both requests at once stop the motor and raise FAULT. Only for motors that may turn both ways: a pump may not. Its inputs are pulled to a known side, so that a cut cable means STOP and not RUN.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Both ways**, 10 V, 8 looks, passed:
  `ENABLE=1 FORWARD=1 FORWARD_DRIVER?0 wait=0.3 FORWARD_DRIVER?1 REVERSE_DRIVER?0 FORWARD=0 FORWARD_DRIVER?0 REVERSE=1 REVERSE_DRIVER?0 wait=0.3 REVERSE_DRIVER?1 FORWARD_DRIVER?0 FAULT?0`
- **Both at once**, 10 V, 7 looks, passed:
  `ENABLE=1 FORWARD=1 wait=0.3 REVERSE=1 FORWARD_DRIVER?0 REVERSE_DRIVER?0 FAULT?1 wait=0.5 FORWARD_DRIVER?0 REVERSE_DRIVER?0 FORWARD=0 wait=0.3 REVERSE_DRIVER?1 FAULT?0`
- **Stop beats all**, 10 V, 4 looks, passed:
  `ENABLE=1 FORWARD=1 wait=0.3 FORWARD_DRIVER?1 STOP=1 FORWARD_DRIVER?0 STOP=0 wait=0.3 FORWARD_DRIVER?1 ENABLE=~ wait=0.1 FORWARD_DRIVER?0`
- **After a power cut**, 10 V, 3 looks, passed:
  `ENABLE=1 REVERSE=1 wait=0.3 REVERSE_DRIVER?1 off=1 REVERSE_DRIVER?0 FORWARD_DRIVER?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 227 pieces of copper track and 10 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 6 [Carbon resistor](../../items/components/carbon_resistor.md), 2 [Signal diode](../../items/components/signal_diode.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 3 [AND chip](../../items/chips/ic_and.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead FORWARD to screw 1, REVERSE to screw 2, ENABLE to screw 3, STOP to screw 4; FORWARD_DRIVER to screw 5, REVERSE_DRIVER to screw 6, FAULT to screw 7 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A belt that runs both ways
- Two contactors that must never close together
- D and S of a motor drive

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
