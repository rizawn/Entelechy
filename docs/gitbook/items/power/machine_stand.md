# Machine stand

Bears a machine of your own. Material comes from behind, what is made leaves to the front and what is bad to the right. Signals go to IN1 to IN4 and come from OUT1 to OUT4. Without a wire at IN1 it is told to run. [T] shows programs to begin with.

| | |
|---|---|
| Identifier | `machine_stand` |
| Era | Era VII, Precision Engineering |
| Category | Own machines |
| Required research | Stage 62, Machines of your own |
| Workstation | Machine assembly bench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Machine assembly bench: 8 [Frame rail](../materials/frame_rail.md), 2 [Machine plate](../materials/machine_plate.md), 1 [Switch box](../materials/electrical_enclosure.md), 8 [Coined contact](../materials/coined_contact.md), 16 [Steel bolts](../materials/steel_bolt.md) → 1 [Machine stand](../power/machine_stand.md) (40.0 N·m, 7.5 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front; cable terminal |
| Output ports | as input, both ways |
| Energy | it is a power source, see the description |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, OUT1, OUT2, OUT3, OUT4 |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 12000.0 W |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Frame rail](../materials/frame_rail.md), [Machine plate](../materials/machine_plate.md), [Switch box](../materials/electrical_enclosure.md), [Coined contact](../materials/coined_contact.md), [Steel bolts](../materials/steel_bolt.md)

[All power](README.md)
