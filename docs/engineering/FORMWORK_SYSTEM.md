# Formwork

`Concrete.formwork(kind, cells, level)` is the only place that says what a shape needs, and the same list is given back.

| Shape | Panels | Corners | Supports |
|---|---|---|---|
| Area | open sides of the cells | 4 | cells / 4, rounded up, if a metre deep or upstairs |
| Line | 2 a cell | 2 | cells / 2, rounded up |
| Piece | 2 | 2 | 1 |

Giving a site up returns formwork, cages and concrete as long as it has not been smoothed.
