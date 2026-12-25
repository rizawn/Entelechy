# IZO LABS — ENTELECHY
# GENESIS REFINEMENT: FACTORY AUTOMATION, INDUSTRIAL GAMEPLAY AND ENGINEERING EXPERIENCE OVERHAUL
## Post-v1.0.0 Production Directive
### From Engineering Sandbox to Living Industrial Factory

---

# PRIMARY DEVELOPMENT MISSION

Entelechy has reached the Genesis v1.0.0 milestone, but reaching version 1.0.0 does not mean that the game has achieved its intended gameplay identity. The project already contains a large collection of engineering systems, manufacturing machines, mechanical components, electrical equipment, electronic circuits, programmable controllers, robots and industrial technologies. Your responsibility now is to transform these systems into a coherent, enjoyable, understandable and expandable factory automation game.

The Founder wants Entelechy to have the addictive industrial gameplay loop found in Factorio, Mindustry and Satisfactory, while maintaining its original engineering depth. Players should enjoy finding resources, constructing mining facilities, connecting machines, watching materials move through production lines, identifying bottlenecks, increasing manufacturing capacity and gradually transforming a primitive workshop into an enormous automated industrial complex.

Engineering complexity must enhance this experience rather than obstruct it.

A player should not need to understand semiconductor physics or computer programming merely to transport iron ore from a mining drill into a furnace. Fundamental automation must become available during the Steam Age. More sophisticated electronics, programmable controllers, robotics and industrial networks should progressively improve existing factories instead of being mandatory prerequisites for basic factory operation.

The intended experience is that a player can construct a machine, supply its required input, connect its source of energy, select an appropriate manufacturing recipe and receive its output through an understandable physical connection.

Every major manufacturing system should support this experience.

The ultimate objective is to create a factory that manufactures the technology required to expand and improve itself.

Do not treat this directive as an instruction to blindly add hundreds of new items. Begin by understanding the actual game, identifying what already exists, repairing incomplete implementations and expanding only the systems that provide meaningful gameplay improvements.

---

# CHAPTER 1 — DEVELOPMENT ENVIRONMENT AND BASELINE PROTECTION

## Establish the actual repository before making changes

The current release branch is reportedly:

`release/v1.0.0-genesis`

The main PC audit reviewed commit:

`8307ae9ca58db25e6cbd711ee9c7b45f7d5b0520`

The historical main PC workspace is:

`C:\Users\Riza Wahyu Nugraha\Documents\Works\Entelechy`

The Windows development server workspace is:

`C:\Users\DIREKTORAT SMK 23\OneDrive\Documents\entelechy`

Determine which computer and workspace are currently being used. Discover the actual repository root rather than hardcoding either historical path throughout the source code.

Fetch the authorized remote references, inspect Git status and establish the latest available Genesis baseline. Preserve existing local changes, untracked source files, Git LFS assets, development worktrees and personal save files.

Create an isolated development branch from the verified Genesis baseline. A proposed branch name is:

`dev/genesis-factory-refinement`

Use the existing versioning convention where possible. The proposed release designation for this refinement is v1.0.1, subject to the actual scale of the completed changes and Founder approval.

Do not overwrite the historical v1.0.0 release artifact. Do not force-push, rewrite remote history or publish a new release without authorization.

Before modifying gameplay systems, create a verified backup of relevant source state and save data. A backup on the same physical disk is useful for accidental file modification but must not be described as protection against hardware failure.

## Development operating principles

Continue using the established Godot, C17 native simulation, C++ GDExtension and typed GDScript architecture.

Use Claude Opus and Ponytail where genuinely available. Continue using the approved Forma asset pipeline, Godot MCP and existing development tools. Do not introduce Blender, agent swarms, unnecessary architectural rewrites or unapproved paid dependencies.

If Sentinel is available, use its independent review process. Coordinate file ownership, build processes and patch integration. The principal developer and Sentinel must not modify the same source files concurrently.

The Founder expects actual implementation, not another collection of conceptual reports. Documentation must support development, but it must not become a substitute for completing the game.

---

# CHAPTER 2 — READ AND RESOLVE THE EXISTING GENESIS AUDIT

The supplied main PC audit classified Entelechy v1.0.0 as a RELEASE CANDIDATE rather than a fully verified release.

Read the actual file:

`docs/review/V100_MAIN_PC_AUDIT.md`

Locate its associated test logs, screenshots, executable build information and independent review evidence.

The historical audit reported 998 registered items, including 420 placeable definitions, 1,641 recipes, 68 workstations, 64 research stages, 265 goals, 413 models, 998 icons, 61 sounds and 250 official blueprint families.

These counts are baseline observations, not evidence that every individual item has been used successfully in ordinary gameplay.

The audit also reported 488 passing headless tests and one failure, 863 passing visual checks out of 866, 68 passing design-desk checks out of 69, and 46 passing laboratory checks out of 48. The 250 official blueprints passed their individual tests, but this did not demonstrate that every blueprint had been physically constructed in a survival world.

Resolve the difference between structural validity, isolated functional correctness and complete gameplay integration.

## Correct the identified visual and functional defects

The hydraulic motor and machine stand reportedly contain rotating components that are not registered correctly in the machine motion system. Inspect `visuals/machine_motion.gd` and its actual motion table. Connect the relevant visible shafts to authoritative simulation state so that they rotate at the correct supported speed and direction.

Do not simply play an animation whenever a machine exists. A shaft must stop when its actual rotational speed reaches zero, reverse when its supported mechanical state reverses and visibly respond when the machine stalls.

The machine bench reportedly has no rotating part. If the visual test expects one, correct the test according to the real model rather than adding a meaningless spinning component to satisfy an obsolete assertion.

The electronics workbench contains two controls named "Drawing." One navigates to a page, while the other converts a breadboard design into a drawing. Replace ambiguous naming with distinct, descriptive labels, such as "Circuit Drawings" and "Convert to Schematic." Verify that existing navigation, automated interaction tests and player instructions use the correct controls.

The SCADA operator interface reportedly truncates alarm messages after approximately 40 characters. Implement a consistent text presentation policy. Long messages may wrap, expand into a detail panel or display an explicit ellipsis with the complete text available through inspection. Never silently remove meaningful information from an alarm.

The distant river representation reportedly becomes stepped, thin or partially disconnected when viewed from high altitude. Investigate terrain LOD transitions, river geometry and coarse terrain sampling. Preserve a continuous visible river representation at distant LOD levels without creating an expensive full-detail water mesh across the entire world.

## Correct robot startup and recovery behavior

The Genesis campus blueprint reportedly contains a robotic workcell that can remain in FAULT after an initial lack of electrical power.

Distinguish a controller that has never started from a controller that unexpectedly lost power during an active operation.

A newly placed and unpowered robot should normally display WAITING FOR POWER rather than an unexplained persistent operational fault. Once valid power, configuration and workspace conditions are available, the robot should become READY.

If power is lost during motion or while carrying an item, preserve the actual robot state and payload. A protective reset may remain mandatory where appropriate, but the player must understand what happened and how to recover.

Update BP-250 and every affected blueprint tutorial to explain startup, initialization, fault reset and recovery procedures.

Extend BP-250's acceptance test so that it verifies the robotic cell, CNC hall, warehouse, material transport, controller programs and final manufacturing output rather than only confirming that the overall campus exists.

## Repair obsolete tests without hiding genuine defects

Regenerate or expand outdated QA worlds so that they contain the current registered content.

If the previous QA fixture lacks approximately 226 newer definitions, determine how those definitions should appear in the fixture and ensure that the fixture is generated from the actual registry rather than maintained as an increasingly outdated manual list.

Correct obsolete page counts and visual expectations only after proving that the new behavior is intentional and correct.

Never modify an expected result simply because a test failed.

When a test fails, first determine whether the implementation is incorrect, the fixture is outdated, the test is exercising an unsupported interaction, or the test environment is unreliable.

Windowed tests must run in a manner that avoids competing for focus. The previous audit identified simultaneous graphical test windows as a probable cause of inconsistent input handling and pause behavior. Run focus-dependent test sessions sequentially and explicitly verify that simulated input reaches the intended window.

Preserve normal pause-on-focus-loss behavior unless the Founder approves a gameplay change.

## Improve graphical device detection

The main PC audit reported that Vulkan selected AMD 860M integrated graphics because the NVIDIA Vulkan driver registration was unavailable.

Do not silently modify the user's Windows registry or reinstall graphics drivers.

Implement an appropriate in-game hardware diagnostic or startup notice showing the actual selected rendering device. If a dedicated graphics card appears to be available but the engine uses a substantially slower integrated device, explain the situation through a useful diagnostic message.

Preserve Vulkan compatibility and verify other rendering backends only where justified.

Do not classify an operating-system driver installation problem as a gameplay defect.

## Complete missing verification

The historical audit did not complete survival progression for Era V through Era VII.

Complete those missing scenarios before claiming that the entire technological progression is verified.

Recover or create legitimate survival test fixtures through normal gameplay actions. Do not inject advanced resources to bypass missing manufacturing dependencies.

A technology stage is complete only when its materials can be obtained, its machines constructed, its recipes executed and its output used to progress into the next technology stage.

---

# CHAPTER 3 — THE FACTORY GAMEPLAY IDENTITY

## Understand what makes the reference games enjoyable

Use Factorio, Mindustry and Satisfactory as industrial gameplay references. Study their documented mechanics, production systems and gameplay patterns using legitimate sources.

Do not copy their source code, artwork, proprietary assets, interface designs or exact balance tables.

Entelechy must remain an original game.

### Factorio-inspired production flow

Factorio's fundamental industrial experience is built around extracting resources from deposits, transporting those resources through belts, processing them through machines and combining intermediate products into increasingly complex manufactured goods.

The player does not simply unlock a better factory through a menu. The player physically constructs the infrastructure required to manufacture its components.

A player begins with a small mining operation and gradually increases production capacity. The first bottleneck may be ore extraction, the next may be smelting, then transportation, then intermediate manufacturing and eventually power supply.

This creates a continuous engineering problem that is both understandable and rewarding.

Adapt this principle to Entelechy.

When a mining drill extracts iron ore, the ore must enter an actual output buffer. A conveyor or supported transfer device removes ore from that buffer and transports it to an appropriate processing machine.

The processing machine receives the ore, verifies that its energy and recipe requirements are satisfied, performs the manufacturing operation over a meaningful duration and places the result into its output buffer.

A furnace may then consume prepared ore and produce refined metal. A rolling machine converts refined metal into plates. A gear manufacturing machine consumes those plates or other appropriate inputs and produces gears.

Those gears are then used to construct more machines.

Each production stage must provide a visible reason to expand the factory.

### Mindustry-inspired accessibility

Mindustry demonstrates how an industrial production network can remain understandable even when it contains many machines and distribution connections.

A player should be able to place a drill, recognize its output direction, connect a conveyor and immediately understand where the extracted material will go.

Apply the same clarity to Entelechy's world-space machine interfaces.

A machine should communicate its input ports, output ports, required material, current production state and connection compatibility through visual feedback.

A player should not need to open several menus just to discover that a conveyor has been placed in the wrong direction.

Early factory automation should be accessible through mechanical and steam-powered machines, basic conveyor routing, simple splitters, mergers, automatic feeders and mechanical control components.

Do not require programmable electronics for ordinary early-game transportation.

### Satisfactory-inspired physical industrial construction

Satisfactory demonstrates the satisfaction of constructing a factory inside a physical 3D environment, using foundations, machines, conveyors, walkways, pipelines and multi-level industrial structures.

Entelechy must make factory construction feel like building a real facility rather than placing disconnected crafting stations across a landscape.

Maintain the first-person experience, physical machine scale, industrial aesthetics and terrain-based construction.

Give players practical tools for preparing land, laying foundations, connecting machine ports, organizing manufacturing halls and expanding production across multiple levels.

A player should be able to walk through a factory and visually understand the flow of material.

Machines should have believable moving components. Ore should travel along conveyors. Furnaces should visibly operate. Pumps should respond to fluid flow. Robotic arms should physically transfer supported items.

These visual details must correspond to actual game simulation.

## Entelechy's original advantage

The distinguishing feature of Entelechy is that the player may eventually manufacture the internal technology used by the factory.

A player can construct gears, create mechanical power networks, manufacture electronic components, design a NAND-based circuit, convert it into a PCB, manufacture the PCB, assemble a controller and write a program that operates an industrial machine.

Preserve this engineering depth.

However, the player must not be forced to design a transistor-level computer just to make a basic conveyor operate.

Use layered complexity.

Simple manufacturing should remain simple. Advanced engineering should offer additional freedom, performance, customization and control.

---

# CHAPTER 4 — REBUILD THE CORE PRODUCTION LOOP

The primary industrial gameplay loop shall be:

Discover resources → Extract resources → Transport raw materials → Process materials → Manufacture intermediate components → Assemble useful products → Store output → Expand the factory → Improve automation.

Every manufacturing chain must be examined against this loop.

A machine that produces a material with no meaningful downstream consumer is not a successful content addition. A material that requires a machine that cannot be constructed until after obtaining that same material creates an invalid dependency.

