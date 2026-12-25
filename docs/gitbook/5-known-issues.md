# Known issues

- **Known limitation:** not yet played or listened to by a person. All checks are scripts.
- **Basic:** railway signals. They show what the contacts you wire tell them. There is no built-in block system, no timetable, no derailing.
- **Deferred:** dams and pumped storage, because every lake has the same water level. Steam locomotives, passenger cars.
- **Known limitation:** current is worked out as a steady state: no switching sparks, no harmonics. Alternators on one line count as in phase.
- **Known limitation:** the game does not model earth faults or electric shock. An earth rod is a building rule for 3300 V.
- **Known limitation:** electronics leave out noise, change with temperature and the capacitance of junctions. A board that swings faster than the game can follow says so.
- **Known limitation:** the processor of a computer is not worked out gate by gate. You build its parts from gates as tasks; the machine itself runs instructions.
- **Known limitation:** a drawing is judged at 10 V and at 20 degrees unless its test says otherwise. Drift and noise do not exist.
- **Known limitation:** the page Logic finds a short circuit for a table, not surely the shortest, and only up to a certain number of inputs.
- **Known limitation:** a hundred controllers that all compute at once take more time than a small PC has. They fall behind and say so; at rest they cost nearly nothing.
- **Basic:** a pump that is switched off runs on for ten to twenty seconds by its flywheel.
- **Planned:** more industrial blueprints, for 0.7.5. Sequence controllers, robots and warehouses that run themselves: later than that.
- **Not supported:** an operating system, files, colour or sound of a computer, radio, variable capacitors, a network outside of the game.
- **Basic:** the bench has no undo. Taking a part off gives it back.
- **Known limitation:** loops of shafts are refused.
- **Known limitation:** water and steam have no pipe friction and boilers do not explode. A boiler that is too full closes its damper or blows off.
- **Known limitation:** soil is one kind of material. There are no soil layers, and ground cannot be shaped under buildings.
- **Known limitation:** concrete does not crack, and weather does not change its curing.
- **Known limitation:** goods put from crate to crate by an arm count again for the goal "products put into crates".
- **Known limitation:** English only, no gamepad, tested on two PCs, one with an RTX 5060 and one with Intel Iris Xe graphics. AMD graphics were never tried.
- **Known limitation:** no progress for the time the game was closed.

The full list is in the known-issues report of the release.
