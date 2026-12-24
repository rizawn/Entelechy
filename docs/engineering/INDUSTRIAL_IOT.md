# Data cables and monitoring

`scripts/electronics/data_net.gd`

- Whoever hangs on a data cable has an address from 1 to 250 and may send single bytes to another address, or to 0 for all.
- A byte is good for 60 m of cable, through any number of controllers. A data hub with current sends it on as fresh as it came and joins up to 16 cables.
- Everything that hangs together shares 200 bytes a second. Each receiver keeps 64 bytes; what does not fit is lost.
- Cables carry no power. A cut cable, a dead hub and a controller without current stop the bytes.

**The words the book uses:** 255 begins a message, then one byte for each measurement, 0 to 254. An order is a single byte; what it means is up to the program that reads it. In the book 1 releases and 0 stops.

## Monitoring station

Shows the last measurement of every line that came, with the name and scale the player gives it, says when a line has been quiet for ten seconds, writes down 200 points of each at 1, 5, 30 or 300 seconds and sends orders. It measures nothing itself: without a controller that sends there is nothing to see.

## Limits

No broadcast storm can grow: queues are bounded and a net carries 20 bytes in a step. No message leaves the game. Histories are part of the save and have a fixed length ([test_era4_audit.gd](../../entelechy/tests/test_era4_audit.gd)).
