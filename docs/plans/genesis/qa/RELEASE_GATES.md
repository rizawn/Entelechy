# Common QA and release gates

## Evidence policy
All results must reference version, commit or coordinated immutable snapshot, configuration, command, expected behavior, observed behavior, log path, evidence and timestamp. Test status: PASS, FAIL, BLOCKED, NOT RUN, NA (justification required). Coverage = executed applicable mandatory cases / total applicable mandatory cases; pass rate = passed / executed cases. Report both, plus blocked and not-run. Native assertion counts, registry counts and compile success do not establish gameplay completion. Repeat tests after integrating patches and freezing release commit. A successful headless rerun does not alone prove the cause of a GUI focus failure. Do not falsify human playtesting.

## Gate matrix
| Gate | Required proof | Failure action |
|---|---|---|
| G0 preservation | Git/LFS, uncommitted changes backed up, prior verified parent, actual server capability | Stop destructive changes, recover or report |
| G1 architecture | Requirement traceability, canonical state, dependencies, interface contracts | Fix design or get approved scope change |
| G2 native | Debug/Release actual native cases, ABI and memory safety, solver reference cases | Diagnose and regression test |
| G3 content | Every registered mandatory item/tool/machine/recipe reachable and useful | Repair missing acquisition/use/ports |
| G4 blueprint | All applicable official families and independently authored custom designs tested | Fix actual engine; no hardcoded bypass |
| G5 conservation | Items, fluids, energy, material reservations, actuator authority | P0 if duplication or loss/corruption |
| G6 water | Manual and automated source-to-consumer, steam, cooling, sensors, interruptions | Mandatory fix |
| G7 survival | Legitimate progression on reproducible seed and actual player interfaces | Reproduce blocker, fix, rerun affected path |
| G8 save | Historical fixtures where available, active state, exported save/exit/relaunch/reload | Backup, fix and test migration |
| G9 performance | Comparable representative scenes, measured workload and timings, bounded queues | Profile and fix significant regression |
| G10 presentation | Actual graphical launch, interaction and renderer/asset checks where required | Block certification if unavailable |
| G11 review | Sentinel independent review and accepted fixes retested or review explicitly pending | Do not impersonate review |
| G12 release | Frozen exact executable, hash, clean launch, verified gameplay/save, GitBook and manifest | No VERIFIED classification |

## Per-definition audit
Discover from actual registry (not catalog alone). Each item: acquisition, stack/metadata, meaningful use, consumption, removal, persistence. Each machine: construction, ports, rotation, recipe, input/output, energy, water/cooling where applicable, actual production, blocked output, missing input, interruption, dismantle and save. Each tool: actual interaction, invalid target, conservation. Each recipe: reachable inputs/research/machine, quantities, time, outputs, interruption. Each program instruction: correct expected result, boundaries, invalid input, execution budget and persistence where applicable. Each sensor/actuator: actual measured quantity/physical effect, range, valid/invalid signal, power and control authority. Every blueprint family: stable ID/revision, dependencies, editable actual representation, functional test, BOM, physical manufacturing or legitimate module/config use, install/operate, failure case, save/reload and usefulness. Mark not applicable only with reason.

## Critical regression suite
A. Mechanical: crank, gearing, stall, multiple supported sources, shaft removal, no free power.
B. Water: visible source, swim, partial bucket, funnel, siphon lower outlet, actual pump power, pipes/valves/tanks, boiler/fuel, condenser/cooling, water/concrete, dry source, full destination, disconnect, reload. No stationary lake hydro without supported head; river energy bounded. Water controller cannot create water or bypass protection.
C. Electrical: DC/AC reference networks, terminal polarity, phase compatibility, transformer, current limit, breaker, relay, battery, motor/generator, real instrument values, save. Closed conversion cycles must not yield net energy.
D. Electronics: semiconductor models, logic truth tables, state/clock, invalid inputs, board/PCB equivalence, revisions, BOM, CPU instructions, controller program safety.
E. Automation: scan ordering, timers/counters, control arbitration, robot motion limits, unique payload ownership, job replay, power interruption.
F. Networks/logistics: stale data, duplicate/drop/reorder, leases, physical stock/reservations, AGV/rail cargo, route deadlock recovery, no teleportation.
G. Manufacturing: hydraulic fluid and energy, air mass and compression energy, part geometry, actual machine compatibility, stock/scrap, no output before completion, custom machine limits.
H. Construction/persistence: formwork and curing, blueprint costs, rotation, collision, no resources copied, offscreen, inventory, historical saves, interrupted write recovery.
I. Security: bounded inputs, malformed imports, recursive modules, program budgets, no host commands/files/network, redacted credentials.

## Test progression and release policy
Run small deterministic native and integration tests first; then dedicated creative labs for exhaustive content and negative cases; then fresh survival through mandatory progression without injected resources; then actual exported binary with save/exit/relaunch/reload; then graphical interaction, screenshots and hardware coverage; then independent review. For each failure reproduce on exact source, establish cause, add test that fails pre-fix when practical, fix minimally, rebuild, re-run failed and relevant regressions, record handoff. Do not weaken meaningful assertion/tolerance to produce pass. If requirements change, record approval and new expectation. Preserve logs of failures and fixes. Benchmark 100/500/1000 active components and realistic mixed workloads; compare identical hardware/settings; note CPU/GPU, frame p50/p95/p99, memory, solver duration, actual throughput. Server Intel graphics limitations and missing previous RTX 5060 evidence remain limitations until tested.

## Templates
Use LEDGER_TEMPLATE.csv for one row per requirement/test. Use explicit severity P0 critical (source loss/crash/corruption/duplication/mandatory progression), P1 mandatory function failure, P2 usability, P3 optimization/maintainability, P4 future proposal. Release classifications: VERIFIED, RELEASE CANDIDATE, DEVELOPMENT BUILD, PARTIAL, INCOMPLETE, BLOCKED. Mandatory failures, blocked or not-run gate prevent VERIFIED. Human playtest is a separate category and 1.0 policy needs Founder signoff if absent. Never guarantee absence of unknown bugs. Record exact release path and SHA-256.
