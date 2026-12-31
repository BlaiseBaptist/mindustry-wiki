NOT FINISHED: step 1 (what must be known about a longer line, tested by program) is done; in Bend only its arithmetic is proved, not yet for real blocks.

# Longer lines for the general law, Serpulo

Session metaglass, branch claude/bend2-genlines, on claude/bend2-genauto 87491deb (the frame: definitions, `Sound` is open there too).
Nothing here says that any print keeps up; no print counts as proved because of this branch. The whole story and the table of prints
are in explore/genlines/README.md.

## The idea

A block has a debt: an item that comes in adds its worth, each tick takes off what the makers use. Its targets become hungry only while it has
no item that is due, and from then on it serves them in time. So a full block with hungry targets still has a debt, if its places last longer than an
item's way through it. If the first block refuses without a debt, nothing is hungry: the stock is known but for a few steps, and a print
passes if that is more than a line with a starved maker can hold. Every condition is about one block and its targets, however long the line.

## Tested, not proved

- explore/genlines/serve.py, 16 runs of 9000 ticks for each print, both timings, steady supply, lumps, long pauses, stops of makers. The supply half
  passes for 9 of the 10 prints of class 1+: oil k1, k2 (both), k4, k6; cryofluid k1, k2; slag k1; two crucibles 8x3. Not oil k5: the
  places of its bridge don't last for an item's way. With phase conveyors instead (explore/genlines/prints, same size, cost 469 instead of 429) it passes.
- Of class 2, only the crucible prints whose lines cross in a junction pass (their outlets don't). The two graphite prints, the cheap surge
  print and plast k3 don't: a router that waits for the goal's belt, or routers in a circle. Class 2 needs another idea.
- The simulator agrees with GenBlocks after every tick (7 dry prints, 28 runs of 400 ticks) and with sim2 (17 prints; one differs only since it
  is asked for another rate there). wrong.py: with wrong lags, sums or paces put in, serve.py fails, as it should.

## Proved (verdict ALL PROOFS CHECK seen for each file; explore/genlines/verify.txt)

- GenLineServe: a block with hungry targets. `serves_fresh`, `serves_came`, `serves_went`, `serves_tick`: debt + k (through + lag) stays at least
  q x items held + the largest debt of a target. `full_owes`, `full_calm`: so a full block with places enough has a debt.
- GenLineCalm: `all_refuse`: if every target refuses, one has a lasting debt, or together they aren't hungry. `slow`, `lasting`: so it stays for
  the ticks of a lag. `line_full`: a first block that refuses without hungry targets has a line behind it that lacks at most its loss.
- GenLineBank: the credit with a bank for what goes over five items while the first block has a debt: `earned`, `entered`, `no_less`,
  `banked`, `filled`, `owes_less`. GenLinePay: small lemmas for both.
- GenLineSum holds definitions only: `long_ok`, the sums of a line, for GenAutoCert.line_ok. tests/model/gen-lines.bend: the kernel finds
  it True for the lines of all prints that pass, and False with one unit more.
No open arguments in these. They are about numbers, not about blocks. (An earlier version, GenLineTies, is gone: what it proved was right, but
too weak to show that a block that refuses is jammed.)

## Missing, and where to pick it up

1. That real blocks do as the idea says, block by block: "an item that is due goes on unless every target refuses", and the two sentences 1 and 2 of
   README.md. For belts that is Drift and AutoFill, for phase conveyors GenPhaseLag; routers, junctions and bridges have nothing yet.
2. Spots in GenAutoSpot for the blocks before the last, with their debt and the age of their oldest item; Inv.Front and Ok.line_at for a
   longer list.
3. To agree on with session recipe: `Inv.Stocks` needs the bank beside the credit of a line.
4. The goal through a junction (multi/crucible-k2-8x3) needs the outlet's sums to know that lane.
