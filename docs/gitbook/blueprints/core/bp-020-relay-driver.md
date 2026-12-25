# BP-020 Relay driver

A signal of a few milliamperes works a contact that carries a machine.

| | |
|---|---|
| Identifier | `BP-020` |
| Kind | Electronic interfaces |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| CONTROL | in | 1 |
| COMMON | both | 2 |
| CLOSES | both | 3 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Works (`kind`) | a relay on the board | a relay on the board, a relay module, posts K |

## Schematic

![Drawing of BP-020](img/bp-020.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in CONTROL@1
io COMMON@2
io CLOSES@3
r#13 CONTROL -
r#8 CONTROL b
npn b c -
relay + COMMON . CLOSES c
d c +
r#7 + l
led#2 l c
```

## Dependencies

Built of components alone, no other blueprint is inside.

## Component list

7 components, 10 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 3 |
| [NPN transistor](../../items/components/npn_transistor.md) | 1 |
| [Signal relay 12 V](../../items/components/signal_relay.md) | 1 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Light-emitting diode](../../items/components/led.md) | 1 |

## How it behaves

The relay on the board carries 2 A and 24 V between its two screws; the relay module 10 A and 400 V at the posts K of the housing. The coil takes 30 to 40 mA. A diode catches its kick.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Closes and opens**, 10 V, 4 looks, passed:
  `COMMON=9V load=CLOSES:2000 CONTROL=0 wait=0.2 CLOSES?<0.5V CONTROL=1 wait=0.2 CLOSES?>8V CONTROL=0 wait=0.2 CLOSES?<0.5V burnt?0`
- **Without supply it opens**, 10 V, 2 looks, passed:
  `COMMON=9V load=CLOSES:2000 CONTROL=1 wait=0.2 CLOSES?>8V supply=0V wait=0.3 CLOSES?<0.5V`

## Making the board

Laid out by itself it takes a board of 36 by 24 steps, with 44 pieces of copper track and 0 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 3 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [NPN transistor](../../items/components/npn_transistor.md), 1 [Signal relay 12 V](../../items/components/signal_relay.md), 1 [Signal diode](../../items/components/signal_diode.md), 1 [Light-emitting diode](../../items/components/led.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead CONTROL to screw 1, COMMON to screw 2, CLOSES to screw 3. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Pumps, valves and contactors
- Everything a chip is too weak for

## Used in

[BP-024 Water level control](bp-024-water-level-control.md), [BP-025 Reservoir transfer](bp-025-reservoir-transfer.md), [BP-026 Boiler supervisor](bp-026-boiler-supervisor.md), [BP-027 Cooling control](bp-027-cooling-control.md), [BP-050 Motor starter](bp-050-motor-starter.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-052 Valve control](bp-052-valve-control.md), [BP-054 Cooling for three branches](bp-054-cooling-for-three-branches.md), [BP-055 Condenser control](bp-055-condenser-control.md), [BP-056 Feed water for a boiler](bp-056-feed-water-for-a-boiler.md), [BP-059 Battery charging](bp-059-battery-charging.md), [BP-060 Load shedding](bp-060-load-shedding.md), [BP-061 Backup supply](bp-061-backup-supply.md), [BP-068 Signals of a single track](bp-068-signals-of-a-single-track.md)

[All blueprints](README.md)
