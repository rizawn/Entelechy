# Acceptance, regression and definition of done

Use PASS / FAIL / BLOCKED / NOT TESTED / NOT APPLICABLE (with reason). Record actual command, version/commit, input fixture, expected vs observed, output artifact or screenshot, and hardware. Automated clicks and scripted movement are not human playtesting. Never fabricate pass counts. Prior v0.3.5 report is historical evidence, not new validation.

## A — Baseline and safety
- A01 Inspect actual Git, branch, dirty files, previous tags, source and asset licenses; preserve user work.
- A02 Verify old release SHA256SUMS, create local checkpoint, no push/publication.
- A03 Run existing native Debug/Release, Godot unit/visual/smoke/play/career tests; record actual regressions.
- A04 Test copies of saves 0.1/0.2/0.3/0.3.5, exact item totals, original backups, terrain recipe unchanged.
- A05 Verify existing nine-slot inventory, I/Tab, map M, J/N, Home, multiple worlds, recipe book and build mode.

## B — Power and engineering
- B01 Native crank no-load speed/stall/peak against actual curve; release stops input, coast-down.
- B02 Compare one, two and three loads, direct shaft vs reduction; record RPM, torque, W, throughput and bottleneck; no fixed count cutoff.
- B03 Flywheel finite energy, braking and clutch, gear efficiency, invalid topology.
- B04 Multiple compatible sources share same tree loads; incompatible source and loop reject; no duplicate energy.
- B05 Steam crank replacing hand crank drives old crusher/sawmill with real steam and power; disconnect steam stops new work.
- B06 Engine and dynamo shaft coupling, zero speed/no input no sustained electricity.

## C — World/water
- C01 Surface iron/copper/coal/clay/sand patches deterministic, visible, manual mine and drill, depletion across unload.
- C02 Legacy ore path and old terrain preserved; no resource duplication on overlay migration.
- C03 Latex tap produces bounded resource; full cup stops, felling ends collection; recover contents.
- C04 Walk collision tree/rock, clear harvested object collider, stairs/ramp/shoreline.
- C05 Swim in lake and river, ascend/descend, exit safely, save/reload while in water.
- C06 Fill/partial/full bucket, pour to funnel/tank, excess retained, drop/retrieve and storage transfer.
- C07 Gravity downhill line works; primed siphon crosses raised section to lower outlet, equal/uphill outlet stops; air break and shutoff.
- C08 Powered beam pump moves to higher tank, no flow without valid work, full tank blocks, no energy creation.
- C09 Water and steam ports incompatible; wrong hose rejected, disconnected line water accounted.

## D — Workbench/recipes
- D01 Stand before physical bench, E, move tools to fixture, correct mouse/camera state; exit safely.
- D02 Cut virtual 100×100 stock, preserve complementary pieces and copper units; reject overlap/zero size.
- D03 Roll/form strip to rod, draw wire with actual crank progress, wire cutter and winder use actual stock.
- D04 Latex→gel→sheet, sleeve wire; no material creation from cancel, exit, reload, full inventory.
- D05 Build steam crank and dynamo assemblies from real components; invalid socket rejected; revision and disassembly safe.
- D06 All added recipes reachable, required tools present, no bootstrap loops, unique IDs, proper icon/model.
- D07 Research desk separate; actual experiments unlock capabilities, no duplicate reward after reload.

## E — Steam/thermal
- E01 Kiln/furnace require fuel and appropriate condition; actual material/byproduct output, no hidden slag deletion.
- E02 Boiler firebox and water chamber visible; fill manually, heat, generate actual vapor and steam energy.
- E03 Water/fuel exhaustion, cold boiler, closed valve, blocked output, relief/protective shutdown; UI reason.
- E04 Two steam consumers share finite mass/energy; sum output bounded, no duplicate buffer.
- E05 Steam crank/piston animation follows actual state; larger steam engine conversion bounded.
- E06 Save/load while hot and producing, mass/energy conserved; disconnect/reconnect and exhaust accounted.

## F — Pilot electricity
- F01 Manual manufacture conductor, insulation, coil, magnet assembly, rotor, stator, dynamo.
- F02 Place pole/cable with actual cost and valid closed circuit; switch, meter, simple load.
- F03 Four modest machines at ~60 W or five ~50 W target load profiles where actual energy fits; actual useful outputs, not all lamps. Log source/line losses and delivered work.
- F04 Add load past cap: deterministic limit/trip, no free power, actionable reason.
- F05 Disconnect return/cable/shaft, zero electrical work without valid source; fuse and reset work within game rules.
- F06 Motor drives old machine; motor-generator loop cannot produce net energy; save/reload electrical topology.

