# BP-070 Monitoring hub

Four readings, four lamps and one horn. What is new blinks until somebody has seen it.

| | |
|---|---|
| Identifier | `BP-070` |
| Kind | Works and railway |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| CHANNEL0 | in | 1 |
| CHANNEL1 | in | 2 |
| CHANNEL2 | in | 3 |
| CHANNEL3 | in | 4 |
| ACK | in | 5 |
| LAMP0 | out | 6 |
| LAMP1 | out | 7 |
| LAMP2 | out | 8 |
| LAMP3 | out | 9 |
| HORN | out | 10 |
| LOST | out | 11 |
| FIRST0 | out | 12 |
| FIRST1 | out | none, inside another drawing only |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Lower limit, tenths (`low`) | 3 | 1 to 8 |
| Upper limit, tenths (`high`) | 8 | 2 to 9 |
| Channel 0 warns (`m0`) | when low | when low, when high |
| Channel 1 warns (`m1`) | when low | when low, when high |
| Channel 2 warns (`m2`) | when high | when low, when high |
| Channel 3 warns (`m3`) | when high | when low, when high |

The lower limit has to be below the upper one.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in CHANNEL0@1
in CHANNEL1@2
in CHANNEL2@3
in CHANNEL3@4
in ACK@5
out LAMP0@6
out LAMP1@7
out LAMP2@8
out LAMP3@9
out HORN@10
out LOST@11
out FIRST0@12
out FIRST1
r#11 CHANNEL0 -
r#11 CHANNEL1 -
r#11 CHANNEL2 -
r#11 CHANNEL3 -
r#13 ACK -
r#13 + p
ce#0 p -
schmitt p fresh
rp#2 + a
rp#2 a hi
rp#2 lo b
rp#2 b -
pot#3 lo pl hi
pot#8 lo ph hi
rp#13 + z
rp#5 z -
opamp x0 CHANNEL0 pl
opamp x1 CHANNEL1 pl
opamp x2 ph CHANNEL2
opamp x3 ph CHANNEL3
opamp ok0 z CHANNEL0
opamp ok1 z CHANNEL1
opamp ok2 z CHANNEL2
opamp ok3 z CHANNEL3
not ok0 l0
not ok1 l1
not ok2 l2
not ok3 l3
BP-004(n=4,make=3) l0 l1 l2 l3 LOST
clock#7 c
clock#2 blink
or x0 l0 y0
or x1 l1 y1
or x2 l2 y2
or x3 l3 y3
dff y0 c fresh b0 .
dff y1 c fresh b1 .
dff y2 c fresh b2 .
dff y3 c fresh b3 .
dff b0 c fresh o0 no0
dff b1 c fresh o1 no1
dff b2 c fresh o2 no2
dff b3 c fresh o3 no3
and b0 no0 n0
and b1 no1 n1
and b2 no2 n2
and b3 no3 n3
or ACK fresh seen
BP-011(wins=1,make=2) n0 seen u0 .
BP-011(wins=1,make=2) n1 seen u1 .
BP-011(wins=1,make=2) n2 seen u2 .
BP-011(wins=1,make=2) n3 seen u3 .
and u0 blink w0
and u1 blink w1
and u2 blink w2
and u3 blink w3
not u0 v0
not u1 v1
not u2 v2
not u3 v3
and b0 v0 s0
and b1 v1 s1
and b2 v2 s2
and b3 v3 s3
or w0 s0 LAMP0
or w1 s1 LAMP1
or w2 s2 LAMP2
or w3 s3 LAMP3
BP-004(n=4,make=3) u0 u1 u2 u3 HORN
BP-004(n=4,make=3) b0 b1 b2 b3 any
or any HORN awake
not awake asleep
BP-033(first=1,make=3) b0 b1 b2 b3 + f0 f1 .
dff awake c fresh late first
BP-013(n=2,make=3) f0 f1 c first fresh FIRST0 FIRST1
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md), [BP-033 Priority encoder](bp-033-priority-encoder.md), [BP-003 AND](bp-003-and.md), [BP-013 Register](bp-013-register.md), [BP-009 Selector, 2 to 1](bp-009-selector-2-to-1.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md).

## Component list

53 components, 165 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 10 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Precision resistor](../../items/components/precision_resistor.md) | 6 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 8 |
| [Adjustable clock](../../items/chips/clock_module.md) | 2 |
| [Selector chip](../../items/chips/ic_mux.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 2 |
| [OR chip](../../items/chips/ic_or.md) | 6 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 6 |
| [AND chip](../../items/chips/ic_and.md) | 4 |
| [NAND chip](../../items/chips/ic_nand.md) | 4 |

## How it behaves

A channel is out of order above its limit, or below it, as you set it; one that is cut off is out of order too and lights LOST. A lamp blinks from the moment it happens until ACK, then stays lit until it is over. What was over before ACK blinks on, so nothing goes by unseen. FIRST is the channel that began, until all is quiet. It keeps no list: for that take a monitoring station.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **New, seen, over**, 10 V, 8 looks, passed:
  `CHANNEL0=95% CHANNEL1=95% CHANNEL2=5% CHANNEL3=5% wait=0.5 ACK^ wait=0.1 HORN?0 LAMP?0 CHANNEL2=95% wait=0.2 HORN?1 LAMP2?50% ACK^ HORN?0 LAMP?4 wait=1 LAMP?4 CHANNEL2=5% wait=0.1 LAMP?0`
- **Over before anybody looked**, 10 V, 4 looks, passed:
  `CHANNEL0=95% CHANNEL1=95% CHANNEL2=5% CHANNEL3=5% wait=0.5 ACK^ CHANNEL1=5% wait=0.2 CHANNEL1=95% wait=0.2 HORN?1 LAMP1?50% ACK^ HORN?0 LAMP?0`
- **Who was first**, 10 V, 4 looks, passed:
  `CHANNEL0=95% CHANNEL1=95% CHANNEL2=5% CHANNEL3=5% wait=0.5 ACK^ wait=0.1 CHANNEL3=95% wait=0.2 CHANNEL0=5% wait=0.2 FIRST?3 ACK^ FIRST?3 CHANNEL3=5% wait=0.1 FIRST?3 CHANNEL0=95% wait=0.2 CHANNEL1=5% wait=0.2 FIRST?1`
- **Cut off**, 10 V, 5 looks, passed:
  `CHANNEL0=55% CHANNEL1=55% CHANNEL2=55% CHANNEL3=55% wait=0.5 ACK^ wait=0.1 LAMP?0 LOST?0 CHANNEL1=~ wait=0.2 LOST?1 HORN?1 ACK^ LAMP?2`

## Making the board

It is a module: FIRST1 has no screw. A board has 12 of them; without a screw it is a module. Use it inside another drawing.

## What it is good for

- The board at the door of a power house
- Four tanks at a look

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
