# Industrial interfaces

**Status: available**, panel, tower and terminal from stage 39 and 40, the others from stage 41, the route gate from 42.

A board thinks in 0 and 10 V. These stand between it and the works. Each one gets + and - from a housing or a rack.

| Device | Gives to the board | Takes from the board |
|---|---|---|
| Operator panel | KEY 1 to 4 | LAMP 1 to 4 |
| Signal tower | - | GREEN, YELLOW, RED, HORN |
| Machine interface | RUN, FAULT, INPUT, SPACE, DONE | ENABLE, STOP |
| Item reader | VALID, CLASS 0 and 1, MOVE, SPACE | - |
| Route gate | READY 1 to 3 | ROUTE 0 and 1 |
| Sensors of Era III and IV | 1 to 9 V | - |
| Relay module on the board | - | K1 to K4, 10 A |
| Motor drive | - | S, 0 to 10 V |

**Machine interface.** Put it against a machine or belt.

![Machine interface](../img5/device_interface.png)

| | |
|---|---|
| Automatic | works while ENABLE is high and STOP is low; a cut cable holds it |
| By hand | works whatever the board says |
| Off | is held |

DONE goes high for a tenth of a second for every piece made: twelve pieces from one run are twelve pulses.

**Item reader.** Put it against a belt or a route gate and choose three things. CLASS is 1, 2 or 3 for them and 0 for anything else.

**Keys** stay down or spring back; set it on the panel itself.

**Cables:** a sensor cable has three cores, a bus cable five, a control wire one. A **signal terminal** splits and joins them. Boards in two housings that talk to each other need their minus joined too.

**The control rack** holds four boards. Line 1 to 12 of its backplane joins the same screw of all of them; any screw can be led to another line or to none. K1 to K4 are shared out in order.

![Control rack](../img5/device_rack.png)
