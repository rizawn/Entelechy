IZO LABS
ENTELECHY — MASTER PRODUCTION DIRECTIVE
ERA IV — THE ELECTRONIC & DIGITAL AGE
Production v0.6.0
From Electricity to Computation
Semiconductor Engineering, Electronics, Computer Architecture and Embedded Systems
PART I — PROJECT AUTHORITY
001. Project identity
Studio: Izo Labs.
Project: Entelechy.
Original codename: Genesis.
Previous milestone: Era III — The Electrical Revolution.
Target milestone: Era IV — The Electronic & Digital Age.
Target version: v0.6.0.
Entelechy is an original engineering sandbox and factory-building game inspired by the gameplay coherence of Factorio and Mindustry.
Its defining advantage is the ability to construct technology from fundamental engineering principles.
Era IV must allow players to manufacture electronic components, design circuits, build digital logic, manufacture circuit boards, construct computers and automate industrial processes using programmable devices.
002. Canonical workspace
Use the migrated Windows server workspace:
`C:\Users\DIREKTORAT SMK 23\OneDrive\Documents\entelechy`
Discover the actual project and repository layout.
Do not reuse obsolete paths from the previous computer.
Read the server migration reports before beginning.
003. Mandatory release dependency
Do not begin Era IV implementation until:

* Server migration is sufficiently verified.
* Era II v0.4.0 mandatory release requirements pass.
* Era III v0.5.0 mandatory release requirements pass.
* The electrical solver is stable.
* Terminal interactions function.
* Electrical circuit boards function.
* Electrical manufacturing functions.
* Water and steam regression tests pass.
* Existing saves load correctly.
* The actual v0.5.0 executable is verified.

Design research and planning may proceed before these gates pass.
Do not merge unfinished Era IV implementation into previous release branches.
004. Git branch
Create the Era IV branch only from the verified v0.5.0 release baseline.
Proposed branch:
`dev/v0.6.0-electronics`
Record the exact parent commit.
Preserve all historical releases.
Do not push externally without Founder authorization.
005. Approved development stack
Preserve:

* Godot.
* C17 native simulation core.
* C++ GDExtension bridge.
* Typed GDScript.
* Existing physics architecture.
* Forma 3D.
* Forma MCP.
* Godot MCP.
* CMake.
* MSVC.
* SCons.
* Git.
* Git LFS.
* Existing testing framework.

Operate as one principal Claude Opus agent.
Use Ponytail where genuinely available.
Do not use agent swarms.
Do not use Blender.
006. Existing directive continuity
Read:

* Steambridge production documentation.
* Era II production directive.
* Era II exhaustive functional audit.
* Era III DIRECTIVE.md.
* Era III CHECKPOINT.md.
* Factory Gameplay Review Directive.
* Server migration reports.
* Current GitBook documentation.
* Current item and recipe registry.

Do not reconstruct existing systems based solely on this directive.
007. Complete scope
Implement seven integrated phases:
Phase A — Semiconductor Engineering.
Phase B — Analog Electronics.
Phase C — Circuit Prototyping.
Phase D — Digital Logic.
Phase E — PCB Manufacturing and Integrated Circuits.
Phase F — Computer Architecture.
Phase G — Embedded Systems and IoT.
These phases belong to one major release.
Do not treat completion of only the first phase as completion of Era IV.
008. Content target
Target approximately 150–200 meaningful new or upgraded definitions.
Include:

* Materials.
* Electronic components.
* Manufacturing machinery.
* Laboratory equipment.
* Tools.
* Circuit boards.
* Digital logic components.
* Integrated circuits.
* Computer components.
* Embedded devices.
* Sensors.
* Industrial control interfaces.

Count actual new and upgraded definitions separately.
Do not add redundant items to satisfy a numerical quota.
PART II — GAMEPLAY AND TECHNOLOGICAL PHILOSOPHY
009. Primary progression
The intended progression is:
Extract silica and metals → Purify semiconductor materials → Manufacture semiconductor components → Construct analog circuits → Prototype digital logic → Manufacture integrated circuits → Fabricate PCBs → Assemble a computer → Write programs → Control industrial machinery.
Every stage must provide practical gameplay benefits.
010. Factorio-inspired production coherence
Electronic components must be connected to industrial production chains.
Players should be able to automate electronic manufacturing using:

* Mining drills.
* Conveyors.
* Inserters.
* Industrial furnaces.
* Processing machines.
* Assemblers.
* Storage.
* Electrical power networks.
* Water and cooling infrastructure.

Do not isolate electronics from existing factory gameplay.
011. Mindustry-inspired readability
Maintain clear:

* Input and output ports.
* Resource flow.
* Manufacturing requirements.
* Power requirements.
* Machine states.
* Connection previews.
* Component functions.
* Production bottlenecks.

Complex electronic engineering must remain understandable through appropriate interfaces.
012. Preserve physical engineering
Continue using physical mechanical, thermal, fluid and electrical simulation.
Digital devices must consume electricity.
Computer-controlled pumps must still require power and valid fluid networks.
A program must never bypass physical limitations.
013. Manual-to-automated manufacturing
Players should initially manufacture electronic components manually using laboratory tools.
Later, they should automate those same production chains using specialized machines.
Automation must reduce repetitive work.
Do not require manual placement of every individual transistor inside every mass-produced integrated circuit.
014. Era boundaries
Era IV introduces early semiconductor manufacturing, electronic circuits, digital computers and embedded industrial control.
Do not introduce:

* Modern nanometer-scale semiconductor fabrication.
* High-end modern GPUs.
* Modern x86 compatibility.
* Modern operating systems.
* Advanced cloud computing.
* Artificial intelligence accelerators.
* Large language model simulation.
* Quantum computing.
* Modern programmable logic controllers as a replacement for the future automation era.

Provide bounded abstractions appropriate for the technological stage.
PART III — ELECTRONIC SIMULATION ARCHITECTURE
015. Existing electrical core
Inspect the actual Era III circuit implementation.
The historical design used:
`core/src/circuit.c`
It represented electrical branches through electromotive force and impedance, using nodal analysis and phasors.
DC was represented as the case without an imaginary component.
Preserve the verified electrical network architecture.
016. Semiconductor extension
Extend the native electrical simulation to support appropriate nonlinear semiconductor behavior.
Introduce validated models for:

* Diodes.
* Bipolar junction transistors.
* Field-effect transistors.
* Supported voltage regulation.
* Supported analog amplifiers.

Use bounded numerical iteration.
Do not model a transistor as an unlimited ideal switch when that would violate the supported circuit behavior.
017. Analog solver limitations
Distinguish:

* DC steady-state analysis.
* AC steady-state analysis.
* Time-dependent circuit behavior.
* Digital event simulation.

A phasor solver alone cannot accurately represent every switching or transient circuit.
Implement bounded transient models where required by approved features.
Document limitations.
018. Native architecture
Keep electrical and electronic simulation authoritative in the native core.
Possible module boundaries:

* circuit.c
* semiconductor.c
* analog.c
* digital.c
* logic.c
* computer.c
* embedded.c

These are proposed filenames.
Adapt to the actual repository architecture.
Do not create redundant authoritative simulations in GDScript.
019. Analog and digital integration
Use appropriate analog-to-digital and digital-to-analog interfaces.
Support:

* Logic voltage thresholds.
* Input impedance.
* Output drive limitations.
* Pull-up resistors.
* Pull-down resistors.
* Defined supply rails.
* Supported signal conversion.

A digital signal must not silently appear without a valid source.
020. Digital simulation
Implement an efficient event-driven digital logic system.
Support appropriate logic states:

* LOW.
* HIGH.
* UNKNOWN.
* HIGH IMPEDANCE.

Represent floating inputs and conflicting outputs clearly.
Do not resolve all invalid circuits to arbitrary HIGH or LOW values.
021. Propagation delay
Introduce simplified component propagation delays.
Allow meaningful clocked behavior.
Prevent infinite zero-time event loops.
Bound event processing and detect unstable oscillation.
022. Sequential logic
Support:

* Latches.
* Flip-flops.
* Clocked registers.
* Counters.
* Memory.
* Reset behavior.

Use deterministic timing rules.
023. Electronic power consumption
Electronic circuits must consume electrical energy.
Use practical bounded models for:

