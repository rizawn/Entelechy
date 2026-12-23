# Fluid networks

| Question | Evidence | Result |
|---|---|---|
| Wide steam main against pipe, three cells, 2 s | 27.7 kJ against 4.6 kJ | PASS |
| Isolation valve shuts a main | `test_isolation_valve_shuts_a_main` | PASS |
| Check valve one way, drain valve empties, meter reads | `test_era2_heat` | PASS after D-001, D-002 |
| Steam hose alone joins two lines | `test_steam_hose_bridges_a_gap` | PASS |
| Lines cut and joined again at random: no litre lost or made | `test_audit_stress`, seeds 1 to 4 | PASS |
| Lips on the model are where the simulation connects | `test_steam :: test_belts_dock_to_every_machine`, ports in 4 directions | PASS |
| Wrong ports do not join | `test_steam :: test_wrong_ports_do_not_join` | PASS |
| Line cut in the middle: the mill stops; mended: it runs | lake to mill, `recovery`, 8 checks | PASS |
