# Era IV: recipes

Written by `entelechy/tests/gitbook.gd` from the game's registries. Do not edit by hand. 324 entries.

| Id | Stage | Where | In | Out | Work |
|---|---|---|---|---|---|
| `washed_quartz` | 29 | Ore washer | 3 silica sand | 2 washed quartz | 5.0 N·m, 4 turns |
| `quartz_powder` | 29 | Ball mill | 2 washed quartz | 2 quartz powder | 14.0 N·m, 4 turns |
| `quartz_crucible` | 29 | Industrial kiln | 4 quartz powder, 1 fireclay | 2 quartz crucible | 120 kJ |
| `industrial_silicon` | 29 | Silicon furnace | 3 quartz powder, 2 coke | 2 industrial silicon | 120 kJ |
| `refined_silicon` | 29 | Silicon furnace | 3 industrial silicon, 1 limestone powder | 2 refined silicon, 1 slag | 90 kJ |
| `electronic_silicon` | 29 | Crystal grower | 3 refined silicon | 2 electronic silicon | 100 kJ |
| `silicon_crystal` | 29 | Crystal grower | 4 electronic silicon, 1 quartz crucible | 1 silicon crystal | 160 kJ |
| `raw_wafer` | 29 | Wafer saw | 1 silicon crystal | 8 raw wafer | 12.0 N·m, 16 turns |
| `polished_wafer` | 29 | Wafer polisher | 2 raw wafer, 1 fine sand | 2 polished wafer | 12.0 N·m, 8 turns |
| `donor_material` | 29 | Ball mill | 2 ash, 1 limestone powder | 2 donor material | 8.0 N·m, 4 turns |
| `acceptor_material` | 29 | Ball mill | 2 clay, 1 ash | 2 acceptor material | 8.0 N·m, 4 turns |
| `junction_wafer` | 29 | Process chamber | 2 polished wafer, 1 donor material, 1 acceptor material | 2 junction wafer | 40 kJ |
| `transistor_wafer` | 29 | Process chamber | 2 polished wafer, 2 donor material, 1 acceptor material | 2 transistor wafer | 60 kJ |
| `junction_die` | 29 | Die saw | 1 junction wafer | 16 junction die | 6.0 N·m, 8 turns |
| `transistor_die` | 29 | Die saw | 1 transistor wafer | 12 transistor die | 6.0 N·m, 8 turns |
| `break_junction_wafer` | 29 | Workbench | 1 junction wafer | 8 junction die | - |
| `break_transistor_wafer` | 29 | Workbench | 1 transistor wafer | 6 transistor die | - |
| `electronic_glass` | 29 | Stone furnace | 2 quartz powder, 1 ash | 2 clear glass | 60 kJ |
| `moulding_resin` | 29 | Workbench | 1 coal tar, 1 insulating varnish, 1 limestone powder | 4 moulding resin | - |
| `mix_moulding_resin` | 29 | Ball mill | 2 coal tar, 1 insulating varnish, 2 limestone powder | 8 moulding resin | 8.0 N·m, 4 turns |
| `bonding_wire` | 29 | Workbench | 1 copper wire | 6 bonding wire | - |
| `draw_bonding_wire` | 29 | Wire mill | 1 copper wire | 10 bonding wire | 8.0 N·m, 4 turns |
| `lead_frame` | 29 | Workbench | 2 copper strip, 1 tin ingot | 4 lead frame | - |
| `press_lead_frame` | 29 | Industrial press | 2 copper strip, 1 tin ingot | 8 lead frame | 40.0 N·m, 4 turns |
| `component_lead` | 29 | Workbench | 2 copper wire, 1 tin ingot | 16 component leads | - |
| `draw_component_lead` | 29 | Wire mill | 2 copper wire, 1 tin ingot | 32 component leads | 10.0 N·m, 4 turns |
| `heat_plate` | 29 | Workbench | 1 copper bar | 2 cooling plate | - |
| `press_heat_plate` | 29 | Industrial press | 1 copper bar | 4 cooling plate | 35.0 N·m, 4 turns |
| `photo_lacquer` | 33 | Electronics workbench | 1 insulating varnish, 1 raw latex | 4 photo lacquer | - |
| `circuit_mask` | 33 | Electronics workbench | 1 clear glass, 1 tin foil, 1 photo lacquer | 1 circuit mask | - |
| `oxidised_wafer` | 33 | Wafer furnace | 4 polished wafer | 4 oxidised wafer | 40 kJ |
| `patterned_logic_wafer` | 33 | Pattern projector | 4 oxidised wafer, 1 photo lacquer, 1 circuit mask | 4 patterned wafer, logic | 5.0 N·m, 8 turns |
| `patterned_memory_wafer` | 34 | Pattern projector | 4 oxidised wafer, 2 photo lacquer, 1 circuit mask | 4 patterned wafer, memory | 5.0 N·m, 12 turns |
| `patterned_processor_wafer` | 34 | Pattern projector | 4 oxidised wafer, 2 photo lacquer, 2 circuit mask | 4 patterned wafer, processor | 5.0 N·m, 24 turns |
| `logic_wafer` | 33 | Process chamber | 2 patterned wafer, logic, 1 donor material, 1 acceptor material | 2 logic wafer | 60 kJ |
| `memory_wafer` | 34 | Process chamber | 2 patterned wafer, memory, 1 donor material, 1 acceptor material, 1 copper foil | 2 memory wafer | 80 kJ |
| `processor_wafer` | 34 | Process chamber | 2 patterned wafer, processor, 2 donor material, 2 acceptor material, 1 copper foil | 2 processor wafer | 100 kJ |
| `logic_die` | 33 | Die saw | 1 logic wafer | 9 logic die | 6.0 N·m, 8 turns |
| `memory_die` | 34 | Die saw | 1 memory wafer | 6 memory die | 6.0 N·m, 8 turns |
| `processor_die` | 34 | Die saw | 1 processor wafer | 3 processor die | 6.0 N·m, 8 turns |
| `test_logic_wafer` | 33 | Wafer tester | 1 logic wafer | 12 logic die | 4.0 N·m, 12 turns |
| `test_memory_wafer` | 34 | Wafer tester | 1 memory wafer | 8 memory die | 4.0 N·m, 12 turns |
| `test_processor_wafer` | 34 | Wafer tester | 1 processor wafer | 4 processor die | 4.0 N·m, 12 turns |
| `mounted_logic_die` | 33 | Die bonder | 2 logic die, 1 lead frame, 2 bonding wire | 2 mounted logic die | 4.0 N·m, 4 turns |
| `mounted_memory_die` | 34 | Die bonder | 1 memory die, 1 lead frame, 2 bonding wire | 1 mounted memory die | 4.0 N·m, 4 turns |
| `mounted_processor_die` | 34 | Die bonder | 1 processor die, 1 lead frame, 4 bonding wire | 1 mounted processor die | 4.0 N·m, 8 turns |
| `ic_package` | 33 | Electronics workbench | 2 moulding resin, 1 lead frame | 2 chip package | - |
| `ceramic_package` | 34 | Electronics workbench | 2 ceramic plate, 1 lead frame, 1 cooling plate | 1 ceramic chip package | - |
| `ic_socket` | 34 | Electronics workbench | 1 moulding resin, 2 spring, 1 lead frame | 2 chip socket | - |
| `ram_chip` | 34 | Packaging press | 1 mounted memory die, 1 chip package | 1 data memory chip | 14.0 N·m, 8 turns |
| `rom_chip` | 34 | Packaging press | 1 mounted memory die, 1 chip package, 1 clear glass | 1 program memory chip | 14.0 N·m, 8 turns |
| `processor_chip` | 34 | Packaging press | 1 mounted processor die, 1 ceramic chip package | 1 processor e8 | 18.0 N·m, 12 turns |
| `microcontroller` | 35 | Packaging press | 1 mounted processor die, 1 mounted memory die, 1 chip package | 1 microcontroller | 18.0 N·m, 12 turns |
| `signal_diode` | 29 | Workbench | 4 junction die, 4 component leads, 1 clear glass | 4 signal diode | - |
| `rectifier_diode` | 29 | Workbench | 4 junction die, 4 component leads, 1 moulding resin | 4 rectifier diode | - |
| `power_diode` | 29 | Workbench | 4 junction die, 1 cooling plate, 1 ceramic insulator, 1 copper wire | 2 power diode | - |
| `zener_diode` | 29 | Workbench | 4 junction die, 1 donor material, 4 component leads, 1 clear glass | 4 zener diode | - |
| `led` | 29 | Workbench | 4 junction die, 1 acceptor material, 4 component leads, 1 moulding resin | 4 light-emitting diode | - |
| `photodiode` | 29 | Workbench | 2 junction die, 1 clear glass, 1 lead frame | 2 photodiode | - |
| `npn_transistor` | 29 | Workbench | 4 transistor die, 1 lead frame, 1 bonding wire, 1 moulding resin | 4 npn transistor | - |
| `pnp_transistor` | 29 | Workbench | 4 transistor die, 1 lead frame, 1 bonding wire, 1 moulding resin, 1 acceptor material | 4 pnp transistor | - |
| `nmos_transistor` | 29 | Workbench | 4 transistor die, 1 lead frame, 1 bonding wire, 1 moulding resin, 1 quartz powder | 4 n-channel mosfet | - |
| `pmos_transistor` | 29 | Workbench | 4 transistor die, 1 lead frame, 1 bonding wire, 1 moulding resin, 1 quartz powder, 1 acceptor material | 4 p-channel mosfet | - |
| `power_transistor` | 29 | Workbench | 4 transistor die, 1 lead frame, 1 bonding wire, 1 cooling plate | 1 power transistor | - |
| `power_mosfet` | 29 | Workbench | 4 transistor die, 1 lead frame, 1 bonding wire, 1 cooling plate, 1 quartz powder | 1 power mosfet | - |
| `ferrite_core` | 30 | Brick kiln | 2 crushed iron ore, 1 clay | 4 ferrite core | 50 kJ |
| `kiln_ferrite_core` | 30 | Industrial kiln | 4 crushed iron ore, 2 clay | 10 ferrite core | 100 kJ |
| `resistor_paste` | 30 | Workbench | 1 charcoal, 1 insulating varnish | 4 resistor paste | - |
| `mix_resistor_paste` | 30 | Ball mill | 1 charcoal, 1 insulating varnish | 6 resistor paste | 6.0 N·m, 4 turns |
| `ceramic_substrate` | 30 | Workbench | 1 porcelain insulator | 4 ceramic plate | - |
| `saw_ceramic_substrate` | 30 | Industrial saw | 1 porcelain insulator | 6 ceramic plate | 10.0 N·m, 4 turns |
| `tin_foil` | 30 | Workbench | 1 tin ingot | 4 tin foil | - |
| `roll_tin_foil` | 30 | Rolling mill | 1 tin ingot | 6 tin foil | 15.0 N·m, 4 turns |
| `carbon_resistor` | 30 | Electronics workbench | 1 resistor paste, 1 ceramic plate, 8 component leads | 8 carbon resistor | - |
| `precision_resistor` | 30 | Electronics workbench | 1 resistor paste, 1 ceramic plate, 4 component leads, 1 tin foil | 4 precision resistor | - |
| `power_resistor` | 30 | Electronics workbench | 1 heating wire, 1 ceramic insulator, 2 component leads | 2 power resistor | - |
| `trimmer_resistor` | 30 | Electronics workbench | 1 resistor paste, 1 ceramic plate, 1 spring, 1 lead frame | 2 variable resistor | - |
| `potentiometer` | 30 | Electronics workbench | 1 resistor paste, 1 ceramic plate, 1 steel rod, 1 lead frame | 2 potentiometer 10 kilohm | - |
| `thermistor` | 30 | Electronics workbench | 1 crushed iron ore, 4 component leads, 1 clear glass | 2 thermistor | - |
| `photoresistor` | 30 | Electronics workbench | 1 lead plate, 4 component leads, 1 clear glass | 2 photoresistor | - |
| `ceramic_capacitor` | 30 | Electronics workbench | 1 ceramic plate, 1 tin foil, 8 component leads | 8 ceramic capacitor | - |
| `film_capacitor` | 30 | Electronics workbench | 1 insulating paper, 1 tin foil, 4 component leads | 4 film capacitor | - |
| `electrolytic_capacitor` | 30 | Electronics workbench | 1 sealed electrolyte, 2 tin foil, 1 insulating paper, 4 component leads | 4 electrolytic capacitor | - |
| `reservoir_capacitor` | 30 | Electronics workbench | 2 sealed electrolyte, 6 tin foil, 3 insulating paper, 1 terminal block | 2 reservoir capacitor | - |
| `signal_inductor` | 30 | Electronics workbench | 1 ferrite core, 1 magnet wire, 2 component leads | 2 signal inductor | - |
| `power_inductor` | 30 | Electronics workbench | 2 ferrite core, 3 magnet wire, 2 component leads | 1 power inductor | - |
| `board_transformer` | 30 | Electronics workbench | 1 laminated core, 4 magnet wire, 1 lead frame | 2 board transformer | - |
| `voltage_regulator` | 30 | Electronics workbench | 4 transistor die, 1 ceramic plate, 1 lead frame, 1 bonding wire, 1 cooling plate | 2 voltage regulator | - |
| `operational_amplifier` | 30 | Electronics workbench | 8 transistor die, 1 ceramic plate, 1 lead frame, 1 bonding wire, 1 moulding resin | 2 operational amplifier | - |
| `signal_relay` | 30 | Electronics workbench | 1 electromagnet, 1 contact set, 1 lead frame, 1 moulding resin | 1 signal relay 12 v | - |
| `crystal_clock` | 30 | Electronics workbench | 1 washed quartz, 2 npn transistor, 1 lead frame, 1 steel sheet | 1 crystal clock | - |
| `clock_module` | 30 | Electronics workbench | 1 timer chip, 1 potentiometer 10 kilohm, 1 film capacitor, 1 lead frame | 1 adjustable clock | - |
| `dip_switch` | 31 | Electronics workbench | 4 contact set, 1 lead frame, 1 moulding resin | 2 switch row | - |
| `pulse_button` | 32 | Electronics workbench | 1 push button, closing, 2 npn transistor, 2 carbon resistor, 1 lead frame | 1 pulse button | - |
| `led_array` | 31 | Electronics workbench | 8 light-emitting diode, 8 carbon resistor, 1 lead frame, 1 moulding resin | 1 lamp row | - |
| `seven_segment` | 32 | Electronics workbench | 7 light-emitting diode, 7 carbon resistor, 1 lead frame, 1 moulding resin | 1 seven-segment display | - |
| `binary_display` | 32 | Electronics workbench | 2 seven-segment display, 2 display decoder chip, 1 lead frame | 1 two-figure display | - |
| `character_display` | 32 | Electronics workbench | 2 clear glass, 16 light-emitting diode, 2 register chip, 8 bits, 2 decoder chip, 2 lead frame | 1 character display | - |
| `line_driver` | 33 | Electronics workbench | 4 npn transistor, 1 power diode, 1 lead frame, 1 cooling plate | 1 driver, four ways | - |
| `motor_bridge` | 33 | Electronics workbench | 4 power mosfet, 4 signal diode, 1 lead frame, 1 cooling plate | 1 motor bridge | - |
| `relay_board` | 33 | Electronics workbench | 1 relay, 1 npn transistor, 1 signal diode, 1 carbon resistor, 1 terminal block | 1 relay module | - |
| `serial_interface` | 35 | Electronics workbench | 1 shift register chip, 1 three-state buffer chip, 1 crystal clock, 1 terminal block | 1 serial interface | - |
| `glass_fibre` | 33 | Wire mill | 1 clear glass | 4 glass fibre | 8.0 N·m, 4 turns |
| `fibreglass_board` | 33 | Laminator | 2 glass fibre, 1 moulding resin | 2 fibreglass board | 20.0 N·m, 4 turns |
| `copper_foil` | 33 | Rolling mill | 1 copper strip | 4 copper foil | 18.0 N·m, 4 turns |
| `copper_clad_board` | 33 | Laminator | 1 fibreglass board, 2 copper foil | 1 copper-clad board | 24.0 N·m, 4 turns |
| `etch_resist` | 33 | Electronics workbench | 1 insulating varnish, 1 coal tar | 6 track ink | - |
| `solder_mask` | 33 | Electronics workbench | 1 insulating varnish, 1 copper grit | 6 green coat | - |
| `flux` | 31 | Electronics workbench | 1 raw latex, 1 coal tar | 6 flux | - |
| `solder_wire` | 31 | Electronics workbench | 1 tin ingot, 1 lead ingot, 1 flux | 12 solder wire | - |
| `solder_paste` | 33 | Electronics workbench | 1 tin ingot, 1 lead ingot, 2 flux | 12 solder paste | - |
| `breadboard_small` | 30 | Electronics workbench | 1 moulding resin, 4 spring | 1 small breadboard | - |
| `breadboard` | 30 | Electronics workbench | 2 moulding resin, 8 spring, 1 copper strip | 1 breadboard | - |
| `breadboard_large` | 31 | Electronics workbench | 1 breadboard, 1 small breadboard | 1 large breadboard | - |
| `breadboard_lab` | 31 | Electronics workbench | 2 large breadboard, 1 steel sheet, 1 terminal block | 1 laboratory breadboard | - |
| `jumper_wire` | 30 | Electronics workbench | 1 copper wire, 1 rubber sheet | 24 jumper wire | - |
| `sensor_cable` | 30 | Electronics workbench | 2 copper wire, 1 rubber sheet | 8 sensor cable | - |
| `data_cable` | 35 | Electronics workbench | 2 copper wire, 1 rubber sheet, 1 tin foil | 12 data cable | - |
| `tweezers` | 30 | Workbench | 1 steel sheet | 1 tweezers | - |
| `precision_cutter` | 30 | Workbench | 1 steel plate, 1 spring, 1 rubber sheet | 1 flush cutter | - |
| `precision_screwdriver` | 30 | Workbench | 1 steel rod, 1 bronze bushing | 1 precision screwdriver | - |
| `fine_soldering_iron` | 31 | Electronics workbench | 1 heating wire, 1 copper wire, 1 ceramic insulator, 1 wooden rod | 1 fine soldering iron | - |
| `desoldering_pump` | 31 | Electronics workbench | 1 copper tube, 1 spring, 1 rubber sheet | 1 desoldering pump | - |
| `hand_drill` | 33 | Workbench | 2 machined gear, 1 steel rod, 1 cutting tool, 1 wooden rod | 1 hand drill | - |
| `inspection_lens` | 31 | Electronics workbench | 1 clear glass, 1 bronze bushing, 1 wooden rod | 1 inspection lens | - |
| `logic_probe` | 31 | Electronics workbench | 2 light-emitting diode, 2 npn transistor, 4 carbon resistor, 1 copper tube | 1 logic probe | - |
| `lab_supply` | 30 | Electronics workbench | 1 bench transformer, 4 power diode, 1 power transistor, 1 reservoir capacitor, 1 switch box | 1 laboratory supply | - |
| `digital_multimeter` | 30 | Electronics workbench | 1 test meter, 1 operational amplifier, 4 precision resistor, 4 light-emitting diode | 1 digital multimeter | - |
| `oscilloscope` | 30 | Electronics workbench | 4 clear glass, 2 electromagnet, 2 operational amplifier, 8 npn transistor, 1 switch box | 1 oscilloscope | - |
| `function_generator` | 30 | Electronics workbench | 2 operational amplifier, 2 potentiometer 10 kilohm, 4 film capacitor, 4 npn transistor, 1 switch box | 1 function generator | - |
| `frequency_counter` | 31 | Electronics workbench | 1 crystal clock, 1 timer chip, 12 npn transistor, 8 light-emitting diode, 1 switch box | 1 frequency counter | - |
| `component_tester` | 31 | Electronics workbench | 1 operational amplifier, 4 precision resistor, 1 switch row, 4 light-emitting diode, 1 switch box | 1 component tester | - |
| `logic_analyzer` | 32 | Electronics workbench | 2 register chip, 8 bits, 2 counter chip, 1 lamp row, 1 crystal clock, 1 switch box | 1 logic analyzer | - |
| `motherboard` | 34 | Electronics workbench | 4 copper-clad board, 7 chip socket, 2 decoder chip, 2 bus chip, 1 crystal clock, 12 ceramic capacitor | 1 motherboard | - |
| `computer_supply` | 34 | Electronics workbench | 1 bench transformer, 4 power diode, 2 voltage regulator, 2 reservoir capacitor, 2 steel sheet | 1 computer supply | - |
| `computer_case` | 34 | Electronics workbench | 4 steel sheet, 4 steel bolts, 1 rubber sheet | 1 computer case | - |
| `keyboard` | 34 | Electronics workbench | 12 contact set, 12 spring, 4 moulding resin, 2 encoder chip, 1 register chip, 8 bits | 1 keyboard | - |
| `screen_tube` | 34 | Electronics workbench | 6 clear glass, 2 electromagnet, 1 heating wire, 1 copper foil | 1 picture tube | - |
| `silicon_furnace` | 29 | Workbench | 6 furnace lining, 4 copper bar, 4 steel plate, 2 insulation panel, 2 terminal block | 1 silicon furnace | - |
| `crystal_grower` | 29 | Workbench | 1 steel machine frame, 6 heating wire, 2 glass pane, 1 induction motor, 2 precision gear, 4 copper tube | 1 crystal grower | - |
| `wafer_saw` | 29 | Workbench | 2 cutting tool, 1 induction motor, 1 machine spindle, 1 housing casting, 1 copper tube | 1 wafer saw | - |
| `wafer_polisher` | 29 | Workbench | 2 steel plate, 2 reinforced rubber, 1 induction motor, 1 machine spindle, 1 housing casting | 1 wafer polisher | - |
| `process_chamber` | 29 | Workbench | 4 heating wire, 3 glass pane, 4 steel sheet, 2 valve body, 1 switch box, 2 copper tube | 1 process chamber | - |
| `die_saw` | 29 | Workbench | 1 cutting tool, 1 induction motor, 1 machine spindle, 2 steel sheet | 1 die saw | - |
| `packaging_press` | 29 | Workbench | 1 steel machine frame, 1 induction motor, 2 machined gear, 2 heating wire, 1 switch box | 1 packaging press | - |
| `electronics_assembler` | 30 | Workbench | 1 steel machine frame, 1 three-phase motor, 4 precision gear, 4 relay, 8 npn transistor, 1 switch box | 1 electronics assembler | - |
| `laminator` | 33 | Workbench | 1 steel machine frame, 1 induction motor, 4 steel rod, 2 heating wire, 2 machined gear | 1 laminator | - |
| `pcb_printer` | 33 | Workbench | 1 induction motor, 1 machine spindle, 8 npn transistor, 1 switch box, 2 steel sheet | 1 board printer | - |
| `pcb_drill` | 33 | Workbench | 1 induction motor, 2 machine spindle, 1 drill head, 4 npn transistor, 2 steel sheet | 1 board drill | - |
| `pcb_finisher` | 33 | Workbench | 4 heating wire, 4 steel sheet, 1 insulation panel, 1 switch box | 1 board finisher | - |
| `component_placer` | 33 | Workbench | 1 induction motor, 2 precision gear, 12 npn transistor, 2 solenoid, 1 steel machine frame | 1 component placer | - |
| `reflow_oven` | 33 | Workbench | 6 heating wire, 4 steel sheet, 2 insulation panel, 1 switch box, 1 thermistor | 1 soldering oven | - |
| `board_tester` | 33 | Workbench | 24 spring, 1 induction motor, 1 lamp row, 2 comparator chip, 1 switch box | 1 board tester | - |
| `wafer_furnace` | 33 | Workbench | 4 heating wire, 4 clear glass, 4 steel sheet, 1 insulation panel, 1 thermistor | 1 wafer furnace | - |
| `pattern_projector` | 33 | Workbench | 6 clear glass, 2 lamp bulb, 1 induction motor, 4 precision gear, 1 steel machine frame, 2 operational amplifier | 1 pattern projector | - |
| `die_bonder` | 33 | Workbench | 1 induction motor, 2 precision gear, 2 solenoid, 1 clear glass, 8 npn transistor | 1 die bonder | - |
| `chip_tester` | 33 | Workbench | 1 induction motor, 16 spring, 2 comparator chip, 1 counter chip, 1 clear glass, 1 switch box | 1 wafer tester | - |
| `electronics_workbench` | 30 | Workbench | 1 steel machine frame, 4 planks, 1 bench transformer, 4 terminal block, 1 lamp bulb, 4 rectifier diode | 1 electronics workbench | - |
| `electronics_housing` | 33 | Electronics workbench | 1 switch box, 4 terminal strip, 4 rectifier diode, 1 voltage regulator, 1 reservoir capacitor | 1 electronics housing | - |
| `sensor_controller` | 35 | Electronics workbench | 1 microcontroller, 1 serial interface, 1 copper-clad board, 1 electronics housing | 1 sensor controller | - |
| `motor_controller` | 35 | Electronics workbench | 1 microcontroller, 1 serial interface, 1 relay module, 1 copper-clad board, 1 electronics housing | 1 pump controller | - |
| `industrial_controller` | 35 | Electronics workbench | 1 microcontroller, 1 serial interface, 4 relay module, 2 copper-clad board, 1 electronics housing | 1 industrial controller | - |
| `motor_drive` | 35 | Electronics workbench | 4 power mosfet, 4 power diode, 1 power inductor, 2 reservoir capacitor, 1 switch box | 1 motor drive | - |
| `temperature_sensor` | 30 | Electronics workbench | 1 thermistor, 2 precision resistor, 1 operational amplifier, 1 steel tube | 1 temperature sensor | - |
| `light_sensor` | 30 | Electronics workbench | 1 photoresistor, 1 precision resistor, 1 clear glass, 1 steel sheet | 1 light sensor | - |
| `level_sensor` | 30 | Electronics workbench | 1 potentiometer 10 kilohm, 1 steel rod, 1 copper tube, 1 terminal block | 1 level sensor | - |
| `pressure_sensor` | 30 | Electronics workbench | 4 precision resistor, 1 operational amplifier, 1 industrial seal, 1 steel sheet | 1 pressure sensor | - |
| `speed_sensor` | 30 | Electronics workbench | 1 permanent magnet, 1 signal inductor, 2 signal diode, 1 operational amplifier | 1 speed sensor | - |
| `position_sensor` | 30 | Electronics workbench | 1 potentiometer 10 kilohm, 2 spring, 1 steel rod, 1 terminal block | 1 position sensor | - |
| `proximity_sensor` | 30 | Electronics workbench | 1 signal inductor, 2 npn transistor, 2 film capacitor, 1 copper tube | 1 proximity sensor | - |
| `current_sensor` | 30 | Electronics workbench | 2 ferrite core, 1 magnet wire, 1 operational amplifier, 1 terminal block | 1 current sensor | - |
| `voltage_sensor` | 30 | Electronics workbench | 4 precision resistor, 4 signal diode, 1 operational amplifier, 1 terminal block | 1 voltage sensor | - |
| `flow_sensor` | 30 | Electronics workbench | 1 water meter, 1 photodiode, 1 light-emitting diode, 1 operational amplifier | 1 flow sensor | - |
| `computer` | 34 | Electronics workbench | 1 computer case, 1 motherboard, 1 computer supply, 1 keyboard, 1 picture tube | 1 computer | - |
| `monitoring_station` | 35 | Electronics workbench | 1 computer case, 1 microcontroller, 1 serial interface, 2 picture tube, 1 computer supply, 4 push button, closing | 1 monitoring station | - |
| `data_hub` | 35 | Electronics workbench | 2 serial interface, 4 three-state buffer chip, 1 switch box | 1 data hub | - |
| `press_signal_diode` | 29 | Packaging press | 4 junction die, 4 component leads, 1 clear glass | 6 signal diode | 14.0 N·m, 4 turns |
| `press_rectifier_diode` | 29 | Packaging press | 4 junction die, 4 component leads, 1 moulding resin | 6 rectifier diode | 14.0 N·m, 4 turns |
| `press_power_diode` | 29 | Packaging press | 4 junction die, 1 cooling plate, 1 ceramic insulator, 1 copper wire | 3 power diode | 14.0 N·m, 4 turns |
| `press_zener_diode` | 29 | Packaging press | 4 junction die, 1 donor material, 4 component leads, 1 clear glass | 6 zener diode | 14.0 N·m, 4 turns |
| `press_led` | 29 | Packaging press | 4 junction die, 1 acceptor material, 4 component leads, 1 moulding resin | 6 light-emitting diode | 14.0 N·m, 4 turns |
| `press_photodiode` | 29 | Packaging press | 2 junction die, 1 clear glass, 1 lead frame | 3 photodiode | 14.0 N·m, 4 turns |
| `press_npn_transistor` | 29 | Packaging press | 4 transistor die, 1 lead frame, 1 bonding wire, 1 moulding resin | 6 npn transistor | 14.0 N·m, 4 turns |
| `press_pnp_transistor` | 29 | Packaging press | 4 transistor die, 1 lead frame, 1 bonding wire, 1 moulding resin, 1 acceptor material | 6 pnp transistor | 14.0 N·m, 4 turns |
| `press_nmos_transistor` | 29 | Packaging press | 4 transistor die, 1 lead frame, 1 bonding wire, 1 moulding resin, 1 quartz powder | 6 n-channel mosfet | 14.0 N·m, 4 turns |
| `press_pmos_transistor` | 29 | Packaging press | 4 transistor die, 1 lead frame, 1 bonding wire, 1 moulding resin, 1 quartz powder, 1 acceptor material | 6 p-channel mosfet | 14.0 N·m, 4 turns |
| `press_power_transistor` | 29 | Packaging press | 4 transistor die, 1 lead frame, 1 bonding wire, 1 cooling plate | 2 power transistor | 14.0 N·m, 4 turns |
| `press_power_mosfet` | 29 | Packaging press | 4 transistor die, 1 lead frame, 1 bonding wire, 1 cooling plate, 1 quartz powder | 2 power mosfet | 14.0 N·m, 4 turns |
| `ic_inverter` | 32 | Electronics workbench | 6 npn transistor, 3 carbon resistor, 1 ceramic plate, 1 lead frame | 1 inverter chip | - |
| `pack_ic_inverter` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 inverter chip | 14.0 N·m, 8 turns |
| `ic_schmitt` | 32 | Electronics workbench | 8 npn transistor, 4 carbon resistor, 1 ceramic plate, 1 lead frame | 1 schmitt inverter chip | - |
| `pack_ic_schmitt` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 schmitt inverter chip | 14.0 N·m, 8 turns |
| `ic_and` | 32 | Electronics workbench | 10 npn transistor, 5 carbon resistor, 1 ceramic plate, 1 lead frame | 1 and chip | - |
| `pack_ic_and` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 and chip | 14.0 N·m, 8 turns |
| `ic_or` | 32 | Electronics workbench | 10 npn transistor, 5 carbon resistor, 1 ceramic plate, 1 lead frame | 1 or chip | - |
| `pack_ic_or` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 or chip | 14.0 N·m, 8 turns |
| `ic_nand` | 32 | Electronics workbench | 8 npn transistor, 4 carbon resistor, 1 ceramic plate, 1 lead frame | 1 nand chip | - |
| `pack_ic_nand` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 nand chip | 14.0 N·m, 8 turns |
| `ic_nor` | 32 | Electronics workbench | 8 npn transistor, 4 carbon resistor, 1 ceramic plate, 1 lead frame | 1 nor chip | - |
| `pack_ic_nor` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 nor chip | 14.0 N·m, 8 turns |
| `ic_xor` | 32 | Electronics workbench | 12 npn transistor, 6 carbon resistor, 1 ceramic plate, 1 lead frame | 1 xor chip | - |
| `pack_ic_xor` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 xor chip | 14.0 N·m, 8 turns |
| `ic_xnor` | 32 | Electronics workbench | 12 npn transistor, 6 carbon resistor, 1 ceramic plate, 1 lead frame | 1 xnor chip | - |
| `pack_ic_xnor` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 xnor chip | 14.0 N·m, 8 turns |
| `ic_buffer` | 32 | Electronics workbench | 10 npn transistor, 5 carbon resistor, 1 ceramic plate, 1 lead frame | 1 three-state buffer chip | - |
| `pack_ic_buffer` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 three-state buffer chip | 14.0 N·m, 8 turns |
| `ic_mux` | 32 | Electronics workbench | 12 npn transistor, 6 carbon resistor, 1 ceramic plate, 1 lead frame | 1 selector chip | - |
| `pack_ic_mux` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 selector chip | 14.0 N·m, 8 turns |
| `ic_decoder` | 32 | Electronics workbench | 16 npn transistor, 8 carbon resistor, 1 ceramic plate, 1 lead frame | 1 decoder chip | - |
| `pack_ic_decoder` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 decoder chip | 14.0 N·m, 8 turns |
| `ic_encoder` | 32 | Electronics workbench | 18 npn transistor, 9 carbon resistor, 1 ceramic plate, 1 lead frame | 1 encoder chip | - |
| `pack_ic_encoder` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 encoder chip | 14.0 N·m, 8 turns |
| `ic_display_decoder` | 32 | Electronics workbench | 24 npn transistor, 12 carbon resistor, 1 ceramic plate, 1 lead frame | 1 display decoder chip | - |
| `pack_ic_display_decoder` | 32 | Packaging press | 2 mounted logic die, 1 chip package | 1 display decoder chip | 14.0 N·m, 8 turns |
| `ic_adder` | 32 | Electronics workbench | 24 npn transistor, 12 carbon resistor, 1 ceramic plate, 1 lead frame | 1 adder chip | - |
| `pack_ic_adder` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 adder chip | 14.0 N·m, 8 turns |
| `ic_comparator` | 32 | Electronics workbench | 24 npn transistor, 12 carbon resistor, 1 ceramic plate, 1 lead frame | 1 comparator chip | - |
| `pack_ic_comparator` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 comparator chip | 14.0 N·m, 8 turns |
| `ic_alu` | 33 | Electronics workbench | 60 npn transistor, 30 carbon resistor, 3 ceramic plate, 1 lead frame | 1 arithmetic chip | - |
| `pack_ic_alu` | 33 | Packaging press | 3 mounted logic die, 1 chip package | 1 arithmetic chip | 14.0 N·m, 8 turns |
| `ic_latch` | 32 | Electronics workbench | 16 npn transistor, 8 carbon resistor, 1 ceramic plate, 1 lead frame | 1 latch chip | - |
| `pack_ic_latch` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 latch chip | 14.0 N·m, 8 turns |
| `ic_flipflop` | 32 | Electronics workbench | 16 npn transistor, 8 carbon resistor, 1 ceramic plate, 1 lead frame | 1 d flip-flop chip | - |
| `pack_ic_flipflop` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 d flip-flop chip | 14.0 N·m, 8 turns |
| `ic_jk` | 32 | Electronics workbench | 18 npn transistor, 9 carbon resistor, 1 ceramic plate, 1 lead frame | 1 jk flip-flop chip | - |
| `pack_ic_jk` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 jk flip-flop chip | 14.0 N·m, 8 turns |
| `ic_register` | 32 | Electronics workbench | 24 npn transistor, 12 carbon resistor, 1 ceramic plate, 1 lead frame | 1 register chip, 4 bits | - |
| `pack_ic_register` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 register chip, 4 bits | 14.0 N·m, 8 turns |
| `ic_register_8` | 32 | Electronics workbench | 32 npn transistor, 16 carbon resistor, 2 ceramic plate, 1 lead frame | 1 register chip, 8 bits | - |
| `pack_ic_register_8` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 register chip, 8 bits | 14.0 N·m, 8 turns |
| `ic_counter` | 32 | Electronics workbench | 32 npn transistor, 16 carbon resistor, 2 ceramic plate, 1 lead frame | 1 counter chip | - |
| `pack_ic_counter` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 counter chip | 14.0 N·m, 8 turns |
| `ic_decade` | 32 | Electronics workbench | 32 npn transistor, 16 carbon resistor, 2 ceramic plate, 1 lead frame | 1 decade counter chip | - |
| `pack_ic_decade` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 decade counter chip | 14.0 N·m, 8 turns |
| `ic_shift` | 32 | Electronics workbench | 32 npn transistor, 16 carbon resistor, 2 ceramic plate, 1 lead frame | 1 shift register chip | - |
| `pack_ic_shift` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 shift register chip | 14.0 N·m, 8 turns |
| `ic_memory` | 33 | Electronics workbench | 80 npn transistor, 40 carbon resistor, 3 ceramic plate, 1 lead frame | 1 memory chip, 16 by 4 | - |
| `pack_ic_memory` | 33 | Packaging press | 4 mounted logic die, 1 chip package | 1 memory chip, 16 by 4 | 14.0 N·m, 8 turns |
| `ic_bus` | 32 | Electronics workbench | 24 npn transistor, 12 carbon resistor, 1 ceramic plate, 1 lead frame | 1 bus chip | - |
| `pack_ic_bus` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 bus chip | 14.0 N·m, 8 turns |
| `ic_clock_buffer` | 32 | Electronics workbench | 8 npn transistor, 4 carbon resistor, 1 ceramic plate, 1 lead frame | 1 clock distributor chip | - |
| `pack_ic_clock_buffer` | 32 | Packaging press | 1 mounted logic die, 1 chip package | 1 clock distributor chip | 14.0 N·m, 8 turns |
| `ic_timer` | 30 | Electronics workbench | 10 npn transistor, 5 carbon resistor, 1 ceramic plate, 1 lead frame | 1 timer chip | - |
| `pack_ic_timer` | 30 | Packaging press | 1 mounted logic die, 1 chip package | 1 timer chip | 14.0 N·m, 8 turns |
| `ic_adc` | 30 | Electronics workbench | 40 npn transistor, 20 carbon resistor, 2 ceramic plate, 1 lead frame | 1 converter chip, analog to digital | - |
| `pack_ic_adc` | 30 | Packaging press | 2 mounted logic die, 1 chip package | 1 converter chip, analog to digital | 14.0 N·m, 8 turns |
| `ic_dac` | 30 | Electronics workbench | 12 npn transistor, 6 carbon resistor, 1 ceramic plate, 1 lead frame | 1 converter chip, digital to analog | - |
| `pack_ic_dac` | 30 | Packaging press | 1 mounted logic die, 1 chip package | 1 converter chip, digital to analog | 14.0 N·m, 8 turns |
| `assemble_photo_lacquer` | 33 | Electronics assembler | 1 insulating varnish, 1 raw latex | 8 photo lacquer | 24.0 N·m, 8 turns |
| `assemble_circuit_mask` | 33 | Electronics assembler | 1 clear glass, 1 tin foil, 1 photo lacquer | 2 circuit mask | 24.0 N·m, 8 turns |
| `assemble_ic_package` | 33 | Electronics assembler | 2 moulding resin, 1 lead frame | 4 chip package | 24.0 N·m, 8 turns |
| `assemble_ceramic_package` | 34 | Electronics assembler | 2 ceramic plate, 1 lead frame, 1 cooling plate | 2 ceramic chip package | 24.0 N·m, 8 turns |
| `assemble_ic_socket` | 34 | Electronics assembler | 1 moulding resin, 2 spring, 1 lead frame | 4 chip socket | 24.0 N·m, 8 turns |
| `assemble_carbon_resistor` | 30 | Electronics assembler | 1 resistor paste, 1 ceramic plate, 8 component leads | 12 carbon resistor | 24.0 N·m, 8 turns |
| `assemble_precision_resistor` | 30 | Electronics assembler | 1 resistor paste, 1 ceramic plate, 4 component leads, 1 tin foil | 8 precision resistor | 24.0 N·m, 8 turns |
| `assemble_power_resistor` | 30 | Electronics assembler | 1 heating wire, 1 ceramic insulator, 2 component leads | 4 power resistor | 24.0 N·m, 8 turns |
| `assemble_trimmer_resistor` | 30 | Electronics assembler | 1 resistor paste, 1 ceramic plate, 1 spring, 1 lead frame | 4 variable resistor | 24.0 N·m, 8 turns |
| `assemble_potentiometer` | 30 | Electronics assembler | 1 resistor paste, 1 ceramic plate, 1 steel rod, 1 lead frame | 4 potentiometer 10 kilohm | 24.0 N·m, 8 turns |
| `assemble_thermistor` | 30 | Electronics assembler | 1 crushed iron ore, 4 component leads, 1 clear glass | 4 thermistor | 24.0 N·m, 8 turns |
| `assemble_photoresistor` | 30 | Electronics assembler | 1 lead plate, 4 component leads, 1 clear glass | 4 photoresistor | 24.0 N·m, 8 turns |
| `assemble_ceramic_capacitor` | 30 | Electronics assembler | 1 ceramic plate, 1 tin foil, 8 component leads | 12 ceramic capacitor | 24.0 N·m, 8 turns |
| `assemble_film_capacitor` | 30 | Electronics assembler | 1 insulating paper, 1 tin foil, 4 component leads | 8 film capacitor | 24.0 N·m, 8 turns |
| `assemble_electrolytic_capacitor` | 30 | Electronics assembler | 1 sealed electrolyte, 2 tin foil, 1 insulating paper, 4 component leads | 8 electrolytic capacitor | 24.0 N·m, 8 turns |
| `assemble_reservoir_capacitor` | 30 | Electronics assembler | 2 sealed electrolyte, 6 tin foil, 3 insulating paper, 1 terminal block | 4 reservoir capacitor | 24.0 N·m, 8 turns |
| `assemble_signal_inductor` | 30 | Electronics assembler | 1 ferrite core, 1 magnet wire, 2 component leads | 4 signal inductor | 24.0 N·m, 8 turns |
| `assemble_power_inductor` | 30 | Electronics assembler | 2 ferrite core, 3 magnet wire, 2 component leads | 2 power inductor | 24.0 N·m, 8 turns |
| `assemble_board_transformer` | 30 | Electronics assembler | 1 laminated core, 4 magnet wire, 1 lead frame | 4 board transformer | 24.0 N·m, 8 turns |
| `assemble_voltage_regulator` | 30 | Electronics assembler | 4 transistor die, 1 ceramic plate, 1 lead frame, 1 bonding wire, 1 cooling plate | 4 voltage regulator | 24.0 N·m, 8 turns |
| `assemble_operational_amplifier` | 30 | Electronics assembler | 8 transistor die, 1 ceramic plate, 1 lead frame, 1 bonding wire, 1 moulding resin | 4 operational amplifier | 24.0 N·m, 8 turns |
| `assemble_signal_relay` | 30 | Electronics assembler | 1 electromagnet, 1 contact set, 1 lead frame, 1 moulding resin | 2 signal relay 12 v | 24.0 N·m, 8 turns |
| `assemble_crystal_clock` | 30 | Electronics assembler | 1 washed quartz, 2 npn transistor, 1 lead frame, 1 steel sheet | 2 crystal clock | 24.0 N·m, 8 turns |
| `assemble_clock_module` | 30 | Electronics assembler | 1 timer chip, 1 potentiometer 10 kilohm, 1 film capacitor, 1 lead frame | 2 adjustable clock | 24.0 N·m, 8 turns |
| `assemble_dip_switch` | 31 | Electronics assembler | 4 contact set, 1 lead frame, 1 moulding resin | 4 switch row | 24.0 N·m, 8 turns |
| `assemble_pulse_button` | 32 | Electronics assembler | 1 push button, closing, 2 npn transistor, 2 carbon resistor, 1 lead frame | 2 pulse button | 24.0 N·m, 8 turns |
| `assemble_led_array` | 31 | Electronics assembler | 8 light-emitting diode, 8 carbon resistor, 1 lead frame, 1 moulding resin | 2 lamp row | 24.0 N·m, 8 turns |
| `assemble_seven_segment` | 32 | Electronics assembler | 7 light-emitting diode, 7 carbon resistor, 1 lead frame, 1 moulding resin | 2 seven-segment display | 24.0 N·m, 8 turns |
| `assemble_binary_display` | 32 | Electronics assembler | 2 seven-segment display, 2 display decoder chip, 1 lead frame | 2 two-figure display | 24.0 N·m, 8 turns |
| `assemble_character_display` | 32 | Electronics assembler | 2 clear glass, 16 light-emitting diode, 2 register chip, 8 bits, 2 decoder chip, 2 lead frame | 2 character display | 24.0 N·m, 8 turns |
| `assemble_line_driver` | 33 | Electronics assembler | 4 npn transistor, 1 power diode, 1 lead frame, 1 cooling plate | 2 driver, four ways | 24.0 N·m, 8 turns |
| `assemble_motor_bridge` | 33 | Electronics assembler | 4 power mosfet, 4 signal diode, 1 lead frame, 1 cooling plate | 2 motor bridge | 24.0 N·m, 8 turns |
| `assemble_relay_board` | 33 | Electronics assembler | 1 relay, 1 npn transistor, 1 signal diode, 1 carbon resistor, 1 terminal block | 2 relay module | 24.0 N·m, 8 turns |
| `assemble_serial_interface` | 35 | Electronics assembler | 1 shift register chip, 1 three-state buffer chip, 1 crystal clock, 1 terminal block | 2 serial interface | 24.0 N·m, 8 turns |
| `assemble_etch_resist` | 33 | Electronics assembler | 1 insulating varnish, 1 coal tar | 9 track ink | 24.0 N·m, 8 turns |
| `assemble_solder_mask` | 33 | Electronics assembler | 1 insulating varnish, 1 copper grit | 9 green coat | 24.0 N·m, 8 turns |
| `assemble_flux` | 31 | Electronics assembler | 1 raw latex, 1 coal tar | 9 flux | 24.0 N·m, 8 turns |
| `assemble_solder_wire` | 31 | Electronics assembler | 1 tin ingot, 1 lead ingot, 1 flux | 18 solder wire | 24.0 N·m, 8 turns |
| `assemble_solder_paste` | 33 | Electronics assembler | 1 tin ingot, 1 lead ingot, 2 flux | 18 solder paste | 24.0 N·m, 8 turns |
| `assemble_breadboard_small` | 30 | Electronics assembler | 1 moulding resin, 4 spring | 2 small breadboard | 24.0 N·m, 8 turns |
| `assemble_breadboard` | 30 | Electronics assembler | 2 moulding resin, 8 spring, 1 copper strip | 2 breadboard | 24.0 N·m, 8 turns |
| `assemble_breadboard_large` | 31 | Electronics assembler | 1 breadboard, 1 small breadboard | 2 large breadboard | 24.0 N·m, 8 turns |
| `assemble_breadboard_lab` | 31 | Electronics assembler | 2 large breadboard, 1 steel sheet, 1 terminal block | 2 laboratory breadboard | 24.0 N·m, 8 turns |
| `assemble_jumper_wire` | 30 | Electronics assembler | 1 copper wire, 1 rubber sheet | 36 jumper wire | 24.0 N·m, 8 turns |
| `assemble_sensor_cable` | 30 | Electronics assembler | 2 copper wire, 1 rubber sheet | 12 sensor cable | 24.0 N·m, 8 turns |
| `assemble_data_cable` | 35 | Electronics assembler | 2 copper wire, 1 rubber sheet, 1 tin foil | 18 data cable | 24.0 N·m, 8 turns |
| `assemble_motherboard` | 34 | Electronics assembler | 4 copper-clad board, 7 chip socket, 2 decoder chip, 2 bus chip, 1 crystal clock, 12 ceramic capacitor | 1 motherboard | 24.0 N·m, 24 turns |
| `assemble_computer_supply` | 34 | Electronics assembler | 1 bench transformer, 4 power diode, 2 voltage regulator, 2 reservoir capacitor, 2 steel sheet | 1 computer supply | 24.0 N·m, 24 turns |
| `assemble_computer_case` | 34 | Electronics assembler | 4 steel sheet, 4 steel bolts, 1 rubber sheet | 1 computer case | 24.0 N·m, 24 turns |
| `assemble_keyboard` | 34 | Electronics assembler | 12 contact set, 12 spring, 4 moulding resin, 2 encoder chip, 1 register chip, 8 bits | 1 keyboard | 24.0 N·m, 24 turns |
| `assemble_screen_tube` | 34 | Electronics assembler | 6 clear glass, 2 electromagnet, 1 heating wire, 1 copper foil | 1 picture tube | 24.0 N·m, 24 turns |
| `assemble_electronics_housing` | 33 | Electronics assembler | 1 switch box, 4 terminal strip, 4 rectifier diode, 1 voltage regulator, 1 reservoir capacitor | 1 electronics housing | 24.0 N·m, 24 turns |
| `assemble_sensor_controller` | 35 | Electronics assembler | 1 microcontroller, 1 serial interface, 1 copper-clad board, 1 electronics housing | 1 sensor controller | 24.0 N·m, 24 turns |
| `assemble_motor_controller` | 35 | Electronics assembler | 1 microcontroller, 1 serial interface, 1 relay module, 1 copper-clad board, 1 electronics housing | 1 pump controller | 24.0 N·m, 24 turns |
| `assemble_industrial_controller` | 35 | Electronics assembler | 1 microcontroller, 1 serial interface, 4 relay module, 2 copper-clad board, 1 electronics housing | 1 industrial controller | 24.0 N·m, 24 turns |
| `assemble_motor_drive` | 35 | Electronics assembler | 4 power mosfet, 4 power diode, 1 power inductor, 2 reservoir capacitor, 1 switch box | 1 motor drive | 24.0 N·m, 24 turns |
| `assemble_temperature_sensor` | 30 | Electronics assembler | 1 thermistor, 2 precision resistor, 1 operational amplifier, 1 steel tube | 1 temperature sensor | 24.0 N·m, 24 turns |
| `assemble_light_sensor` | 30 | Electronics assembler | 1 photoresistor, 1 precision resistor, 1 clear glass, 1 steel sheet | 1 light sensor | 24.0 N·m, 24 turns |
| `assemble_level_sensor` | 30 | Electronics assembler | 1 potentiometer 10 kilohm, 1 steel rod, 1 copper tube, 1 terminal block | 1 level sensor | 24.0 N·m, 24 turns |
| `assemble_pressure_sensor` | 30 | Electronics assembler | 4 precision resistor, 1 operational amplifier, 1 industrial seal, 1 steel sheet | 1 pressure sensor | 24.0 N·m, 24 turns |
| `assemble_speed_sensor` | 30 | Electronics assembler | 1 permanent magnet, 1 signal inductor, 2 signal diode, 1 operational amplifier | 1 speed sensor | 24.0 N·m, 24 turns |
| `assemble_position_sensor` | 30 | Electronics assembler | 1 potentiometer 10 kilohm, 2 spring, 1 steel rod, 1 terminal block | 1 position sensor | 24.0 N·m, 24 turns |
| `assemble_proximity_sensor` | 30 | Electronics assembler | 1 signal inductor, 2 npn transistor, 2 film capacitor, 1 copper tube | 1 proximity sensor | 24.0 N·m, 24 turns |
| `assemble_current_sensor` | 30 | Electronics assembler | 2 ferrite core, 1 magnet wire, 1 operational amplifier, 1 terminal block | 1 current sensor | 24.0 N·m, 24 turns |
| `assemble_voltage_sensor` | 30 | Electronics assembler | 4 precision resistor, 4 signal diode, 1 operational amplifier, 1 terminal block | 1 voltage sensor | 24.0 N·m, 24 turns |
| `assemble_flow_sensor` | 30 | Electronics assembler | 1 water meter, 1 photodiode, 1 light-emitting diode, 1 operational amplifier | 1 flow sensor | 24.0 N·m, 24 turns |
| `assemble_computer` | 34 | Electronics assembler | 1 computer case, 1 motherboard, 1 computer supply, 1 keyboard, 1 picture tube | 1 computer | 24.0 N·m, 24 turns |
| `assemble_monitoring_station` | 35 | Electronics assembler | 1 computer case, 1 microcontroller, 1 serial interface, 2 picture tube, 1 computer supply, 4 push button, closing | 1 monitoring station | 24.0 N·m, 24 turns |
| `assemble_data_hub` | 35 | Electronics assembler | 2 serial interface, 4 three-state buffer chip, 1 switch box | 1 data hub | 24.0 N·m, 24 turns |
| `cut_ceramic_substrate` | 30 | Industrial saw | 1 dense ceramic | 8 ceramic plate | 12.0 N·m, 4 turns |
| `jacket_sensor_cable` | 30 | Electronics workbench | 2 copper wire, 1 cable jacket | 12 sensor cable | - |
| `jacket_data_cable` | 35 | Electronics workbench | 2 copper wire, 1 cable jacket, 1 tin foil | 18 data cable | - |
| `film_capacitor_polymer` | 30 | Electronics workbench | 1 insulating film, 1 tin foil, 6 component leads | 6 film capacitor | - |
| `assemble_jacket_sensor_cable` | 30 | Electronics assembler | 2 copper wire, 1 cable jacket | 18 sensor cable | 24.0 N·m, 8 turns |
| `assemble_jacket_data_cable` | 35 | Electronics assembler | 2 copper wire, 1 cable jacket, 1 tin foil | 27 data cable | 24.0 N·m, 8 turns |
| `assemble_film_capacitor_polymer` | 30 | Electronics assembler | 1 insulating film, 1 tin foil, 6 component leads | 9 film capacitor | 24.0 N·m, 8 turns |