* Idle consumption.
* Switching activity.
* Output loading.
* Device efficiency.
* Thermal dissipation.

Avoid simulating every transistor at full analog detail inside large packaged chips.
024. Hierarchical simulation
Allow multiple simulation representations:

* Discrete analog components.
* Discrete digital components.
* Validated reusable circuit modules.
* Packaged integrated circuits.
* Higher-level computer execution.

Maintain equivalent supported external behavior.
Clearly distinguish transistor-level simulation from behavioral chip simulation.
025. Performance
Separate digital event processing from rendering frequency.
Use:

* Dirty-state updates.
* Cached circuit topology.
* Event queues.
* Hierarchical modules.
* Bounded clock execution.
* Offscreen logical simulation.
* Efficient native data structures.

Do not instantiate a full Godot scene for every internal transistor inside a large integrated circuit.
PART IV — PHASE A: SEMICONDUCTOR ENGINEERING
026. Phase objective
Establish a complete semiconductor material and component manufacturing ecosystem.
Players must obtain semiconductor materials from the existing industrial world.
027. New resource definitions
Introduce or upgrade meaningful resource definitions:

* Quartz.
* Quartz sand.
* Silica.
* Silica powder.
* Industrial carbon.
* Silicon-bearing material.
* Semiconductor dopant material.
* Ceramic substrate material.
* Electronic-grade glass.

Reuse existing resources wherever appropriate.
028. Resource extraction
Quartz and silica must have legitimate acquisition paths.
Verify:

* World generation.
* Resource deposits.
* Manual extraction.
* Industrial mining.
* Processing.
* Transportation.
* Storage.

Preserve existing world generation compatibility.
029. Silicon production chain
Implement a simplified fictional industrial production chain:
Quartz → Silica processing → Industrial silicon → Refined silicon → Electronic-grade silicon → Silicon crystal → Wafer.
Use safe abstract recipes rather than real hazardous chemical processing instructions.
030. Semiconductor materials
Introduce:

* Industrial silicon.
* Refined silicon.
* Electronic-grade silicon.
* Silicon crystal.
* Silicon ingot.
* Raw silicon wafer.
* Polished silicon wafer.
* P-type semiconductor material.
* N-type semiconductor material.
* Semiconductor substrate.
* Insulating oxide layer component.
* Semiconductor die.

Each definition must have a manufacturing purpose.
031. Semiconductor processing machinery
Introduce appropriate machines:

* Silica processing machine.
* Silicon refining furnace.
* Crystal growth machine.
* Wafer cutting machine.
* Wafer polishing machine.
* Wafer treatment station.
* Semiconductor processing chamber.
* Die cutting machine.

Use meaningful input, output, power, time and cooling requirements.
Do not create decorative machines without recipes.
032. Semiconductor manufacturing abstraction
Represent doping, wafer treatment, deposition and related processes through simplified game-specific consumables and bounded manufacturing states.
Do not reproduce real-world dangerous fabrication chemistry.
The objective is technological progression and manufacturing gameplay.
033. Semiconductor diode
Introduce a functional diode.
Support:

* Anode.
* Cathode.
* Forward conduction.
* Reverse blocking within supported limitations.
* Forward voltage drop.
* Current rating.
* Power dissipation.

Do not treat the diode as lossless.
034. Diode variants
Introduce:

* Signal diode.
* Rectifier diode.
* Power diode.
* Zener diode.
* Light-emitting diode.
* Photodiode where supported.

Each variant must have a distinct use.
035. Rectifier circuits
Allow players to construct supported rectifier circuits.
Examples:

* Half-wave rectifier.
* Full-wave bridge rectifier.
* Rectifier with smoothing capacitor.

Use a simulation model capable of representing the claimed behavior.
Do not represent rectification as an unexplained AC-to-DC conversion.
036. Bipolar junction transistor
Introduce NPN and PNP transistors.
Support:

* Base.
* Collector.
* Emitter.
* Appropriate current relationships.
* Switching behavior.
* Simplified amplification.
* Supported operating limits.

037. Field-effect transistor
Introduce appropriate MOSFET variants.
Support:

* Gate.
* Drain.
* Source.
* Voltage-controlled switching.
* Supported conduction resistance.
* Gate behavior where modeled.

Do not treat every transistor type as identical.
038. Transistor variants
Proposed definitions:

* Small-signal NPN transistor.
* Small-signal PNP transistor.
* Power transistor.
* N-channel MOSFET.
* P-channel MOSFET.
* Power MOSFET.

Use meaningful differences in applications and limits.
039. Component packaging
Introduce:

* Semiconductor die.
* Lead frame.
* Bonding wire.
* Insulating package.
* Transistor housing.
* Diode housing.
* Component terminals.
* Heat dissipation plate.

Allow components to be manufactured through supported packaging recipes.
040. Phase A gameplay acceptance
Construct an automated production chain that:

1. Extracts semiconductor resources.
2. Manufactures silicon.
3. Produces wafers.
4. Manufactures semiconductor dies.
5. Packages diodes and transistors.
6. Stores actual manufactured components.
7. Uses those components in functioning circuits.

PART V — PHASE B: ANALOG ELECTRONICS
041. Phase objective
Allow players to construct meaningful analog electronic circuits.
The player should understand how electronic components modify electrical signals.
042. Resistor expansion
Reuse existing Era III resistors.
Introduce or upgrade:

* Carbon resistor.
* Precision resistor.
* Power resistor.
* Variable resistor.
* Potentiometer.
* Thermistor.
* Photoresistor.

Avoid duplicating existing definitions.
043. Capacitor expansion
Introduce or upgrade:

* Ceramic capacitor.
* Film capacitor.
* Electrolytic capacitor.
* High-capacity capacitor.
* Variable capacitor.

Represent supported energy storage and transient behavior.
044. Inductive components
Introduce or upgrade:

* Signal inductor.
* Power inductor.
* Choke coil.
* Electronic transformer.
* Ferrite core where supported.

045. Voltage regulation
Introduce electronic voltage regulation.
Support:

* Zener-based regulation.
* Linear voltage regulator.
* Transistor-based switching control.
* Regulated DC power supply.

Do not create free electrical energy.
Account for input power, output power and losses.
046. Electronic power supply
Allow players to construct a low-voltage electronics power supply using:

* Transformer where needed.
* Rectifier.
* Smoothing capacitor.
* Voltage regulator.
* Protection components.

Provide a stable supply only when the actual circuit conditions support it.
047. Amplifier circuits
Support meaningful simplified amplifier circuits.
Examples:

* Single-transistor amplifier.
* Two-stage transistor amplifier.
* Sensor signal amplifier.

Measure supported input and output signals.
048. Oscillator circuits
Introduce supported oscillator behavior.
Examples:

* RC oscillator.
* Transistor oscillator.
* Crystal-controlled clock module.

A generated clock must originate from a valid powered circuit or a documented behavioral component.
049. Timing circuits
Support:

* RC charging.
* RC discharging.
* Time-delay circuit.
* Pulse generation.
* Adjustable timer module.

Use deterministic timing.
050. Electronic sensors
Introduce:

* Electronic temperature sensor.
* Light sensor.
* Water level sensor.
* Pressure transducer.
* Rotational speed sensor.
* Position sensor.
* Proximity sensor.
* Current sensor.
* Voltage sensor.
* Flow sensor.

Sensors must read actual game state.
Do not generate random decorative measurements.
051. Analog signal standards
Use understandable game-specific signal ranges.
Clearly distinguish:

* Electrical supply voltage.
* Analog measurement signal.
* Digital control signal.
* Actual measured engineering quantity.

Document conversion rules.
052. Analog instrumentation
Introduce or upgrade:

* Digital multimeter.
* Oscilloscope.
* Function generator.
* Laboratory DC power supply.
* Frequency counter.
* Signal probe.
* Component tester.

Instruments must read actual supported simulation data.
Do not fabricate oscilloscope traces.
053. Analog-to-digital conversion
Introduce a bounded ADC component or module.
Convert supported analog input into digital values.
Define:

* Input range.
* Resolution.
* Sampling interval.
* Saturation behavior.
* Electrical requirements.

