# What a board can move

A board gives 10 V and little current. Everything below needs its own power besides: a signal never replaces it.

| Way | For | What it does |
|---|---|---|
| Relay module, K1 to K4 of a housing or rack | pumps, fans, arms, lamps, contactors | closes a real contact in the line of the machine. No current in the line, nothing moves |
| Machine interface, ENABLE and STOP | machines and belts | holds the machine or lets it work |
| Route gate, ROUTE0 and ROUTE1 | goods | sends the piece in it left, ahead or right |
| S of a motor drive | motors | 0 to 10 V is nothing to full speed |
| Plus and an output | small motors, lamps | straight from the board, up to what its parts stand |
| Signal tower, lamps of a panel | people | show and sound |

## The interface can only hold

`ElGadgets.allows`: a machine may work when its interface has current, ENABLE is high **and** STOP is low. No current, a cut wire or a level that is neither: held. A key on it chooses

- **Automatic**: the board decides;
- **By hand**: nothing holds it, as if there were no interface;
- **Off**: held, whatever the board says.

It never makes a machine work that lacks power, material or room. `Processing` asks for `halt` beside all the other reasons, so there is no second way round them.

## Protection stays apart

Breakers, relays for overload, safety valves and floats work without a board, and no board can switch them off. BP-023 and BP-026 watch and ask for a stop; they do not replace the breaker or the valve.

## Route gate

It holds one piece. ROUTE is read when the piece has arrived. If the chosen way is full the piece waits; it is never put anywhere else and never lost.
