# S01 — Manual limits, native mechanical power and source combining

## Baseline
Audit actual C17 source and bridge. Do not replace with GDScript calculations. Preserve documented 40 N·m stall / 75 RPM unloaded hand-crank and ~79 W maximum if code agrees. With linear torque-speed curve, P=Tω, optimum 37.5 RPM and 20 N·m ≈78.5 W. A gear ratio changes the tradeoff, not energy budget. Existing test reported crank+sawmill+assembler at 36.4 RPM, 9 timber/min and 3 walls/min; adding second assembler remained 3 walls/min at 19.5 RPM; gear pair gave 4 walls/min at 22.7 RPM. Reproduce and label any differences.

## Source behavior and diagnostics
Define source model per existing source (hand, waterwheel, steam crank, engine, pilot motor), supported signed rotation, stall torque, no-load speed, allocated energy budget, losses. Each tick integrate native net torque and inertia. Hand cranking requires held action and one player; mini workbench crank is same human capability and cannot simultaneously power another independent source. Shaft/friction/gear loss, loads and minimum operating speed determine how many machines move. Show current RPM, torque, power delivered, peak available, load demand, limiting source and bottleneck. No hard cap of two machines; 1–2 is a tuning example only. At stall, torque may exist while useful power is zero. Flywheel energy is finite. Never multiply power by gear ratio.

## Multi-source expansion
Existing graph supports tree/one source. Implement multiple compatible sources on a tree only; do not promise arbitrary closed mechanical loops. Map each shaft section to common angular coordinate with ratio/sign, transform source torque and load torque consistently with efficiency; sum bounded compatible source contributions, evaluate per-source work, distribute only actual consumed energy. Use fixed 60 Hz, preserve state on topology rebuild. Reject incompatible rotations, unsupported overconstrained paths, sources beyond configured bounds with actionable diagnostics; isolate via clutch. No silently clipping topology or duplicating source budget. If algorithm cannot safely support multi-source, keep one source and mark this requirement partial; never fake.

## Balance cases (fictional game targets)
| Source | Proposed ceiling | Notes |
|---|---:|---|
| Existing crank | ~79 W peak | verify existing curve; source only while player operates |
| Existing waterwheel | measured flow dependent | no fixed cap invented from docs |
| Steam crank | 200 W | steam allocation and torque curve can reduce actual |
| Larger steam engine | 480 W | 20% of 2400 W usable steam at nominal conditions |
| Small dynamo | 320 W electrical | <=75% actual mechanical work |
| Pilot motor | <=75% electrical input | no extra energy on motor-generator loop |

Tune game balance based on logged actual machine loads. Proposed source capacities must never override available steam or electrical input. Test single source with unloaded shaft, one/two/three loads, correct and wrong ratios, two sources on branched tree, clutch disconnection, reverse/invalid cases, no load/free spin, released crank, blocked machine, reload. Record measured power and throughput. Benchmarks must identify whether demand is power-limited, torque-limited or logistics-limited.
