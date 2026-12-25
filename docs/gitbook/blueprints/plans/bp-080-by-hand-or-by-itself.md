# BP-080 By hand or by itself

Who may tell a machine what to do: the panel or the program, never both.

| | |
|---|---|
| Identifier | `BP-080` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Input module](../../items/electronics/plc_inputs.md), [Output module](../../items/electronics/plc_outputs.md), [Operator screen](../../items/electronics/hmi_panel.md) |

## What it is good for

- Every machine that has to be looked after

## Limits

Changing over stops the machine first, so nothing starts by surprise. STOP beats both.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in AUTO_WANTS 1.1
in STOP 1.2
out REQUEST 2.1
switch AUTO "By itself"
key GO "Start by hand"
key HALT "Stop by hand"
bit HAND
bit REST
CHANGED pulse 1s if rise(AUTO) | fall(AUTO)
HAND = (GO | HAND) & !HALT & !AUTO & !STOP & !CHANGED
REST = STOP | CHANGED
REQUEST = !REST & (AUTO & AUTO_WANTS | HAND)
lamp REQUEST "Asked to run"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **By hand**
  `GO^ REQUEST?1 AUTO_WANTS=1 HALT^ REQUEST?0`
- **By itself**
  `AUTO=1 wait=2 REQUEST?0 AUTO_WANTS=1 REQUEST?1 GO^ AUTO_WANTS=0 REQUEST?0`
- **Changing over stops**
  `GO^ REQUEST?1 AUTO=1 REQUEST?0 wait=2 REQUEST?0 AUTO=0 wait=2 REQUEST?0`
- **Stop**
  `AUTO=1 AUTO_WANTS=1 wait=2 REQUEST?1 STOP=1 REQUEST?0`

[All plans](README.md)