Build an authoritative recipe and resource dependency graph from the actual item registry.

The graph must identify which resources are obtained from the world, which materials are produced through processing, which items are assembled from intermediate products and which finished products unlock new industrial capabilities.

Validate that each mandatory production chain has a legitimate starting point.

## Standard machine operating contract

Every manufacturing machine must expose a consistent operating contract.

A machine receives physical items through supported input ports or through manual inventory interaction when appropriate. Its input storage has a finite capacity. When the required recipe ingredients are present, the machine verifies its power, mechanical load, fluid supply, temperature and other relevant operating conditions.

If the machine can operate, it reserves or consumes the required resources through the established transaction system and begins processing.

Production progresses according to the actual available energy and supported machine speed. A partially powered machine must not automatically produce at its maximum rate.

When processing completes, the machine transfers the resulting items into its output buffer. If the output buffer cannot accept the result, the machine must preserve the completed or pending production state according to a documented transaction rule.

The machine must not delete its output, create duplicate items or continue consuming input indefinitely when the downstream production line is blocked.

Each machine must provide understandable operating states.

For example:

- WAITING FOR INPUT means that a required recipe ingredient is unavailable.
- WAITING FOR POWER means that the machine cannot obtain the necessary energy.
- PROCESSING means that legitimate manufacturing work is occurring.
- OUTPUT BLOCKED means that manufacturing cannot continue because output storage or transportation is unavailable.
- INSUFFICIENT TORQUE means that a mechanical source cannot satisfy the required load.
- WAITING FOR FLUID means that the required water, steam, lubricant or coolant is unavailable.
- FAULT means that the machine has detected a supported operational problem requiring investigation.

These states must originate from the actual simulation rather than from independent decorative UI logic.

## Production scheduling and transaction algorithm

Use deterministic simulation steps.

During each appropriate logistics and production update, establish available input resources, supported output capacity and current energy allocation. Reserve eligible manufacturing transactions in a consistent order. Advance only the jobs that satisfy their requirements.

When several machines share the same storage source, prevent two machines from consuming the same item simultaneously. When multiple conveyors attempt to deliver into the same destination, ensure that transfers respect available capacity.

If two drills access the same mineral deposit, their combined extraction must never exceed its remaining resource quantity.

Where the existing architecture uses fixed-step native simulation and a separate logistics update rate, preserve that structure. Do not introduce rendering-frame-dependent manufacturing.

A factory must produce the same supported output over the same simulated duration regardless of whether the player is rendering the machines at 30 FPS or 200 FPS.

---

# CHAPTER 5 — GROUND-INTEGRATED ORE DEPOSIT SYSTEM

## Replace the primary resource extraction experience

The Founder does not want the industrial mining experience to revolve around repeatedly collecting isolated, oversized ore boulders.

The primary industrial resources should exist as mineral deposits integrated into the terrain.

Create a ground-based resource deposit system in which mineral-bearing terrain can appear as visible surface patches, exposed mineral seams, rock outcrops or identifiable geological formations.

The visible surface representation must communicate that the mineral extends into the ground.

An industrial iron deposit should resemble iron-bearing ground or exposed mineralized rock embedded in the terrain rather than an enormous detached iron-colored object placed on top of grass.

Copper, coal, limestone, quartz and other mineral resources should receive appropriate visual identities.

Use natural-looking terrain blending and instanced detail where suitable. Do not create thousands of expensive individual ore objects.

## Preserve primitive resource gathering

During the Primitive Mechanical Age, players must still be able to obtain initial resources manually.

Provide loose stones, small surface fragments and exposed mineral outcrops as legitimate bootstrap resources.

Players should be able to use the appropriate hand tool on a surface deposit or exposed seam to obtain small quantities of mineral.

However, once Steambridge technology becomes available, players should have a clear path toward installing mining machinery and automating the extraction process.

Do not make the player manually mine hundreds of ores to manufacture an entry-level industrial drill.

## Geological deposit structure

Represent each resource deposit through a stable authoritative data structure.

A deposit should have a stable identifier, mineral type, world position, occupied area, accessible extraction layers, quality classification and remaining resource quantity.

Support at least three practical geological depth classes.

The surface layer contains readily accessible minerals and can be exploited by early drills.

The intermediate layer contains deeper reserves and requires stronger industrial mining equipment.

The deep layer contains additional reserves or harder mineral types that require advanced extraction technology.

Use this depth system as an industrial gameplay abstraction. Do not implement a physically enormous underground voxel world merely to support deeper mining.

Reserve a consistent relationship between terrain appearance, geological data and drill compatibility.

## Mineral resource categories

Audit the existing resources before introducing new material IDs.

The mining system should support relevant existing or approved materials such as:

- Iron-bearing deposits.
- Copper-bearing deposits.
- Coal deposits.
- Limestone deposits.
- Clay deposits.
- Sand and silica deposits.
- Quartz deposits.
- Tin-bearing deposits.
- Aluminum-bearing deposits.
- Other metallic and industrial minerals already required by the existing technology tree.

Do not introduce rare minerals merely to create artificial recipe complexity.

Every mineral must have a downstream manufacturing purpose.

Oil, natural gas and other fluid resources should use separate appropriate extraction systems. A normal solid-material mining drill must not produce petroleum simply because it is placed on arbitrary terrain.

## Deposit placement and world generation

Use the existing deterministic world-generation system.

Mineral deposits must be generated consistently from the world seed and geological generation version.

Players should be able to discover resource fields through exploration. Starter regions must provide reasonably accessible quantities of essential resources so that the early industrial progression cannot become impossible because of unlucky terrain generation.

Avoid placing every useful material directly beside the spawn location. Some materials should require exploration, transportation infrastructure or factory expansion.

Preserve existing worlds. Introduce a new terrain or resource generation version where necessary.

Existing explored chunks must not unexpectedly regenerate, move structures or overwrite player modifications.

For historical saves, migrate existing ore resources conservatively. An old ore object may remain available as a legacy resource or be converted through an explicit safe migration mechanism. Never delete resources that a player has already discovered or constructed around.

## Long-lasting mineral reserves

The Founder wants mining facilities to remain useful for substantial periods of gameplay.

Use large finite resource reserves rather than small deposits that disappear after a few minutes.

The following are proposed initial balance ranges, measured in extractable game resource units:

| Deposit category | Accessible reserve |
|---|---:|
| Primitive exposed seam | 10,000–30,000 |
| Small industrial field | 60,000–180,000 |
| Standard industrial field | 240,000–600,000 |
| Rich industrial field | 600,000–1,500,000 |
| Deep geological reserve | 1,200,000–6,000,000 |

Treat these quantities as shared deposit reserves or defined extraction-layer reserves, not independent quantities duplicated for every drill placed on the same field.

Introduce resource quality classes with initial production multipliers of approximately 0.5 for impure deposits, 1.0 for normal deposits and 1.5 for rich deposits.

Calculate nominal production according to the drill's base extraction rate, resource compatibility, deposit quality and actual operating conditions.

The resulting rate must be limited by available power, remaining reserve, extraction capacity and output throughput.

Do not multiply every factor blindly if the existing physical simulation already accounts for the same restriction. Avoid double-counting energy limitations.

## Deposit exhaustion behavior

As a deposit is depleted, its visual appearance and inspection information should communicate the remaining accessible resource.

A depleted surface layer may expose a deeper geological layer if one exists.

A drill that cannot access the next layer must stop and display an understandable reason.

A fully exhausted deposit must not regenerate through save/load, chunk unloading, world streaming or drill replacement.

Allow the player to inspect remaining reserves, estimated production rate and approximate remaining operational time.

---

# CHAPTER 6 — FIFTEEN LEVELS OF INDUSTRIAL MINING DRILLS

Develop a coherent fifteen-level mining progression beginning during the Steambridge Age.

The purpose of this progression is not to create fifteen cosmetic copies of the same machine. Each drill tier should represent a meaningful industrial advancement involving extraction mechanism, materials, power source, resource compatibility, depth, throughput or control capability.

Reuse existing drills where possible. The total target is fifteen meaningful mining drill tiers after the overhaul, not necessarily fifteen entirely new duplicate items.

Preserve stable identifiers for existing drills and provide migration rules where their capabilities change.

The proposed nominal production values below are measured in extractable resource units per minute on a normal deposit with sufficient output capacity and full operating power.

## Level 1 — Steambridge Shaft Drill

Available during Era I.5.

Nominal production: 8 ore per minute.

This is the first industrial ground-extraction machine. It uses rotational power delivered through a mechanical shaft connected to an appropriate steam-powered source.

The drill should be relatively inexpensive and simple to construct. Its manufacturing requirements should include a basic structural frame, a drill head, an iron or otherwise appropriate shaft, primitive gears, bearings and the necessary mechanical mounting components.

The drill head is manufactured through the available early metalworking tools. The player must not require an electric motor, dynamo, electronic controller or advanced metallurgy to construct this machine.

The drill accesses soft surface deposits, including compatible exposed iron, copper, coal and limestone.

Its output is extracted mineral material rather than refined metal.

Provide an automatic output port so that the player can connect an early conveyor or compatible storage container.

The first functional mining factory should consist of a steam source, a mechanical transmission network, this drill, a conveyor and an ore storage destination.

## Level 2 — Steam Piston Drill

Available during Era I.5.

Nominal production: 12 ore per minute.

This drill introduces a direct steam-powered extraction mechanism.

Manufacture it using a supported reinforced drill head, piston components, cylinder components, structural supports, basic metal pipes and appropriate steam seals.

The machine consumes steam through its designated fluid port. It converts the available steam energy into extraction work through the authoritative simulation.

It must not simultaneously receive full shaft power and full steam power unless an explicitly supported hybrid mechanism exists.

This drill should be useful for players who want to distribute steam through pipes rather than build long mechanical shafts across a mining field.

It supports the same early mineral categories, with improved production or hardness tolerance.

## Level 3 — Steam Rotary Drill

Available during Era II.

Nominal production: 20 ore per minute.

Construct this drill using improved steel components, a stronger rotary drill head, shaft couplings, an industrial bearing assembly, a reduction mechanism and a suitable foundation.

Use either an explicitly defined steam drive or an established mechanical transmission connection.

The machine should represent the first robust industrial rotary extraction unit.

It can process harder surface mineral deposits and sustain longer production cycles.

Provide improved output capacity relative to earlier models.

## Level 4 — Reinforced Steam Drill

Available during Era II.

Nominal production: 30 ore per minute.

This drill uses a strengthened structural frame, higher-quality drill tooling, improved bearings and more capable mechanical transmission components.

Introduce access to suitable shallow intermediate mineral reserves where supported.

The machine may require lubrication if the existing industrial fluid system provides a legitimate lubrication mechanic.

Do not add a decorative lubricant port that has no effect.

If lubrication is required, its absence must produce an understandable reduction in supported operating capability or an appropriate stopped state.

## Level 5 — Industrial Steam Drill

Available during late Era II.

Nominal production: 45 ore per minute.

This is the largest dedicated steam-era mining machine.

Manufacture it using industrial steel plates, reinforced shafts, large gears, improved drill heads, robust steam or mechanical drive components and industrial foundation materials.

The drill should provide sufficient extraction capacity to feed a meaningful industrial smelting facility.

It must remain possible to operate a useful mining factory before electricity is unlocked.

A player who prefers steam-powered industry should not be forced to immediately abandon this drill when entering Era III.

## Level 6 — DC Electric Drill

Available during Era III.

Nominal production: 60 ore per minute.

This drill introduces electrical mining.

Manufacture it using an appropriate DC motor, conductive wiring, insulation, structural components, a drill head, bearings and mechanical couplings.

Connect it to the existing DC electrical simulation.

The machine must require a compatible voltage supply and draw actual current according to its supported operating load.

The drill should be easier to distribute across a mining field because it no longer requires a continuous mechanical shaft or dedicated steam pipe.

## Level 7 — Geared Electric Drill

Available during Era III.

Nominal production: 90 ore per minute.

Use improved electric motor components, a reduction gearbox, reinforced drill tooling and a stronger structural assembly.

The machine should benefit from suitable torque multiplication and mechanical transmission efficiency.

Expose compatibility with harder intermediate deposits.

The actual extraction rate should respond to available operating power rather than remaining constant during undervoltage or insufficient torque conditions.

## Level 8 — AC Industrial Drill

Available during late Era III.

Nominal production: 120 ore per minute.

This mining unit uses compatible industrial AC electrical infrastructure.

Manufacture it from supported AC motor components, industrial conductors, insulation, reinforced bearings, steel structures and appropriate electrical protection devices.

It should integrate into industrial distribution networks and permit centralized electrical mining facilities.

Require the actual electrical conditions supported by the existing AC solver.

Do not invent unsupported AC frequency or phase behavior.

## Level 9 — Electronic Precision Drill

Available during Era IV.

Nominal production: 150 ore per minute.

Introduce electronic sensing and improved extraction control.

The drill uses a compatible motor, appropriate electronic monitoring components, a sensor interface and reinforced extraction machinery.

It should provide useful diagnostics concerning deposit quality, production progress, remaining reserves and supported extraction load.

Basic operation remains available without custom programming.

