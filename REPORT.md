FINISHED: the verdict of model/Final.bend about blueprint files, branch claude/bend-files

New: model/Files.bend, tests/model/files.bend. Base: t3/bend-laws-snapshot 0052dea. model/BlockPlace.bend and
tests/model/blockplace.bend are those of claude/bend-placing, unchanged. No other file is changed.

## What is said (F = Final, S = BlockPlace, Msch = BlockFile)
    Entry{bytes, inlets, outlets, grid, copies}   # a file, and beside it all that a file does not hold
    Counts(Works, q, e, l) = {Msch.decode(bytes) == Some{l}} & (0 < n & Works(q, S.pasted(l, ins, os, gs), n))
    Measure = Own | Built                         # area(m, l), cost(m, l): of the file's own tiles, or of S.built(l)
    Floor(m, Works, q, p) = @e @l Counts(Works, q, e, l) -> F.Beats(p, F.Plan{area(m, l), copies(e)})
    Good(Works, q, e, l)  = Counts(Works, q, e, l) & ({S.built(l) == l} & Yes(Z.bytes(bytes(e), True{})))
    Verdict(m, Works, q)  = Certain | Gap | Unknown | Unserved | Supply.Short(q) | F.Idle(q)
Certain: e, l, Good, and Floor at e's own plan. Gap: e, l, low, Good, Floor at low, and low strictly below e. Unknown: only
a Floor. Unserved: no file counts. A rival is ANY list of U32 that decodes, with any ports, grid and copies > 0. A file holds
no ports, rates, grid link or copy count: these are in the answer next to the bytes, and free in every rival.

## Proved in Bend, for every rule Works and for BOTH measures m (Built is the stronger one)
    from_final:    +m, -Works, +q, v: F.Verdict(Works, q). Verdict(m, Works, q)                          # nothing added
    certain_files: +m, -Works, +q, c: F.Certain(Works, q), +ok: ReadyCertain(Works, q, c). Certain(m, Works, q)
    gap_files:     +m, -Works, +q, c: F.Gap(Works, q), +ok: ReadyGap(Works, q, c). Gap(m, Works, q)
    floor_files:   +m, -Works, +q, +p, floor: F.Floor(Works, q, p). Floor(m, Works, q, p)
    unserved_files: -Works, +q, none: F.Unserved(Works, q). Unserved(Works, q)
    bytes_back:    +l, +ok: Yes(ready(l)). {Msch.decode(Msch.encode(l)) == Some{l}} & {S.built(l) == l}
    entry_good:    -Works, +q, +d, +n, +ok: Yes(ready(S.layout(d))), 0 < n, Works(q, d, n). Good(Works, q, entry(d, n), S.layout(d))
    answer:        ~powered, ~limit, ~rises, +m, -Works, strict, yield, size, +q, rows,
                   serve: Supply.Fits(q) -> F.Serves(Filing(Works), q, rows). Verdict(m, Works, q)
    certain_for:   F.certain_for with +m added and serve: F.Served(Filing(Works), ..). Certain(m, Works, ask(a, p, c, s))
    with_cost:     +m and the arguments of F.with_cost. No file is better in score, copies and total cost.
    entry_plan, entry_cost: the winner's file has the design's area, copies and cost under both measures.
ready(l) = Msch.in_range(l) && S.clean(l) is computed. ReadyCertain and ReadyGap are Yes(ready(..)) of the winner's layout.
Filing(Works)(q, d, n) = Works(q, d, n) & Yes(ready(S.layout(d))). It binds only the table's prints: rivals stay under Works.

## The check on the winner, and where it is lost
from_final needs no argument, as it computes `ready`. If a winner fails it, Certain or Gap becomes Unknown: the limit stands
for every file, but no bytes are given. To rule that out use `certain_files`/`gap_files` with the check, or `answer`, where
each print of the table carries it. `answer` has Final's arguments; only `serve` asks for more, that one check per print.

## Computed ({==}, tests/model/files.bend)
- 15 prints of tests/model/law.bend pass `ready`. p_joined, which is not legal there, fails it: a paste would link its two
  open phase conveyors.
- A file with overlaps measures 9 tiles by its own box, 4 by what it builds. All six cases of the verdict are reached,
  Unknown by a winner that fails `ready`. The bytes returned are encode of the winner's layout.

## Verdicts seen (`$BEND <file> --verdict`)
ALL PROOFS CHECK for model/Files.bend, tests/model/files.bend, model/BlockPlace.bend, tests/model/blockplace.bend,
model/Final.bend, model/BlockFile.bend. No @unsafe, holes or assumed lemmas.

## Assumed, and gaps
- Final's arguments (yield, size, serve) stay arguments. No print is proved to meet L.works here.
- That S.built says what the game builds and Msch.decode what it reads: from the source, see those two reports. Files that
  decode refuses though the game loads them (listed in BlockFile's head, e.g. blocks not in B.Block) are no rivals here.
- A paste is taken as the file lies, on free ground. Turning or flipping a schematic before the paste is not modelled, and
  all copies are of one file with the same ports, as in Law.works.