## G — Logistics and automation
- G01 Machine alone capped port/no protruding belt; place low belt → connector appears; remove/rotate → connector disappears.
- G02 Existing crusher/sawmill/sifter/lathe/trip hammer/grindstone/rock drill/mechanical assembler direct output; real belt input, byproducts, manual feed.
- G03 Belt height <=0.5 cell, low supports; incorrect height/orientation blocked; power loss stops movement.
- G04 Direct multi-machine chain, full downstream backpressure, no item skipping/duplication, splitter/merger/sorter.
- G05 Steam arm 1x1 pickup two cells ahead, configure output right/left/back/supported diagonal; reject invalid reach.
- G06 Arm holds one item; lose steam mid-motion, restore, remove destination/source/arm, recover exactly once.
- G07 Steam assembler two ingredient streams → real cable, output storage, slow V1; missing input/blocked output/steam loss.
- G08 Upgrade assembler with actual resources, preserve contents and state, no free tier jump.
- G09 Drain/removal during in-transit/reserved process; chunk unload and reload, offscreen policy and pause.

## H — Construction, blueprint and world quality
- H01 Upper floor machine on supported floor; no overlap or floating; support removal safe.
- H02 Inclined conveyor powered uphill, vertical port coordinates and save/reload.
- H03 Blueprint save/rotate/preview/place with cost, duplicate filled machine design yields empty buffers, invalid/oversized import refused.
- H04 Gable, roof, ramps, stairs, machine collision; custom build remains usable.
- H05 Camera close/far range and recovery; first-person hand stability controlled 20/100 km and beyond if feasible.
- H06 River/forest/terrain LOD before/after screenshots, felled tree distant appearance, no invisible world barrier.

## I — Release and human checks
- I01 UI readable at 720p,1080p,1440p and tested 4K; all new items actual icons, prompts, input contexts, no debug labels.
- I02 Runtime actual moving parts and sound events; human audio explicitly unverified if not listened.
- I03 Benchmark 100/500/1000 components and new fluid/electric/arm factory; actual frame times, CPU/GPU, hitches, frame cap behavior, memory.
- I04 Soak actual duration, no crash/item/energy drift; identify any untested hardware and thermal data limitations.
- I05 Export release executable outside editor, fresh profile, normal survival acceptance (not debug item injection), actual save/reload in release build.
- I06 Preserve old builds and checksums, licenses, release manifest, local Git checkpoint, continuation. Human approval and wider QA separate from publication.

## Mandatory end-to-end vertical playthrough
Start fresh survival. Gather wood/stone/legacy ore, existing stage progression, benchmark hand crank under increasing load. Discover surface deposits, produce charcoal/brick/refined iron/copper. Place universal bench and research desk; hand-build bucket, cut/shape/draw copper, collect latex, prepare rubber and cable. Swim in lake; fill bucket, pour into funnel. Build gravity/siphon line from higher water source or tank; test powered pump lifting to boiler supply. Build boiler, add fuel and water, connect steam pipe to compact steam crank, power existing crusher/sawmill. Dock low belt directly, route output to storage. Build larger steam engine and dynamo/converter, connect poles and cable, operate pilot loads and intentionally exceed capacity. Feed two conveyor streams to configurable steam inserters and assembler, manufacture cables and store real output. Build upper-floor machine/incline, custom assembly, save/rotate blueprint; restore a blocked production chain, travel away and return; save, close, launch release executable and reload. Verify previous worlds and settings. Record actual output material and mass/energy totals. No debug resources in the normal career run; synthetic fixtures separately allowed for isolated benchmarks.

## Classification
STEAMBRIDGE VERIFIED only if all mandatory user-requested systems work and full acceptance executed with actual evidence, source and release recoverable. RELEASE CANDIDATE if implemented and scripted checks pass but human/wider hardware review remains. PARTIAL TRANSITION / DEVELOPMENT BUILD if significant mandatory systems deferred or unverified; INCOMPLETE/BLOCKED if core chain fails. Never call a commercial-ready release purely on automated tests.
