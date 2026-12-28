# The rows of claude/bend-window2 (c8d7d34) under model/Law.bend

    python3 make.py > slope.cert ; python3 check.py slope.cert     area >= 4.6415 k - 1.04, less 4 for corners

Checked by machine: `check.py` (exact fractions) accepts slope.cert, and accepts window2's bound.cert and
lanes.cert. The verdicts on the rows below come from reading model/Blocks.bend and model/Law.bend, unless a
kernel check is named. They are not Bend proofs. "k" is work in units of a full smelter, so smelters at part
speed only help the bound.

## Rows that fail

| Row | Why | Effect |
| --- | --- | --- |
| `in-DB` (aB >= yB) with `sides-DB` | An unset unloader can hand ore and silicon to a sorter through one side. The row counts that side twice. No whole print that needs this was found; the step is allowed by `distinct` and `chosen` in Blocks.bend. | weakened to aB + nB >= yB: 4.6722 becomes 4.6415 |
| `inlets-coal`, `inlets-sand` as counts of blocks | One block may be several ports. `double_legal` in tests/model/slope.bend: one phase conveyor is the coal inlet and the sand inlet of a legal print. | constant only, see below |
| k = smelters with power | `powered` also counts lit smelters that get nothing. `idle_lit`: 36 tiles, 8 powered, 1 fed. | k has to be smelters that can work |

**Ports.** Each port that is not a belt pointing inwards has a feeder outside. Two ports on one side of one
block would put two feeders on the same tile, which `placed` refuses (`one_side_refused`, kernel check). So
only a block with two outside sides holds two ports: in a box at least 2 wide and high, one of the four
corners. Counting ports as blocks is wrong by at most 4 tiles. If the rows are dropped altogether the slope
is 4.5714.

**Idle smelters.** An idle smelter needs its four tiles and a share of a node, nothing else, so a law with
`powered` can't have a slope much above 4 1/14: large prints of this kind should come close to it (argued, not
built). The limit proved for u can't be stated for `powered`: `idle_lit` is legal, `powered` is 8 and the area 36, less than 4*8 + ceil(4*8/9) + ceil(9/14) = 37
(kernel checks). It delivers under every supply tried, in both timings (test, not proof).

## Rows that hold

| Rows | Reason in the present model |
| --- | --- |
| `nodes` | proved in PortFacts.bend (`reach_most`) |
| `silicon` | no smelter takes silicon |
| `sides-*`, `front-*`, `edge-*`, `count-*`, `head-*` | sides of a tile; a belt gives in front only; an unlinked bridge or phase end takes nothing from beside it, so silicon can't pass over an inlet of that kind; a linked one can take it, and `sides-L` counts it |
| `small-*` | `L.legal`: all inlets of an item but one bring 30 a second (`slack`), and only a phase conveyor carries 30 (`carries`) |
| `coal-*`, `sand-*`, `coal`, `sand` | count only what a smelter burns, so supply above the use doesn't matter |
| `*-Mt`, `*-Mr`, `*-M` | no mass driver moves anything in the model |
| `out-DB`, `ore-DB`, `silicon-DB`, `*-DO`, `*-DS`, `*-X` | as in BOUND.md |
| `need-N`, `three-N`, `three-Us`, `uD` | sides of an unloader |
| `rate-*`, `through-*` | rates read from the constants in Blocks.bend (unloader 11 moves in 60 ticks). For the unloader Slope.bend proves it for any run of one unloader's updates (`pass_most`), not summed over a print. For the other blocks nothing is proved. The slope proved in Slope.bend uses none of these rows. |

lanes.cert (4.7410) also needs one item per store. The law doesn't say that, so it isn't used.

## What the rate rows are worth

`make.py` with rows left out (computed with scipy, no certificate kept):

| Rows | Slope |
| --- | --- |
| all | 4.6415 |
| without `rate-*` and `through-*` | 4.4548 |
| of those, only `rate-U` (an unloader moves 11 items a second) | 4.6214 |
| without `rate-U` alone | 4.4548 |

Slope.bend proves 4.5159 without rates. That is more than the program gets without them, because the proof counts
the sides and the ways of each block and the program doesn't. The next step up is a Bend proof of `rate-U`. It also
needs the coal and sand each smelter burns, so the count has to be of work done, not of usable smelters. At most
0.126 tiles a smelter are left in this program.

## What they are worth for small prints

Least whole area for k smelters' work, with the number of smelters whole (computed):

| k | 1 | 2 | 3 | 4 | 5 | 5.3 | 6 | 7 | 8 | 9 | 10 | 12 | 16 | 20 | 30 | 50 | 100 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| best_limit (proved) | 7 | 11 | 15 | 19 | 24 | 28 | 28 | 33 | 37 | 41 | 46 | 55 | 74 | 91 | 137 | 227 | 453 |
| program, only rate-U | 6 | 11 | 15 | 19 | 24 | 28 | 28 | 33 | 37 | 42 | 46 | 56 | 75 | 93 | 139 | 231 | 463 |
| program, all rows | 6 | 11 | 15 | 19 | 24 | 28 | 28 | 33 | 37 | 42 | 46 | 56 | 75 | 93 | 140 | 232 | 465 |

So the rates raise nothing up to 8 smelters.
