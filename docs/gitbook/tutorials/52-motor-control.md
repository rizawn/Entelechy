# Motor control

**Speed by a level.** Blueprint: [BP-022](../blueprints/core/bp-022-pulse-width-motor-control.md).

1. Direct current for a **motor drive**, and behind it an industrial motor.
2. Level sensor of a tank to 1 (SPEED). KEY1 to 2 (ENABLE).
3. 4 (SMOOTH) to S of the drive, minus of the housing to 0 of the drive.
4. The fuller the tank, the faster the motor. ENABLE off: it stands.

A motor up to a few watts can hang on the board itself, between plus and 5 (MOTOR).

**Both ways.** Blueprint: [BP-021](../blueprints/core/bp-021-direction-control.md), contacts "K1 forward, K2 back". Two contactors, one of them with the poles crossed. Between one way and the other the board waits, and both keys at once stop the motor and light FAULT. Never for a pump: it may turn one way only.

**Too much current.** Blueprint: [BP-023](../blueprints/core/bp-023-protection-monitor.md). Current sensor to 2, voltage sensor to 1, TRIP_REQUEST to STOP of a machine interface. It waits a second, because a starting motor takes more for a moment. After a trip it holds until RESET. The breaker stays where it is.
