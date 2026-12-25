# An automatic water pump by program

1. A tank, a pump that fills it, an induction motor on the pump.
2. **Pump controller** near the tank, 24 V to L and N.
3. **Level sensor** at the side of the tank. Sensor cable from its +, -, S to +, -, 1 of the controller.
4. The line of the motor goes through K1 and K1' of the controller. Leave the emergency stop and the breaker where they are.
5. The controller leaves the works with "Keep a tank full": on below 25 %, off above 90 %.
6. Open the drain. At a quarter the pump starts, at nine tenths it stops.
7. **Other limits:** click the controller, change `LOW` and `HIGH`. A level of x percent is 25.5 + 2.04 times x.
8. Pull the sensor cable off. The pump stops. That was on purpose: look for `DEAD` in the program.

With a motor drive between line and a direct current motor, and post 7 at its S, the pump runs softly up and down.
