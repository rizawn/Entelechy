# Boards at work

## Where a board lives

- **Electronics housing** (Era IV): one board, 12 screws, 4 relay contacts, 12 to 60 V.
- **Control rack**: four boards on one backplane. Lines 1 to 12 run past all of them. At first each screw is led to the line of its own number; any can be led to another line or to none. Everything in the rack is one circuit on one solver, so boards talk without a delay, and two outputs on one line fight, as they would on copper.
- **Signal terminal** and **bus cable** bring lines from one place to another.

## A control, from end to end

```
tank -> level sensor -> 1..9 V -> board -> relay module -> contact -> line of the pump -> motor -> shaft -> pump -> water -> tank
```

Every arrow is a part of the simulation. Cut any of them and what comes behind stands still. The survival play cuts the line that feeds a hall, takes sensors away, shuts valves and looks at what happens; `test_era5_control` does the same for each of BP-024 to BP-030.

## How the blueprints fail

| What goes wrong | What the board does |
|---|---|
| Sensor cut off or without current | below 0.5 V: stops, reports |
| Supply gone and back | begins at rest; a latch with a start circuit comes up "off" |
| Pump runs, nothing flows | BP-025 stops after five seconds and holds until a person looks |
| Both ways at once | BP-021 stops the motor and waits between one way and the other |
| Goal reached, or too many pieces | BP-030 stays at its number; it does not begin again by itself |

## Cost

A board at rest is not worked out again until something at its screws, its warmth or its light changes; it goes on paying for what it takes (D-032). A board with a clock, a motor, a program or a hot part never rests. A hundred boards at rest take about as long as a dozen that compute. A board that cannot keep up says "RUNS BEHIND" and by how much.

## Several plants

A plan (`scripts/core/blueprints.gd`) keeps devices, their settings, cables and the name of the board in each housing. Built again, it puts the boards in when the bag has them.
