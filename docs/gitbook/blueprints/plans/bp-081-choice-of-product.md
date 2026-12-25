# BP-081 Choice of product

Chooses one of up to four products, only one that is allowed and only while the machine is empty.

| | |
|---|---|
| Identifier | `BP-081` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Input module](../../items/electronics/plc_inputs.md), [Output module](../../items/electronics/plc_outputs.md), [Item reader](../../items/electronics/item_reader.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Which of four machines or lines works

## Limits

ALLOWED0 to 3 come from switches or from other machines. A product that is not allowed is refused and says so. The choice does not change while READY is low.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in ALLOWED0 1.1
in ALLOWED1 1.2
in ALLOWED2 1.3
in ALLOWED3 1.4
in READY 1.5
out MAKE0 2.1
out MAKE1 2.2
out MAKE2 2.3
out MAKE3 2.4
set PRODUCT 0..4 = 0 "Product, 0 for none"
num NOW
bit REFUSED
bit MAY
MAY = PRODUCT == 0 | PRODUCT == 1 & ALLOWED0 | PRODUCT == 2 & ALLOWED1 | PRODUCT == 3 & ALLOWED2 | PRODUCT == 4 & ALLOWED3
NOW = PRODUCT if MAY & READY
REFUSED = !MAY
MAKE0 = NOW == 1 & ALLOWED0
MAKE1 = NOW == 2 & ALLOWED1
MAKE2 = NOW == 3 & ALLOWED2
MAKE3 = NOW == 4 & ALLOWED3
lamp REFUSED "Not allowed"
show NOW "Makes"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Changes when empty**
  `READY=1 ALLOWED0=1 ALLOWED2=1 PRODUCT=1 MAKE0?1 READY=0 PRODUCT=3 MAKE0?1 MAKE2?0 READY=1 MAKE2?1 MAKE0?0`
- **Refused**
  `READY=1 ALLOWED0=1 PRODUCT=1 PRODUCT=2 REFUSED?1 MAKE1?0 MAKE0?1`
- **Permission goes**
  `READY=1 ALLOWED0=1 PRODUCT=1 MAKE0?1 ALLOWED0=0 MAKE0?0`

[All plans](README.md)
