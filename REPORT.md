FINISHED

# Chain: the ways items take, as lists of blocks

Branch `claude/bend-chain`, from the snapshot c997560247bb0039e13a26affbfd20b7b1df0f04 with `claude/bend-handover` merged.
`--verdict` printed `ALL PROOFS CHECK` for model/Chain, Handover, Final, Law, Blocks and tests/model/chain, handover. No @unsafe, no holes, no assumed lemmas.

**One class is left out of 1 and 3: `crossed(d)`**, a Bool. Some inlet for more than 11/s stands on a phase conveyor whose own link points at the spot two tiles outside that inlet. `met` in tests/model/chain.bend is such a design and is legal (but has no maker). A limit for all of `L.works` must treat these designs separately.

## 1. The lists: proved for every design that is not crossed

    chains_uncrossed(q, d, n, Yes(Bool.not(crossed(d))), L.works(q, d, n)) -> Chains(q, d, n)
    Chains(q, d, n) = Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))) & (@i -> Yes(maker(d, i)) -> Chained(d, i))
    Chained(d, i) = (&xs -> Yes(brought(d, Coal, i, xs))) & (&xs -> Yes(brought(d, Sand, i, xs))) & (&xs -> Yes(carried(d, i, xs)))
    one_maker(q, d, n, H.Wanted(q), ample) -> Yes(0 < makers(d))
    tidy_uncrossed(d, q, Yes(B.legal(d, q)), Yes(Bool.not(crossed(d)))) -> Yes(tidy(d));  goal() -> Goal() is the same as chains_uncrossed with tidy(d)
    trailed(d, i, Yes(maker(d, i))) -> Trailed(d, i)      every design, crossed too: only steps from a supply and to a sink

- `xs : List<Stop>`, `Stop{at, dir, deep}`: block number in `places(d)` (the print's tiles in the design's order, moved by 4, 4, then the blocks outside), the way through a sorter, gate or junction, and 1 or 2 for the first or second sorter or gate in a row.
- `brought` is read backwards, `carried` forwards: smelter i first, the inlet or outlet block last. A `step` is to a touching block that takes, along a link, from a smelter or plastanium conveyor to an unloader, or from a plastanium conveyor to the block it faces (`by_stack`). Both blocks can carry the item (`carries`). Only kinds, positions, rotations, set items and links are read.
- Every block is the print's own, except a bridge or phase conveyor outside an inlet.
- Changed since the first push: `carries`, `by_stack`, and the condition on `crossed`.

## 3. Lists of distinct blocks, and at most three movers: proved, not crossed

    shorts_uncrossed(q, d, n, not crossed, L.works(q, d, n), i, Yes(maker(d, i))) -> Shorts(d, i)
    fews_uncrossed(q, d, n, not crossed, Yes(movers(d) <= 3), L.works(q, d, n), i, Yes(maker(d, i))) -> Fews(d, i)
    Few(d, on, item, i) = &ks -> Both(Yes(short(d, on, item, i, ks)), Yes(one_of(word(tail(ks), own(d), places(d)), shapes())))

`Shorts` and `Fews` hold one list each for coal, sand (on = False, read backwards) and silicon (on = True). `ks : List<Nat>` are block numbers without repeats, i first. `short` checks that each block `joins` the next (touching, link or stack) and that the last is a mover on an inlet or outlet for the item. `shorts` and `fews` ask for `legal` and `tidy` instead of `L.works`.
M = a block of the print that is no smelter and no node, S = another smelter, F = the bridge or phase conveyor outside an inlet. After smelter i the thirteen shapes are:

    M   MM   MSM   MFM   MMM   MMSM   MMFM   MSMM   MSMSM   MSMFM   MFMM   MFMSM   MFMFM

- This replaces `routed`: `served` allowed only M, MM, MMM by touching. Two blocks in a row may also be joined by a link, and S and F are new.
- Proved: some list of each item has one of these shapes. Not proved: that each shape occurs. Computed by full search on five small prints: only M and MM occur there.
- S in a silicon list is possible only because `by_stack` does not ask what the plastanium conveyor faces. This is looser than the game; I did not prove it away.
- FloorSmall.bend itself is not changed. Its other open point, `clear` (coal, sand and outlet tiles differ), is not settled here.

## 2. Makers and the table: proved, with one limit

    makers_powered(d) -> makers(d) <= Final.powered(d)
    yield() -> Final.Yield(makers)                        so a limit for m makers gives a limit for the table

- `never_fed`: if the search finds no coal (or no sand) for a smelter of a legal design, it holds none after any number of ticks. `never_makes`: an update of an empty smelter without power, coal or sand changes nothing.
- These are not joined into one law over whole runs. A smelter that is fed but has no way out is no maker either; it can fill itself with silicon, which never arrives. So "never makes silicon" is false for it as worded; what holds is that it adds nothing to what is delivered (`yield`).

## 4. `certified`: proved for every legal design, crossed ones too

    legal_certified(d, q, Yes(B.legal(d, q))) -> Yes(H.certifies(B.init(B.job(d)), design_marks(d)))

## Only tested (tests/model/chain.bend)

- `coal_list`, `sand_list`, `way_out` find lists for every smelter of the filed prints for k = 1 to 7 and four more prints; all are tidy and not crossed. Broken prints fail where they should (no_sand 101, no_way_out 110, no_power 0 makers).
- Not proved: that a crossed design really can work without such lists.
