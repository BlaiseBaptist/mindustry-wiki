FINISHED: Final.Serves for the ten prints, from Law.runs and Law.keeps of each print alone

New: model/Table.bend, tests/model/table.bend. Base: t3/bend-laws-snapshot at 0052dea.
Taken unchanged from claude/bend-placing at adc1bfa, because Table.bend imports it: model/BlockPlace.bend.
Prints: 4x2, k2-6x2, k3-6x3, k4-6x4, k5-7x4, k6-7x5, k7-8x5, k8-9x5, k9-9x6, k10-10x6, tile for tile those of
tests/model/law.bend (proved there by {==} for every q and n). For k = 2, 6x2 (cost 129) was taken over 4x3 (130).

## Signatures (model/Table.bend; F = Final, L = Law, X = this file)
    def design(k: Nat, +q: R.Request, +n: Nat) -> B.Design   # rates: L.use of one copy's share
    def layout(k: Nat) -> B.Layout       def listed(k: Nat) -> Bool   # 1 <= k <= 10
    def copies(+k: Nat, +q: R.Request) -> Nat                # = F.times_used of the row, for F.needed(q)
    def Runs(+k: Nat, +q: R.Request) -> Type                 # L.runs & L.keeps (Filed) of design(k, q, copies(k, q))
    def Milder(-Works: F.Rule()) -> Type                     # L.works and F.ports_apart give Works
    law serves: for -Works, mild: Milder(Works), +q, +want: F.Wants(q), fit: Supply.Fits(q),
      runs: @k:Nat -> Yes(listed(k)) -> Runs(k, q).  F.Serves(Works, q, F.prints())
    law served: the same for one k: F.Served(Works, q, F.row(k, area_at(k))) from Runs(k, q)
    def loose_milder() -> Milder(F.loose)                    def spread_milder() -> Milder(F.spread)

## Proved in Bend for ALL q and n, and every k = 1 to 10
- numbers: area, cost and powered of design(k, q, n), with the functions of Final.bend:
      k        1   2    3    4    5    6    7    8    9    10
      area     8   12   18   24   28   35   40   45   54   60
      cost     66  129  192  335  442  504  667  804  990  999
      powered  1   2    3    4    5    6    7    8    9    10
- legal: if F.Wants(q), Supply.Fits(q) and F.Enough(q, n * k), then L.legal(design(k, q, n), M.split(q, n - 1)).
  No request is an exception. n = 0 can't meet Enough.
- idle_never: if q wants nothing, NO design is legal for any split of q. So Wants can't be dropped, and an argument
  `Supply.Fits(q) -> Serves(..)` of Final.answer can only be given for q that wants something. Final.answer takes the
  Idle branch for such q before it uses the argument, but its type still asks for it: split on Wants(q) first.
- copies_enough: copies(k, q) copies hold the smelters q needs.
- apart_is: F.ports_apart holds, so `serves` covers F.spread (best_counted) as well as F.loose.
- file: File.decode(File.encode(layout(k))) == Some{layout(k)}, by BlockFile.round, and Pl.built(layout(k)) == layout(k),
  by BlockPlace.built_same. file_tiles: design(k, q, n) has exactly the tiles of layout(k).
- in_range and clean: File.in_range(layout(k)) and Pl.clean(layout(k)) are True for all ten. None is unclean, so no file
  needs an "unlinked" link to nowhere. Several prints have two phase conveyors, but none the game would link.

## Only for examples (tests/model/table.bend, by {==})
7 silicon a second on two copies of k = 3 is legal; on one copy it is not (14 sand on a block that carries 11), nor with
13 sand. The full 15 a second on k = 10 is legal. A turned sorter is not clean.

## Only run, not proved
`main` of tests/model/law.bend: all ten prints deliver what is asked at the six supplies, both timings,
no fault, within two items of the full count (k = 8, 9, 10). Those runs are at full rate. Requests far below a print's
full rate were not run here.

## Verdicts seen (`$BEND <file> --verdict`)
model/Table.bend (54 s), tests/model/table.bend (71 s), model/BlockPlace.bend (16 s): each ALL PROOFS CHECK. Changing one
area, or the 1.5 a second per smelter, makes Table.bend fail, as it should.
No @unsafe, holes or assumed lemmas. The kernel had no fuel for F.powered of k = 8, 9, 10 in one go, so Table.bend writes
out their placed blocks and power stages and proves each stage; ovens_parts and staged join them.

## Left
Runs(k, q) for each k: L.runs and L.keeps, for sessions timing and fable-whole. Nothing else of Serves is open.
What clean means for the game is BlockPlace's reading of the source, as its own report says.