054. Digital-to-analog conversion
Introduce a bounded DAC component or module.
Convert digital values into supported analog output.
Account for output loading and power consumption.
055. Phase B acceptance
Demonstrate:
Sensor → Analog signal → Signal conditioning → Measurement → ADC → Digital reading.
Construct a powered electronic circuit that reacts to actual temperature, water level or machine state.
PART VI — PHASE C: ELECTRONICS LABORATORY AND BREADBOARD
056. Existing workstation preservation
Preserve the Universal Workbench.
Preserve the Electrical Engineering Workstation.
Do not force the player to discard previous workstations.
Introduce an electronics-focused workstation or compatible extension with appropriate capabilities.
057. Electronics Workbench
Provide a physical Electronics Workbench containing:

* Breadboard.
* Laboratory power supply connection.
* Component organizer.
* Soldering equipment.
* Multimeter.
* Oscilloscope connection.
* Wire tools.
* PCB preparation area.

Use the existing first-person workstation interaction architecture.
058. Breadboard system
Introduce reusable breadboards.
Suggested variants:

* Small breadboard.
* Standard breadboard.
* Extended breadboard.
* Modular laboratory breadboard.

Each must have an actual internal connection topology.
059. Breadboard connectivity
Represent:

* Connected terminal groups.
* Power rails.
* Signal rows.
* Component pins.
* Jumper wires.

The breadboard visual model must correspond to the authoritative circuit topology.
060. Breadboard component placement
Allow the player to:

* Select a component.
* Position it.
* Rotate it.
* Insert pins.
* Remove it.
* Connect jumper wires.
* Inspect its properties.
* Energize the circuit.
* De-energize the circuit.
* Measure signals.

Prevent invalid placement and item duplication.
061. Schematic editor
Extend the existing Era III board editor.
Provide:

* Circuit symbols.
* Named terminals.
* Connection lines.
* Signal names.
* Supply rails.
* Component values.
* Measurement points.
* Error highlighting.

Do not create a separate unrelated circuit state.
The schematic and physical breadboard must represent the same underlying circuit.
062. Electronic tools
Introduce or upgrade:

* Precision screwdriver.
* Electronic tweezers.
* Precision wire cutter.
* Jumper wire tool.
* Soldering iron.
* Solder wire.
* Flux consumable.
* Desoldering tool.
* Solder wick.
* Component holder.
* PCB vise.
* Logic probe.
* Test clips.
* Inspection magnifier.

Every tool must have a practical gameplay function.
063. Soldering interaction
Allow supported permanent electronic assembly.
Use actual components and consumables.
Provide an accessible alternative to repetitive manual soldering.
Do not require unnecessary individual actions when mass-production equipment becomes available.
064. Circuit testing mode
Provide a laboratory test mode.
Support:

* Controlled power supply.
* Signal injection.
* Input switches.
* Output indicators.
* Measurement.
* Test vectors.
* Circuit state inspection.

Do not grant free inventory or industrial production through laboratory testing.
065. Circuit fault detection
Detect and explain:

* Missing supply.
* Incorrect polarity.
* Floating input.
* Short circuit.
* Incorrect pin placement.
* Conflicting outputs.
* Overloaded component.
* Missing connection.
* Unsupported circuit configuration.

066. Circuit blueprints
Allow players to save reusable circuit designs.
Preserve:

* Component definitions.
* Component positions.
* Wiring.
* Settings.
* Supported parameters.

Do not duplicate physical components.
067. Breadboard persistence
Save:

* Installed components.
* Wires.
* Circuit topology.
* Unfinished work.
* Configuration.
* Relevant supported circuit state.

Prevent item loss when exiting the workstation.
068. Phase C acceptance
Build a physical breadboard circuit containing:

* Power source.
* Resistors.
* Transistor.
* Switch.
* LED.
* Measurement points.

Operate it through normal player interaction.
Save, reload and verify the circuit remains functional.
PART VII — PHASE D: DIGITAL LOGIC
069. Phase objective
Allow players to construct digital systems from electronic logic.
The player must be able to progress from simple gates to arithmetic and memory circuits.
070. Logic signal model
Define:

* Logic HIGH.
* Logic LOW.
* Undefined input.
* High-impedance output.
* Supply requirements.
* Clock behavior.
* Reset behavior.

Use consistent logic conventions.
071. Basic logic gates
Introduce:

* NOT gate.
* AND gate.
* OR gate.
* NAND gate.
* NOR gate.
* XOR gate.
* XNOR gate.
* Buffer.
* Tri-state buffer.

Every gate must produce correct outputs for supported inputs.
072. Discrete transistor logic
Allow players to construct supported gates using discrete transistors and passive components.
Require actual components and valid supply connections.
Do not force transistor-level construction for every later logic circuit.
073. Truth table interface
Allow inspection of component truth tables.
Provide an interactive test mode.
Compare expected and actual outputs.
074. Combinational logic
Introduce or support construction of:

* Half adder.
* Full adder.
* Binary adder.
* Subtractor.
* Comparator.
* Multiplexer.
* Demultiplexer.
* Encoder.
* Decoder.
* Binary-to-display decoder.

075. Sequential logic
Introduce:

* SR latch.
* D latch.
* D flip-flop.
* JK flip-flop.
* T flip-flop.
* Shift register.
* Binary counter.
* Program counter.
* Clock divider.

Model supported clock and reset behavior.
076. Digital clocks
Introduce:

* Manual clock.
* Adjustable clock generator.
* Fixed-frequency clock.
* Crystal clock module.
* Clock distribution component.

Respect simulation event limits.
077. Registers
Support multi-bit registers.
Proposed widths:

* 4-bit.
* 8-bit.
* 16-bit where validated.

Use actual stored logic state.
078. Digital buses
Introduce multi-bit signal buses.
Support:

* Bus connectors.
* Bus splitters.
* Bus joiners.
* Address buses.
* Data buses.
* Control signals.

Detect invalid or conflicting bus drivers.
079. Display components
Introduce:

* Single LED.
* LED indicator array.
* Seven-segment display.
* Multi-digit display.
* Binary display.
* Simple character display.

Display actual circuit or computer output.
080. Digital logic debugging
Provide:

* Logic probe.
* Bus inspector.
* Logic analyzer.
* Clock stepping.
* Reset.
* Signal history.
* Test vectors.

Keep histories bounded.
081. Modular logic design
Allow a verified logic circuit to become a reusable module.
Specify:

* Input pins.
* Output pins.
* Power pins.
* Supported timing.
* Component requirements.
* Physical manufacturing representation.

Do not allow arbitrary behavioral code to masquerade as a circuit the player never built or unlocked.
082. Phase D acceptance
Demonstrate:

1. A transistor-based NOT gate.
2. A complete basic logic gate test.
3. A half adder.
4. A full adder.
5. A multi-bit adder.
6. A clocked register.
7. A counter.
8. A digital display.
9. A reusable logic module.

Test every supported truth table and sequential state transition.
PART VIII — PHASE E: PCB MANUFACTURING
083. Phase objective
Allow players to convert electronic designs into permanent manufactured circuit boards.
Prototype circuits should become repeatable industrial products.
084. PCB materials
Introduce:

* Fiberglass substrate.
* Resin substrate component.
* Copper foil.
* Copper-clad board.
* Blank PCB.
* Prepared PCB.
* Patterned PCB.
* Drilled PCB.
* Protective coating.
* Solder mask material.
* PCB mounting hardware.

Use simplified safe material processing recipes.
085. PCB manufacturing machinery
Introduce:

* Substrate processing machine.
* Copper lamination machine.
* PCB patterning machine.
* PCB drilling machine.
* PCB finishing machine.
* Component placement machine.
* Automated soldering machine.
* PCB inspection station.

Integrate all machines with existing electrical and logistics systems.
086. PCB manufacturing workflow
Implement:
Substrate → Copper-clad board → Circuit pattern → Finished traces → Drilled board → Component placement → Soldering → Inspection → Functional circuit board.
Use actual input resources.
087. PCB editor
Provide a practical board design interface.
Support:

* Board dimensions.
* Component footprints.
* Component placement.
* Rotation.
* Pads.
* Copper traces.
* Connection routing.
* Mounting points.
* Input and output connectors.
* Design validation.

