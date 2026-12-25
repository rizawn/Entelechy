# Planned blueprints for 0.7.5

**All of it is planned. None of it is in 0.7.0**, no item, recipe or stage of the game names it, and it is not counted anywhere as shipped.

## Rules for new ones

- Numbers go on from **BP-031**. A number is never used twice, also not when a plan is dropped.
- A blueprint is data: an entry in a book with settings, text of the drawing, limits and tests ([BLUEPRINT_ENGINE](../../engineering/BLUEPRINT_ENGINE.md)). The solver, the board engine, orders, saves and the pages stay as they are.
- It has to pass the same standard ([BLUEPRINT_VALIDATION_STANDARD](../../engineering/BLUEPRINT_VALIDATION_STANDARD.md)), and one that runs a machine has to run it in a test with real machines.
- It has to fit a housing: 12 screws, 4 relay contacts, 100 parts, 160 on a reinforced board. What does not is a module.

## Proposals

"Built from" names blueprints of 0.7.0. Work: small is an evening of the kind BP-006 took, middle like BP-023, large like BP-026.

| No. | Family | What for | Built from | Sensors | Moves | Needs to be made | Missing for it | Work | Stage |
|---|---|---|---|---|---|---|---|---|---|
| BP-031 | Logic: selector 4 to 1 | one display or one board for four sources | BP-009 | - | - | any board | - | small | 40 |
| BP-032 | Logic: first of four | which of four callers is served, the lowest number first | BP-003, BP-004 | - | - | any board | - | small | 40 |
| BP-033 | Sums: adder and subtractor | stock left, difference of two counts, with a sign | BP-005, BP-007 | - | - | fibreglass | - | small | 40 |
| BP-034 | Sums: between two limits | sort by number, good or not good | BP-008 | - | - | fibreglass | - | small | 40 |
| BP-035 | Memory: shift register | remembers what went past the last four places of a belt | BP-012 or chip `ic_shift` | item reader | - | fibreglass | - | small | 40 |
| BP-036 | Memory: table of sixteen numbers | a recipe or a route for each kind of piece | chip `ic_memory` | - | - | fibreglass | keys to fill it in | middle | 41 |
| BP-037 | Time: timer | waits before it switches on, before it switches off, or gives one pulse | BP-018 | - | relay | any board | - | small | 40 |
| BP-038 | Time: watchdog | a sign of life has to come every few seconds, or it stops the machine | BP-037 | machine interface | interface | any board | BP-037 | small | 41 |
| BP-039 | Interlock: first fault | which of four alarms came first, held until somebody looks | BP-011 | any | tower | fibreglass | - | middle | 41 |
| BP-040 | Interlock: permit chain | starts only when all guards are good; after one was not, somebody has to start again | BP-011, BP-003 | any | relay, interface | fibreglass | - | small | 41 |
| BP-041 | Motors: start in turn | three motors one after the other, so that the line does not break down after a power cut | BP-037 | voltage sensor | 3 relays | fibreglass | BP-037 | middle | 41 |
| BP-042 | Motors: speed regulator | holds the speed when the load changes | amplifiers | speed sensor | motor drive | fibreglass | - | large, has to settle without swinging | 42 |
| BP-043 | Water: two pumps in turn | wears both alike; the second helps when one is not enough or fails | BP-024, BP-012 | level, flow | 2 relays | reinforced | - | large | 42 |
| BP-044 | Water: level regulator | the pump runs as fast as water is taken, not on and off | BP-042 | level sensor | motor drive | fibreglass | BP-042 | middle | 42 |
| BP-045 | Power: load shedder | takes off the least important lines first when the voltage sinks and brings them back one by one | BP-018, BP-037 | voltage sensor | 3 relays | reinforced | BP-037 | middle | 41 |
| BP-046 | Power: battery keeper | charges between two limits, cuts the load off before the battery is ruined | BP-018 | voltage, current | 2 relays | fibreglass | - | middle | 41 |
| BP-047 | Making: stock keeper | counts in and out and makes the machine work when stock is under a limit | up and down counter | item reader, interface | interface | reinforced | a counter that counts both ways | large | 42 |
| BP-048 | Making: ratio feeder | two of this for one of that into one machine | BP-014, BP-010 | item reader | route gate or 2 interfaces | fibreglass | - | middle | 42 |
| BP-049 | Transport: merge in turn | two belts into one, neither starves | BP-012 | 2 item readers | 2 interfaces | fibreglass | - | middle | 42 |
| BP-050 | Transport: loading gate | lets so many pieces through to a station or crate and shuts | BP-030 | item reader | route gate | fibreglass | - | middle | 42 |
| BP-051 | Lines: sender | four bits over one wire and a clock | BP-037, shift register | - | - | fibreglass | BP-035 | middle | 42 |
| BP-052 | Lines: receiver | takes them in again, and notices when nothing comes | BP-035, BP-038 | - | - | fibreglass | BP-035, BP-038 | middle | 42 |
| BP-053 | Watch: alarm with a key | blinks and sounds until somebody has seen it, stays lit until it is over | BP-011, a clock | any | tower | fibreglass | - | small | 41 |
| BP-054 | Watch: tally | counts pieces and shows the number on figures | BP-014, chip `ic_display_decoder`, figures | interface, reader | figures on the board | fibreglass | - | middle | 41 |

## What the engine needs for them

| Wish | Why | Work |
|---|---|---|
| Families in the library | 54 blueprints want more order than six levels | small |
| A blueprint may name chips whose program it fills in | BP-036 | middle, and `Sheet.read` has to check the text |
| A longer test with a load that reacts | BP-042 and BP-044 have to be judged by how they settle | middle |

None of these is begun in 0.7.0.