Electronic control improves monitoring and supported precision rather than being a mandatory obstacle to ordinary mining.

## Level 10 — Smart Mining Drill

Available during Era V.

Nominal production: 180 ore per minute.

Manufacture this drill using advanced materials, improved drill heads, custom control PCB capability, industrial connectors and a compatible electrical drive system.

Support an optional programmable or configurable control board.

The player may connect storage sensors, power monitoring, extraction targets and manufacturing demand signals.

The machine should be able to stop when downstream storage becomes full and resume when the appropriate conditions return.

Its basic mining functionality must remain usable through a simple configuration interface.

## Level 11 — PLC Automated Drill

Available during Era VI.

Nominal production: 240 ore per minute.

This drill supports explicit industrial control through the existing PLC architecture.

Manufacture it using industrial motor components, robust extraction assemblies, control terminals, compatible sensors and an appropriate PLC interface.

Support machine enable, production monitoring, supported operating mode selection and fault reporting.

A starter control template must be available.

The player may choose to operate the drill through ordinary machine controls or integrate it into a broader automation network.

## Level 12 — Multi-head Mining Drill

Available during Era VI.

Nominal production: 300 ore per minute.

Introduce several supported extraction heads within one industrial mining structure.

Each head contributes to the machine's total extraction capability, but all heads must consume the appropriate shared deposit reserves and operating energy.

Use reinforced mechanical transmission, multiple extraction components and industrial control interfaces.

If one head becomes unavailable, represent the reduced supported capacity where practical.

Do not calculate full output while the actual required extraction assemblies are inactive.

## Level 13 — Hydraulic Deep Drill

Available during Era VII.

Nominal production: 360 ore per minute.

This mining machine uses advanced hydraulic equipment and a supported rotary or linear extraction mechanism.

Manufacture it using hydraulic pumps or compatible hydraulic power units, cylinders or motors, reinforced drill tooling, manifolds, structural frames and industrial control components.

Allow access to appropriate deeper and harder geological reserves.

The machine must respect hydraulic flow, available pressure difference, energy supply and supported mechanical load.

Hydraulic fluid must remain conserved within the modeled system.

Do not create an infinite pressure source.

## Level 14 — CNC-Controlled Mining Rig

Available during late Era VII.

Nominal production: 480 ore per minute.

Introduce a highly configurable industrial mining rig incorporating precision-manufactured mechanical parts, electronic control systems, supported motion control and advanced extraction tooling.

Allow the player to manufacture compatible custom drill components using the existing CAD and CNC systems.

Custom components must provide only the properties that the simulation actually supports.

Do not allow arbitrary component geometry to generate unlimited extraction capacity.

Provide useful improvements in extraction compatibility, efficiency, monitoring or controllable operating behavior.

## Level 15 — Autonomous Extraction Station

Available during the final Genesis technological stage.

Nominal production: 600 ore per minute.

This is an integrated mining facility rather than a simple standalone drill.

It combines supported advanced extraction heads, precision mechanical components, industrial electrical or hydraulic drive systems, programmable controllers, material monitoring and high-capacity output interfaces.

The station should integrate with SCADA, automated storage, industrial communication networks and production demand systems.

It must support advanced extraction control while remaining understandable to the player.

A factory may request a specific quantity of raw material. The extraction station processes that request according to actual resource availability, energy, output capacity and operating conditions.

The station cannot extract from arbitrary empty ground.

## Drill recipe balancing

After inspecting the existing item registry, create a complete recipe and construction specification for every drill tier.

Define exact stable ingredient IDs and quantities using actual existing components.

The proposed component families in this directive describe the intended progression. Where a required component does not exist, implement a meaningful obtainable manufacturing path rather than silently substituting unrelated materials.

Use basic drill heads, mechanical components and structural materials for early mining.

Introduce electric motors only after the Electrical Revolution.

Introduce sensors, custom PCBs and programmable interfaces only when their technologies are available.

Introduce precision hydraulic and CNC components in the advanced industrial era.

Prevent circular dependencies.

A Level 1 drill must never require materials obtainable only through a Level 1 or higher drill without an independent manual bootstrap path.

## Drill operation interface

Every drill should provide a consistent machine panel showing its mining tier, detected deposit, accessible geological layer, mineral type, reserve quantity, nominal production, measured production, energy input, output capacity and current operating state.

Display a placement preview before construction.

If the player attempts to construct a drill over unsuitable terrain, explain the exact reason.

If a drill covers multiple mineral types, provide an explicit extraction policy. Allow the player to select a compatible mineral or use a documented supported priority rule.

Do not generate random mixed resources without clear geological justification.

## Drill upgrade workflow

Allow meaningful in-place upgrades where compatible with the machine footprint, mounting system and connection architecture.

An upgrade must consume the required upgrade materials or replacement machine components.

Preserve the actual mineral deposit, existing output inventory, compatible transport connections and appropriate configuration.

If a larger drill cannot fit into the existing location, explain the required additional space.

Do not silently destroy existing conveyors, foundations or neighboring machines.

## Mining acceptance scenario

Begin with a fresh survival world.

Obtain the initial materials manually. Construct the first steam-powered drill. Connect it to an actual power source and a conveyor. Extract raw ore into storage without further manual mining.

Expand the operation with additional mining drills, process the ore into refined materials and use those materials to manufacture later drill tiers.

Repeat the extraction test for all fifteen levels.

Test valid deposits, incompatible deposits, empty deposits, shared reserves, insufficient energy, blocked output, save/load, chunk unloading and upgrades.

Verify that every mining tier provides a useful gameplay improvement and that none exists solely to increase the machine count.

---

# CHAPTER 7 — INDUSTRIAL MINING AND RESOURCE DISTRIBUTION ALGORITHM

The mining simulation must remain efficient enough to support large industrial facilities.

A deposit should not require one independent physics object for every remaining ore unit.

Store reserve quantities and relevant geological properties in compact authoritative records.

A mining drill identifies compatible deposit cells or resource layers within its supported extraction footprint.

During each extraction update, determine the amount of eligible mining work using the drill's actual available operating capability.

Accumulate fractional production progress where necessary. When enough work has been completed to generate a resource unit, validate output capacity and reserve availability.

Only after these conditions are satisfied should the deposit reserve be reduced and the extracted material enter the machine's output buffer.

If several drills access the same deposit, use a deterministic allocation policy to prevent duplicate extraction.

If there are insufficient remaining resources to satisfy every extraction request, allocate only the available amount.

When output transport becomes blocked, the drill must eventually stop accumulating new physical output. It must not silently consume underground reserves while deleting extracted items.

Preserve any legitimate completed extraction transaction during save/load.

## Resource overlays

Provide a mining overlay that reveals discovered deposits, mineral types, reserve classifications and existing extraction footprints.

Display the area covered by a selected drill.

Allow players to inspect overlapping drill coverage.

Where advanced geological scanning is available, show supported deeper reserve information.

Do not reveal unexplored world resources merely because the player opens a map.

## Deposit visual feedback

Surface deposits should visually integrate with terrain.

Use changes in ground material, mineral coloration, scattered fragments and appropriate exposed seams.

As extraction progresses, represent supported depletion states without requiring continuous expensive terrain mesh regeneration.

A fully depleted deposit may display a worked geological surface, excavated markings or another suitable exhausted appearance.

Visual changes must correspond to actual geological state.

---

# CHAPTER 8 — CONVEYOR-DRIVEN FACTORY AUTOMATION FROM THE STEAM AGE

## Basic automation must not require programming

By the time players unlock Steambridge technology, they must be able to build a self-operating production line.

A steam-era factory should be capable of continuously extracting ore, transporting the material, crushing or preparing it, feeding a furnace, transporting the refined output and storing the finished material.

All of this must be achievable without transistors, digital logic, PLCs or robots.

Introduce or improve mechanical conveyors, steam-driven conveyors, basic automatic feeders, mechanical transfer arms, splitters, mergers and storage buffers where necessary.

If the existing machine logistics architecture already supports these systems, improve its usability and integration rather than replacing it unnecessarily.

## Machine port consistency

Every supported manufacturing machine must provide identifiable physical input and output connections.

When the player places a compatible conveyor next to a machine, display a preview showing whether the connection is valid.

Preserve the previous automatic docking-lip design: a compatible short transfer connector appears when an appropriate conveyor is placed next to a supported machine port.

A machine should not have unnecessary protruding conveyor attachments when no conveyor is connected.

Rotate port directions with the machine.

Avoid requiring the player to manually place several tiny intermediary objects merely to connect a standard production line.

## Conveyor movement and capacity

Every conveyor must have a supported direction, transport speed and item capacity.

Items should move through the transport system according to simulation time.

Do not instantly transfer items across an entire production line unless the supported game abstraction explicitly represents a different transportation mechanism.

An item entering a conveyor must occupy a valid transport position.

If the next transport section is full, the item must wait. This backpressure must propagate toward upstream machines.

A full storage container should eventually cause the connected production line to stop rather than destroy newly produced items.

## Conveyor progression

Reuse existing conveyor definitions and develop meaningful transport tiers aligned with mining production.

Proposed initial throughput classes:

| Conveyor tier | Nominal capacity |
|---|---:|
| Basic mechanical conveyor | 30 items/min |
| Steam industrial conveyor | 60 items/min |
| Reinforced industrial conveyor | 120 items/min |
| Electric conveyor | 240 items/min |
| High-speed electric conveyor | 480 items/min |
| Advanced industrial conveyor | 720 items/min |
| Precision logistics conveyor | 960 items/min |
| Heavy automated transport conveyor | 1,200 items/min |

These are initial game-balance targets. Reconcile them with existing conveyor behavior and avoid unnecessary duplicate tiers.

The purpose of the progression is to allow players to match mining output with transportation capacity.

A player using a 120-item-per-minute drill connected to a 60-item-per-minute conveyor should be able to identify the transport bottleneck through machine inspection.

## Splitter and merger behavior

Provide understandable distribution rules.

A basic splitter should distribute items across available compatible outputs using a documented fair scheduling policy.

If one output is blocked, other valid outputs should continue receiving material where the supported configuration allows it.

A merger must combine incoming transport streams without duplicating items or exceeding output capacity.

Introduce configurable priority and filter behavior when appropriate technology becomes available.

Do not make programmable filtering mandatory for ordinary early-game splitters.

## Fast factory construction

Improve conveyor placement through:

- Continuous drag placement.
- Direction previews.
- Valid connection highlighting.
- Automatic corner selection where supported.
- Consistent rotation.
- Clear removal previews.
- Convenient replacement and upgrade behavior.

These features should reduce repetitive construction actions without giving players free construction materials.

When a long conveyor is placed through a build preview, calculate and display the total required resources before confirming construction.

---

# CHAPTER 9 — COMPLETE INDUSTRIAL PRODUCTION CHAINS

Every major resource must have a meaningful route through the factory.

The following chains establish the intended manufacturing structure. Adapt them to actual existing recipes and preserve legitimate alternative paths.

## Iron manufacturing

A mining drill extracts raw iron-bearing material from the ground.

The material travels along a conveyor into a supported ore preparation machine. Depending on the technological stage, the player may use a basic crusher, industrial crusher or more advanced preparation facility.

Prepared ore enters a furnace that consumes appropriate fuel or another supported heat source.

The resulting refined iron becomes an input for metal forming and manufacturing.

An appropriate rolling machine produces plates. A rod-forming machine produces rods. Gear and machining equipment produces supported mechanical components.

These components are consumed by machine construction, structural assembly, mining upgrades, motor manufacturing and later industrial equipment.

Provide a simple early route from raw ore to usable metal. Introduce more efficient processing stages later rather than forcing every beginner to construct an enormous refinery before obtaining their first iron plate.

## Copper manufacturing

Copper-bearing ore is extracted by a mining drill and transported into appropriate preparation and smelting equipment.

Refined copper is converted into plates, rods, strands, wire and conductive components.

Early players may use the existing Universal Workbench to manually form wire. Later machinery automates wire forming, drawing and insulation.

Copper wire becomes an input for electrical cables, coils, generators, motors, transformers and electronic components.

Advanced copper foil production supplies PCB manufacturing.

Ensure the entire chain supports automatic item transfer between compatible machines.

## Steel manufacturing

Steel production should consume the actual supported refined metal and carbon-related material requirements.

Use existing metallurgical systems.

Industrial steel becomes a significant requirement for stronger mining drills, machine frames, rail infrastructure, heavy manufacturing equipment and advanced construction.

Do not require high-grade steel for primitive components that should be obtainable earlier.

## Coal and fuel manufacturing

Coal deposits supply thermal energy infrastructure and any supported industrial material processing.

Coal should be transportable through conveyors into suitable fuel input ports or fuel buffers.

Where charcoal, coke or other approved fuel products exist, establish meaningful production paths and practical efficiency differences.

Do not require players to manually refuel every boiler once steam-powered logistics are available.

A functional industrial fuel feeder should be achievable during the Steam Age.

## Limestone and cement manufacturing

Limestone is extracted from terrain deposits using appropriate mining machinery.

The limestone is transported into a crusher and converted into a suitable prepared mineral.

Prepared limestone is processed with other required supported materials through the existing cement production chain.