Begin with a bounded supported design scope.
088. Board layers
Support single-layer boards.
Introduce double-layer boards where validated.
Use supported vias when applicable.
Do not introduce advanced multilayer manufacturing before its prerequisites exist.
089. Design rule checking
Detect:

* Unconnected required pads.
* Invalid component placement.
* Overlapping footprints.
* Illegal trace crossing on the same layer.
* Missing power connections.
* Missing ground or return connections.
* Unsupported board dimensions.

Use actual board design data.
090. Netlist consistency
Ensure the manufactured PCB matches its approved schematic.
A PCB design must not create electrical connections absent from its authoritative netlist.
091. PCB assembly
Support manual component assembly first.
Unlock automated assembly later.
Manufacturing must consume:

* The prepared board.
* Required electronic components.
* Required consumables.
* Electrical energy.
* Processing time.

092. PCB manufacturing blueprints
Allow verified boards to become reusable manufacturing designs.
Manufacturing additional copies must consume actual resources.
093. PCB inspection
Test finished boards for:

* Correct topology.
* Required components.
* Supported input behavior.
* Supported output behavior.
* Electrical consumption.
* Functional operation.

Use deterministic quality checks.
094. Circuit board products
Introduce meaningful products:

* Regulated power supply board.
* Signal amplifier board.
* Sensor interface board.
* Clock generator board.
* Logic control board.
* Memory board.
* Processor board.
* Motor control board.
* Communication interface board.

Each must have a practical use.
PART IX — INTEGRATED CIRCUIT MANUFACTURING
095. Integrated circuit objective
Allow players to manufacture packaged electronic circuits.
Integrated circuits must reduce the size and complexity of repeatedly assembled electronic systems.
096. IC manufacturing materials
Introduce:

* Prepared semiconductor wafer.
* Circuit pattern mask.
* Processed wafer.
* Integrated circuit die.
* Bonding wire.
* IC lead frame.
* Ceramic IC package.
* Plastic IC package.
* IC socket.
* Heat spreader.

Use simplified industrial abstractions.
097. Integrated circuit machinery
Introduce appropriate machines:

* Circuit patterning station.
* Wafer patterning machine.
* Integrated circuit processing chamber.
* Wafer inspection machine.
* Die separation machine.
* Die bonding machine.
* IC packaging machine.
* Chip testing machine.

Avoid unnecessary duplicate machine functions.
098. Manufacturing progression
Progress from:
Discrete transistor manufacturing → Basic logic IC → Arithmetic IC → Register IC → Memory IC → Processor IC.
Do not unlock complex chips before their required manufacturing capabilities.
099. Logic integrated circuits
Introduce:

* Inverter IC.
* AND gate IC.
* OR gate IC.
* NAND gate IC.
* NOR gate IC.
* XOR gate IC.
* Buffer IC.
* Multiplexer IC.
* Decoder IC.
* Counter IC.
* Register IC.
* Adder IC.

Each must expose documented pin behavior.
100. Integrated circuit abstraction
Use validated behavioral models for packaged circuits.
Derive functionality from supported circuit design or approved manufactured chip definitions.
Do not simulate millions of internal transistors unnecessarily.
Do not claim transistor-level simulation when using behavioral models.
101. IC manufacturing efficiency
Integrated circuits should provide measurable advantages:

* Reduced board area.
* Reduced component count.
* Improved assembly efficiency.
* Improved repeatability.
* Appropriate electrical behavior.

Do not make all discrete circuits obsolete.
102. Custom integrated circuit designs
Where feasible, allow validated small digital modules to become manufacturable custom IC designs.
Restrict:

* Supported circuit size.
* Supported component classes.
* Pin count.
* Manufacturing complexity.
* Timing behavior.

Larger arbitrary ASIC design is outside the required minimum scope.
103. Phase E acceptance
Design a digital logic circuit.
Convert it into a PCB.
Manufacture the PCB using actual materials.
Assemble its components.
Operate the finished board.
Manufacture and test a packaged logic IC.
Use the IC to construct a more compact functional circuit.
PART X — PHASE F: COMPUTER ARCHITECTURE
104. Phase objective
Allow the player to construct a functioning programmable computer from electronic components manufactured in Entelechy.
Do not implement a computer as a decorative crafting recipe with a fake terminal.
105. Computer architecture scope
Implement an original, documented, bounded educational computer architecture.
Recommended initial target:

* 8-bit data width.
* Explicit address bus.
* Accumulator or general-purpose registers.
* Program counter.
* Instruction register.
* Arithmetic logic unit.
* Status flags.
* RAM.
* ROM.
* Clock.
* Control unit.
* Input/output interfaces.

Choose exact address width, memory capacity and instruction encoding through actual engineering design.
106. Arithmetic logic unit
Implement supported operations:

* Addition.
* Subtraction.
* AND.
* OR.
* XOR.
* NOT.
* Shift.
* Comparison.

Provide status flags where appropriate.
107. CPU registers
Introduce:

* Accumulator.
* General-purpose register.
* Instruction register.
* Memory address register.
* Program counter.
* Status register.

Every register must store actual simulation state.
108. CPU control unit
Support a documented instruction cycle.
Example:
Fetch → Decode → Execute → Update state.
Provide step-by-step inspection.
109. Instruction set architecture
Define an original small instruction set.
Support appropriate instructions for:

* Data loading.
* Data storing.
* Register operations.
* Arithmetic.
* Logic.
* Comparison.
* Unconditional jump.
* Conditional jump.
* Input.
* Output.
* Halt.

Use consistent instruction encodings.
Publish the complete instruction specification in the in-game manual.
110. Random-access memory
Introduce functional RAM.
Support:

* Addressing.
* Reading.
* Writing.
* Capacity limits.
* Data persistence rules.
* Volatile state.
* Power-loss behavior.

Do not preserve volatile memory through power loss unless supported backup power or an explicitly documented game abstraction applies.
111. Read-only memory
Introduce functional ROM.
Support:

* Program storage.
* Firmware.
* Boot instructions.
* Supported programming or manufacturing process.

Do not treat ROM as unlimited storage.
112. Memory components
Introduce:

* Memory cell module.
* Register array.
* Small RAM module.
* Industrial RAM module.
* ROM chip.
* Programmable ROM chip.
* Memory address decoder.
* Memory board.

Each component must be useful.
113. System buses
Implement:

* Address bus.
* Data bus.
* Control bus.
* Input/output bus.

Detect supported bus conflicts.
Preserve documented timing behavior.
114. CPU construction stages
Support an educational progression:

1. Build a logic gate.
2. Build an adder.
3. Build a register.
4. Build a counter.
5. Build an ALU.
6. Construct a control unit.
7. Add program memory.
8. Add data memory.
9. Add input/output.
10. Execute a program.

115. Processor packaging
After the required educational and manufacturing milestones, allow players to manufacture a packaged processor.
Use a documented equivalent behavioral model.
Require actual processor manufacturing resources.
116. Computer hardware catalog
Introduce:

* Processor die.
* Processor package.
* CPU socket.
* CPU module.
* Clock crystal.
* Clock generator.
* RAM chip.
* ROM chip.
* Address decoder.
* Bus interface chip.
* Input/output controller.
* Motherboard PCB.
* Computer power supply.
* Computer chassis.
* Control panel.
* Keyboard interface.
* Character display.
* Debug interface.
* Program storage module.

117. Computer motherboard
Allow assembly using actual hardware.
Validate:

* Processor compatibility.
* Memory compatibility.
* Clock.
* Power supply.
* Bus connections.
* Input/output connections.
* Required firmware.

A missing required component must have an understandable consequence.
118. Computer boot process
Implement a meaningful boot sequence.
Verify power.
Reset the processor.
Load the supported boot state.
Execute firmware instructions.
Present actual computer output.
Do not use a fake startup animation as evidence of computation.
119. Computer terminal
Introduce a simple in-game terminal.
Allow:

* Program editing.
* Program loading.
* Execution.
* Pause.
* Step.
* Reset.
* Memory inspection.
* Register inspection.
* Output inspection.

Use an original interface.
120. Assembly language
Introduce a documented assembly language for the in-game processor.
Implement a bounded assembler.
Support:

* Instruction mnemonics.
* Numeric literals.
* Labels.
* Comments.
* Error diagnostics.
* Program size validation.

