# Industrial data cables

- Every controller, computer, hub and monitoring station has a data socket. A **data cable** joins two of them, up to 24 m.
- Each gets an address by itself. Its page shows it.
- `OUT 13` says to whom, 0 is for all; `OUT 12` sends a byte. `IN 13` tells how many wait, `IN 12` takes one.
- 60 m of cable is the end for a byte. A **data hub** with 230 V makes it fresh again and joins up to 16 cables.
- 200 bytes a second for everything that hangs together.

**A message** as all programs of the book send it: 255, then one byte for each measurement.

**Monitoring station:** give each line a name and a scale, choose how often it is written down, look at the curve, send orders. A line that has been quiet for ten seconds is marked.