The resulting cement is transported into storage or concrete manufacturing.

Do not confuse dry cement with wet concrete.

Cement is a binding material. Concrete manufacturing must combine the actual supported cement, aggregate, sand and water requirements.

## Sand, silica and glass manufacturing

Extract sand or silica from suitable deposits.

Use processing machinery to produce appropriate industrial silica materials.

Manufacture glass, insulating substrates, fiberglass and semiconductor-related materials through their supported recipes.

These materials should connect naturally to advanced construction, PCB substrates, electronics and semiconductor manufacturing.

## Semiconductor manufacturing

Connect the existing silicon production chain to the mining and industrial material systems.

Players should be able to automate silica supply, silicon refining, crystal or wafer production, semiconductor processing, component packaging and finished electronic component distribution.

Do not bypass the established engineering progression.

The objective is to remove unnecessary manual transportation between machines, not to eliminate manufacturing stages.

## Electronic component manufacturing

Automate the production of supported resistors, capacitors, diodes, transistors, connectors and integrated circuits.

Use meaningful intermediate components and available manufacturing machines.

A finished transistor must be transportable into storage or directly into compatible electronic assembly equipment.

A PCB manufacturing facility should be able to request the necessary physical components for a verified board design.

## Custom PCB production line

The player should be able to select a verified custom PCB blueprint and manufacture multiple physical copies.

The production line receives substrate, copper material, electronic components, soldering consumables and other supported required resources.

It prepares the board, applies the verified circuit design, places the required components, completes assembly and performs functional inspection.

The manufactured board retains its design identity and revision.

No PCB should appear in the output buffer unless the required physical resources have been consumed through valid manufacturing transactions.

## Computer and controller manufacturing

Processors, memory, PCBs, connectors and power supply components become inputs for computer and industrial controller assembly.

A player should be able to manufacture hardware automatically, then configure or program that hardware for a particular purpose.

Programming and physical manufacturing are separate activities.

A manufactured processor does not automatically contain every possible industrial program.

## Robot manufacturing

Industrial robotic arms should be manufactured from actual structural components, supported motors or actuators, bearings, transmission mechanisms, sensors, electronic control hardware and suitable end effectors.

The assembled robot becomes a physical industrial machine.

The player may then install a compatible program or create a custom program.

Automation must not create free robot components.

## Factory expansion manufacturing

Create practical automated production paths for frequently used factory infrastructure, including conveyor sections, pipes, gears, shafts, electrical cables, structural parts and machine construction components.

The player should eventually be able to supply most ordinary factory expansion requirements through industrial production instead of repeatedly crafting every component by hand.

---

# CHAPTER 10 — INDUSTRIAL PRODUCTION PLANNER

Improve the existing production planner so that it becomes a central engineering tool.

The player should be able to select a finished product, specify the desired production rate and inspect the manufacturing requirements.

The planner must use actual recipe data.

For example, if a player wants to produce 60 iron gears per minute, the planner should determine the appropriate supported gear recipe, its input quantity, production duration, required machine count, upstream metal demand and relevant raw resource requirement.

If a machine receives inadequate power and operates below its nominal rate, distinguish theoretical production from measured production.

Provide both planning and live factory views.

The theoretical view answers what a factory could produce under defined operating conditions.

The live view reports what the current factory is actually producing.

Display bottlenecks clearly.

A factory might have sufficient mining capacity but inadequate furnace capacity. Another may have enough machines but insufficient steam supply. Another may be limited by a blocked conveyor or lack of storage capacity.

The planner should help players discover these conditions without requiring them to manually inspect every machine.

Use bounded historical production measurements. Do not store unlimited frame-by-frame statistics.

Where alternative recipes exist, allow the player to select which supported production path to analyze.

Detect circular recipe dependencies and avoid infinite graph expansion.

---

# CHAPTER 11 — PROGRAMMABLE ITEM DISCOVERY

The Founder wants players to learn programming through the machines they construct.

However, the game must distinguish between electronic components, configurable machines and genuinely programmable devices.

A transistor is not a programmable computer.

A NAND gate does not require a firmware file.

A simple logic PCB may operate entirely through its physical circuit topology.

A standard steam-powered mining drill does not require code.

A microcontroller, programmable robot, PLC or general-purpose computer may require an appropriate program to perform customized behavior.

Inspect the complete actual item and machine registry and discover every device that exposes a programming editor, firmware storage, instruction interpreter, script runtime, ladder editor, motion program, configurable program graph, manufacturing program or other executable configuration.

Generate an authoritative programmable device catalog.

For each device, record its stable item ID, display name, program type, supported language or representation, input capabilities, output capabilities, available commands, required technology and supported operating limits.

Group devices according to their actual runtime capabilities, but ensure that each individually programmable item exposes its own compatible starter template selection.

Shared templates may be reused across compatible models only when they are independently validated for each device.

---

# CHAPTER 12 — THREE STARTER PROGRAMS FOR EVERY PROGRAMMABLE ITEM

## Universal template requirement

Every genuinely programmable device must provide at least three meaningful, working starter templates.

These templates must be accessible directly from the in-game programming interface.

They must not exist solely as Markdown documentation or pseudocode.

The player should be able to select a template, inspect its source or visual program, configure required parameters, bind the appropriate input and output ports, validate the program and install it into the device.

Use the actual supported programming language of each device.

Do not write examples using imaginary commands that the interpreter cannot execute.

If the device currently lacks a command required by an essential approved template, implement a properly specified and tested command or construct an equivalent template using existing supported functionality.

Every template must perform a useful gameplay action.

Three versions of the same program that differ only in their display name do not satisfy the requirement.

## Template metadata

Each template must include a stable identifier, compatible device IDs, supported language, program source or executable representation, display name, difficulty level, explanation, required inputs, required outputs, configurable parameters, expected behavior and supported failure behavior.

Provide a short explanation of each important instruction.

The player should understand what happens if a source container is empty, a destination is full, a sensor is disconnected or a machine loses power.

Store templates as data-driven content.

Do not scatter hardcoded template strings across unrelated UI scripts.

Templates must be versioned alongside their supported programming runtimes.

If a language or instruction changes, automatically identify incompatible templates and migrate or update them through an explicit compatibility process.

## Template selection interface

Add a Templates control to every supported programming interface.

When opened, display the available starter programs, their intended purpose and required hardware connections.

For beginners, provide a configuration view allowing them to choose source positions, destination positions, target values or other supported parameters.

For advanced players, provide access to the complete editable program.

The player should be able to duplicate a template into a personal program, modify it, save it under a new name and restore the original example when necessary.

Loading a template must not immediately activate industrial machinery without an explicit run, upload or apply action.

Before installation, validate the program and show missing requirements.

The interface should identify an invalid instruction, unresolved input, unavailable output or unsupported command rather than displaying a generic failure.

---

# CHAPTER 13 — ROBOTIC ARM PROGRAMMING TEMPLATES

Every programmable robotic arm must expose three primary starter programs.

Use the robot's actual coordinate system, supported workcell positions, reach limitations, end effector capabilities and motion programming language.

Define LEFT, RIGHT and FRONT relative to the robot's installed orientation.

When a robot is rotated within the world, its local directions must rotate consistently.

Do not hardcode world-space coordinates into a reusable starter template.

## Template 1 — Right-to-Front Transfer

The robot waits until a compatible item becomes available at the configured right-hand pickup location.

It verifies that the item is within its supported reach and payload capacity. It reserves or acquires the item through the actual item ownership system.

The robot then moves to the configured pickup position, grips the item, moves toward the front output location and places the item only when the destination can accept it.

After completing the transfer, it returns to its configured home or ready position and repeats the operation.

A conceptual representation is:

```text
REPEAT
    WAIT FOR ITEM AT RIGHT
    WAIT FOR SPACE AT FRONT
    MOVE TO RIGHT
    PICK ITEM
    MOVE TO FRONT
    PLACE ITEM
    RETURN HOME
    YIELD
END REPEAT
```

This is an intended behavioral specification. Translate it into valid Entelechy robot instructions.

If the current robot language expresses these actions differently, use the correct supported syntax.

If the destination becomes blocked after pickup, preserve the actual payload. The robot may wait, enter a documented recoverable blocked state or return the item through a supported operation.

Never delete the item.

## Template 2 — Left-to-Front Transfer

This template performs the equivalent industrial operation using the left-hand pickup position.

The player should be able to see that changing the input source in a program changes the physical robot behavior.

Validate that the source is compatible with the robot's reach and current orientation.

This template is useful for a production line in which material arrives from the left and the finished or intermediate product must be placed into a front-facing machine or conveyor.

Provide the editable program and explain the role of each motion and transfer instruction.

## Template 3 — Front-to-Alternating-Sides Distribution

This template introduces state, repetition and conditional behavior.

The robot takes an item from the configured front pickup location and alternates between the left and right destinations.

If one destination cannot accept an item, the template follows a documented policy: either wait for the preferred destination or use the other available destination.

For the starter example, prefer the other available destination when doing so is compatible with the configured sorting policy.

Preserve the next-destination state across supported program pauses and save/load.

This example should teach players how a loop and a small amount of stored state can create useful distribution behavior.

Test that twenty transferred items remain twenty physical items across the combined destinations and any legitimately held robot payload.

## Robot programming education

Provide additional contextual explanations for MOVE, PICK, PLACE, WAIT, HOME, LOOP and conditional instructions where those instructions are supported.

When the player selects a line of code, display an appropriate explanation or highlight the related waypoint.

Provide a single-step execution mode.

Allow the player to pause a program, inspect its current instruction, view the held item and resume safely.

Implement bounded program execution so that an infinite loop without a yielding operation cannot freeze the game.

---

# CHAPTER 14 — TEMPLATES FOR OTHER PROGRAMMABLE SYSTEMS

Inspect all actual device variants and apply the three-template requirement individually.

The following is the mandatory functional direction for the major programmable device families.

## General-purpose computers

The first template is a basic arithmetic and display program. It loads supported values, performs arithmetic using the actual processor instruction set and writes the result to an appropriate output.

The second template reads a compatible sensor through the supported input interface and displays or stores the measured value. It teaches the distinction between a hardcoded number and a value obtained from the industrial world.

The third template is a repeated monitoring and control program. It reads an input, compares the value with a configurable threshold, changes an output through the supported interface and repeats within the bounded execution system.

Do not implement these programs as fake terminal output.

They must execute through the actual processor or documented behavioral CPU runtime.

## Microcontrollers

The first template is an indicator blink program, demonstrating timing, output pins and repeated execution.

The second template is a sensor threshold controller, reading an actual supported sensor and changing a digital output when the configured condition is reached.

The third template is an automatic water tank controller with lower and upper thresholds, stable hysteresis and invalid-sensor handling.

The water-control template must command an appropriate relay, driver or actuator interface. A GPIO pin must not directly supply industrial motor power.

## Programmable embedded control boards

The first template monitors a machine's readiness and enables it when its required operating conditions are satisfied.

The second template counts actual production-completion events and stops requesting additional production after reaching a configured target.

The third template monitors a supported analog or digital industrial condition and activates an alarm or compatible output when that condition becomes abnormal.

The board must use its actual available connectors and supported signal types.

## PLC devices

The first template is a Start/Stop latching controller. It demonstrates input contacts, stored control state, output coils, stop priority and valid machine enable behavior.

The second template is an automatic conveyor controller. It enables transportation when upstream material is available and downstream storage can accept it, then stops when the destination becomes blocked.

The third template is an automatic tank-filling program. It reads actual water-level information, maintains the tank within configured limits and requests operation of a compatible pump.

All templates must execute through the existing PLC scan cycle.

PLC output commands must be requests to the authoritative simulation. They cannot bypass power, mechanical, fluid or machine constraints.

## Programmable motor controllers

The first template starts and stops a compatible motor according to an external command.

The second template selects between supported forward and reverse operation while preventing contradictory direction requests.

The third template demonstrates a supported speed request or sequential operating profile.

The device must only offer motor operations compatible with the installed motor and actual electrical model.

## Programmable mining controllers

Apply these templates to compatible Smart Mining Drills, PLC Automated Drills and advanced extraction stations.

The first template continuously extracts material while power, mineral reserve and output capacity are available.

The second template operates according to storage demand, stopping when downstream storage reaches its upper target and resuming when stock falls below the lower target.

The third template extracts a requested batch of mineral resources, counts actual output and stops requesting additional extraction when the target is reached.

The controller must not create resources by setting a production counter directly.

It must observe actual extraction transactions.

## Programmable item sorters

The first template routes a selected supported item class to one destination and other compatible items to another destination.

The second template distributes material between two destinations according to an alternating policy.

The third template prioritizes a selected output but redirects material through an available secondary route when the preferred destination is blocked.

All routing decisions must respect physical transport capacity.

## Programmable manufacturing controllers

The first template continuously operates a compatible manufacturing machine while inputs, power and output capacity are available.

The second template produces a configurable batch quantity and stops after the requested production is completed.

The third template coordinates two or more supported manufacturing stages, allowing the downstream machine to consume intermediate products without requiring manual transfer.

Count actual manufactured quantities, including recipes that produce multiple items per transaction.

Document whether a partially completed manufacturing cycle finishes or pauses when a stop request is received.

