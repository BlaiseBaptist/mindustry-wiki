PAUSED, NOT FINISHED: CrossedBuilt (LastColumnsBuilt.bend), the task after part (a). The report on part (a) follows below and still holds.
Proved, --verdict seen on the final text: LastCrossSite, Lone, Board, Trees, Way, Beside, Walk, Spot, Rim, Pair, Empty (all model/LastCross*.bend).
Only the quick check (--check-only) passed: LastCrossShut (the trees refute each of the six places) and LastCrossFed (no_cross: no such print of the ten shapes).
Was running when paused, stopped without a result: the verdicts of LastCrossShut and LastCrossFed, and the first quick check of LastCrossIn.
LastCrossIn.bend is unchecked: which inlet is crossed, the size, and crossed() -> RestJoin.Crossed(). Known gap: Flow.makers_pf and Tight.left_for
speak of Chain.makers, the file gives them ChainLoad.makers; take the Chain count for the size and the ChainLoad count for the strip.
Next: verdicts of Shut and Fed, repair LastCrossIn, then crossed_built and small_built with one argument less, a test in tests/model/, SEAM.md and this report.
No crossed print that works was found.

FINISHED: search's part (a) is proved for real designs. A listed print of at most 23 tiles that needs its four smelters and has no crossed inlet never works, or it is an 11 x 2 in which coal or sand has a way from its inlet to an outlet.

Session search, branch claude/bend2-columns. The last case itself (LastSmall.Small) is not proved: it has two open arguments, named below, which are last's and rest's.
No @unsafe, no holes, no assumed lemma. The exact statements and who does what: explore/columns/SEAM.md.

## Proved (each file printed ALL PROOFS CHECK under --verdict, seen on the final text)
model/LastColumns.bend, no open argument:

    columns(q, d, n, Wants(q), 0 < n, All_needed(q, d, n), listed, area(d) <= 23, OneInlet.single(d), not C.crossed(d), {TapGiven.tapped(d) == False},
            ChainLoad.Worked(q, d, n), Ample(q, d, n)) -> Tight.Tighten(d) | OnStrip(d)
    refuted(the same without Ample, claim: Type, to: claim -> L.works(q, d, n), no: OnStrip(d) -> claim -> Empty, c: claim) -> Empty

- `Tighten(d)`: a tight pair of tiles. Such a print never works (NoTight). All listed prints of 19, 20, 21 and 23 tiles are of this kind.
- `OnStrip(d)`: the box is 11 x 2 or 2 x 11 with its smelters as in one of the ten drawings, and coal or sand has a trail over the six free tiles from its
  inlet to an outlet (LastCheck.Leaky). The six tiles are read off by place, so any order of tiles, inlets and outlets is covered. Mirror images and turns come
  from three case trees (LastTreesAAll, BAll, CAll).
- `refuted` takes a refutation of L.works, or of more than that, such as "works in every building order".

The joins:

    LastColumnsBuilt.small_built(s: StripBuilt(), x: CrossedBuilt()) -> LastAnyBuild.SmallBuilt()      OPEN ARGUMENTS: s, x
    LastColumnsJoin.small_strip(s: Strip(), x: RestJoin.Crossed()) -> LastSmall.Small()                OPEN ARGUMENTS: s, x
    LastColumnsJoin.rooms_strip(s, x, ...) -> RuleRooms3.Rooms(...)   the size limit under Rule.works   OPEN ARGUMENTS: s, x

- `StripBuilt`: no print as in OnStrip works in every building order. `Strip`: none works in the order of its file.
- `CrossedBuilt`, `Crossed`: the same for an inlet of more than 11 a second on a linked phase conveyor.

The steps, all without open arguments: LastView (six tiles off a design), LastPlaced and LastHeld (each block has a seat, each tile its block), LastHop, LastFire, LastPorts, LastRim, LastStrip
(a trail of the print is a walk on the strip), LastWorks (every smelter has its three walks), LastBoarded (kinds the trees know), LastTap, LastLone, LastBright, LastInlets, LastGood
(no tap, no lone unloader, a node in reach, one inlet each), LastLeaky (the trees apply).

## Tests
tests/model/lastgood.bend: one real print with shuffled tiles, and the same with a second coal inlet, which is refused.
tests/model/lastcolumns.bend: the laws said again in full.

## Computed only
- explore/columns: every way to fill the six tiles that feeds the smelters lets coal or sand out. results/ has the counts.
- Which designs are left for StripBuilt: 624 with a quick trail, 192 with two ways, 112 with a gate (rest and last, on their branches).

## Finding
`Flow.Last` says nothing of the size of the box and is probably false: last's print of 11 x 5 keeps up (computed). Nothing here is joined to it.

## Missing, and where to pick up
1. `StripBuilt`: from the six tiles to the written-out blocks, then `family_fails` for the 624 (last), runs in a chosen order for the 192 (last) and the 112 (rest).
   The 112 leak within 8,000 visits only in a chosen order (rest, computed), so aim for `StripBuilt` and `SmallBuilt`, not for `Strip`.
2. `CrossedBuilt` (rest).

## Copied unchanged
t3/finish-bend-proof 4c045fc is merged. Not on it yet: ChainLoad, Served, Tap*, OneInlet, NodeCell, Reach*, Tray* and RestJoin from claude/bend2-rest 399987f.
