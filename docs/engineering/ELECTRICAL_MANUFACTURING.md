# Making electrical parts

```
copper wire + varnish ─ magnet wire ─┬─ electromagnet ─ relay, contactor
steel sheet + varnish ─ electrical sheet ─ laminated core ─┼─ wound stator ─ motor, generator
                                                           └─ transformer coil ─ transformers
copper bar + tin + springs ─ contact tips ─ switches, relays, breakers
slag + coke ─ lead ─ lead plates + electrolyte ─ sealed cell ─ bank, rack
fireclay + silica sand ─ porcelain ─ overhead line
```

Every recipe can be made by hand at a bench with tools, and most also in a machine: wire mill, coil winder, press, and the third assembler. The machine ways give more pieces for the same material.

The whole list is generated: [ERA_III_RECIPE_INDEX](ERA_III_RECIPE_INDEX.md). `tests/test_audit.gd` proves that each item has a way to be made from things of its own stage or earlier, and something that uses it.
