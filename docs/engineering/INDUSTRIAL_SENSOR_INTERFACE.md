# What a board can see

All of it is read from the running simulation, none of it is made up for the board.

## Sensors that give a voltage

Level, temperature, pressure, speed, flow, voltage, current (`el_sensors.gd`, Era IV). 1 V is nothing, 9 V is the end of the scale, and the scale can be set (`T`). **0 V means that the sensor is cut off.** Every blueprint for control tells "empty" from "no sensor": that is what the volt at the bottom is for.

## Machine interface

It stands against a machine or belt and tells five things at 10 V:

| Post | High when |
|---|---|
| RUN | it works at this moment |
| FAULT | its protection tripped, its tool is worn out, or it has had everything it needs for 5 s and still stands |
| INPUT | all it takes for one more run is there |
| SPACE | there is room for what it makes |
| DONE | a pulse of a tenth of a second for each piece, with a tenth between two, so that each can be counted |

A machine that is held by a board is not at fault. Pieces that come faster than five a second wait and are told later, up to 99.

## Item reader

Against a belt or a route gate. VALID: a piece is there. CLASS0, CLASS1: which of three chosen things it is, 0 for any other. MOVE: the belt runs. SPACE: there is room ahead.

## Operator panel

Four keys, each stays or springs back after half a second.

## Levels

Below 3 V is a no, above 6 V is a yes. In between a device does nothing it would not do without a signal. What a device gives goes through 100 ohm, so a short circuit harms neither side but shows in the volts.
