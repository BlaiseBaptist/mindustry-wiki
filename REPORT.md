FINISHED: a row of the table is one definition; k = 2 is now the 2x6 for 127

Base: t3/bend-laws-snapshot at c997560, with claude/bend-table merged in. Law.bend is untouched.
Changed: model/Table.bend, tests/model/table.bend (one line). New: tests/model/table_swap.bend.

## How to swap a row
1. In model/Table.bend, find the row (`one()` to `ten()`) and replace its `Print{area, cost, design}`: paste the
   design as filed in tests/model/law.bend, and write its area and cost. The rates in it don't count.
   The coal inlet comes first and the sand inlet second. One inlet of each; more are not supported.
2. `$BEND model/Table.bend` (7 s). If it stops, the place it names says why:
       tiles_K  area or cost is wrong (it prints the right one), the file can't say it, pasting it builds something
                else, or an inlet block carries too little for k smelters
       lit_K    not exactly k smelters have power, or there is an outside tray for items
       sound_K  not legal at the rates k smelters may use, or the inlets are in the wrong order
       apart_K  two ports share a tile
3. `$BEND model/Table.bend --verdict` (about 40 s).
4. tests/model/table.bend compares each row with a filed print by name: change that name in `filed_K`. It is the only
   other line, and only a test.
A new area also needs the row in Final.prints; Table.bend fails at `find` until they agree.
The checks do NOT show that a print runs. p_k2_cost126 passes them all, yet stops at 2 percent more supply. That is
what Runs(k, q) (L.runs and L.keeps) is for, and a new row needs a new proof of it.

## How it is built (model/Table.bend)
    type Print: Print{area: Nat, cost: Nat, base: B.Design}         def chosen(k: Nat) -> Print
    def made(p: Print, +coal, +sand) -> B.Design                    # base with these rates (Law.supplied)
    def Good(+k: Nat, +p: Print) -> Type = Tiles(k, p) & (Lit(k, p) & (Sound(p) & Apart(p)))
    law legal_good:  for any k, p with Good(k, p): what `legal` says, for p
    law served_good: for any p with Good(k, p) that runs (RunsOf(k, p, q)): F.Served(Works, q, F.row(k, area_in(p)))
    law serves_each: F.Serves(Works, q, F.prints()) from F.Served of each row by itself
    also area_good, cost_good, powered_good, in_range_good, clean_good, for any p with Good(k, p)
Four terms per print prove Good by computation, the same text for every print. The bytes are File.encode(layout(k)).
`serves`, `legal` and `idle_never`, and design, listed, copies, Runs, layout, area_at, cost_at, numbers, file and
file_tiles, state what they did. Gone: fed (now made(chosen(k), ..)), area_is, cost_is, powered_is, apart_is and the
other per-k facts, and the hand-copied block and link lists for the power of k = 8, 9, 10.

## The swaps
- k = 2 from k2_6x2 to p_k2_cost127, before the change of form: the layout, the ports, the cost in cost_at and one test
  line. After it: only the row and that test line. Every law checks. This is the table's row now: 2x6, area 12, cost 127.
- Tried on copies, then deleted: k2_6x2 (129), k2_4x3 (130), k2_cost126 (126) and k3_9x2 (243). Only the row differed
  each time; each got ALL PROOFS CHECK. For k2_6x2 the whole table test passed as well.
- Rows that must fail do: wrong cost, wrong area, a print for one smelter, inlets swapped, no link to the grid.
- tests/model/table_swap.bend keeps k2_6x2 (12, 129): its Good, legal for all q, area, cost, power, file and built, and
  `serves`: Final.Serves (spread) from RunsOf of k2_6x2 and Runs of the other nine. So if k2_6x2 is proved to run
  first, that proof is enough for k = 2.

## Other places that state k = 2
- Final.prints: row(2n, 12n), area only, still right. No price is stated in Final.bend.
- model/DISTRIBUTION.md, the table in part 3: 6x2, 129. Out of date (its text in part "facts" already has the 127).
  Its costs for other k are not all the table's either (k = 1: 73, here 66). Not changed.
- tests/model/blocks.bend k2_6x2, tests/model/law.bend and tests/model/files.bend: prints by name, still right.

## Verdicts (`--verdict`, each ALL PROOFS CHECK)
model/Table.bend 41 s, tests/model/table.bend 55 s, tests/model/table_swap.bend 56 s, four at a time.
No @unsafe, holes or assumed lemmas. Proved for all q and n, as before: all but the examples in tests/model/table.bend.
Not proved: Runs(k, q) for any k. That p_k2_cost127 passed its real-game check is from the task, not checked here. In the
simulation of tests/model/law.bend it gives the full 180 at all six supplies, both timings.
