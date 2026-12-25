# Transformers

**Status: available**, from stage 24. For alternating current only.

A transformer trades volts for amperes. Twice the volts on one side means half the amperes there. The watts stay the same, less a few per cent.

| Transformer | From | To | Size |
|---|---|---|---|
| Control | 230 V | 24 V | 200 VA |
| Lighting | 400 V, two wires | 230 V | 3 kVA |
| Step-up | 400 V, three wires | 3300 V | 15 kVA |
| Step-down | 3300 V | 400 V | 15 kVA |
| Pole | 3300 V | 400 V | 4 kVA |

**Why 3300 V.** The loss in a cable grows with the square of the amperes. In our test line of 71 m the same load lost 2.69 W in all three wires together at 400 V and 0.07 W at 3300 V.

- The three big ones need an **earth rod** within 4 m. Without it they stay off and say so.
- Tie each cable to the right side: `[T]` chooses the posts, the panel names the volts of each pair.
- A transformer that carries more than its size gets hot and burns out.
- Every link of the chain costs a little voltage: a long line at full load arrives with less than it left with.
