# Directive of the Founder, 2026-12-27, as received

Own words with it: "ini pake pc server, no gpu, tapi optimize juga di spek low gini biar bisa pake high res"

---

IZO LABS — ENTELECHY
PERFORMANCE ENGINEERING, RENDERING OPTIMIZATION AND STABILITY DIRECTIVE
Baseline: v1.0.1
Proposed milestone: v1.0.2 — Performance & Stability Update
Make Entelechy exceptionally smooth, responsive, scalable and efficient.
PRIMARY MISSION
Entelechy has reached a stage where the game contains a substantial industrial ecosystem, including mechanical machinery, steam systems, electrical networks, electronic circuits, programmable controllers, robotic arms, mining infrastructure, automated factories, hydraulic machinery, CNC manufacturing, custom blueprints and a procedurally generated open world.
The current priority is no longer to introduce additional technological eras or hundreds of new items.
The current priority is to make the existing game run exceptionally well.
The Founder uses a main Windows computer equipped with an NVIDIA GeForce RTX 5060. Entelechy must make appropriate use of this hardware while maintaining efficient CPU utilization, stable frame times, responsive controls, smooth world streaming and reliable industrial simulation.
A game with hundreds of machines should remain enjoyable to play. Looking toward a large factory must not cause severe frame drops. Walking through the world must not produce repeated stuttering. Opening an inventory, circuit editor, PLC interface or construction menu must feel responsive.
The objective is not merely to achieve a high FPS number while standing still inside an empty world.
The objective is to improve the actual experience of playing Entelechy while exploring, constructing, operating and expanding large industrial factories.
Preserve the game's engineering depth, visual identity, production functionality and technological progression.
Do not achieve performance improvements by silently removing simulation features, disabling important visual effects, stopping offscreen factories or lowering the quality of every asset.
Optimize the game intelligently.
CHAPTER 1 — FETCH AND ESTABLISH THE CURRENT v1.0.1 BASELINE
Locate the existing Entelechy repository on the Founder's main computer.
The historical workspace is:
`C:\Users\Riza Wahyu Nugraha\Documents\Works\Entelechy`
Discover the actual Git repository root and Godot project location before executing commands.
The latest information indicates that the local main branch has already been advanced from v0.2.0 to the current origin/main containing v1.0.1.
Do not assume this information is still current.
Inspect Git status, local branches, remote references, tags, current commit, untracked files, worktrees and existing stashes.
Fetch the latest authorized remote references.
Verify the actual version associated with `origin/main`.
If the remote has advanced beyond v1.0.1, identify the exact intended v1.0.1 commit or tag rather than accidentally optimizing an unrelated development version.
Preserve all existing local modifications.
The previous session reported that historical modifications were saved in a stash, including project.godot and development documentation.
Do not automatically apply, pop, delete or overwrite that stash.
The gdharness addon was reportedly added again to project.godot and remains uncommitted. Inspect this modification and preserve it.
Before advancing the local branch, determine whether a fast-forward update is safe. If local modifications would conflict, establish a separate review worktree or use another non-destructive procedure.
Create a dedicated optimization branch from the verified v1.0.1 baseline.
Proposed branch:
`dev/v1.0.2-performance`
Do not modify the historical v1.0.0 or v1.0.1 release artifacts.
Do not force-push, rewrite Git history or publish a new release without Founder authorization.
Rebuild the native simulation library and GDExtension using the actual current source code. Do not trust binaries left over from the previous v0.4.0 installation.
Verify that the game launches correctly before beginning optimization.
Record the exact baseline commit so that every performance comparison refers to a known source state.
CHAPTER 2 — MANDATORY SKILL, PLUGIN AND MCP UTILIZATION
The Founder has specifically installed additional Godot development skills, performance engineering skills, asset creation skills and MCP integrations for this task.
These tools must be actively evaluated and used where they provide meaningful benefits.
Do not merely list them in a final report.
Before modifying the project, discover the installed skills and plugins, read their actual instructions, verify their compatibility with the installed development environment and determine their appropriate role in the optimization workflow.
Do not invent skill names, tool capabilities or successful tool executions.
Ponytail
Continue using the installed Ponytail plugin as the primary coding-efficiency and token-efficiency assistant.
Use Ponytail to reduce unnecessary code verbosity, avoid overengineering, identify unnecessarily complicated implementations and keep optimization patches focused.
Use ponytail-audit where available to inspect duplicated logic, excessive abstractions, redundant code, unused functionality and unnecessarily expensive implementation patterns.
However, do not blindly shorten native simulation code if doing so reduces numerical correctness, safety or maintainability.
Performance-sensitive code should remain understandable and testable.
Godot Performance
Source:
`glitchless-gg/game-dev-skills`
Skill:
`godot-performance`
Read and apply its actual recommendations when examining Godot scene organization, node processing, rendering overhead, resource management, memory allocation and engine-specific performance issues.
Use the skill during initial profiling, investigation of expensive Godot operations and verification of proposed engine-level optimizations.
Game Performance
Source:
`glitchless-gg/game-dev-skills`
Skill:
`game-performance`
Use this skill to evaluate overall frame budgets, CPU and GPU bottlenecks, resource consumption, loading behavior and frame-time consistency.
Apply its relevant principles to large factories rather than only empty benchmark scenes.
Godot Performance Optimization
Source:
`thedivergentai/Game-Dev-Agentic-Skills`
Skill:
`godot-performance-optimization`
Use this skill as an additional optimization review layer.
Compare its recommendations with actual profiler measurements.
Apply supported improvements to rendering, scene processing, draw calls, memory usage, physics, loading and simulation scheduling.
If two installed skills recommend incompatible approaches, use the actual project architecture and measured evidence to determine the appropriate solution.
Godot development skills
Source:
`alexmeckes/godot-claude-skills`
Read and use the following installed skills where relevant:

* godot-code-gen
* godot-interactive
* godot-live-edit
* godot-scene-design
* godot-shader

Use godot-code-gen when repairing or optimizing Godot-specific implementation patterns.
Use godot-interactive to inspect actual game behavior where supported.
Use godot-live-edit for controlled development and visual verification, but ensure that accepted changes are properly persisted in the authoritative source files.
Use godot-scene-design to examine unnecessary scene complexity, excessive node hierarchies, duplicated visual components and inefficient scene organization.
Use godot-shader to investigate expensive materials, shader variants, terrain shading, water rendering, transparency and other GPU-intensive visual features.
Do not rewrite every existing scene or shader merely because these skills are available.
General Godot skill
Source:
`Randroids-Dojo/Godot-Claude-Skills`
Skill:
`godot`
Use the actual installed skill as a general Godot architecture and implementation reference.
Apply it during scene inspection, project configuration review, resource management, testing and compatibility verification.
Asset optimization skills
The following additional skills are reportedly installed:

* blender-image-to-3d from majidmanzarpour/blender-game-skills.
* trellis2-asset-skill from jokrasno/trellis2-asset-skill.
* add-3d-assets from playableintelligence/game-creator.