## Programmable cranes and gantry systems

The first template transfers a supported load from one configured station to another.

The second template repeatedly loads an appropriate storage or freight destination until its capacity or requested quantity is reached.

The third template retrieves supported material from an assigned storage location and delivers it to a manufacturing station.

The system must validate reach, supported motion, payload, connection state and destination capacity.

## Automated guided vehicles

The first template follows a configured route between a pickup point and a delivery point.

The second template performs repeated delivery between a warehouse and a manufacturing facility.

The third template services a supported sequence of multiple destinations according to available delivery requests.

Use actual route topology and physical transport.

A vehicle that loses power, encounters an unavailable route or cannot unload its cargo must preserve the actual transported inventory.

Do not teleport cargo.

## Railway control devices

The first template controls a supported signal according to actual track occupancy.

The second template coordinates loading and unloading at a freight station.

The third template demonstrates a supported transport schedule or destination selection policy.

Do not offer railway control templates for unsupported railway commands.

If a required feature is not implemented, either complete the approved interface or use a genuinely supported alternative.

## SCADA and industrial monitoring systems

The first template creates a basic machine status overview using actual device tags.

The second template creates a water and energy monitoring display with supported live values, historical trends and alarms.

The third template creates a manufacturing overview showing production rates, storage levels, blocked machines and important operational warnings.

SCADA templates must read actual networked industrial measurements.

Do not generate attractive but fabricated dashboard numbers.

Where SCADA configuration is not executable programming in the strict sense, identify these examples as configuration templates rather than firmware.

## CNC equipment

The first template manufactures a simple supported cylindrical or shaft component from compatible raw stock.

The second template manufactures a supported precision mechanical component, such as a plate or bracket containing approved geometric features.

The third template demonstrates repeatable production of a verified parametric component design.

Use the actual supported CNC manufacturing and toolpath representation.

Validate available stock dimensions, fixture compatibility, tooling, machine capability, material requirements and output.

Keep the examples inside the game's simulated manufacturing environment.

Do not require the player to write a complex manufacturing program to produce an ordinary supported component when an existing validated CAM job can perform the operation.

## Custom programmable machines

If a custom machine contains a supported programmable controller, expose templates based on that controller's installed capabilities.

A custom belt machine may receive transport-control examples.

A custom press may receive supported cycle-control examples.

A custom mining machine may receive extraction-control examples.

Generate only templates compatible with the actual installed components and interfaces.

Do not provide a robot motion template to a machine that has no supported motion system.

---

# CHAPTER 15 — IN-GAME PROGRAMMING LEARNING EXPERIENCE

The programming system should teach players through practical industrial challenges.

Do not require a player to already know an external programming language.

Provide contextual instruction explanations, visible input and output mappings, examples of valid parameters and meaningful error messages.

When a beginner opens a programmable device for the first time, the interface should explain what the device can control and what must be connected before it can operate.

For a robotic arm, show the available workcell positions and supported transfer commands.

For a PLC, show its connected input and output modules.

For a microcontroller, show the available GPIO, analog inputs and compatible connected hardware.

For a CNC machine, show the installed tool, available stock and compatible manufacturing operations.

## Live program debugging

Provide an appropriate debugger for each programmable runtime.

A general-purpose computer should expose its supported registers, instruction pointer, program state, memory inspection and output.

A PLC should expose live contact states, timer values, counter values and output requests.

A robot should expose its current instruction, position, target waypoint, held payload and operational state.

An embedded controller should expose relevant input values, output values and supported timers.

A CNC machine should expose current operation, manufacturing progress, tool position where modeled and actual material state.

The debugger must show real runtime information.

Do not display prerecorded animations or simulated values disconnected from authoritative execution.

## Safe testing environment

Allow players to test programs in a controlled preview or laboratory mode where appropriate.

A virtual test may provide simulated input values, but those values must be clearly distinguished from real factory measurements.

Virtual program testing must not create real industrial output.

Installing a program into a physical machine requires the actual compatible device and its legitimate operating resources.

## Program persistence

Store custom programs and their supported configuration through the existing save architecture.

When a player saves and reloads a world, the program source, compiled representation where appropriate, installed device configuration and relevant execution state must remain consistent.

Define which runtime state survives a saved-world restoration and which volatile state is lost during simulated power failure.

Do not confuse saving the game with removing electrical power from the device.

## Program security

All in-game programming must operate inside the game's bounded simulation environment.

Programs must not access arbitrary host files, operating-system processes, credentials, external network connections or unrestricted native code.

Prevent runaway instruction execution, unbounded memory allocation and excessive event scheduling.

A deliberately incorrect player program should produce a controlled in-game fault or validation error rather than crash the game.

---

# CHAPTER 16 — VISUAL PROGRAMMING AND EDITOR COMPLETION

The previous audit identified several approved editor capabilities that remain incomplete.

Complete them as part of this refinement.

## Visual Ladder Logic editor

The PLC system reportedly supports textual ladder programs and live ladder visualization, but not direct graphical ladder construction.

Provide an actual visual editor that allows players to place supported contacts, coils, timers, counters and branches through mouse interaction.

The graphical representation and the textual program must share a compatible authoritative program model.

A player should be able to create a valid rung graphically, inspect its textual equivalent where supported and execute it through the existing PLC runtime.

Do not create an editor that only draws electrical symbols without modifying the actual program.

Provide validation for incomplete rungs, unsupported connections, ambiguous output ownership and invalid instructions.

## Function Block programming

Provide a bounded function-block editor using supported logic, arithmetic, comparison, timer and stateful control blocks.

A player should be able to connect a sensor value into a comparator, connect the comparator into a control block and connect the resulting output into a compatible industrial interface.

The program must execute through a validated runtime representation.

Where function blocks correspond to existing blueprint modules, reuse the actual supported module definitions.

## Structured Text subset

Implement or complete a small documented industrial Structured Text-style language where required by the approved v0.8.0 directive.

Support practical conditions, assignments, supported arithmetic, Boolean expressions and bounded repetition.

Do not attempt to implement every feature of a professional industrial programming standard.

Document the supported subset accurately.

Use the same validated I/O binding and execution budget policies as other programmable runtimes.

## Robot teach mode

Allow players to define supported robot waypoints through an interactive teaching workflow.

The player can select or move the target position within the robot's supported workspace, validate the pose and save it as a named waypoint.

The generated waypoint must be used by the actual robot motion runtime.

Reject unreachable positions, invalid orientations and unsupported poses.

Provide the player with a clear preview before executing the motion.

## Visual SCADA editor

Allow players to construct supported monitoring displays using graphical placement of status indicators, measurement fields, trend displays, alarm panels and compatible control widgets.

Each widget must bind to a real industrial tag or supported networked variable.

A decorative text box does not become an industrial measurement without a valid binding.

Preserve the existing textual configuration mode for advanced users.

## Parametric CAD preview

Complete the missing geometry preview.

When a player changes a supported shaft diameter, gear parameter, bracket dimension or mounting position, update the preview using the actual parametric design data.

The preview should communicate component dimensions and orientation.

Do not present an unrelated static image.

## CNC toolpath visualization

Display supported manufacturing paths using the actual verified CAM or machining job representation.

Show the relationship between available stock, target geometry and manufacturing progress.

Allow the player to inspect relevant manufacturing stages before beginning production.

Do not claim professional machining accuracy beyond the capabilities of the game's simplified model.

---

# CHAPTER 17 — TERRAIN MODIFICATION AND INDUSTRIAL LAND EXPANSION

## Give players the ability to prepare large factory sites

The Founder wants players to build factories near mountains, foothills, rivers and uneven terrain without being permanently restricted by the original landscape.

Entelechy must support meaningful industrial land preparation.

The player should be able to clear vegetation, remove surface obstacles, excavate supported terrain, flatten selected areas and prepare foundations.

Do not implement terrain destruction as a purely visual decal that leaves the original collision geometry intact.

When the terrain is modified, the visual surface, physical collision, navigation and construction queries must remain consistent.

## Terrain architecture

Inspect the existing world generation, chunk streaming and terrain mesh systems.

Determine whether the current implementation supports editable heightfields or another suitable terrain representation.

Prefer a sparse persistent terrain-modification layer over rewriting the entire procedural world.

An untouched terrain chunk should continue using its deterministic procedural generation.

A modified terrain chunk stores the necessary height or surface changes relative to its original generation.

When the chunk reloads, apply those changes consistently.

Avoid allocating a complete high-resolution editable terrain volume across the infinite world.

For the initial factory-land-preparation feature, a bounded heightfield excavation system is acceptable. Full underground tunnels, arbitrary caves and overhanging terrain are not required unless already supported.

## Basic manual terrain tools

During the early technological stages, preserve or improve appropriate terrain preparation tools such as the shovel, hoe, pickaxe and leveling tool.

Manual tools should allow small-scale terrain preparation suitable for primitive workshops.

They should not be the only practical way to prepare land for large factories.

Industrial terrain modification becomes available during the Steam Age.

## Industrial terrain-clearing consumable

Introduce an abstract industrial demolition or excavation consumable, presented in-game as Dynamite or Industrial Blasting Charge.

Unlock this item during the Steam Age.

The item is intended exclusively as a game-world terrain preparation mechanic.

Use fictionalized crafting requirements derived from appropriate unlocked game resources. Do not reproduce real explosive composition, chemical ratios, manufacturing procedures or real-world deployment instructions.

The game should represent the consumable through an abstract terrain-clearing transaction.

The player selects an eligible terrain area, previews the intended excavation and confirms the operation.

The simulation applies a bounded terrain modification and consumes the required game item.

Provide appropriate visual and audio feedback using original or properly licensed assets.

Do not introduce unnecessary combat, weapon systems or destructive gameplay outside the intended industrial terrain-preparation scope.

## Targeted terrain leveling

Provide a terrain preparation interface with supported controls for area selection and target elevation.

The player may select a foundation reference elevation or another valid target ground height.

Terrain above the target elevation may be removed through supported excavation operations.

Terrain already at the requested level should remain unchanged.

The Founder specifically wants repeated terrain clearing to stop once a factory site is flat.

Therefore, the leveling operation must clamp excavation to the selected target elevation.

If the entire selected area has already reached its valid target height, the operation should refuse further excavation and explain that no additional terrain removal is required.

Do not allow repeated activation to create an unintended infinitely deep hole beneath a completed factory site.

Changing the target elevation should require a deliberate separate player action and must respect existing terrain, world and construction restrictions.

## Proposed land preparation progression

The Primitive Age provides manual clearing and limited leveling.

The Steambridge Age introduces basic industrial terrain-clearing consumables and small selected excavation areas.

The Industrial Revolution introduces mechanical excavation machinery, improved leveling tools and larger supported land preparation operations.

The Electrical Revolution introduces powered excavation and material-handling improvements.

The Electronic and Digital Age introduces improved surveying and measurement.

The Automation Age introduces supported programmable grading, excavation scheduling and industrial construction machinery.

The Advanced Industrial Age introduces precision terrain preparation and high-capacity earthmoving equipment.

Avoid making every land preparation machine a cosmetic replacement. Each technological improvement should meaningfully reduce manual work, improve construction precision or increase supported preparation capacity.

## Terrain protection

Before applying terrain changes, inspect existing structures, utilities and supported infrastructure within the affected area.

Do not silently erase player-built foundations, machines, conveyors, cables, pipes or railways.

If a selected operation would invalidate existing construction, either reject the operation or provide a clearly documented authorized demolition workflow.

Protect historical save data and player structures.

Terrain modification must never cause the player to fall through an outdated collision mesh.

Update affected collision data, construction surfaces, navigation data and terrain rendering consistently.

## Excavated material accounting

Where the game supports recoverable earthmoving material, use a bounded and documented excavation yield.

Excavating ordinary terrain may produce appropriate stone, soil or fill material according to the existing resource system.

Excavation must not become an unlimited mineral duplication exploit.

Terrain modification must preserve authoritative geological resource accounting.

Removing a visual layer above a mineral deposit does not automatically duplicate the deposit's entire stored mineral reserve.

If excavation exposes a previously inaccessible layer, update its accessibility through the geological system.

If terrain removal legitimately affects a mineral resource, define the relationship between the terrain transaction and deposit reserve explicitly.

## Terrain and water interaction

Terrain changes near rivers and lakes must not create free water, invalid hydraulic head or disconnected visual water surfaces.

Preserve existing hydrological constraints.

If the current game does not support dynamic water redistribution across edited terrain, define protected water boundaries and reject unsupported modifications rather than creating broken fluid behavior.

Document the supported terrain modification scope honestly.

## Terrain acceptance scenario

Select an uneven site near a mountain or foothill.

Prepare the area using the available Steam Age terrain-clearing system.

Remove eligible elevated terrain until the selected construction level is reached.

Confirm that further identical leveling operations do not remove additional terrain.

Construct a concrete foundation across the prepared area.

Place manufacturing machines and transport infrastructure.

Save the world, travel far enough for the terrain chunks to unload, return to the site and verify that the terrain, collision and factory remain correct.

Repeat the test through an actual exported executable save/load cycle.

---

