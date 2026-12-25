# Electronics assembler

The fourth assembler. Fine grippers for what is too small for the others: resistors, capacitors, sockets and whole modules.

| | |
|---|---|
| Identifier | `electronics_assembler` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 30, Analog electronics |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Three-phase motor](../electrical/three_phase_motor.md), 4 [Precision gear](../materials/precision_gear.md), 4 [Relay](../electrical/relay.md), 8 [NPN transistor](../components/npn_transistor.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Electronics assembler](../manufacturing/electronics_assembler.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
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
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 1200.0 W |
| Rated speed | 180.0 rpm |
| Efficiency | 87 % |

### Recipes

- 1 [Insulating varnish](../materials/varnish.md), 1 [Raw latex](../resources/latex.md) → 8 [Photo lacquer](../materials/photo_lacquer.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Clear glass](../materials/electronic_glass.md), 1 [Tin foil](../materials/tin_foil.md), 1 [Photo lacquer](../materials/photo_lacquer.md) → 2 [Circuit mask](../electronics/circuit_mask.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Moulding resin](../materials/moulding_resin.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Chip package](../materials/ic_package.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Ceramic chip package](../materials/ceramic_package.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Moulding resin](../materials/moulding_resin.md), 2 [Spring](../materials/steel_spring.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Chip socket](../materials/ic_socket.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 8 [Component leads](../materials/component_lead.md) → 12 [Carbon resistor](../components/carbon_resistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 4 [Component leads](../materials/component_lead.md), 1 [Tin foil](../materials/tin_foil.md) → 8 [Precision resistor](../components/precision_resistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Heating wire](../materials/heating_wire.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 2 [Component leads](../materials/component_lead.md) → 4 [Power resistor](../components/power_resistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Spring](../materials/steel_spring.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Variable resistor](../components/trimmer_resistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Resistor paste](../materials/resistor_paste.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Potentiometer 10 kilohm](../components/potentiometer.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Crushed iron ore](../materials/crushed_iron_ore.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 4 [Thermistor](../components/thermistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Lead plate](../materials/lead_plate.md), 4 [Component leads](../materials/component_lead.md), 1 [Clear glass](../materials/electronic_glass.md) → 4 [Photoresistor](../components/photoresistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Tin foil](../materials/tin_foil.md), 8 [Component leads](../materials/component_lead.md) → 12 [Ceramic capacitor](../components/ceramic_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Insulating paper](../materials/insulating_paper.md), 1 [Tin foil](../materials/tin_foil.md), 4 [Component leads](../materials/component_lead.md) → 8 [Film capacitor](../components/film_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Sealed electrolyte](../materials/sealed_electrolyte.md), 2 [Tin foil](../materials/tin_foil.md), 1 [Insulating paper](../materials/insulating_paper.md), 4 [Component leads](../materials/component_lead.md) → 8 [Electrolytic capacitor](../components/electrolytic_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Sealed electrolyte](../materials/sealed_electrolyte.md), 6 [Tin foil](../materials/tin_foil.md), 3 [Insulating paper](../materials/insulating_paper.md), 1 [Terminal block](../materials/terminal_block.md) → 4 [Reservoir capacitor](../components/reservoir_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Ferrite core](../materials/ferrite_core.md), 1 [Magnet wire](../materials/magnet_wire.md), 2 [Component leads](../materials/component_lead.md) → 4 [Signal inductor](../components/signal_inductor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Ferrite core](../materials/ferrite_core.md), 3 [Magnet wire](../materials/magnet_wire.md), 2 [Component leads](../materials/component_lead.md) → 2 [Power inductor](../components/power_inductor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Laminated core](../materials/laminated_core.md), 4 [Magnet wire](../materials/magnet_wire.md), 1 [Lead frame](../materials/lead_frame.md) → 4 [Board transformer](../components/board_transformer.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Transistor die](../materials/transistor_die.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Cooling plate](../materials/heat_plate.md) → 4 [Voltage regulator](../components/voltage_regulator.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 8 [Transistor die](../materials/transistor_die.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Bonding wire](../materials/bonding_wire.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [Operational amplifier](../components/operational_amplifier.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Electromagnet](../materials/electromagnet.md), 1 [Contact set](../materials/contact_tip.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Signal relay 12 V](../components/signal_relay.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Washed quartz](../materials/washed_quartz.md), 2 [NPN transistor](../components/npn_transistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Steel sheet](../materials/steel_sheet.md) → 2 [Crystal clock](../chips/crystal_clock.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Timer chip](../chips/ic_timer.md), 1 [Potentiometer 10 kilohm](../components/potentiometer.md), 1 [Film capacitor](../components/film_capacitor.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Adjustable clock](../chips/clock_module.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Contact set](../materials/contact_tip.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 4 [Switch row](../components/dip_switch.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Push button, closing](../electrical/push_button_no.md), 2 [NPN transistor](../components/npn_transistor.md), 2 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Pulse button](../components/pulse_button.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 8 [Light-emitting diode](../components/led.md), 8 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Lamp row](../components/led_array.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 7 [Light-emitting diode](../components/led.md), 7 [Carbon resistor](../components/carbon_resistor.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Moulding resin](../materials/moulding_resin.md) → 2 [Seven-segment display](../components/seven_segment.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Seven-segment display](../components/seven_segment.md), 2 [Display decoder chip](../chips/ic_display_decoder.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Two-figure display](../components/binary_display.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Clear glass](../materials/electronic_glass.md), 16 [Light-emitting diode](../components/led.md), 2 [Register chip, 8 bits](../chips/ic_register_8.md), 2 [Decoder chip](../chips/ic_decoder.md), 2 [Lead frame](../materials/lead_frame.md) → 2 [Character display](../components/character_display.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [NPN transistor](../components/npn_transistor.md), 1 [Power diode](../components/power_diode.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Driver, four ways](../components/line_driver.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Power MOSFET](../components/power_mosfet.md), 4 [Signal diode](../components/signal_diode.md), 1 [Lead frame](../materials/lead_frame.md), 1 [Cooling plate](../materials/heat_plate.md) → 2 [Motor bridge](../components/motor_bridge.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Relay](../electrical/relay.md), 1 [NPN transistor](../components/npn_transistor.md), 1 [Signal diode](../components/signal_diode.md), 1 [Carbon resistor](../components/carbon_resistor.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Relay module](../components/relay_board.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Shift register chip](../chips/ic_shift.md), 1 [Three-state buffer chip](../chips/ic_buffer.md), 1 [Crystal clock](../chips/crystal_clock.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Serial interface](../components/serial_interface.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Insulating varnish](../materials/varnish.md), 1 [Coal tar](../materials/coal_tar.md) → 9 [Track ink](../materials/etch_resist.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Insulating varnish](../materials/varnish.md), 1 [Copper grit](../materials/copper_grit.md) → 9 [Green coat](../materials/solder_mask.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Raw latex](../resources/latex.md), 1 [Coal tar](../materials/coal_tar.md) → 9 [Flux](../materials/flux.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Tin ingot](../materials/tin_ingot.md), 1 [Lead ingot](../materials/lead_ingot.md), 1 [Flux](../materials/flux.md) → 18 [Solder wire](../materials/solder_wire.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Tin ingot](../materials/tin_ingot.md), 1 [Lead ingot](../materials/lead_ingot.md), 2 [Flux](../materials/flux.md) → 18 [Solder paste](../materials/solder_paste.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Moulding resin](../materials/moulding_resin.md), 4 [Spring](../materials/steel_spring.md) → 2 [Small breadboard](../materials/breadboard_small.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Moulding resin](../materials/moulding_resin.md), 8 [Spring](../materials/steel_spring.md), 1 [Copper strip](../materials/copper_strip.md) → 2 [Breadboard](../materials/breadboard.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Breadboard](../materials/breadboard.md), 1 [Small breadboard](../materials/breadboard_small.md) → 2 [Large breadboard](../materials/breadboard_large.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Large breadboard](../materials/breadboard_large.md), 1 [Steel sheet](../materials/steel_sheet.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Laboratory breadboard](../materials/breadboard_lab.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper wire](../materials/copper_wire.md), 1 [Rubber sheet](../materials/rubber_sheet.md) → 36 [Jumper wire](../components/jumper_wire.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Copper wire](../materials/copper_wire.md), 1 [Rubber sheet](../materials/rubber_sheet.md) → 12 [Sensor cable](../electronics/sensor_cable.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Copper wire](../materials/copper_wire.md), 1 [Rubber sheet](../materials/rubber_sheet.md), 1 [Tin foil](../materials/tin_foil.md) → 18 [Data cable](../electronics/data_cable.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Copper-clad board](../materials/copper_clad_board.md), 7 [Chip socket](../materials/ic_socket.md), 2 [Decoder chip](../chips/ic_decoder.md), 2 [Bus chip](../chips/ic_bus.md), 1 [Crystal clock](../chips/crystal_clock.md), 12 [Ceramic capacitor](../components/ceramic_capacitor.md) → 1 [Motherboard](../electronics/motherboard.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Bench transformer](../electrical/bench_transformer.md), 4 [Power diode](../components/power_diode.md), 2 [Voltage regulator](../components/voltage_regulator.md), 2 [Reservoir capacitor](../components/reservoir_capacitor.md), 2 [Steel sheet](../materials/steel_sheet.md) → 1 [Computer supply](../electronics/computer_supply.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 4 [Steel sheet](../materials/steel_sheet.md), 4 [Steel bolts](../materials/steel_bolt.md), 1 [Rubber sheet](../materials/rubber_sheet.md) → 1 [Computer case](../electronics/computer_case.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 12 [Contact set](../materials/contact_tip.md), 12 [Spring](../materials/steel_spring.md), 4 [Moulding resin](../materials/moulding_resin.md), 2 [Encoder chip](../chips/ic_encoder.md), 1 [Register chip, 8 bits](../chips/ic_register_8.md) → 1 [Keyboard](../electronics/keyboard.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 6 [Clear glass](../materials/electronic_glass.md), 2 [Electromagnet](../materials/electromagnet.md), 1 [Heating wire](../materials/heating_wire.md), 1 [Copper foil](../materials/copper_foil.md) → 1 [Picture tube](../electronics/screen_tube.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Switch box](../materials/electrical_enclosure.md), 4 [Terminal strip](../electrical/terminal_strip.md), 4 [Rectifier diode](../components/rectifier_diode.md), 1 [Voltage regulator](../components/voltage_regulator.md), 1 [Reservoir capacitor](../components/reservoir_capacitor.md) → 1 [Electronics housing](../electronics/electronics_housing.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 1 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Sensor controller](../electronics/sensor_controller.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 1 [Relay module](../components/relay_board.md), 1 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Pump controller](../electronics/motor_controller.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 4 [Relay module](../components/relay_board.md), 2 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Industrial controller](../electronics/industrial_controller.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 4 [Power MOSFET](../components/power_mosfet.md), 4 [Power diode](../components/power_diode.md), 1 [Power inductor](../components/power_inductor.md), 2 [Reservoir capacitor](../components/reservoir_capacitor.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Motor drive](../electronics/motor_drive.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Thermistor](../components/thermistor.md), 2 [Precision resistor](../components/precision_resistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Steel tube](../materials/steel_tube.md) → 1 [Temperature sensor](../electronics/temperature_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Photoresistor](../components/photoresistor.md), 1 [Precision resistor](../components/precision_resistor.md), 1 [Clear glass](../materials/electronic_glass.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Light sensor](../electronics/light_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Potentiometer 10 kilohm](../components/potentiometer.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Copper tube](../materials/copper_tube.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Level sensor](../electronics/level_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 4 [Precision resistor](../components/precision_resistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Industrial seal](../materials/industrial_seal.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Pressure sensor](../electronics/pressure_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Permanent magnet](../materials/permanent_magnet.md), 1 [Signal inductor](../components/signal_inductor.md), 2 [Signal diode](../components/signal_diode.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Speed sensor](../electronics/speed_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Potentiometer 10 kilohm](../components/potentiometer.md), 2 [Spring](../materials/steel_spring.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Position sensor](../electronics/position_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Signal inductor](../components/signal_inductor.md), 2 [NPN transistor](../components/npn_transistor.md), 2 [Film capacitor](../components/film_capacitor.md), 1 [Copper tube](../materials/copper_tube.md) → 1 [Proximity sensor](../electronics/proximity_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Ferrite core](../materials/ferrite_core.md), 1 [Magnet wire](../materials/magnet_wire.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Current sensor](../electronics/current_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 4 [Precision resistor](../components/precision_resistor.md), 4 [Signal diode](../components/signal_diode.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Voltage sensor](../electronics/voltage_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Water meter](../instrumentation/water_meter.md), 1 [Photodiode](../components/photodiode.md), 1 [Light-emitting diode](../components/led.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Flow sensor](../electronics/flow_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Computer case](../electronics/computer_case.md), 1 [Motherboard](../electronics/motherboard.md), 1 [Computer supply](../electronics/computer_supply.md), 1 [Keyboard](../electronics/keyboard.md), 1 [Picture tube](../electronics/screen_tube.md) → 1 [Computer](../electronics/computer.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Computer case](../electronics/computer_case.md), 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 2 [Picture tube](../electronics/screen_tube.md), 1 [Computer supply](../electronics/computer_supply.md), 4 [Push button, closing](../electrical/push_button_no.md) → 1 [Monitoring station](../electronics/monitoring_station.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Serial interface](../components/serial_interface.md), 4 [Three-state buffer chip](../chips/ic_buffer.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Data hub](../electronics/data_hub.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Cable jacket](../materials/cable_jacket.md) → 12 [Insulating sleeve](../materials/insulating_sleeve.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Copper wire](../materials/copper_wire.md), 1 [Cable jacket](../materials/cable_jacket.md) → 18 [Sensor cable](../electronics/sensor_cable.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Copper wire](../materials/copper_wire.md), 1 [Cable jacket](../materials/cable_jacket.md), 1 [Tin foil](../materials/tin_foil.md) → 27 [Data cable](../electronics/data_cable.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Insulating film](../materials/insulating_film.md), 1 [Tin foil](../materials/tin_foil.md), 6 [Component leads](../materials/component_lead.md) → 9 [Film capacitor](../components/film_capacitor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 12 [Connector pins](../materials/connector_pins.md), 1 [Cured resin](../materials/cured_resin.md) → 4 [Edge connector](../materials/edge_connector.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper-clad reinforced board](../materials/clad_reinforced_board.md), 4 [Edge connector](../materials/edge_connector.md), 2 [Solder wire](../materials/solder_wire.md) → 1 [Backplane](../materials/backplane.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Polymer casing](../materials/polymer_casing.md), 1 [Sealing gasket](../materials/sealing_gasket.md) → 2 [Sealed casing](../materials/sealed_casing.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Sealed casing](../materials/sealed_casing.md), 1 [Heat sink](../materials/heat_sink.md), 1 [Thermal pad](../materials/thermal_pad.md) → 1 [Electronics enclosure](../materials/electronics_enclosure.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Contact set](../materials/contact_tip.md), 2 [Spring](../materials/steel_spring.md), 1 [Rigid polymer](../materials/rigid_polymer.md) → 8 [Panel key](../materials/panel_key.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Polymer sheet](../materials/polymer_sheet.md) → 6 [Coloured lens](../materials/coloured_lens.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 3 [Copper wire](../materials/copper_wire.md), 1 [Cable jacket](../materials/cable_jacket.md), 1 [Insulating film](../materials/insulating_film.md) → 18 [Bus cable](../materials/bus_cable.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Power transistor](../components/power_transistor.md), 1 [Heat sink](../materials/heat_sink.md), 1 [Thermal pad](../materials/thermal_pad.md) → 2 [Cooled power transistor](../materials/cooled_transistor.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Power MOSFET](../components/power_mosfet.md), 1 [Heat sink](../materials/heat_sink.md), 1 [Thermal pad](../materials/thermal_pad.md) → 2 [Cooled power MOSFET](../materials/cooled_mosfet.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Voltage regulator](../components/voltage_regulator.md), 1 [Heat sink](../materials/heat_sink.md), 1 [Thermal pad](../materials/thermal_pad.md) → 2 [Cooled voltage regulator](../materials/cooled_regulator.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Junction die](../materials/junction_die.md), 1 [Tin foil](../materials/tin_foil.md), 4 [Component leads](../materials/component_lead.md), 1 [Encapsulating resin](../materials/encapsulation_resin.md) → 8 [Low-drop diode](../materials/schottky_diode.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Junction die](../materials/junction_die.md), 1 [Donor material](../materials/donor_material.md), 4 [Component leads](../materials/component_lead.md), 1 [Encapsulating resin](../materials/encapsulation_resin.md) → 8 [Surge diode](../materials/surge_diode.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Component leads](../materials/component_lead.md), 1 [Refined tin](../materials/refined_tin.md), 1 [Insulating sleeve](../materials/insulating_sleeve.md), 1 [Clear glass](../materials/electronic_glass.md) → 9 [Board fuse](../materials/board_fuse.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Planks](../materials/planks.md), 1 [Steel machine frame](../materials/steel_frame.md), 1 [Picture tube](../electronics/screen_tube.md), 1 [Computer supply](../electronics/computer_supply.md), 1 [Keyboard](../electronics/keyboard.md), 1 [Memory chip, 16 by 4](../chips/ic_memory.md) → 1 [Design desk](../electronics/design_desk.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Electronics enclosure](../materials/electronics_enclosure.md), 1 [Backplane](../materials/backplane.md), 1 [Electronics housing](../electronics/electronics_housing.md), 1 [Cooled voltage regulator](../materials/cooled_regulator.md) → 1 [Control rack](../electronics/control_rack.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Sealed casing](../materials/sealed_casing.md), 1 [Edge connector](../materials/edge_connector.md), 4 [NPN transistor](../components/npn_transistor.md), 2 [Photodiode](../components/photodiode.md), 5 [Light-emitting diode](../components/led.md) → 1 [Machine interface](../electronics/machine_interface.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Sealed casing](../materials/sealed_casing.md), 4 [Photodiode](../components/photodiode.md), 4 [Light-emitting diode](../components/led.md), 1 [Comparator chip](../chips/ic_comparator.md), 1 [Clear glass](../materials/electronic_glass.md) → 1 [Item reader](../electronics/item_reader.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 3 [Steel sheet](../materials/steel_sheet.md), 2 [Solenoid](../electrical/solenoid.md), 3 [Photodiode](../components/photodiode.md), 1 [Sealed casing](../materials/sealed_casing.md) → 1 [Route gate](../logistics/route_gate.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Polymer casing](../materials/polymer_casing.md), 4 [Panel key](../materials/panel_key.md), 4 [Coloured lens](../materials/coloured_lens.md), 4 [Light-emitting diode](../components/led.md), 1 [Edge connector](../materials/edge_connector.md) → 1 [Operator panel](../electronics/operator_panel.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel tube](../materials/steel_tube.md), 3 [Coloured lens](../materials/coloured_lens.md), 6 [Light-emitting diode](../components/led.md), 1 [Buzzer](../electrical/buzzer.md), 4 [NPN transistor](../components/npn_transistor.md) → 1 [Signal tower](../electronics/signal_tower.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Polymer casing](../materials/polymer_casing.md), 1 [Cured resin](../materials/cured_resin.md), 12 [Connector pins](../materials/connector_pins.md) → 2 [Signal terminal](../electronics/signal_terminal.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)

### What its panel says, and what to do

- RUNNING
- WAITING: a material is missing, it says which
- STOPPED: output full. Collect it or lead it away
- BLOCKED: what stands ahead cannot take more
- NO CURRENT: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Three-phase motor](../electrical/three_phase_motor.md), [Precision gear](../materials/precision_gear.md), [Relay](../electrical/relay.md), [NPN transistor](../components/npn_transistor.md), [Switch box](../materials/electrical_enclosure.md)

[All manufacturing](README.md)
