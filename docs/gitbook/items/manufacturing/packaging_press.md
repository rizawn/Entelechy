# Packaging press

Puts dies on their leads and closes glass or resin around them: diodes, transistors and chips.

| | |
|---|---|
| Identifier | `packaging_press` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Induction motor](../electrical/induction_motor.md), 2 [Machined gear](../materials/steel_gear.md), 2 [Heating wire](../materials/heating_wire.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Packaging press](../manufacturing/packaging_press.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.8 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 750.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 85 % |

### Recipes

- 1 [Mounted memory die](../materials/mounted_memory_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Data memory chip](../electronics/ram_chip.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted memory die](../materials/mounted_memory_die.md), 1 [Chip package](../materials/ic_package.md), 1 [Clear glass](../materials/electronic_glass.md) → 1 [Program memory chip](../electronics/rom_chip.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted processor die](../materials/mounted_processor_die.md), 1 [Ceramic chip package](../materials/ceramic_package.md) → 1 [Processor E8](../electronics/processor_chip.md) (18.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Mounted processor die](../materials/mounted_processor_die.md), 1 [Mounted memory die](../materials/mounted_memory_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Microcontroller](../chips/microcontroller.md) (18.0 N·m, 5.0 runs a minute at 60 rpm)
- 4 [Junction die](../materials/junction_die.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 6 [Signal diode](../components/signal_diode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Junction die](../materials/junction_die.md), 4 [Component leads](../materials/component_lead.md), 1 [Moulding resin](../materials/moulding_resin.md) → 6 [Rectifier diode](../components/rectifier_diode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Junction die](../materials/junction_die.md), 1 [Cooling plate](../materials/heat_plate.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 1 [Copper wire](../materials/copper_wire.md) → 3 [Power diode](../components/power_diode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Junction die](../materials/junction_die.md), 1 [Donor material](../materials/donor_material.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 6 [Zener diode](../components/zener_diode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Junction die](../materials/junction_die.md), 1 [Acceptor material](../materials/acceptor_material.md), 4 [Component leads](../materials/component_lead.md), 1 [Moulding resin](../materials/moulding_resin.md) → 6 [Light-emitting diode](../components/led.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Junction die](../materials/junction_die.md), 1 [Clear glass](../materials/electronic_glass.md), 1 [Lead frame](../materials/lead_frame.md) → 3 [Photodiode](../components/photodiode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md) → 6 [NPN transistor](../components/npn_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md), 1 [Acceptor material](../materials/acceptor_material.md) → 6 [PNP transistor](../components/pnp_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md), 1 [Quartz powder](../materials/quartz_powder.md) → 6 [N-channel MOSFET](../components/nmos_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md), 1 [Quartz powder](../materials/quartz_powder.md), 1 [Acceptor material](../materials/acceptor_material.md) → 6 [P-channel MOSFET](../components/pmos_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Power transistor](../components/power_transistor.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Transistor die](../materials/transistor_die.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md), 1 [Quartz powder](../materials/quartz_powder.md) → 2 [Power MOSFET](../components/power_mosfet.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Inverter chip](../chips/ic_inverter.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Schmitt inverter chip](../chips/ic_schmitt.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [AND chip](../chips/ic_and.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [OR chip](../chips/ic_or.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [NAND chip](../chips/ic_nand.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [NOR chip](../chips/ic_nor.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [XOR chip](../chips/ic_xor.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [XNOR chip](../chips/ic_xnor.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Three-state buffer chip](../chips/ic_buffer.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Selector chip](../chips/ic_mux.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Decoder chip](../chips/ic_decoder.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Encoder chip](../chips/ic_encoder.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Display decoder chip](../chips/ic_display_decoder.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Adder chip](../chips/ic_adder.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Comparator chip](../chips/ic_comparator.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 3 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Arithmetic chip](../chips/ic_alu.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Latch chip](../chips/ic_latch.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [D flip-flop chip](../chips/ic_flipflop.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [JK flip-flop chip](../chips/ic_jk.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Register chip, 4 bits](../chips/ic_register.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Register chip, 8 bits](../chips/ic_register_8.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Counter chip](../chips/ic_counter.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Decade counter chip](../chips/ic_decade.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Shift register chip](../chips/ic_shift.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Memory chip, 16 by 4](../chips/ic_memory.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Bus chip](../chips/ic_bus.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Clock distributor chip](../chips/ic_clock_buffer.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Timer chip](../chips/ic_timer.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Converter chip, analog to digital](../chips/ic_adc.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Converter chip, digital to analog](../chips/ic_dac.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Induction motor](../electrical/induction_motor.md), [Machined gear](../materials/steel_gear.md), [Heating wire](../materials/heating_wire.md), [Switch box](../materials/electrical_enclosure.md)

[All manufacturing](README.md)
