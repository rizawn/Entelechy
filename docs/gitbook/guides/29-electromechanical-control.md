# Electromechanical control

**Status: available**, from stage 25.

A coil pulls, a contact moves. With that, a small current switches a big one, and a machine can start another one. There are no computers in this era; you wire the logic.

| Want | Wire |
|---|---|
| A **and** B | two closing contacts in series |
| A **or** B | two closing contacts in parallel |
| **not** A | an opening contact |
| remember | a contactor that feeds its own coil through its contact 13-14, or a latching relay |
| wait | a time relay, 2 to 10 seconds |

**Contact numbers:** a coil lies between A1 and A2. 13-14 closes when it pulls, 21-22 opens. A changeover leads 11 to 14 when worked and to 12 at rest.

**Pick and drop:** a coil pulls at 70 % of its volts and holds down to 35 %, so it does not chatter when the line sags a little. Two are stricter: the transfer switch pulls at 85 % and lets go at 75 %, the load shedder at 90 and 82 %.

| Switch | Stands against | [T] sets | Lets go at |
|---|---|---|---|
| Float switch | tank | 95, 75, 50, 25 % full | 30 % of that |
| Pressure switch | boiler, steam line | 80, 60, 40, 20 % | 70 % of that |
| Temperature switch | furnace, kiln, boiler | 1000, 1200, 1400, 80 °C | 90 % of that |
| Speed switch | turning machine | 60, 120, 180, 240 rpm | 85 % of that |
| Limit switch | belt, crate, rail | something is there | when it is gone |

**Motor circuit:** power goes breaker → contactor → overload relay → motor. Control goes 230 V → emergency stop → overload contact 95-96 → coil A1, and from A2 back.

The **control cabinet** has a board like the workstation and twelve posts to the outside. A blueprint copies it with all its wires.
