# Prints that are proved, or tested

The calculator reads every `*.json` here (`gen/gen.mjs` puts the rows with `"on": true` into `calc/data.json` as `prints`). For a
request that such a row answers it hands out the row's file unchanged, in the row's number of copies. Every other request goes to the
generator. One file for each recipe: `silicon.json`, `graphite-press.json`, ... All rows of a file have the same `product` and
`recipes`, and no other file has them. Adding a file is enough, no code changes.

A row answers a request for one product alone on Serpulo, without overdrive, input vault or generators, made by exactly the
row's recipes from supplied raw inputs, for more than `above` and up to `upTo`. Rates are compared as exact fractions.

| field | meaning |
| --- | --- |
| `planet`, `game` | `serpulo`; the game version the row is about. On any other version it only counts as tested |
| `product`, `recipes` | names as in `calc/data.json` (`recipes[].key`), all recipes that run inside the print |
| `above`, `upTo` | the range, in items (or units of liquid, or units) a second for all copies together: `"0"`, `"3/2"`, `"4.5"` |
| `copies` | how many separate copies serve the whole range. Another number of copies is another row |
| `on` | `true`: the calculator offers it. `false`: the row is only kept here, and the generator answers |
| `status` | `"proved best"`, `"proved to keep the rate"` or `"tested"`, as below |
| `runs` | that the print keeps its rate: `{"proved": "FILE.bend LAW"}` or `{"open": "what is missing, or how it was tested"}` |
| `best` | that no other print has a lower score, or the same with fewer copies: the same two forms |
| `cheapest` | that none of the same score and copies costs less: the same two forms |
| `without` | blocks that the size limit leaves out, each with the reason why they can't win: `{"power-node-large": "one of those and a smelter already fill 8 tiles"}`. With an empty reason the calculator says that the proof is only about blueprints without that block. Leave the field out when nothing is missing |
| `print` | a fixture in the format of `tests/fixtures/banks`; an inlet may have `liquid` for `item`, an outlet an `item` other than the product. `want` and the rates are for one copy |
| `file` | the .msch file in base64 |

**Status.**

| `status` | needs | the calculator says |
| --- | --- | --- |
| `proved best` | laws in `runs` and `best` | Proved the best |
| `proved to keep the rate` | a law in `runs` | Proved to keep its rate, not proved the best |
| `tested` | no law; say in `runs` how it was tested | Tested |
| no row | | Not proved |

A law counts when `bend FILE --verdict` printed ALL PROOFS CHECK and none of its arguments is an open fact. `gen/prints.mjs` stops
the build when a status says more than the row's laws, when two rows overlap or when a file mixes recipes.

**To add a row,** `node explore/wiring/row.mjs FIXTURE.json [FILE.msch]` prints its `print` and `file` (needs `build/data.json`). Give
it the bytes that your law is about, if there is one. Then fill in the other fields, with `"on": false` until it is to be offered.
A bridge or phase conveyor (or its conduit) without a link must be stored as linked to nowhere, as `row.mjs` does; `model/WiringBytes.bend`
shows how a law can be about such a file.

`tests/prints.test.mjs` checks that a proved law exists and has no argument known to be open, and that
the file holds the print. The build stops if a print needs power and has no power node of its own, small or large.
