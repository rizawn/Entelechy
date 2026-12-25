# Format of drawings and designs

## Drawing

```
sheet: {
  parts: [{k, x, y, r, n: {pin: net}, set, text, bits, on, rev, v}],
  ports: [{n, d, s, x, y}]
}
```

| Key | Meaning |
|---|---|
| `k` | a component (`carbon_resistor`), a single gate (`g:nand`), a module (`m:BP-005`, `m:d12`) |
| `x`, `y`, `r` | place in steps of the grid and turn; only looks |
| `n` | which pin hangs on which net. `+` and `-` are the supply everywhere |
| `set`, `text`, `bits`, `on` | value, program or label, switches, closed |
| `rev`, `v` | revision of a module of one's own; settings of an official one |
| port `n`, `d`, `s` | name, `in` / `out` / `io`, screw of the housing, 0 for none |

Ports named `A0`, `A1`, `A2` can be spoken of as one number, `A`.

## Design

```
design: {kind: "sheet", name, cat, of, v, note, tags, fav, used, sheet, tests, revs, next}
revision: {n, fp, sheet, tests, result}
board:  {kind: "board", name, pcb, ok, from, rev, fp}
```

`fp` is a fingerprint (`SheetFlat.mark`): of all parts after opening, their values and what they are joined to. Places, names of nets and notes are not in it.

## File to share

`user://exchange/<name>.json`:

```
{"format": "entelechy-designs", "version": 1, "main": "d12", "designs": {"d12": {...}, "d3": {...}}}
```

It holds the design, every design inside it and the drawing a board was made after.

## Reading

Files and saves are read by the same functions, which take nothing for granted:

- sizes first: 2 MB, 200 parts, 64 ports, 40 revisions, 400 letters of a note;
- unknown kinds of parts, pins that do not exist and names with odd letters are dropped or refused;
- every design gets a new number, so nothing in the library is overwritten;
- drawings come as drafts, and boards are not released: they are tested here before anything is made of them;
- a program in a design is a text for the computer of the game. It is not run by reading, and it cannot reach the PC when it is run later.

If one part of a file is damaged nothing of it is taken, and the library stays as it was. Tested with nonsense, incomplete files, wrong kinds and files of a newer version in `test_era5_sheets :: test_saves_and_files`.
