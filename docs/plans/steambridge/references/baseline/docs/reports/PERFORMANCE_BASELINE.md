

## RC1 | 2026-12-22 (supersedes earlier status)
Ryzen AI 7 350, RTX 5060 Laptop, Windows. Canonical Godot 4.7.2 Forward+ D3D12, VSync requested, survival seed 20260101, 5 machines. Windowed smoke starts at 1280x720 and resizes for layout checks. Across 15 engine reporting intervals including screenshots, mean 132.9 FPS (54 to 165), mean reported frame cost 8.80 ms, interval SD 4.30 ms. These are interval averages, not individual frame percentiles or standalone FPS.

Headless perf.gd, seed 7 creative, 10 cycles in about 8 seconds. Mean blocking load for three diagonal jumps (+512, -512, origin) 423.5 ms combined including generation, five placements 22.57 ms, 600 idle simulation advances 6.75 ms, save 4.08 ms, Continue with blocking load 60.81 ms. Each reload restored 5 machines and 21 chunks before removal. Forced synchronous loading dominates. Normal traversal uses budgeted updates. No separate generation timing or long-term leak claim.

Standalone Release survival 4242, 57 chunks, 5 machines. Log 02:42:15 to 02:51:07 WIB. Atlas sampled about 423 MB playing, peak 613 MB, 661 CPU seconds across threads. Standalone resolution and continuous CPU utilization not recorded.
