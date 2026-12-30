NOT FINISHED: the kernel verdicts of LargeRoom, LargeBest, LargeBest45 and the tests are still running (all pass --check-only).

Branch claude/bend2-largenode, from t3/finish-bend-proof 9490eb4. No file that was there is changed.
The game's rules with file and line, and all answers in words: `model/NODES.md`.

## Proved

A design may now also have large power nodes (2x2, 15 links, range 15) and surge towers (2x2, 2 links, range 40), any number,
mixed with small ones: `LargeNode.Wide`, with the law `LargeNode.works`. w is silicon a second; coal at least w, sand at least 2w.
`LargeNode.Best(q, design, tiles, 1)` says: the design serves q in one copy, has that many tiles, and no plan of any design, with or without
large nodes, in any number of copies, scores lower.

| Law | For | Best | Open arguments |
| --- | --- | --- | --- |
| LargeBest.best_one | 0 < w <= 3/2 | one 4x2, 8 tiles | none |
| LargeBest.best_two | 3/2 < w <= 3 | one 2x6, 12 | none |
| LargeBest.best_6x3 | 3 < w <= 9/2 | one 6x3, 18 | leak |
| LargeBest45.best_6x4 | 9/2 < w <= 6 | one 6x4, 24 | leak, last |
| LargeBest45.best_7x4 | 6 < w <= 15/2 | one 7x4, 28 | leak, claim |

leak = Flow.NoLeak, last = Flow.Last (four smelters in 11x2), claim = AnyUp of the 7x4 at 150 units. They are about small nodes only.
Steps, none with an open argument:
- LargeNode.works_none, none_works: without a large block it is the old law, both ways.
- LargeRoom.power_room: a legal design with a 2x2 of node tiles in which m smelters have power and food has at least 8, 12, 18, 24, 28 tiles
  for m = 1, 2, 3, 4, 5 and more, whatever has power.
- LargeFloor.big_size: so a design with a large block that serves a request in n copies has that many tiles for its share.
- LargeFloor.floor_all: a floor among old designs that wins against those numbers is a floor among all.
- RuleCertain45.best_6x4, best_7x4: new too, the old law for small nodes at 24 and 28 tiles, with the same open arguments.

The ports don't surely take three tiles: two may share one. The proof uses instead that each fed smelter touches a tile that is no smelter and no node.

Not in the law: cost as a tie-break, batteries and diodes. NODES.md argues, without Bend, that a battery is no better than a small node and a diode useless.

## Computed or argued, not proved (explore/largenode/)

- table.txt: 1 to 40 machines of size 1, 2, 3 in 1, 2, 4, 6 rows: small nodes always take fewer tiles than large ones. NODES.md has the short table for other recipes.
- gaps.txt: across empty ground n small nodes span 6n + 5 tiles, n large ones 15n + 13: never fewer tiles. A surge tower wins from a gap of 30 on.
- Cost: one large node (18) is cheaper than three small (24). It can matter only in a box with an idle 2x2, from about 23 smelters on.
- exchange.txt: in boxes up to 8x4, 7x5 and 7x6 four small nodes on the same tiles do all that the large one does.
- boxes.txt: six to ten smelters, every box under the best print. None found that gets smaller, so nothing to show to designs, seven and four.

## Missing, and where to pick it up

- leak, last and claim, by the sessions that work on them. LargeBest and LargeBest45 need no change when they are proved.
- Six and more: the boxes marked "twin but for" in boxes.txt, only with a large node near an edge: 9x4 (7); 10x4, 8x5, 11x4 (8); and those for 9 and 10.
  A search there needs only these places. The old law has no proved floor from six on, so there is none here.
- The swap of a large node for four small ones isn't in Bend. It would give all boxes up to 8x4, 7x5, 7x6 at once.

## Where this stands

All files are in their final text and pass --check-only. Being done: the kernel verdicts, one file at a time (explore/largenode/verdicts.sh).
Next: run it for LargeRoom, LargeBest, LargeBest45 and the test if they aren't listed below, fill in the list, change the first line, make the final call.
If LargeBest45 runs out of memory, split it and RuleCertain45 into one file for 6x4 and one for 7x4.

## Verdicts seen (`bend FILE --verdict`, each on the final text)

ALL PROOFS CHECK: LargeNode, LargeScan, LargeFloor, RuleCertain45. Still running: LargeRoom, LargeBest, LargeBest45, tests/model/largenode.
Two checks at once run out of 16 GB (LargeBest alone needs over 11): one at a time.