# CHAPTER 18 — CONCRETE INDUSTRY AND AUTOMATED FOUNDATION CONSTRUCTION

The Founder wants concrete construction to become a complete industrial production and delivery process.

The current game already contains cement, concrete, foundation and curing mechanics. Preserve their legitimate functionality while making large-scale construction substantially more convenient.

Players should be able to extract raw materials, manufacture cement, mix concrete, transport wet concrete and pour it into prepared construction areas.

## Distinguish cement manufacturing from concrete mixing

Create a clear separation between the machinery that manufactures cement and the machinery that mixes wet concrete.

A cement manufacturing facility processes supported mineral inputs into dry cement.

A concrete mixer consumes dry cement, sand, aggregate and water according to the established game recipe.

The output is wet concrete, not additional dry cement.

Do not use these terms interchangeably in recipes, machine descriptions or player tutorials.

## Cement processing machine

Reuse the existing crusher, grinding machinery, kiln and cement production equipment where appropriate.

Develop a cohesive production route in which extracted limestone enters the relevant preparation machinery and the resulting material is transformed into cement through legitimate industrial processing.

The cement production machine should have recognizable item input ports, energy requirements and output ports.

Dry cement must be transportable to storage or directly into a compatible concrete manufacturing system.

## Manual concrete mixing

Preserve a simple early method of manufacturing small quantities of concrete.

The player may manually combine the required materials through an appropriate existing workstation or manual mixing interaction.

This method provides the bootstrap needed to construct the first industrial concrete mixer.

Do not create a circular dependency in which the first concrete mixer requires a large concrete foundation that cannot be constructed without owning a concrete mixer.

## Mechanical drum mixer

Introduce or improve a rotating concrete mixer available during the industrial progression.

The machine should visually resemble a concrete mixing drum with an appropriate frame, material input area, actual rotating drum and output connection.

The drum's motion must correspond to the machine's real processing state.

Manufacture it using suitable metal components, a drum, bearings, gears, shafts and structural supports.

Use the appropriate mechanical power source available at its technological stage.

The mixer receives actual dry ingredients and water.

It begins a mixing cycle only when the required resources and power are available.

When the process completes, the output becomes a bounded quantity of wet concrete.

## Steam-powered concrete mixer

Provide a higher-capacity concrete mixer using a supported steam drive or steam-powered mechanical transmission.

This machine should allow a Steam Age or Industrial Revolution factory to manufacture concrete automatically.

Connect dry material inputs to appropriate conveyors, feeders or storage containers.

Connect water through the established fluid network.

Provide a compatible wet-concrete output interface.

The mixer must stop when its concrete output capacity is full.

## Electric industrial concrete mixer

After electricity becomes available, provide an improved mixing machine with an appropriate motor and electrical requirements.

It should offer useful production or control improvements.

A player may connect multiple ingredient supply lines and automate large foundation projects.

Preserve actual material and water accounting.

## Wet concrete transportation

Determine the appropriate supported representation of wet concrete in the current game architecture.

It may be represented as a dedicated bounded material state, a specialized fluid-like construction material or another validated construction resource.

Do not represent wet concrete as ordinary water.

If a concrete transportation system uses hoses or pumping equipment, require compatible material-handling machinery and appropriate construction interfaces.

Ordinary water pipes must not automatically become concrete delivery pipelines.

Where appropriate, introduce a concrete transport container, wet-concrete hopper, transfer chute and concrete pump.

Do not allow wet concrete to appear at a construction site simply because a mixer exists somewhere in the world.

## Mobile concrete mixer

Implement a mobile mixing or transport system suitable for industrial construction.

The initial version may use a supported wheeled or rail-based industrial platform depending on the existing transportation architecture.

Do not force the implementation of a full modern road-vehicle simulation if a supported industrial transport platform can satisfy the gameplay objective.

The mobile unit must physically transport a finite quantity of wet concrete.

It receives material at a compatible loading station or manufactures concrete through its explicitly supported onboard mixing mechanism.

The player moves the unit toward the construction site using the supported transportation controls.

The machine cannot deliver material beyond its supported reach.

Display its current concrete quantity and available discharge capability.

The drum should rotate when the supported mixing or agitation mechanism operates.

Do not animate a permanently stationary or unpowered mixer as if manufacturing were occurring.

## Concrete delivery chute and placement interface

Provide a supported discharge mechanism that allows wet concrete to enter a valid prepared formwork or foundation construction area.

The player selects the intended pouring destination.

The game verifies that the destination is eligible, that the delivery equipment is positioned within its supported operating range and that sufficient wet concrete is available.

Pouring transfers concrete from the actual source into the selected construction state.

A partially filled foundation must retain its actual filled quantity.

If the delivery unit becomes empty, the player can obtain additional concrete and continue filling the same construction area.

Do not require the player to restart the entire construction process because one delivery was insufficient.

## Industrial concrete pump

Introduce a dedicated concrete pumping system where appropriate.

The pump receives compatible wet concrete from a mixer, hopper or transport container.

It delivers the material through a supported concrete delivery connection.

The system consumes appropriate power and respects throughput, capacity and destination requirements.

Do not allow it to create concrete from water or ordinary terrain material.

## Area-based foundation construction

Improve foundation planning so that players can select a rectangular or otherwise supported construction area rather than placing every foundation individually.

The preview should show dimensions, target elevation, required formwork, reinforcement where applicable, total concrete requirement and estimated construction duration.

Allow players to inspect the resource requirements before confirming the project.

Create a persistent construction job that tracks site preparation, required materials, formwork, reinforcement, wet concrete delivery, filling progress and curing.

Use the existing curing rules.

The previous approved design capped large foundation curing durations at approximately three minutes. Verify the actual implemented rules and preserve approved behavior unless a justified balancing change is authorized.

Do not add realistic multi-day waiting periods to ordinary gameplay construction.

## Automated concrete construction

Allow advanced industrial machinery to supply wet concrete automatically to eligible construction jobs.

A player should be able to prepare a factory site, configure a concrete production line, transport material to the construction area and observe the foundation gradually being filled.

Later programmable construction controllers may coordinate material supply, mixing and delivery.

Earlier steam-era construction must remain possible through simple manual configuration and mechanical automation.

## Concrete manufacturing acceptance scenario

Construct a mining operation that extracts the necessary mineral inputs.

Transport those materials to cement manufacturing.

Produce dry cement.

Supply dry cement, sand, aggregate and actual water to a concrete mixer.

Manufacture wet concrete.

Load a supported transport or delivery unit.

Move the material to a prepared construction site.

Pour the material into an eligible foundation area.

Complete filling and curing.

Place an industrial machine on the finished foundation.

Save and reload at each important intermediate stage.

Verify that all materials remain conserved and that no foundation can be completed without consuming its actual requirements.

---

# CHAPTER 19 — FACTORY CONSTRUCTION QUALITY OF LIFE

The primary factory experience must become substantially more convenient.

Players should spend their time designing production lines rather than struggling with repetitive interface operations.

Provide useful construction previews for machines, conveyors, pipes, cables and structural components.

Clearly indicate valid placement, invalid placement, missing materials, incompatible foundations and blocked machine ports.

Allow supported rotation and alignment before confirming construction.

Improve automatic connection behavior where it does not remove meaningful engineering decisions.

A player constructing a line of identical furnaces should be able to place and connect those furnaces efficiently.

Introduce or improve configuration copying so that the player can copy an appropriate machine recipe or supported operating setting to another compatible machine.

Copying configuration must not copy inventory, production progress, stored fluids, energy or physical components.

Improve blueprint placement and reconstruction.

Blueprints should allow players to repeat successful factory modules using legitimate construction resources.

A blueprint preview should identify missing materials, unsupported terrain, obstructed placement and incompatible connections.

Players must be able to expand existing factories without dismantling entire production systems.

## Factory construction presets

Provide useful original industrial layout references for players.

Examples include a compact steam mining cell, iron smelting row, copper wire facility, concrete manufacturing facility, electrical mining field, PCB production cell, automated robot assembly line and centralized industrial storage.

Reuse the existing 250 blueprint families where suitable.

Do not increase the blueprint count by creating insignificant cosmetic variants.

Update existing factory blueprints to remain compatible with the improved mining, conveyor and construction systems.

---

# CHAPTER 20 — INDUSTRIAL DIAGNOSTICS AND PLAYER FEEDBACK

A player must be able to understand why a factory is not operating.

Introduce consistent world-space machine status indicators and inspection information.

If a drill is blocked because its output conveyor is full, the game should say OUTPUT BLOCKED and identify the affected connection.

If a steam engine lacks steam, show the actual steam-related condition rather than merely saying STOPPED.

If a motor receives incompatible voltage or insufficient electrical power, display the relevant supported electrical diagnostic.

If a controller has no valid sensor connection, identify the missing sensor or binding.

If a robotic arm cannot reach a pickup point, explain that the target is outside its supported workspace.

If a CNC machine cannot manufacture a component because the available stock is too small, identify the failed manufacturing requirement.

The player should not need to inspect source code to understand ordinary gameplay failures.

## Factory overlays

Improve or introduce appropriate overlays for:

- Item transportation direction.
- Mechanical power connectivity.
- Steam and fluid networks.
- Electrical distribution.
- Mining deposits.
- Machine operating status.
- Industrial signal connections.
- Factory bottlenecks.
- Construction preparation.

Each overlay must read actual simulation data.

Avoid rendering every overlay simultaneously by default.

Keep the normal game visually clean and allow the player to select the information relevant to the current engineering task.

## Production statistics

Provide useful measured production statistics per machine, production line or supported factory network.

Show input consumption, output production, utilization and supported operating costs.

Use item-per-minute values that the player can compare directly between drills, conveyors and processing machines.

Distinguish instantaneous estimates from measured historical averages.

---

# CHAPTER 21 — COMPLETE GAME MODE AND RELEASE EXPERIENCE

The previous Genesis audit identified Industrial Challenge, Engineering Laboratory and Sandbox Custom as approved but unimplemented game modes.

Complete the appropriate missing functionality while preserving Survival and Creative.

Use shared simulation systems rather than developing entirely separate versions of the game.

## Survival

Survival remains the primary progression experience.

Players obtain resources, manufacture components, research technologies and construct factories through legitimate gameplay.

No developer resources or laboratory-generated items may enter a survival world through unsupported transfers.

## Creative

Creative provides configurable access to construction resources and unlocked technologies for unrestricted design experimentation.

The underlying machine, electrical, fluid and programming behavior should remain meaningful.

## Engineering Laboratory

Provide a controlled environment for testing circuits, logic gates, custom PCB designs, computers, PLC programs, robotic motion and mechanical assemblies.

Allow useful test fixtures and configurable simulated inputs.

Clearly distinguish laboratory experimentation from ordinary survival manufacturing.

## Industrial Challenge

Provide a small collection of original industrial engineering challenges based on existing game systems.

Example objectives include achieving a target iron production rate, maintaining a water supply, producing a specified number of PCBs, optimizing a manufacturing line or coordinating a robotic workcell.

Evaluate actual production results.

Do not use scripted automatic completion that ignores the factory constructed by the player.

## Sandbox Custom

Allow supported world and gameplay settings, including resource abundance, starting technology, simulation difficulty and other compatible configuration options.

Do not expose unsupported settings that have no actual effect.

Preserve the existing world-generation and save compatibility rules.

---

# CHAPTER 22 — EXHAUSTIVE BUG IDENTIFICATION AND REPAIR PROCESS

The Founder wants a game that feels clean, stable and free of known functional defects.

Do not interpret this requirement as permission to claim that software can be proven absolutely bug-free.

The release objective is to eliminate every discovered critical, gameplay-blocking and functional defect within the approved scope, investigate remaining anomalies and disclose unresolved limitations.

## Begin with a reproducible baseline

Before modifying a subsystem, establish its current behavior.

Record the source revision, relevant configuration, test command, world fixture and actual result.

If a problem is discovered during normal gameplay, create a minimal reproduction using the relevant machine, resource, controller or terrain interaction.

A useful reproduction identifies the conditions required to make the defect occur.

For example, if a conveyor loses an item when its destination becomes full, create a small factory with a known input quantity, one conveyor and a destination that can be filled deliberately.

Record the total resource quantity before operating the system.

Observe the behavior during normal transfer, when the destination becomes full and when the destination is emptied again.

This establishes whether the problem is resource loss, incorrect machine state, a visual error or a misunderstanding of supported transport behavior.

## Investigate the actual root cause

Do not immediately add a condition that hides the visible symptom.

Trace the item ownership, manufacturing transaction, logistics scheduler and save representation relevant to the problem.

Determine where the expected state diverges from the actual state.

If a robot duplicates an item after save/load, investigate whether the item is simultaneously stored in the source inventory, robot payload and destination reservation.

The correct fix may require defining one authoritative owner for that item rather than adding a special-case deletion after loading.

If a controller remains active after losing power, investigate the controller runtime, output arbitration, physical actuator and power state.

Do not simply change the UI from RUNNING to STOPPED while leaving the actual actuator operating incorrectly.

## Create a regression test before or alongside the repair

For every confirmed functional defect, construct an appropriate automated regression test where practical.

