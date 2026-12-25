# Fuse box

Two porcelain fuses for 15 A. Quick, and each new wire costs a copper wire.

| | |
|---|---|
| Identifier | `fuse_box` |
| Era | Era III, Electrical Revolution |
| Category | Switchgear |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Cartridge fuse 5 A](../electrical/cartridge_fuse.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Fuse box](../electrical/fuse_box.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L1, N1, L2, N2 |
| Current | direct and alternating |
| Carries for good | 15.0 A |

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

[Cartridge fuse 5 A](../electrical/cartridge_fuse.md), [Switch box](../materials/electrical_enclosure.md), [Terminal block](../materials/terminal_block.md)

[All electrical](README.md)