The assembler must generate actual instructions executed by the simulated processor.
121. Example programs
Provide educational in-game example programs:

* Display a value.
* Add two numbers.
* Count from zero to a limit.
* Flash an indicator.
* Read a sensor.
* Activate an output.
* Stop a machine at a configured threshold.
* Control a tank refill system.

122. Computer execution sandbox
In-game programs must execute only inside the simulated computer environment.
Do not allow them to:

* Execute host operating-system commands.
* Read arbitrary host files.
* Access external networks.
* Access credentials.
* Launch external applications.
* Execute arbitrary GDScript or native code.

Use a bounded instruction budget.
Prevent unbounded programs from freezing the game.
123. Phase F acceptance
Assemble a working computer from manufactured components.
Write and assemble a program.
Execute instructions.
Verify actual changes in registers and memory.
Display the program's output.
Save and reload the computer.
Demonstrate correct supported power-loss behavior.
PART XI — PHASE G: EMBEDDED SYSTEMS AND IoT
124. Phase objective
Connect computation to the existing industrial world.
Players should use programmable electronics to improve factory control.
125. Microcontroller
Introduce an early embedded controller.
Integrate:

* Processor.
* Program memory.
* Data memory.
* Clock.
* Digital input/output.
* Supported analog input.
* Timer.
* Communication interface where available.

Use the existing computer execution architecture where practical.
126. Embedded controller variants
Introduce:

* Basic microcontroller.
* Sensor controller.
* Motor controller.
* Multi-input industrial controller.
* Embedded control board.

Each must have meaningful capabilities and limitations.
127. GPIO system
Support configurable digital pins.
Each pin should have:

* Input mode.
* Output mode.
* Logic state.
* Electrical compatibility.
* Supported output drive.

Do not allow a logic pin to directly power a large industrial motor.
Require an appropriate relay, transistor driver or motor interface.
128. Analog input
Allow embedded devices to receive measurements through supported ADC components.
Examples:

* Water level.
* Temperature.
* Pressure.
* Motor speed.
* Electrical current.
* Battery charge.

Read actual simulation state.
129. PWM
Introduce bounded pulse-width modulation.
Use it for appropriate supported control applications.
Examples:

* Indicator brightness.
* Small motor control.
* Actuator control.
* Supported power regulation.

Document the simulation approximation.
130. Electronic motor control
Introduce:

* Transistor driver.
* Motor driver board.
* H-bridge module.
* Relay interface board.
* Motor speed controller.
* Motor direction controller.

Preserve actual motor and electrical behavior.
131. Sensor network
Allow multiple sensors to connect to a controller.
Support:

* Sensor identification.
* Signal input.
* Sampling.
* Configuration.
* Fault reporting.

132. Industrial actuator interfaces
Introduce:

* Relay output module.
* Solenoid driver.
* Valve controller.
* Pump controller.
* Machine enable interface.
* Indicator module.

Actuators must interact with existing authoritative machine systems.
133. Programmable timer
Support:

* Timed activation.
* Timed shutdown.
* Periodic sampling.
* Delayed operation.

Use bounded scheduling.
134. Interrupts
Where compatible with the original CPU architecture, support a limited documented interrupt model.
Examples:

* Timer event.
* External input event.
* Supported communication event.

Do not implement unreliable interrupt behavior simply to increase the feature count.
135. Wired communication
Introduce a bounded in-game wired communication system.
Components may include:

* Communication cable.
* Serial interface.
* Communication connector.
* Device address module.
* Communication hub.
* Signal repeater.

Use a simulated game-local communication protocol.
Do not require an actual internet connection.
136. Industrial IoT architecture
Support a game-local architecture:
Sensor → Embedded controller → Communication network → Monitoring computer → Control interface → Industrial machine.
Every step must correspond to functional gameplay.
137. Network addressing
Provide:

* Device identifiers.
* Supported local addresses.
* Message destinations.
* Connection status.
* Bounded communication queues.

Prevent unlimited message generation.
138. Monitoring station
Introduce an industrial monitoring station.
Display supported real measurements:

* Water tank level.
* Steam pressure.
* Temperature.
* Generator output.
* Battery charge.
* Motor speed.
* Production rate.
* Machine state.

Do not fabricate sensor readings.
139. Data logging
Allow a monitoring computer to record bounded historical measurements.
Support configurable sampling intervals.
Avoid unlimited save-file growth.
140. Remote machine control
Allow authorized in-game controller connections to:

* Enable machines.
* Disable machines.
* Activate pumps.
* Operate valves.
* Adjust supported control settings.
* Trigger alarms.

Do not bypass existing power, fluid, thermal or mechanical requirements.
141. Smart water system
Mandatory scenario:
Water tank → Water level sensor → ADC → Embedded controller → Output driver → Relay or contactor → Electric pump.
The program must:

* Read actual water level.
* Start the pump below a configured threshold.
* Stop the pump above a configured threshold.
* Handle invalid sensor values.
* Respect available electrical power.
* Respect pump capacity.
* Respect the actual water source.

Provide configurable hysteresis to avoid rapid switching.
142. Smart boiler system
Construct a bounded electronic monitoring and control system.
Monitor:

* Water level.
* Temperature.
* Supported pressure.
* Fuel availability.
* Generator demand.

Allow supported actions through legitimate actuator interfaces.
Preserve independent physical boiler protection.
A software bug must not silently disable mandatory safety limits.
143. Smart factory system
Construct a manufacturing line that:

* Reads storage levels.
* Reads machine states.
* Enables or disables supported machines.
* Controls inserters or conveyors through supported interfaces.
* Reports production shortages.
* Adjusts operation based on actual conditions.

Do not implement hidden scripted automation unrelated to the player's program.
144. Phase G acceptance
Construct a working embedded controller.
Write and execute a control program.
Connect a real sensor.
Connect a supported actuator.
Control an industrial machine.
Transmit actual sensor data to a monitoring station.
Verify continued operation after save/load.
PART XII — FACTORY MANUFACTURING INTEGRATION
145. Semiconductor factory
Construct a complete semiconductor production facility.
Include:

* Resource extraction.
* Silica processing.
* Silicon production.
* Wafer manufacturing.
* Semiconductor processing.
* Component packaging.
* Storage.

Use existing logistics.
146. Electronic component factory
Automate production of:

* Resistors.
* Capacitors.
* Diodes.
* Transistors.
* Electronic connectors.
* Integrated circuits.

Use actual machine recipes.
147. PCB factory
Construct an industrial line manufacturing circuit boards.
Include:

* Substrate production.
* Copper-clad board manufacturing.
* Patterning.
* Drilling.
* Component placement.
* Soldering.
* Inspection.
* Finished product storage.

148. Computer manufacturing factory
Allow advanced production lines to manufacture:

* CPU packages.
* Memory modules.
* Motherboards.
* Controller boards.
* Computer power supplies.
* Completed computers.

Preserve meaningful intermediate requirements.
149. Electronic Assembler V4
Introduce a specialized electronics assembler or a justified upgrade to an existing assembler.
Support:

* Small electronic components.
* Circuit boards.
* Packaged integrated circuits.
* Connector assembly.
* Supported electronic modules.

Use actual power and item throughput.
150. Precision manufacturing
Where existing quality systems support it, distinguish industrial precision requirements.
Avoid arbitrary rarity-based component quality.
Use deterministic manufacturing properties.
151. Cooling integration
Electronic manufacturing may require supported cooling systems.
Connect to:

* Water tanks.
* Electric pumps.
* Heat exchangers.
* Radiators.
* Industrial cooling systems.

Do not introduce fake fluid requirements.
152. Logistics integration
Every new machine must declare compatible:

* Item input ports.
* Item output ports.
* Electrical terminals.
* Fluid ports where applicable.
* Conveyor connections.
* Inserter connections.
* Storage behavior.

Preserve automatic docking behavior.
153. Automated manufacturing modules
Players should be able to create reusable blueprint modules:

* Transistor factory.
* Diode factory.
* Wafer factory.
* PCB factory.
* Logic IC factory.
* Computer assembly factory.