The test should reproduce the incorrect behavior before the fix and demonstrate the expected behavior afterward.

A useful regression test must fail if the underlying bug returns.

Do not create a test that merely confirms the affected function exists.

## Repair the smallest appropriate authoritative subsystem

Implement the repair at the correct source of truth.

If a native simulation quantity is incorrect, repair the native computation or its legitimate integration rather than overriding the displayed value.

If a recipe transaction duplicates materials, repair its reservation and completion rules rather than removing duplicated output through a later cleanup script.

If a terrain modification leaves invalid collision geometry, repair the terrain update and collision lifecycle rather than adding invisible barriers around the affected location.

Preserve unrelated working systems.

Avoid large speculative rewrites when a targeted architecture-consistent repair is sufficient.

## Rebuild and retest

After implementing a repair, rebuild the affected native library or gameplay component using the established development pipeline.

Execute the specific regression test.

Then execute the relevant neighboring subsystem tests.

A repair to conveyor reservations should be followed by tests involving splitters, mergers, inserters, manufacturing buffers, warehouse transport and save/load where those systems share the same transaction mechanism.

A repair to electrical source behavior should be followed by tests involving generators, motors, batteries, protection components and relevant electromechanical coupling.

A repair to terrain modification should be followed by construction, collision, streaming, save/load and geological resource tests.

Finally, run the complete applicable regression suite before release certification.

Do not declare a defect resolved until the corrected behavior has actually been observed.

---

# CHAPTER 23 — AUDIT EVERY ITEM, MACHINE, RECIPE AND PROGRAM

Discover the complete current registry dynamically.

Do not rely on the historical count of 998 items or 1,641 recipes.

The final registry will change during this refinement.

Create an authoritative audit ledger for every obtainable and playable definition.

For each item, determine its legitimate acquisition path, manufacturing requirements, practical purpose, inventory behavior, relevant interactions and save compatibility.

For each machine, construct or instantiate it in an appropriate controlled QA environment using its actual definition.

Provide legitimate compatible inputs and energy.

Observe actual production or supported functional behavior.

Interrupt an important requirement, such as power or material supply, and verify that the machine responds correctly.

Restore the requirement and verify appropriate recovery.

If the machine produces items, block its output and verify that production does not silently delete or duplicate resources.

Save and reload representative operational states.

Every tool must perform its intended actual interaction.

A terrain tool must modify eligible terrain.

A wire tool must create a valid supported connection.

A measuring instrument must read actual simulation state.

A programming terminal must install or edit actual executable device programs.

A concrete delivery tool must transfer real construction material.

Do not classify an item as functional solely because its icon, description, recipe and scene file exist.

## Recipe graph verification

Verify that every mandatory recipe has valid registered inputs, valid registered outputs, a compatible manufacturing location and reachable technological prerequisites.

Identify unreachable recipes and circular progression.

Detect orphaned materials with no legitimate practical use.

Inspect redundant recipes and ensure their alternative manufacturing paths provide meaningful gameplay choices.

Verify that every new drill, concrete machine, terrain preparation component and programming device can be obtained legitimately.

## Programmable item template audit

For every discovered programmable item, verify that at least three compatible starter templates are available.

Compile or validate each template using the actual runtime.

Install it into the intended device.

Provide its required input conditions.

Observe actual supported behavior.

Test an invalid or unavailable input condition.

Test power interruption where applicable.

Test program persistence.

Do not count a template as functional merely because it appears in a menu.

If ten different robotic arm models expose a programmable runtime, each of those ten models must provide three individually validated compatible starter programs, even if they share reusable template definitions.

---

# CHAPTER 24 — BLUEPRINT LIBRARY REGRESSION

Preserve the existing official blueprint library from BP-001 through BP-250.

The previous audit reported that all 250 passed their individual tests. Maintain that baseline while improving the actual gameplay systems.

Revalidate affected blueprints after introducing new mining infrastructure, conveyor behavior, programmable templates, terrain modification and concrete construction.

A blueprint that references an older drill should either remain compatible with the preserved legacy definition or migrate through an explicit approved mapping.

Do not silently replace a player's existing design revision.

## Structural and functional validation

Run structural validation for every official blueprint.

Verify dependency references, component identities, supported connection topology, manufacturing requirements and relevant program definitions.

Run its actual functional test suite.

Where a blueprint represents a physical manufacturing facility, verify its material input, operating requirements and output.

Expand world-based testing beyond isolated blueprint evaluators.

Construct representative physical factories from every technological stage. Include all major subsystem combinations and the final Genesis campus.

Record separately which blueprints passed their isolated tests and which were physically constructed and operated in a world.

## Custom design verification

Create independent circuit and factory designs that do not exist in the official blueprint library.

Build a custom NAND-based circuit, convert a supported design into a PCB, manufacture it and install it into a controller.

Create a custom robot program from the provided starter templates and modify its transfer behavior.

Create a custom production line using the improved mining and transportation systems.

Create a custom foundation construction project using the terrain and concrete systems.

These tests verify that the game supports general-purpose player creativity rather than only developer-defined examples.

---

# CHAPTER 25 — WATER, ENERGY AND ITEM CONSERVATION

Water remains a critical Founder priority.

Repeat the full water-system regression from the previous eras.

Verify actual lakes, rivers, water intakes, buckets, funnels, siphons, pumps, pipes, valves, tanks, boilers, condensers and supported cooling systems.

Construct a complete operating chain from a legitimate water source through a pump and pipe network into a boiler.

Supply the boiler with actual fuel and water.

Generate steam.

Convert steam energy into mechanical work.

Use the resulting mechanical work to operate an appropriate machine or generator.

If a generator supplies an electric motor or pump, account for the actual electrical and mechanical conversion limits.

When fuel is removed, the system must eventually stop producing useful new energy. Stored thermal, electrical, mechanical or fluid energy may continue supporting operation temporarily according to its legitimate modeled state.

Do not falsely classify remaining flywheel momentum or residual steam pressure as free energy.

Measure the relevant input and output quantities over the test duration.

Account for supported storage changes, external resource boundaries and losses.

If the system appears to produce more energy than it receives, investigate the authoritative accounting.

## Mining conservation

A mining drill must reduce the corresponding deposit reserve by the quantity of successfully extracted mineral, subject to any explicitly documented conversion rule.

When an extracted resource moves from a drill buffer to a conveyor, its ownership transfers rather than duplicating.

When it enters a processing machine, it becomes part of an actual manufacturing transaction.

The resulting output must follow the registered recipe.

Test conservation across multiple drills, shared deposits, full conveyors, storage containers, manufacturing processes and save/load.

## Concrete conservation

Measure the dry ingredient inputs, water input, wet concrete output, transport inventory, foundation filling and completed construction state.

No construction job may finish because its visual progress reached one hundred percent while its material requirements remain unsatisfied.

## Terrain conservation

Ensure that terrain excavation does not repeatedly generate material from unchanged ground.

A repeated leveling operation on terrain already at the selected target elevation must produce no additional excavation output.

Ensure the terrain modification system cannot duplicate geological reserves.

## Programmable control conservation

A controller may request actions, enable equipment, select supported operating modes and observe measurements.

It must never directly grant materials, increase stored energy, alter geological reserves without a legitimate mining transaction or bypass actual manufacturing requirements.

---

# CHAPTER 26 — SAVE SYSTEM AND HISTORICAL WORLD COMPATIBILITY

The refinement introduces significant changes to mineral deposits, terrain state, mining machines, industrial programs and concrete delivery.

Design all new persistence requirements before implementing uncontrolled runtime state.

Use versioned save migration.

Preserve historical player worlds.

Test migration using copies of existing saves rather than the only surviving personal save.

An old world must not lose its structures, inventories, discovered resources, research, existing machines, custom PCBs, blueprint revisions or installed programs simply because the resource generation system has changed.

## New persistent state

Persist mineral deposit identifiers, remaining reserves, accessible geological layers and relevant depletion state.

Persist terrain modifications and selected construction elevations where required.

Persist mining drill configuration, extraction progress and output inventory.

Persist wet concrete manufacturing and transportation state.

Persist construction jobs, filled concrete quantity and curing progress.

Persist programmable device templates selected by players, custom programs, I/O bindings and relevant supported runtime state.

Use shared immutable design records where appropriate.

Avoid serializing the full source definition of an identical blueprint separately for every manufactured PCB or installed machine.

## Save interruption handling

Test saving while a drill is extracting material, a conveyor is transporting ore, a robot is carrying an item, a PCB manufacturing order is active, concrete is being transported and a foundation is partially filled.

After reloading, verify that every relevant transaction resumes or returns to an explicitly documented valid state.

No resource should be lost or duplicated because a job was partially complete.

Use atomic or recoverable save-writing behavior where appropriate.

If a save is corrupted or incompatible, report the problem and preserve recoverable backups rather than silently replacing it with an empty world.

---

# CHAPTER 27 — VISUAL QUALITY AND FACTORY PRESENTATION

Improve the appearance of Entelechy without sacrificing its established industrial identity.

The Founder prefers believable industrial machinery, natural terrain and a clean professional interface rather than generic futuristic designs.

## Mining assets

Create appropriate original drill models or improve existing models using the approved Forma asset pipeline.

Each drill tier should visually communicate its technological development.

Early drills may contain exposed gears, basic frames, mechanical shafts and simple drill heads.

Steam drills should show their supported steam-driven components and piping.

Electrical drills should contain appropriate motor housings, cables and industrial structures.

Advanced drilling rigs should contain meaningful reinforced frames, multiple extraction components, hydraulic assemblies and electronic monitoring hardware.

Do not produce fifteen nearly identical meshes with different colors.

Animate only the supported moving parts.

A drill head should respond to the actual extraction state.

## Concrete machinery assets

Create recognizable industrial cement processing equipment, mixing drums, material hoppers, concrete transport units and delivery machinery.

The rotating mixer drum must visually communicate real processing or supported agitation.

Show valid input and output connection areas.

Do not attach decorative pipes or conveyors that imply unsupported functionality.

## Ore presentation

Remove the oversized detached-boulder appearance from primary industrial deposits.

Use appropriate terrain materials, embedded rock detail and mineral-bearing surface patterns.

Keep resources recognizable from normal gameplay distances.

Do not make ore so visually subtle that players cannot discover essential resources.

## Factory visual feedback

Machines should visibly communicate when they are running, idle, blocked or unpowered.

Use supported moving shafts, belts, pistons, indicator lamps, material animation and appropriate sound.

A production line should feel alive because its actual machinery is operating.

Avoid fake decorative animations that continue regardless of simulation state.

---

# CHAPTER 28 — PERFORMANCE AND LARGE FACTORY SCALABILITY

The main PC audit reported that the Genesis campus containing approximately 328 machines could operate at about 125 FPS on the RTX 5060 configuration used during that audit. Larger electrical scenes containing approximately 1,000 machines were increasingly CPU-limited.

Treat these measurements as historical reference points.

Establish comparable benchmarks before and after this refinement.

## Mining performance

A large geological reserve must remain a compact quantity rather than millions of individual entities.

Use efficient spatial indexing to identify deposits beneath drills.

Avoid repeatedly searching the entire world resource collection during each extraction update.

Cache valid deposit references where appropriate and invalidate them when relevant terrain or resource conditions change.

## Conveyor performance

Do not allocate a full rigid-body simulation object for every item transported across a large factory unless the existing architecture explicitly requires it and demonstrates acceptable performance.

Use efficient transport state representations.

Render visible item movement from authoritative transport data.

Keep offscreen logistics operational without rendering every item.

## Terrain performance

Terrain excavation should update only affected chunks and necessary neighboring boundaries.

Do not regenerate the entire world when a player levels one construction site.

Use bounded background processing where supported, while maintaining safe synchronization between generated terrain, rendering and collision state.

A player must not be able to enter invalid terrain while a modification is incomplete.

## Programming performance

Use bounded instruction execution.

Avoid processing thousands of inactive controller programs unnecessarily.

Support appropriate scan intervals, event-driven updates and sleeping states.

A robot waiting for an item should not continuously perform expensive path calculations every rendered frame.

A PLC monitoring a slowly changing storage quantity does not require unnecessary high-frequency updates.

## Factory benchmarks

Benchmark representative scenes containing 100, 500 and 1,000 active industrial machines or components.

Include a large mining field, an active conveyor network, a steam factory, an electrical factory, a programmable robot workcell and an integrated Genesis facility.

Measure CPU time, GPU time, frame-time distribution, memory, relevant simulation throughput and significant stalls.

Record hardware, rendering backend, resolution, graphics settings and active workload.

Compare equivalent scenes.

Do not claim optimization simply because the new benchmark contains fewer active machines.

## Laptop and server settings

Preserve configurable graphics quality and appropriate FPS limits.

A player should not be forced to run the GPU at maximum utilization when 60 FPS is sufficient.

Provide understandable presets for available hardware.

Do not modify operating-system cooling, fan curves, processor clocks or graphics driver settings without authorization.

---

# CHAPTER 29 — COMPLETE SURVIVAL FACTORY PLAYTEST

The final verification must prove that Entelechy operates as a coherent factory automation game.

Create a new survival world and begin with ordinary starting resources.

