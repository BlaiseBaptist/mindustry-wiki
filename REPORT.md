NOT FINISHED, paused on request. These lines are newer than the rest of this file (the 10x6 row below is wrong).
- Proved (ALL PROOFS CHECK seen): ManyCopies; `good`, `core`, `ports` of EightSixNine (6x9), TenNineSeven (9x7), TenTenSix
  (10x6). ManyCopies' 7x4 laws have the open argument `five`. That the 6x9, 9x7 or 10x6 keeps up is NOT proved.
- Tested: rows 8 and 9 of Table stand. The 10x6 fails at 15 in its own tile order and at 14.2 in a random one; no failure at 14
  and below so far. The 9x7 fails at 14.8 in some tile orders, none confirmed at 14.7. So likely: 10x6 (60 tiles) over 13.5 to 14,
  9x7 (63) to 14.7, two 7x4 (67.2) above. The new 10x6b fails with tiles reversed (14.2) and in a random order (14.5).
- Was running, stopped unfinished: 10x6 at 14 and 13.55 (sim2 adversary, reversed and random tiles; again); 9x7 at 14.7 and 14.5
  (again: are the 9 short runs of 100,000 only recovering?). results/k10-9x7-at-14.7.txt: its "jams" are the test's old limit.
- Next: rerun those (anneal/t5.sh), then the corrected lumps and late for both, 10x6b at 14.9 in its own order; then rewrite this.

Older report: no print for 8 to 10 smelters is proved to keep up, and the search for better ones is still going.

Branch claude/bend2-designs, from ebbe1f3. "Tested" is a search that found no failure; it proves nothing.

## Proved (verdict ALL PROOFS CHECK seen on the final text)

- model/ManyCopies.bend, tests/model/manycopies.bend: copies of the 6x4 and 6x3 meet Rule.works for every request they
  cover, with nothing open (`sixfours`, `sixthrees`, `two_sixfours` up to 12/s, `three_sixthrees` to 13.5, `three_sixfours`
  to 18). Copies of the 7x4 (`sevenfours`, `two_sevenfours` to 15) have one open argument,
  `five : AnyUp(Five.five(), rate(150n))`.
- Same file, the most tiles a single print can have and still be best: 57 up to 12/s (`one_twelve`), 77 up to 13.5
  (`one_thirteen`), 103 up to 18 (`one_eighteen`), and 67 up to 15 if `five` holds (`one_fifteen`).
- model/EightSixNine.bend: `good`, `core`, `ports` of a new print, eight smelters in 6x9 (54 tiles, cost 620, no unloader).
  That it keeps up (`AnyUp(eight(), rate(240n))`) is NOT proved.
- Copied unchanged: the Four* files and what they need (bend2-four 9893016), FiveBelt.bend (bend2-three d31530c).

## Tested, not proved (explore/designs/, results in results/)

| silicon/s | best print | tiles, cost | two copies |
| --- | --- | --- | --- |
| over 10.5 to 12 | 9x5 of Table (k8-9x5-table.json) | 45, 804 | 57.6 |
| the same, simplest to prove | 6x9 (k8-6x9.json) | 54, 620 | 57.6 |
| over 12 to 13.5 | 10x5 of Table (k9-10x5-table.json) | 50, 870 | 67.2 |
| over 13.5 to 15 | 10x6 (k10-10x6.json, from bend2-check) | 60, 1092 | 67.2 |

- So rows 8 and 9 of Table stand so far. Row 10 (two 7x4) loses to the 10x6, if that keeps up. Keep its tile order: with the
  tiles reversed it fails.
- Large nodes don't help here: claude/bend2-largenode, model/NODES.md (computed there). All prints here use small ones.

## In progress

- Hostile runs of the 6x9 are done: 30 searches, 1.5 to 12/s, both timings, also with the tiles reversed: no failure.
  Rows 8 and 9 of Table and the 10x6: no failure in either timing with 400 beams at full rate, tiles in the file's order.
- Ten smelters without an unloader in 7x9, 6x11, 13x5 (anneal/mid.sh, three seeds each): none found. Boxes with unloaders
  (anneal/open.sh) had one short run each, and 11x5, 8x7, 9x6 for ten were not finished.
  tried/k8-9x5-cost833.json passed only a short Nominal test; Float ran out of time.
- `sim2 split` can't decide the 6x9: "two items reach smelters in one tick".

## Next

- explore/designs/PROOF-6x9.md: a way to prove that the 6x9 keeps up at every rate, with a potential that passed random runs
  (results/k8-6x9-worth.txt). It has one hole on paper, named there. Next: close it, then in Bend the belt fact of step 1.
- explore/designs/anneal needs explore/sim2 of claude/bend2-check (a51e78f).
