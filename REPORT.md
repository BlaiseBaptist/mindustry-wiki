PAUSED, NOT FINISHED (class 2 by program only; decision A: no new cases of Spot until the law for one-block lines is proved).
Proved: as listed below, only arithmetic and single blocks; no line, no print. Metaglass is finished on its own branch (6ae0b502; its final webhook call isn't sent).
Class 2, simulator only (share.py, hunt.py, climb.py, cycle.py; not compared with the game): no jam for good found in any of the four prints.
- graphite k4, plast k3: at most one good (once two in k3) waited in a maker. surge k2: goods can settle at 7 to 8 of 20, still at full rate.
- **graphite k6-5x6: after four pauses of coal, press (3,0) stood still for 1566 ticks under plentiful coal**, its 10 goods locked out: router (2,1) was
  taken by press (0,0) or the belt each time it was empty. It came free only when press (0,0) had backed up too (stalls-k6.json, stall_k6.py).
Was running: cycle.py on k6, stopped before any result: is there a rhythm that repeats exactly with a press standing still, so for good?
Next: that search again (`cycle.py --from stalls-k6.json graphite/k6-5x6`), the stall in sim2 and the game, then points 2 and 3 for k4 first.

NOT FINISHED: step 1 (what must be known about a longer line, tested by program) is done; in Bend its arithmetic and the updates of routers, junctions and bridge links are proved, but no line as a whole yet.

# Longer lines for the general law, Serpulo

Session metaglass, branch claude/bend2-genlines, on claude/bend2-genauto b2016efb (the frame: definitions, `Sound` is open there too).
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

Real blocks, for every print (over GenMoves; argument: every gate holds its flip bits, `Valves`):
- GenLineHub `hub_is`: a router's update: nobody takes the item, or it waits for its eighth tick before a router or gate, or it lands beyond a
  neighbour. `fast_sends`: no such wait without a router or gate beside it. Argument: the item didn't come through an overflow gate.
- GenLineLane `lane_is`: a junction's lane or a bridge's link: its first item is too young, or no block beyond takes it, or it lands. `ripens`.
Numbers only:
- GenLineServe, GenLineAges: a block with hungry targets. `serves_on`: over a tick, debt + k (through + lag) stays at least q x items held + the
  largest debt of a target, if a target owes a tick or no item is due. `serves_came`, `serves_went`, `young_serves`: an item comes, goes on, the start.
  `full_owes`, `full_calm`: so a full block with places enough has a debt.
- GenLineTry `refused`, `owing_tick`, `owes`: after a refusal a target owes a tick until the next try.
- GenLineCalm `all_refuse`: if every target refuses, one has a lasting debt, or together they aren't hungry. `line_full`: a first block that
  refuses without hungry targets has a line behind it that lacks at most its loss.
- GenLineBank: the credit with a bank for what goes over five items while the first block has a debt: `earned`, `entered`, `no_less`,
  `banked`, `filled`, `owes_less`. GenLinePay: small lemmas for both.
- GenLineSum holds definitions only: `long_ok`, the sums of a line, for GenAutoCert.line_ok. tests/model/gen-lines.bend: the kernel finds
  it True for the lines of all prints that pass, and False with one unit more.
No other open arguments. (An earlier version, GenLineTies, is gone: what it proved was right, but
too weak to show that a block that refuses is jammed.)

## Missing, and where to pick it up

1. The spots: GenAutoCert.Spot needs a case each for a belt, router, lane, and bridge before the last block, with its debt and the ages of its items
   (GenLineAges.Paid, Serves, GenLineTry.Owing as their `Fit`). Every GenAuto file that matches on Spot then needs these cases, so this has
   to be agreed on with sessions recipe and auto. Not started for that reason.
2. With them: sentences 1 and 2 of README.md for each block from the laws above (belts: Drift, GenAutoRoll), and the way of an item through a belt.
3. `Ok.line_at`, `Inv.Front` for a longer list, `Inv.Bank` for it (GenLineBank), and `line_ok` by GenLineSum.long_ok.
4. The goal through a junction (multi/crucible-k2-8x3) needs the outlet's sums to know that lane.