Do not inject advanced materials or use creative mode to bypass the production progression.

## Primitive workshop

Collect the initial resources, construct basic tools and build a small mechanical workshop.

Manufacture the components necessary to enter Steambridge technology.

The player should understand how manual work gradually becomes mechanical production.

## First automated mining factory

Discover an accessible iron deposit and an accessible copper deposit.

Construct the required steam infrastructure.

Manufacture the first supported mining drill.

Install the drill on the deposit and connect its actual mechanical or steam power requirements.

Connect a conveyor and storage destination.

Observe automatic ore extraction.

Construct an appropriate processing and smelting facility.

Transport ore directly from mining to manufacturing.

Produce usable metal without manually collecting every resource unit.

This is a mandatory milestone. If the player cannot establish an understandable automatic resource production line during the Steam Age, the refinement has not achieved its primary objective.

## Industrial expansion

Increase the number of mining drills.

Discover a production bottleneck.

Expand the constrained processing or transportation stage.

Manufacture construction materials.

Prepare uneven terrain.

Manufacture and deliver concrete.

Build a larger industrial foundation.

Construct a production facility that automatically manufactures components required for further expansion.

## Electrical factory

Introduce electrical generation and distribution.

Manufacture compatible electric mining drills.

Connect them to actual electrical infrastructure.

Upgrade mining and transport capacity.

Preserve useful earlier steam-powered machinery.

The player should experience the advantage of electrical distribution without being forced to replace every previously constructed machine.

## Electronic manufacturing

Automate copper wire, electronic materials and semiconductor components.

Construct a functional NAND-based circuit.

Combine supported logic components into a useful module.

Convert a compatible design into a custom PCB.

Manufacture physical copies of the board.

Install the board into a practical industrial control system.

## Programmable automation

Manufacture a compatible microcontroller or PLC.

Load a starter program.

Modify its configuration.

Operate a real industrial machine.

Construct a programmable robotic arm.

Run the Right-to-Front template.

Run the Left-to-Front template.

Run the alternating distribution template.

Create a player-modified robot program and verify the new physical behavior.

Connect the robotic workcell to actual material supply and manufacturing infrastructure.

## Distributed industry

Establish a supported industrial network.

Connect monitoring devices to real production data.

Construct an automated storage facility.

Use legitimate transport systems to move materials between manufacturing areas.

Verify that material requests result in actual physical transportation rather than teleportation.

## Advanced industrial production

Manufacture advanced drill components.

Construct compatible hydraulic and precision mining machinery.

Prepare a large industrial construction area.

Manufacture mechanical components through CAD and CNC where supported.

Assemble a custom industrial machine using actual manufactured components.

Connect that machine to the factory and verify its supported purpose.

## Final Genesis factory

Construct or expand an integrated factory that produces raw materials, refined metals, industrial components, electronics, control boards, machines and additional factory infrastructure.

The factory should contain both early and advanced technological systems where appropriate.

Demonstrate that the player can solve a production shortage by expanding mining, improving logistics, adding processing capacity or optimizing controller behavior.

The final experience should resemble a living industrial facility rather than a disconnected collection of engineering demonstrations.

Save the operating world.

Exit the actual exported executable.

Relaunch the executable.

Reload the world.

Verify continued mining, manufacturing, transport, programmable control, terrain state and construction state.

---

# CHAPTER 30 — REQUIRED DEVELOPMENT EVIDENCE

Maintain concise but complete evidence throughout implementation.

Use the existing documentation structure.

Create or update the following reports where appropriate:

```text
docs/refinement/
    GENESIS_REFINEMENT_PLAN.md
    BASELINE_AUDIT.md
    DEFECT_LEDGER.md
    FACTORY_GAMEPLAY_ARCHITECTURE.md
    MINERAL_DEPOSIT_SYSTEM.md
    MINING_DRILL_CATALOG.md
    MINING_DRILL_BALANCE.md
    MINING_DRILL_RECIPES.md
    PRODUCTION_CHAIN_MAP.md
    PROGRAMMABLE_DEVICE_CATALOG.md
    PROGRAM_TEMPLATE_CATALOG.md
    PROGRAM_TEMPLATE_AUDIT.csv
    TERRAIN_MODIFICATION_SYSTEM.md
    CONCRETE_MANUFACTURING_SYSTEM.md
    ITEM_FUNCTIONAL_AUDIT.csv
    RECIPE_DEPENDENCY_AUDIT.md
    BLUEPRINT_REGRESSION_REPORT.md
    WATER_AND_ENERGY_AUDIT.md
    SAVE_MIGRATION_REPORT.md
    SURVIVAL_PLAYTEST_REPORT.md
    PERFORMANCE_COMPARISON.md
    FINAL_RELEASE_REPORT.md
    CHECKPOINT.md
```

These documents must contain real implementation information.

Do not populate them with fabricated completion percentages or generic statements that every system works.

For every audit result, record the tested revision, relevant command or scenario, expected result, actual result and evidence.

Use explicit PASS, FAIL, BLOCKED, NOT TESTED, NOT IMPLEMENTED and NOT APPLICABLE classifications.

Distinguish confirmed defects from suspected issues.

Record whether a reported bug was repaired in source code, corrected in an obsolete test, resolved through an environment change or determined to be intended supported behavior.

## Programmable template certification

The final template catalog must report the actual number of programmable devices discovered, the number of devices providing at least three compatible templates, the number of unique template definitions, the number of device-template combinations tested and the number of passing combinations.

Do not confuse three shared templates with three tested templates for every device.

## Mining certification

The mining report must list all fifteen supported drill tiers, their actual recipes, required research, resource compatibility, nominal extraction rates, measured extraction rates, energy requirements, depth capabilities and output interfaces.

Record any balance changes made to the proposed values in this directive.

## Terrain certification

Record supported excavation limits, target elevation behavior, affected chunk handling, construction protection, collision updates, geological interactions and save/load behavior.

Provide actual visual evidence of a selected uneven site before and after preparation.

## Concrete certification

Record the complete production chain, material requirements, mixing behavior, delivery system, foundation filling, curing and construction persistence.

Provide evidence of an actual finished foundation constructed using the automated or supported industrial concrete system.

---

# CHAPTER 31 — PRODUCTION EXECUTION STRATEGY

Do not attempt to modify every subsystem simultaneously.

Begin by repairing the confirmed Genesis defects and establishing a trustworthy test baseline.

Once the existing game is stable enough for development, improve the primary mining and factory production experience.

Implement terrain-integrated resource deposits and the first functional Steam Age extraction line before constructing all fifteen mining tiers.

Prove that one complete mining-to-smelting production chain works through ordinary gameplay.

Then expand the drill progression, conveyor compatibility and manufacturing throughput.

After the material extraction foundation is established, improve the programmable device interfaces and starter template system.

Discover all programmable items and implement three valid compatible examples for each.

Complete the missing visual engineering editors using the existing authoritative circuit and program representations.

Develop terrain preparation and concrete construction as integrated industrial workflows.

Prove that a player can prepare an uneven factory site, manufacture cement, mix concrete, transport the concrete and construct a usable industrial foundation.

Integrate the improved systems with existing blueprints, research, inventory, save/load, factory planning and monitoring.

Complete missing approved game modes without duplicating authoritative simulation systems.

Run the exhaustive functional audit and repair confirmed defects.

Complete the missing survival progression and verify the integrated Genesis factory.

Perform the final performance comparison and actual executable validation.

Maintain checkpoints so that development can resume accurately after an interrupted AI session.

A checkpoint must identify the current source revision, last successful build, completed systems, unresolved defects and next required action.

Do not restart completed development merely because the AI session changed.

---

# CHAPTER 32 — FINAL RELEASE CERTIFICATION

The refinement is not complete when the code compiles.

It is not complete when all fifteen drills are registered.

It is not complete when a programming template appears in an interface.

It is not complete when a mountain visually disappears.

It is not complete when a concrete mixer animation rotates.

It is not complete when a factory blueprint can be placed.

Each feature must perform its actual intended gameplay function.

Before release certification, verify that the earlier Genesis audit defects have been resolved or accurately classified, that all mandatory current regression tests pass and that no known critical or gameplay-blocking defect remains.

Verify that players can automate material extraction and basic industrial production during the Steam Age.

Verify that primary industrial ore deposits are integrated into terrain and provide long-lasting extraction opportunities.

Verify all fifteen mining drill tiers and their legitimate manufacturing progression.

Verify that every genuinely programmable device provides at least three working starter programs.

Verify that players can modify templates and create original working programs.

Verify the improved visual engineering editors.

Verify persistent terrain preparation and target-elevation leveling.

Verify industrial cement production, concrete mixing, transportation, pouring and foundation construction.

Verify all 250 official blueprint families through their applicable tests and independently constructed representative factories.

Verify the complete legitimate survival progression.

Verify historical save migration using available real save copies.

Verify performance on available hardware.

Verify the actual exported Windows executable rather than relying exclusively on editor or headless tests.

## Final executable

Use the established Windows export pipeline.

Create a separate release directory under the approved version designation.

Proposed path:

`builds/windows/v1.0.1/Entelechy.exe`

Preserve the historical v1.0.0 Genesis executable.

Record the exact source commit, export configuration, native library versions, executable hash and relevant asset integrity.

Launch the exported executable.

Operate a representative industrial factory.

Save the world.

Close the process.

Relaunch the executable.

Reload the world.

Verify that actual mining, manufacturing, transportation, programmable devices and construction continue correctly.

## Final Founder report

Write the final report in Indonesian.

Explain what changed in ordinary gameplay, not only what files were modified.

Describe how the player now establishes the first automated Steam Age factory.

Report the actual fifteen mining drill tiers and their measured capabilities.

Explain how terrain-integrated ore deposits behave.

Report every programmable device family and the number of validated starter templates.

Explain the robotic arm examples and other industrial programming improvements.

Demonstrate the terrain preparation and concrete manufacturing workflows.

Report the repaired Genesis defects and any remaining limitations.

Include actual native test results, gameplay test results, blueprint test results, survival progression results, save/load results and performance comparisons.

Clearly state which verification was automated, which was interactive agent testing and which was performed by a human.

Do not fabricate human playtesting.

Use an honest release classification:

- RELEASE VERIFIED.
- RELEASE CANDIDATE.
- DEVELOPMENT BUILD.
- INCOMPLETE.
- BLOCKED.

The release may not be classified as fully verified while mandatory implementation or verification requirements remain unresolved.

Do not automatically publish or push the new release without Founder authorization.

---

# FINAL CREATIVE DIRECTION

Entelechy must become a game that players genuinely want to continue playing because every improvement creates another meaningful industrial opportunity.

A player discovers an iron deposit and constructs a drill.

The drill supplies ore to a conveyor.

The conveyor supplies a processing machine.

The processed material supplies a furnace.

The furnace produces metal.

The metal is manufactured into mechanical components.

Those components allow the player to construct stronger machines.

Stronger machines extract additional resources.

Additional resources allow the player to build a larger factory.

The larger factory produces electrical infrastructure.

Electrical infrastructure supports more capable manufacturing.

Electronic manufacturing enables custom circuits.

Custom circuits become physical PCBs.

PCBs become controllers.

Controllers operate robots and industrial equipment.

Robots improve manufacturing.

Advanced manufacturing produces custom mechanical components and new industrial machines.

Those machines expand the factory further.

The player prepares new land, levels uneven terrain, manufactures cement, mixes concrete and constructs new industrial facilities.

The entire cycle becomes increasingly automated, increasingly efficient and increasingly expandable.

This is the experience that must define Entelechy.

Take the production-chain clarity of Factorio.

Take the accessible industrial connectivity of Mindustry.

Take the physical factory-building experience of Satisfactory.

Combine those principles with Entelechy's original engineering systems, custom electronic design, programmable machinery and technological progression.

Do not sacrifice usability for unnecessary complexity.

Do not sacrifice engineering correctness for decorative functionality.

Do not force players to write code for machines that should operate through ordinary industrial connections.

For devices that genuinely benefit from programming, provide practical starter templates that teach the player how to control them.

Make every item meaningful.

Make every machine useful.

Make every production chain understandable.

Make every upgrade worthwhile.

Make every industrial system physically and logically coherent within the supported simulation.

Make automation available early and increasingly powerful throughout the technological progression.

Repair the existing game before claiming it is complete.

Test actual gameplay instead of trusting registration counts.

Build a factory automation game where the player can engineer the technology that builds the factory itself.

IZO LABS

ENTELECHY

GENESIS REFINEMENT

FROM ENGINEERING SANDBOX TO LIVING INDUSTRIAL FACTORY

YOU DON'T UNLOCK TECHNOLOGY. YOU ENGINEER IT.

END OF MASTER PRODUCTION DIRECTIVE.

---

## Added by the Founder in the same message

> . buat juga agar bagian ui halaman utama game nya jadi bagus , di main menu dan di bagian kyk option segala macem, tema ui nya industrialis Rusty dan sedikit techy, buat ui game nya jadi lebih bagus. cari referensi nya di internet untuk ui game ini. sekarang anda kerja di komputer server saya, ini sy kontrol dari hp agar bisa dikasur. gunakan ingatan anda ttg server ini semua.