Read their actual capabilities and requirements.
Use them selectively when existing models require legitimate geometry optimization, replacement, alternative LOD meshes or more efficient asset generation.
Do not regenerate hundreds of functional models unnecessarily.
The existing Forma-based asset pipeline remains an approved primary workflow.
Blender and Blender MCP may now be evaluated as optional tools because the Founder has explicitly installed related integrations. Do not assume that Blender itself is installed or that every asset-generation dependency works.
Avoid unnecessary installation, external uploads, paid generation services and incompatible asset licenses.
MCP integrations
Discover and verify the actual available MCP servers:

* gdharness.
* Godot MCP Enhanced.
* GoPeak.
* Blender MCP.
* Forma MCP.
* CodePawl Free 3D Assets.
* Shep.
* Other existing approved project integrations.

Use gdharness and Godot-related MCP integrations for real runtime inspection, controlled gameplay interaction, scene verification and profiling wherever their actual supported capabilities permit.
Use GoPeak only for capabilities confirmed by its installed documentation and available tools.
Use Forma, Blender and asset-related integrations only when specific optimization work requires them.
Do not assume that an MCP server provides profiling, screenshots, performance counters or live scene editing unless those capabilities are actually available.
If a required MCP is unavailable, record the limitation and continue using appropriate native Godot tools.
Tool utilization evidence
Maintain a concise tool utilization ledger.
For each relevant skill or MCP, record:

* Whether it was actually installed and available.
* Whether its instructions were read.
* What task it supported.
* Which findings or changes resulted from its use.
* Whether the result was verified.

Do not claim that all twelve skills were successfully used if some were incompatible or irrelevant.
The objective is effective tool utilization, not artificial plugin usage statistics.
CHAPTER 3 — VERIFY THAT THE GAME USES THE NVIDIA RTX 5060
Before attempting substantial rendering optimization, determine which graphics device Godot is actually using.
The earlier Genesis audit reported that Vulkan selected an integrated AMD 860M device because the NVIDIA Vulkan driver registration appeared unavailable.
This historical problem may or may not still exist.
Verify the actual current hardware and rendering environment.
Inspect the installed graphics adapters, dedicated GPU availability, driver versions, Godot rendering backend, selected rendering device, available video memory and actual GPU utilization during gameplay.
Record the GPU name reported by the running Godot process.
Do not infer that the game uses the RTX 5060 merely because Windows detects the card.
If the computer contains integrated and dedicated graphics, verify whether the operating system and graphics configuration permit Godot to select the appropriate high-performance device.
Where available, use NVIDIA performance telemetry, Windows graphics diagnostics, Godot rendering information and actual profiler measurements.
Do not modify Windows registry entries, graphics drivers, processor clocks, GPU clocks, fan curves or operating-system power policies without explicit authorization.
If the NVIDIA driver or Vulkan registration remains broken, report it as an environment issue and provide a precise explanation of the required corrective action.
Do not compensate for an incorrectly selected integrated GPU by degrading the entire game's graphical quality.
Rendering backend evaluation
Evaluate Vulkan Forward+ as the primary existing renderer if it is supported and stable.
Compare Direct3D 12 only where the installed Godot version and driver configuration support it.
Use equivalent scenes and identical graphics settings when comparing rendering backends.
Do not assume that Vulkan is universally faster or that Direct3D 12 is universally more stable.
The previous Windows server experienced a Direct3D 12 crash on Intel graphics. Preserve that compatibility consideration.
A renderer that performs well on the main RTX 5060 computer must not automatically become an unconditional requirement for every supported machine.
Document the actual tested configuration.
CHAPTER 4 — PERFORMANCE TARGETS
The following performance objectives are proposed engineering targets, not guaranteed results.
Use the actual measured hardware, game workload and rendering resolution to determine attainable performance.
The primary target resolution is 1920 × 1080.
Test at the monitor's actual native resolution as an additional configuration where practical.
Small factory
A small factory containing approximately 50–100 active industrial machines should target 120 FPS or higher on suitable graphics settings when the hardware and scene complexity permit.
Camera movement and ordinary player interaction should remain smooth.
Medium factory
A factory containing approximately 250–500 active industrial machines should target approximately 90–120 FPS where feasible.
The game should continue to support responsive construction, inventory interaction and world movement while machinery operates.
Large factory
A factory containing approximately 1,000 active industrial machines should target stable 60 FPS or better where practical.
Prioritize consistent frame times and simulation reliability over misleading peak FPS numbers.
Industrial stress scene
Create a larger controlled stress test containing approximately 2,000 active industrial components or more where supported.
This is a scalability measurement rather than an unconditional minimum performance guarantee.
Determine which subsystem becomes the limiting factor and document the actual behavior.
Frame-time objectives
At 60 FPS, the approximate frame-time budget is 16.67 milliseconds.
At 90 FPS, it is 11.11 milliseconds.
At 120 FPS, it is 8.33 milliseconds.
At 144 FPS, it is 6.94 milliseconds.
The target is not merely to reach these average values but to minimize significant recurring frame-time spikes.
Measure median, 95th percentile, 99th percentile and worst observed frame time.
Record 1% low FPS where reliable measurement is available.
A game averaging 120 FPS but repeatedly freezing for 100–200 milliseconds is not acceptably optimized.
CHAPTER 5 — ESTABLISH A REAL PERFORMANCE BASELINE
Before making optimization changes, measure the actual existing v1.0.1 game.
Do not begin by rewriting shaders, replacing assets or changing physics settings.
Create reproducible benchmark scenarios using dedicated test worlds.
Record hardware, source commit, Godot version, rendering backend, resolution, graphics quality, frame cap, world seed, camera position, active machine count and relevant simulation workload.
Use identical or equivalent conditions for before-and-after comparisons.
Required benchmark scenarios
The first benchmark is an empty or minimally developed natural world. It establishes the cost of terrain, vegetation, water, lighting, sky, player movement and world streaming without a large factory.
The second benchmark is a Steam Age industrial facility containing operating drills, mechanical machinery, boilers, steam engines, conveyors and smelting equipment.
The third benchmark is an electrical facility containing generators, motors, transformers, electrical distribution and active manufacturing machines.
The fourth benchmark is a mixed electronic and automation facility containing custom PCBs, computers, PLCs, robotic arms and industrial controllers.
The fifth benchmark is the existing Genesis integrated campus, including the relevant BP-250 systems.
The sixth benchmark is a controlled large-factory stress scene containing approximately 1,000 active machines.
The seventh benchmark is a world-streaming scenario in which the player moves across terrain chunks, approaches a large factory, leaves the facility and later returns.
The eighth benchmark is a UI workload scenario involving inventory, production planning, blueprint browsing, circuit editors, PLC editors and other engineering interfaces.
The ninth benchmark is a prolonged operating factory used to investigate memory growth and long-running simulation stability.
Metrics
Measure actual available values for:

