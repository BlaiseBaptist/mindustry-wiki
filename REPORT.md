FINISHED: the replay of plastanium conveyors never reaches its limit, for every placed design and every luck

Base: t3/bend-laws-snapshot at 456a8c7, claude/bend-calm merged. New: model/Replay.bend, tests/model/replay.bend.
Law.bend and Blocks.bend are unchanged. No change of the limit in Blocks.bend is needed.

## Verdicts seen
`bend <file> --verdict` printed exactly `ALL PROOFS CHECK` for model/Replay.bend, tests/model/replay.bend, and again for
Calm.bend, Law.bend and Blocks.bend in model/ and their tests. No @unsafe, no holes, no assumed lemmas.

## Proved in Bend (public signatures; B Blocks, L Law, C Calm)
- `never_short(+d: B.Design, +l: B.Luck, ok: M.Yes(B.placed(d))) -> M.No(B.dock_short(B.site(d), l))`
  The full claim: closed rings, any number of conveyors, any other blocks between them.
- `site_never(+s: B.Site, +l: B.Luck, +ok: M.Yes(B.apart(B.places_of(s)))) -> M.No(B.dock_short(s, l))`
  Only "no two blocks overlap" is used.
- `enough_steps(+fuel: Nat, +ps, +os, +ok: M.Yes(B.apart(ps)), +le: I.covers(Nat.mul(16n, 1n+B.tlen(ps)), fuel)) ->`
  `M.No(B.short_of(B.lay(ps, 0n, ps, B.rings(ps, 0n, ps, os), fuel, B.Net{B.hauls(ps), B.idle(ps), False{}})))`
  A limit of 16 * (1 + n) per block would do; Blocks.bend has 64 * (1 + n).
- `same_docks(+x: Nat, +ps, +os, +ok: M.Yes(B.apart(ps))) -> {C.replay(x, ps, os) == B.docked(True{}, ps, os) : B.Net}`
  A larger limit gives the same docks. `small_limit` says the same from 16 * (1 + n) on.
- `init_fault(+j: B.Job) -> {stopped(B.init(j)) == Bool.not(B.placed(B.design_of(j))) : Bool}`
  A print faults at its start only if the design can't be placed.

## Why few changes are enough
While one block is being placed:
- Whether a conveyor should unload is an "and" of fixed facts and of "that neighbour unloads". So more unloading
  neighbours never stop it (`up_mono`), and two sets that are each enough are enough in what they share (`up_meet`).
- What it does while it does not unload is fixed (`news_down`).
- So each conveyor goes Fresh -> Risen -> Spent: it starts to unload at most once and stops at most once, and it settles
  between hauling and loading at most once. What a spent conveyor lacks does not come back, in a ring either.
- The quantity: `weight` of a conveyor's mark, at most 3. Every change lowers the total by at least 1 (`spends`).
- A change tells at most 4 neighbours (`ring_four`), so a placement takes at most 2 + 16 n steps (`open_cost`, `walk_ok`).
My earlier note guessed 12 changes for each block; 3 is proved.

## What a reached limit would do to L.works
It could only make a working design count as failing, never the other way round. Proved without `never_short`:
- `cut_fails(+m: B.Plant, +s: B.Site, +l: B.Luck, +q, +n, pos: <q asks for more than 0>,`
  `w: L.delivers(B.Live{m, B.start(s, l, True{})}, q, n)) -> Empty`
  Any start marked as cut short delivers nothing, whatever docks the plant m was left with, so this holds for any limit.
- `works_whole(+q, +d: B.Design, +n, +l: B.Luck, pos: <q asks for more than 0>, w: L.works(q, d, n)) ->`
  `M.No(B.dock_short(B.site(d), l))`
The other direction (a working design refused) can't be excluded for an arbitrary limit: a limit of 34 is too small for the
3x3 below. With the limit in Blocks.bend neither happens, by `never_short`.

## Computed (tests/model/replay.bend, compiled and run)
Steps needed per block: ring of 4: 7; ring of 8 around one: 12; hardest 3x3 known: 35 (limit 640). None of them faults;
two blocks on one tile do.

## Only tested, outside Bend
Before proving, the stages were tried on a C model: 2 million random 3x3 and 5x5 layouts with random orders of the
neighbours, and searches for hard 4x4 and 6x6 ones: no violation. The proof does not use this.

## Gaps and assumptions
None in the claim. It is about the replay as Blocks.bend models it; that this matches the game is not part of the proof.