Verify actual repeatable production.
PART XIII — PLAYER EXPERIENCE AND GAME DESIGN
154. Core gameplay continuity
Maintain the factory-building loop:
Gather → Process → Manufacture → Automate → Research → Expand → Optimize.
Electronic engineering must strengthen this loop.
Do not transform Entelechy into an isolated circuit simulator.
155. Accessible electronics
Provide:

* Clear pin names.
* Connection previews.
* Component tooltips.
* Circuit examples.
* Diagnostic messages.
* Research guidance.
* In-game engineering documentation.

Players should not require external technical knowledge to progress.
156. Advanced engineering freedom
Allow knowledgeable players to construct more sophisticated circuits.
Avoid forcing every player to use only predefined control modules.
157. Physical interaction
Preserve first-person electronic workbench interaction.
Provide an optional schematic view for complex designs.
Ensure the physical view and schematic represent the same circuit.
158. Circuit library
Introduce a player-owned circuit design library.
Support:

* Named designs.
* Reusable modules.
* Saved schematics.
* PCB designs.
* Manufacturing blueprints.
* Program templates.

Use stable identifiers.
159. Manufacturing benefits
Every new electronic capability must provide a practical industrial advantage.
Examples:

* Smaller control cabinets.
* More precise monitoring.
* Reduced repetitive manual work.
* Configurable machine behavior.
* Improved water management.
* More efficient industrial planning.

160. Production planner
Extend the existing production planner to include:

* Semiconductor manufacturing.
* Electronic components.
* PCB manufacturing.
* Computer manufacturing.
* Electrical demand.
* Cooling requirements.
* Manufacturing throughput.

Use actual recipe and simulation data.
PART XIV — TECHNOLOGY TREE
161. Research structure
Introduce seven research branches corresponding to Phases A–G.
Use existing achievement-based technological progression where appropriate.
162. Semiconductor research
Unlock through:

* Obtaining silica.
* Manufacturing silicon.
* Producing wafers.
* Manufacturing a diode.
* Manufacturing a transistor.
* Demonstrating component functionality.

163. Analog electronics research
Unlock through:

* Building a rectifier.
* Building a regulated power supply.
* Measuring electronic signals.
* Building a transistor circuit.
* Demonstrating sensor signal conversion.

164. Prototyping research
Unlock through:

* Constructing an Electronics Workbench.
* Manufacturing a breadboard.
* Building a complete circuit.
* Saving a reusable circuit design.

165. Digital logic research
Unlock through:

* Building logic gates.
* Building an adder.
* Building a register.
* Demonstrating clocked logic.
* Building a reusable digital module.

166. PCB and IC research
Unlock through:

* Manufacturing PCB substrate.
* Designing a functional PCB.
* Manufacturing the board.
* Assembling the board.
* Manufacturing a logic integrated circuit.

167. Computer architecture research
Unlock through:

* Building an ALU.
* Building memory.
* Constructing a processor.
* Assembling a computer.
* Executing an actual program.

168. Embedded systems research
Unlock through:

* Manufacturing a microcontroller.
* Reading a sensor.
* Controlling an actuator.
* Implementing programmable water management.
* Establishing an industrial communication network.

169. Dependency audit
Automatically identify:

* Circular research dependencies.
* Impossible manufacturing recipes.
* Missing resource acquisition paths.
* Locked components required to unlock themselves.
* Unavailable machines.
* Orphan items.
* Research milestones without practical uses.

Ensure manual bootstrap paths exist before automation.
PART XV — SAVE SYSTEM AND PERSISTENCE
170. Save migration
Preserve supported Era I, Era I.5, Era II and Era III worlds.
Back up saves before migration.
Do not overwrite Founder worlds during testing.
171. Circuit persistence
Persist:

* Components.
* Wiring.
* Breadboard topology.
* PCB designs.
* Module definitions.
* Component configuration.
* Supported analog state.
* Supported digital state.

172. Computer persistence
Persist appropriate:

* Program storage.
* ROM.
* Supported RAM state.
* Register state.
* Program counter.
* Device configuration.
* Connected peripherals.
* Supported clock state.

Distinguish save restoration from simulated power loss.
173. Embedded persistence
Persist:

* Controller program.
* Device configuration.
* Sensor assignments.
* Actuator assignments.
* Communication address.
* Supported timers.
* Supported pending events.

174. Energy and inventory protection
Prevent duplication of:

* Electronic components.
* PCB materials.
* Semiconductor wafers.
* Integrated circuits.
* Stored electrical energy.
* Machine inventories.
* Fluids.

175. Offscreen operation
Electronic circuits, computers and embedded controllers must continue supported logical operation during active gameplay when their rendering scenes unload.
Do not automatically introduce offline production while the game is closed.
Preserve existing offline simulation policy.
PART XVI — ASSETS AND PRESENTATION
176. Visual identity
Maintain Entelechy's original industrial visual style.
Use realistic early electronic components and industrial equipment.
Avoid generic futuristic sci-fi designs.
177. Original models
Use Forma MCP where available.
Create appropriate models for:

* Silicon ingots.
* Wafers.
* Semiconductor machinery.
* Electronic components.
* Breadboards.
* Circuit boards.
* IC packages.
* Laboratory instruments.
* Computer hardware.
* Industrial controllers.
* Monitoring stations.

178. Component readability
Every component should be visually recognizable.
Provide:

* Pin identification.
* Orientation.
* Connection indicators.
* Component labels.
* Functional status.

179. Electronic interfaces
Provide a coherent visual language across:

* Breadboard editor.
* Circuit schematic.
* Oscilloscope.
* Logic analyzer.
* PCB editor.
* CPU debugger.
* Program editor.
* Monitoring station.

Keep interfaces modern, minimal and practical.
Avoid generic AI-generated dashboard styling.
180. Performance-aware visual design
Use efficient:

* Meshes.
* Materials.
* Texture atlases.
* Component batching.
* Distance-based rendering.
* Bounded animation updates.

Do not create thousands of independent expensive visual nodes for one circuit board.
181. Audio
Introduce appropriate laboratory and electronic equipment audio.
Examples:

* Switch clicks.
* Relay clicks.
* Instrument feedback.
* Machine operation.
* Semiconductor manufacturing equipment.

Avoid excessive repetitive sounds.
PART XVII — EXHAUSTIVE FUNCTIONAL AUDIT
182. Mandatory audit policy
Apply all previous functional audit and factory gameplay review requirements.
Do not replace exhaustive coverage with selected demonstrations.
183. Audit loop
For every actual registered definition:
CHECK → TEST → OBSERVE → VALIDATE.
If a defect exists:
REPRODUCE → DIAGNOSE → FIX → REBUILD → RETEST → REGRESSION TEST.
If it passes:
RECORD EVIDENCE → CONTINUE.
Repeat until all mandatory definitions are verified or genuine blockers are recorded.
184. Registry coverage
Audit:

* Every obtainable item.
* Every electronic component.
* Every tool.
* Every machine.
* Every construction block.
* Every manufacturing recipe.
* Every supported circuit component.
* Every research milestone.
* Every supported computer instruction.
* Every embedded interface.

185. Semiconductor tests
Verify:

* Diode forward behavior.
* Diode reverse behavior.
* Transistor switching.
* Supported amplification.
* Component ratings.
* Power losses.
* Invalid connections.
* Numerical stability.
* Save/load.

186. Analog electronics tests
Verify:

* Resistor behavior.
* Capacitor behavior.
* Supported inductor behavior.
* Rectification.
* Regulation.
* Timing.
* Oscillation.
* Measurement.
* Sensor conversion.
* ADC and DAC behavior.

Compare against appropriate known circuit cases.
187. Breadboard tests
Verify:

* Internal connectivity.
* Component placement.
* Wiring.
* Component removal.
* Invalid pin placement.
* Measurement.
* Persistence.
* Item conservation.

188. Digital logic tests
Exhaustively test truth tables for supported gates.
Test:

* Floating inputs.
* Conflicting outputs.
* Clock transitions.
* Register storage.
* Counter overflow.
* Reset.
* Bus contention.
* Propagation delay.
* Event loop protection.

189. PCB tests
Verify:

* Schematic consistency.
* Board routing.
* Design rule checking.
* Component assembly.
* Manufacturing resource consumption.
* Manufactured board functionality.
* Blueprint duplication protection.

190. Integrated circuit tests
Verify:

* Manufacturing recipes.
* Pin behavior.
* Functional equivalence.
* Power consumption.
* Timing behavior.
* Supported configuration limits.

191. CPU instruction tests
Test every implemented instruction.
Include:

* Normal inputs.
* Boundary values.
* Register updates.
* Arithmetic flags.
* Memory access.
* Invalid address handling.
* Program counter behavior.
* Conditional branches.
* Halt behavior.

192. CPU program tests
Execute known programs with expected outputs.
Test:

* Arithmetic.
* Counting.
* Loops.
* Conditional behavior.
* Memory access.
* Input/output.
* Program termination.
* Instruction budget limits.

193. Embedded controller tests
Verify:

* GPIO input.
* GPIO output.
* Sensor reading.
* ADC conversion.
* Timer behavior.
* PWM behavior.
* Actuator control.
* Communication.
* Program persistence.
* Invalid configuration handling.

194. Water regression
Repeat all earlier mandatory water tests.
Include:

* Swimming.
* Buckets.
* Funnels.
* Siphons.
* Water intakes.
* Pumps.
* Pipes.
* Tanks.
* Boilers.
* Condensers.
* Concrete mixers.
* Hydroelectric systems.
* Electronic water sensors.
* Programmable pump control.

Treat critical water regressions as release blockers.
195. Cross-domain acceptance
Test:
Water flow → Mechanical generation → Electrical generation → Electronic power supply → Computer → Controller → Pump actuator.
Verify actual energy and fluid accounting.
No digital command may create energy or resources.
196. Historical regression
Run applicable tests for all previous eras.
Do not allow electronic development to break:

* Mechanical factories.
* Steam factories.
* Industrial manufacturing.
* Electrical networks.
* Construction.
* Railways.
* Inventory.
* Blueprints.
* Save/load.

197. Creative QA laboratory
Extend the dedicated QA world.
Include laboratories for:

* Semiconductors.
* Analog electronics.
* Breadboards.
* Digital logic.
* PCB manufacturing.
* Integrated circuits.
* Computer architecture.
* Embedded systems.
* Smart water control.

Keep QA-only resources outside ordinary survival progression.
198. Actual exported executable
Test the actual exported Windows executable.
Use normal gameplay interactions where supported.
Distinguish headless automated tests from graphical playtesting.
If the server cannot support visual testing, report that limitation.
Do not claim human playtesting performed by an automated agent.
PART XVIII — PERFORMANCE AND SERVER OPERATION
199. Server-aware development
Use the hardware classification from the migration report.
Prioritize headless native and gameplay testing when appropriate.
Do not require a high-end GPU for coding, compilation or circuit simulation tests.
200. Simulation benchmarks
Benchmark:

* 100 discrete electronic components.
* 500 discrete components.
* 1,000 discrete components.
* Large digital logic circuits.
* Multiple active computers.
* Multiple embedded controllers.
* Combined electrical and electronic factories.

Record actual circuit topology and complexity.
201. CPU simulation limits
Use configurable bounded instruction budgets.
Prevent a single in-game program from monopolizing the simulation thread.
Prevent massive circuit designs from creating unbounded event processing.
202. Memory management
Limit:

* Signal history.
* Oscilloscope samples.
* Event queues.
* Debug histories.
* Computer logs.
* Monitoring station logs.
* Communication buffers.

203. Large factory performance
Benchmark combined factories containing:

* Mining.
* Mechanical systems.
* Steam generation.
* Electrical distribution.
* Electronic manufacturing.
* Computers.
* Embedded controllers.

Use comparable baseline scenes.
204. Server build optimization
Use appropriate:

* Incremental compilation.
* Build caching.
* Controlled parallelism.
* Headless test execution.
* Generated artifact isolation.

Do not introduce resource-heavy development services that provide no project benefit.
205. Persistent checkpoints
Maintain development checkpoints after each meaningful milestone.
If an AI session ends, resume from the documented next task.
Do not assume continuous unlimited agent availability.
206. Performance report
Record:

* Native compilation duration.
* Test execution duration.
* Analog solver timing.
* Digital event timing.
* CPU execution timing.
* Memory usage.
* Gameplay frame time where measurable.
* Server hardware limitations.

PART XIX — FULL SURVIVAL ACCEPTANCE
207. Fresh world requirement
Create a fresh survival world.
Progress legitimately from primitive technology to Era IV.
Do not inject developer resources.
Do not use creative-mode shortcuts.
208. Previous-era completion
Verify legitimate progression through:

* Primitive mechanical engineering.
* Steambridge.
* Industrial Revolution.
* Electrical Revolution.

Establish an operational industrial electrical factory.
209. Semiconductor survival progression
Complete:

1. Discover silica resources.
2. Extract required materials.
3. Manufacture silicon.
4. Produce refined silicon.
5. Manufacture wafers.
6. Manufacture semiconductor components.
7. Produce diodes.
8. Produce transistors.
9. Automate component manufacturing.

210. Analog survival progression
Complete:

10. Manufacture passive electronic components.
11. Build a regulated power supply.
12. Construct a transistor circuit.
13. Measure its electrical behavior.
14. Construct a sensor interface.
15. Convert an analog measurement into a digital value.

211. Breadboard survival progression
Complete:

16. Construct an Electronics Workbench.
17. Manufacture a breadboard.
18. Mount components.
19. Connect a functioning circuit.
20. Troubleshoot a deliberate circuit fault.
21. Save the circuit design.

212. Digital logic survival progression
Complete:

22. Build a transistor-based logic gate.
23. Build basic logic gates.
24. Build a half adder.
25. Build a full adder.
26. Build a multi-bit arithmetic circuit.
27. Build a register.
28. Build a counter.
29. Display digital output.

213. PCB survival progression
Complete:

30. Manufacture PCB materials.
31. Prepare a PCB.
32. Design a circuit board.
33. Validate the design.
34. Manufacture the board.
35. Assemble the components.
36. Operate the finished board.
37. Manufacture a logic IC.
38. Automate repeatable board production.

214. Computer survival progression
Complete:

39. Manufacture CPU components.
40. Manufacture memory components.
41. Assemble a processor.
42. Assemble RAM.
43. Assemble ROM.
44. Construct a motherboard.
45. Assemble a computer.
46. Supply electrical power.
47. Boot the computer.
48. Write an assembly program.
49. Execute the program.
50. Verify actual output.

215. Embedded survival progression
Complete:

51. Manufacture a microcontroller.
52. Manufacture a sensor.
53. Connect sensor input.
54. Manufacture an output driver.
55. Connect an actuator.
56. Write a controller program.
57. Control an industrial machine.
58. Establish a communication connection.
59. Construct a monitoring station.
60. Display actual industrial measurements.

216. Smart factory acceptance
Complete:

61. Automate water tank filling.
62. Monitor boiler operation.
63. Control supported manufacturing equipment.
64. Build an automated electronics production facility.
65. Manufacture additional embedded controllers.
66. Expand the facility using blueprints.
67. Interrupt power and verify appropriate recovery.
68. Save the world.
69. Exit the exported executable.
70. Relaunch the exported executable.
71. Reload the world.
72. Verify factory production.
73. Verify computer and controller persistence.
74. Verify actual water-system operation.

Record evidence for every completed milestone.
PART XX — GITBOOK DOCUMENTATION
217. Documentation objective
Update local GitBook source to document actual verified Era IV functionality.
Do not publish proposed features as implemented.
218. Era IV navigation
Add appropriate sections:

* Electronic & Digital Age.
* Semiconductor Engineering.
* Silicon Manufacturing.
* Diodes.
* Transistors.
* Analog Electronics.
* Electronic Instrumentation.
* Electronics Workbench.
* Breadboards.
* Circuit Design.
* Digital Logic.
* PCB Manufacturing.
* Integrated Circuits.
* Computer Architecture.
* Assembly Programming.
* Embedded Systems.
* Industrial IoT.
* Smart Factories.
* Troubleshooting.

219. Individual item documentation
Create a dedicated page for each meaningful new item.
Include:

* Item name.
* Stable identifier.
* Era.
* Category.
* Acquisition.
* Manufacturing recipe.
* Required machinery.
* Required research.
* Functional purpose.
* Supported properties.
* Compatible systems.
* Known limitations.