* Average FPS.
* Median frame time.
* 95th and 99th percentile frame time.
* Significant frame-time spikes.
* CPU frame time.
* GPU frame time.
* Render draw calls.
* Rendered object count.
* Triangle count.
* Active scene-node count.
* Physics object count.
* Simulation update duration.
* Native solver duration.
* Memory usage.
* VRAM usage.
* World-streaming duration.
* Asset-loading duration.

Measure actual industrial throughput during the benchmark.
A factory is not equivalent to the baseline if half of its machines are inactive or if its simulation has been disabled.
Separate CPU-bound, GPU-bound, memory-bound, loading-bound and synchronization-bound conditions.
Use Godot's built-in profiler, rendering statistics, native instrumentation and installed MCP capabilities where available.
CHAPTER 6 — PROFILE BEFORE OPTIMIZING
Determine why each observed performance problem occurs.
Do not assume that every frame drop originates from the GPU.
Entelechy contains many interacting simulation domains. A large factory may be limited by native simulation, GDScript processing, scene-node overhead, item logistics, physics, terrain generation, rendering submission or a combination of these systems.
Use actual profiling evidence.
If GPU utilization is relatively low while CPU frame time is high, investigate CPU-side processing.
If GPU frame time is high and rendering workload dominates, investigate shaders, shadows, lighting, geometry, transparency and rendering resolution.
If frame times spike when the player crosses terrain chunk boundaries, investigate world generation, asset loading, mesh creation, collision updates and main-thread resource uploads.
If the game slows down when the inventory or blueprint library opens, investigate UI object creation, texture loading, filtering, sorting and repeated data processing.
If the game becomes progressively slower during long-running factories, investigate retained references, growing collections, memory leaks, unresolved event queues and unnecessary historical data.
Maintain a prioritized bottleneck ledger.
Every significant optimization must be associated with a measured bottleneck or a clearly justified scalability problem.
CHAPTER 7 — GODOT SCENE AND NODE OPTIMIZATION
Inspect the actual scene architecture using the installed Godot scene-design and performance skills.
Large industrial facilities must not create unnecessary processing overhead from thousands of independent nodes.
Identify machines that attach individual `_process()` or `_physics_process()` callbacks despite only needing periodic updates or state-change notifications.
Where appropriate, replace repeated per-node polling with centralized scheduling, event-driven updates, shared managers or bounded update groups.
Do not indiscriminately eliminate every process callback.
Player movement, visible animations, relevant physics interactions and responsive interface behavior may require frequent updates.
Industrial machines should use the update frequency required by their actual functionality.
A stationary storage container does not require expensive logic every rendered frame.
A stopped machine should not repeatedly calculate unchanged output geometry.
A disconnected controller should not continuously evaluate unnecessary processing logic.
A distant decorative object should not run the same visual update workload as an object directly in front of the player.
Inspect scene hierarchies for duplicated helper nodes, unnecessary collision bodies, repeated resource instances, redundant scripts and expensive initialization.
Use object pooling or reusable scene instances only where profiling demonstrates meaningful allocation or instantiation overhead.
Do not introduce a complex pooling architecture merely for theoretical optimization.
CHAPTER 8 — TERRAIN GENERATION AND WORLD STREAMING
Entelechy uses a large procedurally generated world.
The player must be able to explore without experiencing repeated freezing whenever new terrain appears.
Inspect the actual world-generation, terrain LOD, chunk-streaming, vegetation and collision architecture.
Determine which operations run synchronously on the main thread.
Where safe and supported, move suitable pure-data generation tasks away from the frame-critical path.
Do not access Godot scene-tree objects or other non-thread-safe engine APIs from worker threads without a supported synchronization design.
Separate terrain data generation from scene attachment, mesh creation, GPU upload and collision activation.
Schedule expensive main-thread work using a bounded frame budget.
Avoid loading many terrain chunks simultaneously in one frame.
Chunk prioritization
Prioritize terrain near the player and terrain likely to become visible next.
Use sensible streaming priorities according to distance, camera direction and actual movement.
Avoid repeatedly loading and unloading neighboring chunks when the player moves near a streaming boundary.
Introduce appropriate hysteresis or retention margins.
Reuse eligible generated chunk data where memory budgets permit.
Evict old data according to a bounded cache policy.
Do not allow the terrain cache to grow indefinitely.
Terrain LOD
Inspect the existing terrain LOD system and determine whether its mesh complexity is appropriate at different distances.
Near terrain should provide sufficient detail for exploration, construction and collision.
Far terrain should preserve recognizable mountain silhouettes, rivers, forests and landscape structure without retaining unnecessary geometric detail.
Use consistent transition behavior to avoid cracks, holes, sudden visible height changes and distracting popping.
Preserve the existing infinite-world design.
Do not introduce a visible square world boundary or substantially reduce exploration distance simply to increase FPS.
Terrain modification compatibility
If v1.0.1 includes editable terrain and industrial land preparation, verify that optimization preserves these systems.
Modified terrain must remain persistent after chunk unloading and reloading.
Only affected chunks and necessary neighboring boundaries should be regenerated.
Avoid rebuilding distant terrain when a small factory site is leveled.
Ensure that rendering, collision, resource deposits and construction surfaces remain synchronized.
CHAPTER 9 — VEGETATION, ROCKS AND ENVIRONMENTAL ASSETS
Natural environments can create considerable rendering and scene-management overhead.
Inspect the current tree, grass, bush, rock and environmental object systems.
Use efficient instanced rendering where appropriate.
Godot MultiMesh or another supported instancing strategy may significantly reduce draw-call and node overhead for repeated static environmental assets.
Do not use instancing for objects requiring independent gameplay state unless the interaction and persistence architecture correctly supports that distinction.
A tree that the player can cut down must retain its legitimate gameplay identity.
A collectible rock must not reappear merely because an instanced visual representation was regenerated.
Separate static visual representation from authoritative interactive state where appropriate.
Vegetation LOD
Use high-detail vegetation near the player, reduced geometry at intermediate distances and efficient distant representations where suitable.
Preserve natural-looking terrain coverage.
Avoid suddenly removing every tree outside a short radius.
Use distance-based shadow behavior.
Distant vegetation should not cast unnecessarily expensive high-resolution shadows when those shadows contribute little to the rendered image.
Collision optimization
Near interactive trees and rocks should retain appropriate collision behavior.
Distant environmental objects should not require active high-detail physics collision.
Activate or retain collision according to practical gameplay proximity and existing streaming requirements.
Do not create invisible obstacles or allow the player to walk through nearby objects that should remain solid.
CHAPTER 10 — MACHINE MODEL AND ASSET OPTIMIZATION
Entelechy contains hundreds of industrial machine models.
Do not assume that every model generated through Forma or another asset pipeline is automatically suitable for a large factory.
Audit actual geometry complexity, material count, texture dimensions, surface count and draw calls.
Identify unusually expensive models.
Prioritize assets that appear repeatedly in ordinary industrial gameplay, including conveyors, drills, storage containers, shafts, gears, furnaces, pipes and common manufacturing machines.
An optimization applied to a machine that appears hundreds of times can provide a much larger benefit than replacing a unique decorative object.
Geometry optimization
Use Forma, Blender-related skills, TRELLIS-related capabilities or other approved asset tools only where they are genuinely useful and available.
Reduce unnecessary geometric complexity while preserving recognizable industrial silhouettes and important machine components.
Remove geometry that is permanently hidden inside inaccessible models when doing so cannot affect supported inspection views or animation.
Avoid excessive subdivision on simple mechanical surfaces.
Use appropriate smooth shading and normal-map techniques where they preserve visual quality.
Do not replace detailed machinery with generic cubes merely to reduce triangle count.
Machine LOD
Introduce appropriate mesh LOD representations for frequently repeated or expensive machines.
The near representation should preserve important mechanical details.
Intermediate representations may simplify small details and internal geometry.
Distant representations should retain the machine's overall shape and recognizable industrial identity.
Use Godot's supported mesh LOD and visibility features where suitable.
Where a machine has moving components, determine whether distant animation can be simplified without changing the authoritative operating state.
Materials
Audit the number of materials used per machine.
Avoid unnecessarily unique material instances when identical machines can share compatible resources.
Reduce excessive material-slot fragmentation.
Use texture atlases or shared material families where supported and beneficial.
Preserve meaningful visual differences between machine states, industrial materials and technological tiers.
CHAPTER 11 — SHADER AND GPU OPTIMIZATION
Use the installed godot-shader skill to examine the actual shader architecture.
Prioritize expensive shaders that cover large portions of the screen.
Terrain, water, vegetation, sky and repeated machine materials may contribute more GPU cost than small decorative assets.
Inspect shader calculations, texture sampling, transparency, screen-space effects, lighting requirements and unnecessary shader variants.
Do not remove a visual effect solely because it has a measurable cost.
Determine whether that effect provides meaningful visual quality and whether its implementation can be improved.
Terrain shader
Inspect terrain texture blending, material layers, normal maps and distance-dependent calculations.
Reduce unnecessary expensive blending at distances where the player cannot perceive the difference.
Preserve terrain material identity, mining deposit visibility and geological appearance.
Avoid obvious texture repetition and abrupt material transitions.
Water shader
Water must remain visually attractive and readable.
Inspect reflection, refraction, transparency, depth-based effects, surface animation and lighting cost.
Evaluate cheaper supported representations for distant water.
Preserve actual shoreline continuity and the distinction between lakes, rivers and supported industrial water systems.
Do not change fluid simulation merely to simplify water rendering.
The visual water surface and authoritative hydraulic state are separate concerns that must remain consistent.
Shader compilation stutter
Investigate whether first-time appearance of particular materials or effects causes significant frame-time spikes.
Use the actual shader compilation and pipeline-management capabilities of the installed Godot version.
Where supported, preload or warm appropriate common resources without creating an excessive startup delay.
Do not invent unsupported shader-cache settings.
Test both cold startup and subsequent sessions.
CHAPTER 12 — LIGHTING, SHADOWS AND REFLECTIONS
Preserve Entelechy's industrial and natural visual identity while reducing unnecessary rendering cost.
Inspect directional lighting, shadow distance, shadow resolution, local lights, reflection probes, ambient lighting and screen-space effects.
Large factories must not contain hundreds of expensive shadow-casting lights without a meaningful visual reason.
A small indicator LED does not necessarily require a real dynamic light source.
Many machine status indicators can use appropriate emissive materials or another efficient supported representation.
Use local lighting only where it contributes meaningful illumination.
Shadow optimization
Evaluate shadow distance and detail according to the player's practical viewing range.
Preserve nearby industrial shadows and terrain depth.
Use more economical distant shadow behavior.
Avoid unnecessary shadows from small distant objects.
Do not disable all shadows by default.
Reflection optimization
Evaluate the cost of dynamic and screen-space reflections.
Preserve useful reflections on water and metallic machinery where practical.
Use supported reflection quality presets.
Avoid extremely expensive reflection settings as mandatory defaults for every graphics configuration.
Occlusion
Evaluate Godot's supported occlusion-culling features for enclosed industrial buildings and large machine halls.
Use actual benchmark evidence to determine whether occlusion processing provides a net benefit.
A machine hidden behind a solid factory wall should not create unnecessary visible rendering work.
Do not confuse rendering occlusion with simulation inactivity.
The hidden machine may still need to manufacture items.
CHAPTER 13 — CONVEYOR AND ITEM RENDERING OPTIMIZATION
Conveyor networks are central to Entelechy's factory gameplay.
A player may construct hundreds or thousands of conveyor sections transporting large quantities of materials.
The game must not require a full independent Godot scene and rigid-body simulation for every transported ore item unless the existing architecture demonstrates that this is genuinely efficient.
Inspect the actual item transport representation.
Determine whether the authoritative transport state can remain compact while the visible item representation is generated efficiently.
Use appropriate instanced rendering, pooled visual representations or batched geometry where supported.
The visual ore position must derive from the actual logistics state.
Do not create fake decorative item movement unrelated to transportation.
Transport update scheduling
Preserve the authoritative logistics update rate.
Rendering at 144 FPS must not cause the factory to manufacture more items than rendering at 60 FPS.
Use interpolation for smooth visible motion where appropriate.
An item may advance logically at a fixed simulation rate while its displayed position moves smoothly between authoritative states.
Do not require high-frequency logistics recalculation merely to make conveyor animation smooth.
Backpressure preservation
Optimization must preserve actual conveyor capacity, blocked destinations, splitter distribution, merger behavior, inserter ownership and machine output buffers.
A full conveyor must remain full.
A blocked machine must respond correctly.
Do not discard transported items to reduce the number of rendered objects.
CHAPTER 14 — NATIVE C17 SIMULATION OPTIMIZATION
Inspect the existing native simulation core and its integration with Godot.
Entelechy already uses native C17 for significant engineering calculations.
Determine whether the actual performance bottlenecks reside within the native algorithms or in the surrounding GDScript, scene management and bridge calls.
Do not rewrite a fast native solver when the actual cost comes from repeatedly transferring its data through the GDExtension interface.
Mechanical simulation
Inspect mechanical network construction, topology updates, gear ratios, source allocation, load calculations and state propagation.
A mechanical network should not need complete topology reconstruction every frame when no connection has changed.
Use appropriate topology invalidation.
Recalculate only the supported affected networks when a shaft, gear, source or load changes.
Preserve actual mechanical correctness.
Do not skip load calculations in a way that allows machines to operate without sufficient torque or energy.
Electrical simulation
Inspect DC and AC electrical networks, branch construction, matrix solving, source allocation, current limitation, motor coupling and protection behavior.
Identify whether unchanged circuit topology can reuse appropriate cached structures or factorizations.
Only reuse numerical results when the mathematical conditions remain valid.
Do not assume that a stable topology means voltage, current or impedance values cannot change.
Separate disconnected electrical islands where the existing solver supports independent solving.
Avoid rebuilding the entire world's electrical graph when a player changes one isolated circuit.
Preserve energy accounting, current limits, transformer behavior, electrical protection and machine operating conditions.
Thermal and fluid simulation
Inspect fluid network traversal, tank updates, pump behavior, thermal transfers, boiler operation, steam allocation and hydraulic systems.
Use appropriate update schedules and compact network data.
A static disconnected fluid component should not create unnecessary repeated graph processing.
However, a running boiler, pump or industrial cooling system must continue operating correctly even when it is outside the camera's view.
Data-oriented optimization
Where profiling identifies expensive iteration, evaluate data locality, compact arrays, reusable buffers and reduced allocation.
Avoid unnecessary temporary allocations during repeated simulation steps.
Do not introduce unsafe pointer handling or uncontrolled native memory access.
Any substantial native optimization must pass the relevant Debug and Release test suites.
Preserve numerical tolerances and documented simulation behavior.
CHAPTER 15 — GDEXTENSION BRIDGE AND GDSCRIPT OVERHEAD
Inspect the C++ GDExtension bridge between native simulation and Godot.
Identify repeated calls that transfer individual machine values one at a time.
For a factory containing 1,000 machines, thousands of separate native-to-GDScript calls can create unnecessary overhead even when the native solver itself is fast.
Where beneficial, introduce appropriate batch operations.
A supported batch query may retrieve several relevant machine states in one operation instead of requiring separate calls for every voltage, current, torque, production value or status.
Preserve clear ownership and valid memory lifetimes.
Avoid copying large unchanged arrays every rendered frame.
Use compact snapshots, dirty-state updates or other architecture-compatible approaches.
Do not expose raw native pointers to unsafe gameplay scripts.
Inspect GDScript for repeated dictionary construction, expensive string operations, repeated array sorting, unnecessary object lookups and repeated scene-tree traversal inside frequently executed code.
Replace expensive operations only when their cost is relevant.
Keep the code readable and maintainable.
CHAPTER 16 — FACTORY SIMULATION INDEPENDENT FROM RENDERING
One of the most important requirements is that large factories continue functioning when the player travels elsewhere.
Do not optimize Entelechy by disabling industrial production outside the player's camera or rendering distance.
Separate simulation activity from visual representation.
A distant machine may not require a rendered mesh, active visual animation or high-detail collision, but it must preserve its legitimate manufacturing state.
A distant electrical network must still supply compatible machines.
A distant mining drill must still extract material while its requirements are satisfied.
A distant programmable controller must continue supported operation.
A distant conveyor must continue transporting items through the authoritative logistics system.
Use compact logical simulation records for unloaded visual scenes where the existing architecture permits.
Apply safe event-driven, multirate or aggregated processing only when equivalent supported behavior can be demonstrated.
For example, a stable manufacturing process may be advanced using an appropriate larger logical interval if input availability, output capacity, energy allocation and state transitions remain correct.
Do not use coarse simulation steps that allow a machine to consume unavailable resources or ignore a downstream blockage.
Preserve the existing rule regarding offline production. Do not introduce manufacturing while the game is closed unless separately approved.
CHAPTER 17 — PROGRAMMABLE CONTROLLERS, ROBOTS AND AUTOMATION
Inspect the actual runtime cost of computers, microcontrollers, PLCs, custom PCBs, robotic arms, industrial networks and programmable manufacturing machines.
These systems can become expensive if every controller executes continuously at the rendering frame rate.
Digital logic
Use appropriate event-driven execution for supported digital logic.
Avoid evaluating every unchanged gate in every circuit during every rendered frame.
Schedule updates when relevant inputs, power state, clock events or stored state change.
Preserve propagation rules, sequential state, unknown values and supported feedback behavior.
Do not introduce unbounded event processing.
PLC optimization
Preserve the deterministic PLC scan model.
Use supported scan intervals rather than executing every PLC program at maximum rendering frequency.
A controller monitoring a slowly changing tank level does not normally require hundreds of scans per second.
Controllers with stricter supported timing requirements must retain those requirements.
Allow idle and waiting controllers to use appropriate low-cost execution states.
Preserve timers, counters, input snapshots, output staging and command arbitration.
Robot optimization
A robotic arm waiting for a material input should not continuously recompute the same motion path.
Cache or reuse valid supported motion information where appropriate.
Invalidate cached motion information when relevant obstacles, targets, payloads, robot configuration or workcell conditions change.
Preserve actual robot reach, supported orientation, payload ownership, motion constraints and collision rules.
Use simplified distant visual animation without stopping the authoritative robot operation.
Program template verification
Preserve the v1.0.1 requirement for at least three working starter templates per genuinely programmable device where implemented.
Optimization must not remove template availability or alter program semantics.
Revalidate representative and affected templates after changing a runtime.
Pay particular attention to robot transfer loops, automatic water control, production batch counting and PLC manufacturing sequences.
CHAPTER 18 — PHYSICS AND COLLISION OPTIMIZATION
Inspect the actual physics engine configuration and its use throughout the game.
Do not assume that every visual object requires an independent active physics body.
Static industrial machinery may use appropriate simplified collision geometry.
Avoid unnecessarily complex triangle-mesh collision for repeated machine models when a simpler shape provides correct gameplay interaction.
Use compound collision shapes only where they meaningfully improve accuracy.
Preserve the player's ability to walk through legitimate factory spaces, interact with machinery, climb supported structures and navigate terrain.
Physics activity
Inspect sleeping behavior, collision layers, collision masks and unnecessary overlap checks.
A stationary machine should not participate in irrelevant dynamic collision calculations.
A distant decorative object should not require continuous collision updates.
A conveyor item should not need rigid-body physics if its movement is already determined by the logistics simulation.
Physics tick rate
Review the actual fixed physics and simulation rates.
Do not globally reduce the physics tick rate merely to obtain a higher FPS number.
Evaluate any proposed rate change against player movement, collision stability, machine operation, robotics and relevant engineering calculations.
Use independent subsystem update schedules when the architecture supports them.
CHAPTER 19 — INVENTORY, BLUEPRINT LIBRARY AND UI RESPONSIVENESS
The game contains a very large item registry, recipe registry and official blueprint library.
Opening an interface must not instantiate thousands of expensive controls and textures unnecessarily.
Inspect inventory, recipe browser, research tree, production planner, blueprint library and engineering editors.
Determine whether the UI creates every possible item entry even when only a small number can be seen on screen.
Use appropriate virtualization, reusable entries, pagination or other supported efficient presentation methods.
Load icons and previews when required.
Cache appropriate search and filtering data.
Avoid repeatedly sorting the entire item registry while the search input has not changed.
Do not make the player experience sluggish when typing into a search field.
Blueprint previews
The 250 official blueprint families and custom player-created designs may contain complex circuit, mechanical or factory structures.
Do not instantiate the full physical machinery of every blueprint merely to display its library thumbnail.
Use cached lightweight previews.
Generate detailed previews only for selected designs where needed.
Keep metadata available without loading unnecessary assets.
Engineering editor performance
Circuit schematics, PCB layouts, PLC editors and CAD interfaces must remain responsive during pan, zoom, selection and editing.
Render only relevant visible editor content where practical.
Avoid rebuilding the entire circuit graph when the player changes an unrelated UI property.
Preserve authoritative design validation and manufacturing behavior.
UI refresh policy
Displayed measurements should refresh at a suitable rate.
A production rate, machine temperature or storage quantity usually does not require text reconstruction every rendered frame.
Use appropriate bounded refresh rates while keeping important player interaction responsive.
CHAPTER 20 — MEMORY MANAGEMENT AND LOADING PERFORMANCE
Inspect actual memory behavior during gameplay.
Entelechy should not continuously accumulate memory as the player explores the world, opens interfaces, creates factories and unloads scenes.
Run repeated world-streaming and interface-opening scenarios.
Observe whether memory usage stabilizes or continues increasing.
Investigate retained references, unbounded caches, repeated asset loading, unnecessary duplicate resources, orphaned nodes and growing historical data.
Asset loading
Avoid loading every game asset at startup if only a subset is needed.
Use appropriate staged loading, reusable shared resources and background loading where supported.
Preserve reliable startup and prevent severe runtime loading spikes.
Do not remove necessary assets from the export package.
Historical data
Production statistics, SCADA history, controller logs, program debugging history and signal traces must use bounded storage.
A factory operating for many hours should not generate unlimited in-memory measurement records.
Use appropriate sample intervals and retention limits.
Preserve useful player-facing statistics.
Save-file growth
Inspect whether terrain modification, geological depletion, blueprint revisions, production orders and programmable devices cause unnecessary save-file expansion.
Use compact shared definitions and stable references where appropriate.
Do not duplicate complete immutable PCB designs for every identical manufactured board.
Preserve historical save compatibility and actual player state.
CHAPTER 21 — GRAPHICS QUALITY PRESETS
Provide graphics settings that allow players to choose the appropriate balance between visual quality and performance.
Do not force the RTX 5060 computer to operate at maximum GPU utilization merely because the game can render more frames.
Create or improve the following quality presets using settings actually supported by the installed Godot version.
Performance
Designed for maximum responsiveness and lower hardware demand.
Use economical shadow settings, reduced expensive post-processing, suitable vegetation density, efficient distant geometry and supported resolution-scaling options.
Maintain readable machinery, resource deposits, conveyor movement and player interaction.
Do not remove essential gameplay visuals.
Balanced
This should become the recommended starting preset for the Founder's RTX 5060, subject to actual benchmarking.
Maintain attractive industrial machinery, believable terrain, reasonable shadows, water quality and sufficient world visibility.
Prioritize consistent frame times.
High
Preserve more detailed environmental rendering, improved supported shadows, higher-quality materials and appropriate visual effects.
Use measured evidence to determine whether High is suitable as the preferred RTX 5060 configuration.
Ultra
Provide higher-quality visual settings for users who prioritize image quality.
Do not make Ultra mandatory.
Clearly distinguish optional expensive settings.
Individual settings
Expose appropriate controls for:

