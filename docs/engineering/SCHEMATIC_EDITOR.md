# The page Drawing

`scripts/ui/sheet_page.gd` decides, `sheet_edit.gd` does, `sheet_canvas.gd` draws. `sheet_edit.gd` needs no window, so everything one can do to a drawing is tested without one.

| Can | How |
|---|---|
| Place | parts, single gates, blueprints, own modules, ports |
| Join | pin to pin, or give two nets one name |
| Move, turn, copy, delete | one part or all inside a frame |
| Take back | 60 steps and forward again |
| Set out | the page places parts by how the signal goes and draws the lines anew |
| Look | wheel zooms, drag moves; a click on a net lights up all of it |
| Try | with current on, nets show their level and volts |
| Check | findings with the part they are about; a click goes there |

A drawing costs no parts. Parts are used up when something is made.

## Lines

`sheet_lines.gd` finds ways out of a pin, round parts, and not on top of other nets. It tries a handful per line and takes the one that disturbs least. Nets that would cross the whole sheet are written as names instead. Neither changes the circuit: a net is what `n` says, never what a line looks like. Two lines that cross are not joined.

## What it does not do

No free text on the sheet, no buses drawn as one thick line, no curved lines. Notes stand beside the drawing.
