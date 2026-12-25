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
- **Known limitation:** a whole works is tried on level, empty ground with a power station of its own. What it does beside your other machines, on your current, is seen when it stands there.
- **Known limitation:** trying the campus, BP-250, takes two minutes or more for each test. Turn to another page and the trial stops.
- **Known limitation:** laying out a crowded board by itself takes up to half a minute, and the game waits for it.
- **Known limitation:** a works takes trees and rocks for obstacles. Clear its ground first.
- **Not tested by a person:** everything since 0.7.0 was tried by scripts, without a window and in one. Nobody has played it through.
- **Known limitation:** an arm takes as many pieces as it can lift, up to the number its program names. It feels walls and machines in the way of its tool, not in the way of its elbow.
- **Known limitation:** a program of a controller is checked against its tests on a bench. A machine that behaves otherwise than the test says is not found by it.
- **Known limitation:** a vehicle goes to the next stop on its way and no farther. A program that knows the way leads it on from stop to stop.
- **Known limitation:** a vehicle that is taken off its lane loses what was in its battery. A shelf holds one kind of thing.
- **Known limitation:** curves, bars and columns are drawn when one stands at a screen. On the glass in the world they are letters.
- **Known limitation:** hoses do not burst. Where a relief valve is missing the pump stops at its highest pressure instead.
- **Known limitation:** a part of your own can be made and measured, but no recipe asks for it yet. What a machine of your own costs is counted from its drawing and rounded to whole parts.
- **Known limitation:** an own machine on its stand shows the same picture whatever is in it. It works after its drawing.
- **Not supported:** an operating system, files, colour or sound of a computer, radio, variable capacitors, a network outside of the game.
- **Basic:** the bench has no undo. Taking a part off gives it back.
- **Known limitation:** loops of shafts are refused.
- **Known limitation:** water and steam have no pipe friction and boilers do not explode. A boiler that is too full closes its damper or blows off.
- **Known limitation:** soil is one kind of material. Ground cannot be shaped under buildings, and there are no tunnels.
- **Known limitation:** wet concrete does not set in a store or a wagon.
- **Known limitation:** a world holds at most 4096 parts of buildings (floors, walls, foundations) and 200 000 changed corners of the ground.
- **Known limitation:** concrete does not crack, and weather does not change its curing.
- **Known limitation:** goods put from crate to crate by an arm count again for the goal "products put into crates".
- **Known limitation:** English only, no gamepad, tested on two PCs, one with an RTX 5060 and one with Intel Iris Xe graphics. AMD graphics were never tried.
- **Known limitation:** no progress for the time the game was closed.

The full list is in the known-issues report of the release.