* Resolution.
* Fullscreen and windowed mode.
* Render scale.
* FPS limit.
* VSync.
* Anti-aliasing.
* Shadow quality.
* Shadow distance.
* View distance.
* Terrain detail.
* Vegetation detail.
* Texture quality.
* Water quality.
* Reflection quality.
* Ambient occlusion.
* Global illumination where supported.
* Volumetric effects.
* Post-processing.
* Machine LOD.

Only expose settings that produce actual supported changes.
Evaluate available upscaling options using the installed Godot version. Do not advertise DLSS, frame generation, FSR variants or other technologies unless they are genuinely integrated and verified.
Preserve the native resolution interface.
CHAPTER 22 — FRAME PACING AND LAPTOP EFFICIENCY
The Founder previously experienced approximately 50–60 FPS and substantial laptop heat during earlier development.
The optimization update should improve efficiency as well as maximum performance.
Provide configurable FPS limits.
Suggested options:
30, 45, 60, 75, 90, 120, 144, 165 and Unlimited, subject to actual display compatibility.
An appropriate default may be 60 FPS or the monitor's supported refresh rate, depending on the measured configuration and Founder preference.
Do not force an unlimited frame rate by default.
A game capable of rendering 180 FPS may consume unnecessary power when the player prefers a stable 60 or 120 FPS experience.
Test frame pacing with the selected FPS cap.
Evaluate VSync and supported presentation modes.
Distinguish input responsiveness from excessive rendering workload.
Do not modify system-wide thermal management settings.
Where temperature telemetry is actually available, record CPU and GPU temperatures during comparable workloads.
Do not claim that temperature has improved without measurements.
CHAPTER 23 — PERFORMANCE MONITORING INSIDE THE GAME
Provide an optional developer or advanced-player performance overlay.
The overlay must display actual available measurements rather than invented values.
Include FPS, frame time, CPU and GPU time where available, memory usage, active machines, visible objects, simulation update cost, loaded terrain chunks and relevant industrial network information.
Use concise presentation.
The overlay itself must not introduce substantial performance overhead.
Allow the player to enable and disable it through an appropriate existing debug or settings mechanism.
Where useful, separate rendering performance from factory simulation performance.
The player should be able to understand whether a large facility is limited by graphics, industrial simulation or another subsystem.
Preserve ordinary gameplay interface cleanliness when the overlay is disabled.
CHAPTER 24 — STUTTER INVESTIGATION AND ELIMINATION
Investigate frame-time spikes separately from average FPS.
Capture actual events associated with major spikes.
Possible causes include terrain chunk creation, synchronous resource loading, shader compilation, garbage collection or allocation pressure, physics collision creation, large network reconstruction, UI initialization and save-file writing.
Do not assume a cause without evidence.
For each reproducible spike, identify the responsible subsystem and determine whether work can be cached, scheduled, divided across frames, moved to an appropriate worker thread or eliminated.
World movement
Walk, sprint and travel across representative terrain.
Approach a large factory from a distance.
Enter an industrial building.
Turn the camera rapidly toward a busy production facility.
Leave the facility and return.
Identify noticeable loading pauses.
Construction
Place and remove a sequence of conveyors, pipes, cables and industrial machines.
Ensure that a single placement does not cause an unnecessary complete-world graph rebuild.
For large blueprint placement, perform construction and connection updates through a bounded operation where possible.
Preserve actual construction resource accounting.
Save operations
Investigate whether saving produces a significant visible freeze.
Where appropriate, separate safe state snapshot creation from serialization and disk writing.
Do not serialize mutable authoritative state concurrently without a consistent snapshot.
Save integrity is more important than eliminating every millisecond of save-related delay.
CHAPTER 25 — CLEAN UP CODE WITHOUT DAMAGING FUNCTIONALITY
Use Ponytail and the relevant installed audit skills to inspect unnecessary complexity.
Identify obsolete debug paths, duplicated calculations, unused resources, outdated test helpers, redundant scene objects and unnecessarily expensive abstractions.
Do not delete a file merely because its purpose is not immediately obvious.
Check actual references, resource dependencies, export usage and historical save compatibility.
Preserve stable item identifiers.
Do not remove old blueprint definitions that existing player designs still reference.
Do not remove legacy resource migration code without understanding the supported save versions.
Avoid broad automatic refactoring of the entire repository.
Keep each optimization focused, measurable and independently testable.
If an optimization produces no meaningful performance improvement or introduces excessive architectural complexity, reconsider or revert that isolated optimization through safe version-control procedures.
CHAPTER 26 — FUNCTIONAL REGRESSION PROTECTION
Performance improvements are unacceptable if they break the industrial gameplay.
After each significant optimization, test the affected subsystem and its integration with neighboring systems.
If conveyor processing is optimized, verify actual item transport, splitter distribution, merger behavior, inserter ownership, blocked outputs and save/load.
If mining is optimized, verify resource depletion, shared geological reserves, power requirements, extraction throughput and output accounting.
If mechanical simulation is optimized, verify torque, RPM, gear ratios, source limits, stalls and machine production.
If electrical simulation is optimized, verify voltage, current, power, losses, transformers, motors, generators, protection systems and battery behavior.
If fluid simulation is optimized, verify water sources, pumps, pipes, tanks, boilers, steam engines, condensers, hydraulic systems and cooling.
If electronic simulation is optimized, verify transistor behavior, NAND logic, sequential circuits, custom PCB behavior and controller functionality.
If programmable runtimes are optimized, verify actual instruction execution, timers, counters, robot movement, sensor readings and physical actuator response.
If terrain rendering or streaming is optimized, verify player collision, terrain modification, mining deposits, water surfaces and construction persistence.
Do not replace functional tests with visual inspection alone.
CHAPTER 27 — CONSERVATION AND SIMULATION ACCURACY
A performance optimization must never manufacture free resources or energy.
Verify authoritative item conservation across mining, manufacturing, conveyor transport, storage, robotic payloads and production orders.
Create a controlled factory with known initial resource quantities.
Operate it for a known simulated duration.
Compare remaining inputs, completed outputs, resources held in transport and legitimate in-progress manufacturing transactions.
Identify any unexpected loss or duplication.
For energy systems, measure actual supported generation, consumption, losses and stored energy changes.
A reduced simulation rate must not allow an electrical motor to produce more mechanical work than the supplied electrical energy permits.
A steam engine must not continue generating unlimited work after its legitimate steam supply is exhausted.
A pump must not create water to satisfy a controller's requested tank level.
For fluid systems, account for source boundaries, destination storage, supported conversions, pipe or machine storage and legitimate losses.
Do not simplify the simulation in a manner that changes established engineering behavior without explicit approval.
CHAPTER 28 — ACTUAL GAMEPLAY TESTING
Use the installed interactive Godot skills, gdharness and suitable MCP integrations where their actual capabilities permit.
Do not rely exclusively on headless tests.
Launch the real game.
Operate a representative factory using the ordinary player interface.
Move through the world, inspect machines, construct transport infrastructure and observe live industrial production.
Open the inventory, blueprint library, circuit editor, PLC editor and production planner.
Evaluate responsiveness.
Use actual screenshots or recorded runtime evidence where available.
Run graphical tests sequentially when focus-dependent interaction is required.
The previous audit identified window focus as a possible source of unreliable gameplay tests.
Do not launch several competing interactive test windows simultaneously.
Clearly distinguish automated graphical testing from human playtesting.
Do not claim that a human played the game unless that actually occurred.
CHAPTER 29 — LARGE FACTORY STRESS TESTING
Create or reuse appropriate dedicated benchmark worlds.
Test increasingly complex facilities.
The small factory should contain approximately 100 active industrial components.
The medium factory should contain approximately 500.
The large factory should contain approximately 1,000.
Additional stress scenarios may contain 2,000 or more supported industrial components.
Count active machines, conveyors, controllers, electrical nodes and other relevant objects separately.
Do not inflate the machine count by counting inactive decorations.
The benchmark should include meaningful workloads such as mining, continuous material transport, smelting, steam generation, electrical distribution, electronic control, programmable devices and automated manufacturing.
Verify that production throughput remains correct throughout the benchmark.
Measure rendering and simulation behavior while looking directly at the factory, while walking through it and while traveling outside its rendering range.
Run a prolonged soak test of at least 30 minutes of active simulation where practical.
If memory continues increasing or simulation performance degrades over time, investigate the cause.
Longer tests may be appropriate when a specific suspected defect requires them.
Do not delay every useful optimization merely to execute unnecessary repeated long tests.
CHAPTER 30 — BEFORE-AND-AFTER BENCHMARK COMPARISON
After implementing measured optimizations, repeat the original baseline benchmark scenarios.
Use equivalent source-world state, hardware, renderer, resolution, graphics quality, frame cap, camera positions and active factory workload.
Do not compare an optimized empty world against an unoptimized full industrial campus.
Do not claim improved performance because the optimized version silently removed active machines or reduced production throughput.
Where graphics quality has changed, report that comparison separately.
Produce a performance comparison table containing actual measured baseline and optimized results.
Include:

* Average FPS.
* 1% low FPS where reliable.
* Median frame time.
* 95th percentile frame time.
* 99th percentile frame time.
* Significant spike frequency.
* CPU frame time.
* GPU frame time.
* RAM usage.
* VRAM usage.
* Draw calls.
* Active node count.
* Native simulation time.
* Actual industrial throughput.

Calculate percentage improvements from the measured values.
If an optimization improves average FPS but worsens frame-time consistency, investigate the tradeoff rather than automatically classifying it as a success.
If an optimization reduces GPU time but the scene remains CPU-bound, report that distinction.
The final objective is a smoother game, not an attractive benchmark report.
CHAPTER 31 — OPTIMIZATION EXECUTION STRATEGY
Begin with source preservation and verification of the actual v1.0.1 baseline.
Read the installed performance skills and verify the useful MCP tools.
Establish that the game actually uses the intended graphics device.
Build the native core and launch the existing game.
Capture the initial performance baseline.
Use the profiler to identify the most significant bottlenecks.
Prioritize optimizations with high measured impact and low functional risk.
If world streaming is the dominant issue, repair terrain scheduling before spending substantial time reducing the geometry of rarely used machines.
If the game is CPU-bound because thousands of visual nodes are processing every frame, investigate scene architecture before reducing render resolution.
If GPU rendering dominates, inspect expensive terrain shaders, water, shadows, vegetation and repeated machine rendering.
After each significant change, execute a targeted benchmark and relevant regression tests.
Retain optimizations that produce meaningful verified improvements.
Reconsider unnecessary changes.
Once the dominant bottlenecks have been addressed, investigate remaining frame-time spikes, UI delays and memory growth.
Complete the graphics presets.
Run large-factory stress tests.
Run actual exported-executable tests.
Maintain concise checkpoints so that development can resume accurately if the AI session is interrupted.
Do not repeatedly reinstall dependencies, reread unchanged reports or restart completed optimization work.
Use Ponytail to keep the workflow efficient.
CHAPTER 32 — REQUIRED DELIVERABLES
Create the following documentation under the existing project documentation structure:
`docs/performance/BASELINE_V101.md`
Record the original measured performance.
`docs/performance/HARDWARE_AND_GPU_REPORT.md`
Record actual rendering device selection, GPU compatibility and driver-related limitations.
`docs/performance/SKILL_AND_MCP_USAGE.md`
Record the installed skills and MCP integrations genuinely used.
`docs/performance/BOTTLENECK_LEDGER.md`
Record identified performance problems, supporting profiler evidence, affected systems and investigation status.
`docs/performance/OPTIMIZATION_CHANGELOG.md`
Record actual code, scene, shader, asset and configuration changes.
`docs/performance/RENDERING_OPTIMIZATION.md`
Document verified rendering improvements.
`docs/performance/SIMULATION_OPTIMIZATION.md`
Document native and gameplay simulation improvements.
`docs/performance/WORLD_STREAMING_REPORT.md`
Document terrain and asset-streaming measurements.
`docs/performance/FACTORY_STRESS_TEST.md`
Document large-factory performance and active workloads.
`docs/performance/GRAPHICS_PRESET_REPORT.md`
Document tested graphics configurations.
`docs/performance/REGRESSION_REPORT.md`
Document actual functional verification.
`docs/performance/BEFORE_AFTER_COMPARISON.md`
Present the final measured comparison.
`docs/performance/FINAL_RELEASE_REPORT.md`
Provide the final optimization and stability assessment.
`docs/performance/CHECKPOINT.md`
Record the current branch, source revision, completed work, remaining bottlenecks, last successful tests and next required action.
Keep these documents evidence-based and concise.
Do not spend more effort creating reports than repairing the game.
CHAPTER 33 — FINAL WINDOWS BUILD AND RELEASE VERIFICATION
Use the established Windows export pipeline.
If the proposed v1.0.2 version designation is approved, create:
`builds/windows/v1.0.2/Entelechy.exe`
Otherwise use a clearly identified optimization development build without overwriting v1.0.1.
Record the exact source commit, native build configuration, rendering configuration and executable SHA-256 hash.
Launch the actual exported executable.
Do not assume editor performance and exported Release performance are identical.
Verify startup, world creation, exploration, factory operation, programmable controllers, construction, graphics settings and interface responsiveness.
Use a dedicated test world.
Save an operating factory.
Close the executable.
Relaunch it.
Reload the world.
Verify that mining, manufacturing, transportation, fluid networks, electrical systems, controller programs and construction state remain correct.
Compare the exported build's performance against appropriate baseline evidence.
Do not certify the release solely because the executable launches.
FINAL ACCEPTANCE CRITERIA
The optimization milestone is acceptable only when the measured game experience has meaningfully improved without sacrificing mandatory functionality.
The actual rendering device must be identified.
RTX 5060 operation must be verified if the required hardware and driver configuration are available.
Major observed bottlenecks must be investigated.
Performance improvements must be demonstrated through comparable before-and-after measurements.
World exploration should exhibit improved frame-time consistency where the baseline contained streaming problems.
Large factories must preserve legitimate industrial simulation and material throughput.
Offscreen machinery must continue supported operation.
All affected mechanical, electrical, thermal, fluid, electronic and programmable systems must pass their required regression tests.
The official blueprint library must remain compatible.
Historical save data must remain protected.
The game must not contain newly introduced resource duplication, energy duplication, save corruption or gameplay-blocking defects.
Graphics presets must perform real supported configuration changes.
The actual exported executable must be tested.
The final report must disclose unresolved performance limitations.
Do not claim that the game is absolutely bug-free or fully optimized for every possible factory size.
Use measured evidence to establish the degree of improvement.
FINAL FOUNDER REPORT
Write the final report in Indonesian.
Begin with a straightforward explanation of whether Entelechy is now smoother than v1.0.1.
Report the actual GPU used by the game.
Explain whether the primary performance limitation was CPU, GPU, world streaming, Godot scene processing, native simulation or another subsystem.
Present the real before-and-after benchmark results.
Describe the most significant optimizations and their measured effects.
Report the tested performance of small, medium, large and stress-test factories.
Recommend the most appropriate verified graphics settings for the Founder's RTX 5060.
Report actual frame-time consistency.
Report RAM and VRAM usage.
Report temperatures only if genuinely measured.
Explain which installed skills and MCP integrations contributed to the work.
Report all regression tests, executable verification and remaining defects.
State which proposed performance targets were achieved and which were not.
Identify any operating-system or graphics-driver limitation that requires Founder action.
Use an honest release classification:

