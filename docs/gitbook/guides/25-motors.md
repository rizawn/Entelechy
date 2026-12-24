# Motors

**Status: available**, from stage 22.

| Motor | Current | Volts | Watts | Character |
|---|---|---|---|---|
| Direct current motor | direct | 120 | 500 | strong from standstill, slows down under load |
| Heavy direct current motor | direct | 120 | 2000 | the same for mills |
| Induction motor | one phase | 230 | 750 | no brushes, keeps near 150 rpm |
| Three-phase motor | three phases | 400 | 3000 | needs all three wires |
| Great three-phase motor | three phases | 400 | 7500 | for a whole line shaft |

**Starting.** A motor at rest has nothing to push back with, so it draws several times its rated current until it turns. A line that is already full sags at that moment. Start heavy machines one after the other.

**Slip.** An induction motor runs a little slower than the field. The more it has to pull, the more it lags. Past its best torque it falls back and stalls.

**Low voltage.** The torque of an induction motor falls with the square of the volts: at 70 % of the volts half the torque is left. Then it draws more current, gets hot and may burn out. An overload relay stops it before that.

**Turning the other way:** swap the two wires of a direct current motor, or any two of the three wires of a three-phase motor.

**Burnt out:** click the motor with a copper coil in the bag.

A **motor kit** gives an older machine a motor in place, without building it anew. See [Electrification](30-industrial-electrification.md).