220. Electronic component documentation
Document:

* Symbol.
* Pin configuration.
* Supported electrical behavior.
* Input requirements.
* Output behavior.
* Appropriate use.
* Example circuit.
* Failure conditions.

221. Computer documentation
Document:

* Architecture.
* Registers.
* Memory model.
* Instruction set.
* Instruction encoding.
* Input/output model.
* Timing.
* Assembly syntax.
* Supported peripherals.
* Program examples.
* Simulation limitations.

222. Player engineering tutorials
Create tutorials for:

* First transistor circuit.
* First LED circuit.
* First regulated power supply.
* First breadboard.
* Logic gate construction.
* Arithmetic circuit construction.
* Register construction.
* PCB design.
* Integrated circuit manufacturing.
* Computer assembly.
* First assembly program.
* Microcontroller programming.
* Automatic water pump.
* Smart factory monitoring.

223. Documentation verification
Validate internal documentation links.
Verify terminology against implemented systems.
Do not publish externally without Founder authorization.
PART XXI — EXECUTION PLAN
224. Stage 0 — Baseline and migration
Verify the migrated server.
Complete previous release gates.
Read all existing project documentation.
Establish the verified v0.5.0 parent commit.
225. Stage 1 — Native electronics architecture
Implement and validate:

* Semiconductor models.
* Supported nonlinear solving.
* Required transient behavior.
* Analog/digital interfaces.
* Digital event processing.

226. Stage 2 — Phase A
Complete semiconductor materials, manufacturing and components.
227. Stage 3 — Phase B
Complete analog electronics, sensors, instrumentation and signal conversion.
228. Stage 4 — Phase C
Complete the Electronics Workbench, breadboards, circuit interaction and schematic editing.
229. Stage 5 — Phase D
Complete digital logic, sequential logic, reusable modules and debugging.
230. Stage 6 — Phase E
Complete PCB manufacturing, integrated circuit manufacturing and electronic assembly.
231. Stage 7 — Phase F
Complete computer architecture, processor simulation, memory, assembler and computer interaction.
232. Stage 8 — Phase G
Complete embedded controllers, sensors, actuators, communication and smart factory systems.
233. Stage 9 — Integration
Integrate:

* Existing manufacturing.
* Logistics.
* Power.
* Water.
* Cooling.
* Research.
* Blueprints.
* Save/load.
* Factory planner.

234. Stage 10 — Presentation
Complete:

* Models.
* Icons.
* Interfaces.
* Circuit visualization.
* Animations.
* Audio.
* Rendering optimization.

235. Stage 11 — Exhaustive QA
Audit every registered definition.
Repair every mandatory discovered defect.
Repeat earlier-era regression tests.
Complete survival acceptance.
236. Stage 12 — Documentation and release
Complete GitBook source.
Create the release build.
Verify the actual executable.
Prepare the final Founder report.
PART XXII — REQUIRED DELIVERABLES
237. Architecture documentation
Create:

* ERA_IV_ARCHITECTURE.md
* SEMICONDUCTOR_SIMULATION.md
* ANALOG_ELECTRONICS.md
* DIGITAL_LOGIC_ENGINE.md
* BREADBOARD_SYSTEM.md
* PCB_MANUFACTURING.md
* INTEGRATED_CIRCUIT_SYSTEM.md
* COMPUTER_ARCHITECTURE.md
* INSTRUCTION_SET_REFERENCE.md
* ASSEMBLY_LANGUAGE_REFERENCE.md
* EMBEDDED_SYSTEMS.md
* INDUSTRIAL_IOT.md

238. Catalog documentation
Create:

* ERA_IV_ITEM_INDEX.md
* ERA_IV_COMPONENT_CATALOG.md
* ERA_IV_MACHINE_CATALOG.md
* ERA_IV_TOOL_CATALOG.md
* ERA_IV_RECIPE_INDEX.md
* ERA_IV_TECHNOLOGY_TREE.md
* ERA_IV_BALANCING.md

239. QA documentation
Create:

* V060_NATIVE_TEST_REPORT.md
* V060_SEMICONDUCTOR_TEST_REPORT.md
* V060_ANALOG_TEST_REPORT.md
* V060_DIGITAL_LOGIC_TEST_REPORT.md
* V060_BREADBOARD_AUDIT.md
* V060_PCB_AUDIT.md
* V060_IC_AUDIT.md
* V060_CPU_INSTRUCTION_TEST_REPORT.md
* V060_PROGRAM_EXECUTION_REPORT.md
* V060_EMBEDDED_SYSTEM_AUDIT.md
* V060_WATER_REGRESSION_REPORT.md
* V060_FULL_ITEM_AUDIT.md
* V060_SURVIVAL_ACCEPTANCE.md
* V060_SAVE_MIGRATION_REPORT.md
* V060_PERFORMANCE_REPORT.md
* V060_KNOWN_ISSUES.md

240. Production checkpoint
Create:
`docs/plans/era4/CHECKPOINT.md`
Record:

* Current branch.
* Parent release commit.
* Current implementation stage.
* Completed systems.
* Remaining systems.
* Open defects.
* Last verified build.
* Last successful tests.
* Next required action.

241. Functional audit ledger
Maintain the existing item audit and defect ledger.
Report:

* Total registered playable definitions.
* Definitions tested.
* Definitions passed.
* Definitions failed.
* Definitions blocked.
* Coverage percentage.
* Pass percentage.

Do not combine these into one misleading completion percentage.
242. Release location
Target the repository's established release directory.
Expected relative output:
`builds/windows/v0.6.0/Entelechy.exe`
Resolve the actual project root first.
Preserve earlier executables.
243. Release classification
Use one of:
ERA IV — RELEASE VERIFIED.
ERA IV — RELEASE CANDIDATE.
ERA IV — DEVELOPMENT BUILD.
ERA IV — PARTIAL IMPLEMENTATION.
ERA IV — INCOMPLETE.
ERA IV — BLOCKED.
Do not label an incomplete electronics ecosystem as verified.
244. Final Founder report
Write the report in Indonesian.
Include:

* Starting commit.
* Server environment.
* Previous release status.
* Completion of Phases A–G.
* New item count.
* Upgraded item count.
* Electronic component count.
* Manufacturing machine count.
* Recipe count.
* Research count.
* Analog simulation status.
* Digital logic status.
* PCB functionality.
* Computer instruction verification.
* Embedded control functionality.
* Water-system verification.
* Functional audit coverage.
* Functional audit pass rate.
* Performance.
* Save/load compatibility.
* Actual gameplay evidence.
* GitBook status.
* Known limitations.
* Release executable path.
* Release classification.

245. Future progression
Era IV must provide the foundation for:
Era V — Chemical & Materials Engineering.
Potential future capabilities include:

* Expanded industrial chemistry.
* Polymer manufacturing.
* Composite materials.
* Advanced alloys.
* Industrial material processing.
* More advanced semiconductor materials.

Do not begin Era V automatically.
246. Final execution directive
Inspect the migrated environment.
Verify the previous release.
Preserve the original project architecture.
Manufacture semiconductor materials.
Build actual transistors.
Construct analog circuits.
Create physical breadboard prototypes.
Build digital logic.
Manufacture PCBs.
Manufacture integrated circuits.
Assemble functional computers.
Execute real simulated instructions.
Connect programmable controllers to industrial machinery.
Control actual water systems.
Automate electronics manufacturing.
Playtest the complete progression.
Test every registered component.
Repair confirmed defects.
Repeat regression testing.
Document verified functionality.
Export and verify the Windows executable.
Do not stop at successful compilation.
Do not stop at decorative electronic components.
Do not stop at a fake computer terminal.
Do not stop after implementing only one technological phase.
The objective is to allow players to build computation itself from the natural resources, industrial materials and electrical infrastructure they established in earlier technological eras.
Every electronic component must serve a purpose.
Every manufactured circuit must have meaningful behavior.
Every computer must execute real simulated instructions.
Every programmable controller must interact with actual game systems.
Every factory must remain governed by engineering constraints.
IZO LABS
ENTELECHY
ERA IV — THE ELECTRONIC & DIGITAL AGE
FROM ELECTRICITY TO COMPUTATION
END OF MASTER PRODUCTION DIRECTIVE.