* PERFORMANCE UPDATE VERIFIED.
* PERFORMANCE UPDATE RELEASE CANDIDATE.
* PARTIALLY OPTIMIZED DEVELOPMENT BUILD.
* PERFORMANCE TARGET NOT ACHIEVED.
* BLOCKED BY ENVIRONMENT OR IMPLEMENTATION ISSUE.

Do not automatically push or publish the new version.
Preserve the complete optimized source and development evidence.
FINAL DEVELOPMENT DIRECTION
Entelechy should feel like a professionally optimized industrial simulation game.
The player must be able to move smoothly through a detailed world, approach a large factory, observe hundreds of machines working, build new industrial infrastructure and interact with complex engineering systems without unnecessary stuttering.
The GPU should spend its resources rendering visible and meaningful visual detail.
The CPU should spend its resources performing legitimate gameplay and engineering simulation.
Inactive machines should not create unnecessary processing overhead.
Distant factories should remain operational without requiring full visual rendering.
Repeated industrial models should be rendered efficiently.
Terrain should stream smoothly.
Conveyor items should move naturally.
Robots should operate without redundant processing.
Electronic circuits and PLCs should execute efficiently.
The inventory and engineering editors should feel responsive.
The game should offer attractive graphics without unnecessary hardware demand.
Do not downgrade Entelechy into an empty low-detail demonstration.
Do not sacrifice its engineering identity.
Do not introduce new technological eras during this optimization milestone.
Use the newly installed Godot skills and MCP integrations intelligently.
Profile first.
Identify the real bottleneck.
Optimize the correct subsystem.
Measure the result.
Verify gameplay.
Repeat where meaningful.
Deliver a genuinely smoother, more efficient and more enjoyable Entelechy.
IZO LABS
ENTELECHY
PERFORMANCE & STABILITY UPDATE
END OF MASTER OPTIMIZATION DIRECTIVE.
