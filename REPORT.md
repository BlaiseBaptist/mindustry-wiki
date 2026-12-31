NOT FINISHED: step 1 (what must be known about a longer line, tested by program) is done; in Bend only its arithmetic is proved, not yet for real blocks.

# Longer lines for the general law, Serpulo

Session metaglass, branch claude/bend2-genlines, on claude/bend2-genauto 87491deb (the frame: definitions, `Sound` is open there too).
Nothing here says that any print keeps up; no print counts as proved because of this branch. The whole story and the table of prints
are in explore/genlines/README.md.

## The idea

Each block of a line has a debt: an item that comes in adds its worth, each tick takes off what the makers use, down to the block's own rest.
From block to block one inequality holds: debt(target) + k lag <= debt(block) + q x free places. So when the first block is at rest and
refuses, everything behind it is full but for a few steps, and a print passes if that stock is more than a line with a starved maker can hold.

## Tested, not proved

- explore/genlines/check.py, 16 runs of 9000 ticks for each print, both timings, steady supply, lumps, long pauses, stops of makers. The supply half
  passes for 9 of the 10 prints of class 1+: oil k1, k2 (both), k4, k6; cryofluid k1, k2; slag k1; two crucibles 8x3. Not oil k5: its bridge
  is too slow for the count. With phase conveyors instead (explore/genlines/prints, same size, cost 469 instead of 429) it passes.
- Of class 2, only the crucible prints whose lines cross in a junction pass (their outlets don't). The two graphite prints, the cheap surge
  print and plast k3 don't: a router that waits for the goal's belt, or routers in a circle. Class 2 needs another idea.
- The simulator agrees with GenBlocks after every tick (7 dry prints, 28 runs of 400 ticks) and with sim2 (17 prints; one differs only since it
  is asked for another rate there). wrong.py: with wrong lags, sums or paces put in, check.py fails, as it should.

## Proved (verdict ALL PROOFS CHECK seen for each file; explore/genlines/verify.txt)

- GenLinePay: `came`, `went`, `aside`, `ticked`: the inequality between two blocks through an item that comes in, one that goes on, and a
  tick. `quiet`: a full block at rest has targets at rest.
- GenLineTies: `ties_came`, `ties_went`, `ties_left`, `ties_tick`: the same for all blocks of a line at once, for every tree of blocks,
  checked by `rests_ok`, `first` and `only_from`.
- GenLineBank: the credit with a bank for what goes over five items while the first block is only busy: `earned`, `entered`, `no_less`, `banked`,
  `filled`, `owes_less`.
- GenLineSum holds definitions only: `long_ok`, the sums of a line, for GenAutoCert.line_ok. tests/model/gen-lines.bend: the kernel finds
  `long_ok` and the ties right for the lines of all prints that pass, and `long_ok` false with one unit more.
No open arguments in these. They are about numbers: that belts, routers, junctions, phase conveyors and bridges keep the inequality
with the lags of the table isn't proved.

## Missing, and where to pick it up

1. The jam: "a block at rest that refuses is full, and all behind it", from tick to tick. Each block needs a countdown for its lag. That is
   the one step that looks at real blocks; for belts it is Drift and AutoFill, for phase conveyors GenPhaseLag.
2. Spots in GenAutoSpot for the blocks before the last (belt that hands to a belt, router, junction lane, store and link of a bridge),
   with debt and countdown; Inv.Front and Ok.line_at for a longer list.
3. One link in the chain to agree on with session recipe: `Inv.Stocks` needs the bank beside the credit of a line.
4. The goal through a junction (multi/crucible-k2-8x3) needs the outlet's sums to know that lane.
