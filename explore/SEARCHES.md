# Search for the smallest silicon prints: final state, 28 December 2026

Repository: BlaiseBaptist/mindustry-wiki (issue #75). Ten sessions, each on its own branch `claude/bend-search-<name>` with a
`REPORT.md` and a folder `explore/search-<name>/`. All are stopped. The commits are unsigned and machine-written: take files from them, don't merge them.

**Nothing in this batch is proved in Bend.** Limits are computed. No NEW print except the four cheap ones below passed every order in `sim2 drift`.

Terms: w = requested silicon/s; k = w / 1.5 rounded up, so a request for k is any w above (k-1) x 1.5. A print may hold more than k smelters.
"Every rate" = every w above (k-1) x 1.5. Coal needed = w, sand = 2w; a print must also work at every higher supply up to what the inlet carries.
Score = tiles x copies x 1.2^(copies-1), then fewer copies, then lower cost. "Drift" = `explore/sim2`, all neighbour orders. "Sampled" = random orders only.

## 1. Files for the snapshot branch

| File | Branch, commit | Why |
|---|---|---|
| explore/search-cheap/prints/k2-6x2-cost127-1.json, k3-6x3-cost185-1.json, k4-6x4-cost277-1.json, k5-7x4-cost440-1.json | bend-search-cheap d87a6c6 | cheapest known at the least area; all passed drift at 44 settings |
| explore/search-lim9/prints/k8-7x6-6.json, k8-7x6-1.json | bend-search-lim9 4d89ff7 | candidate: 42 tiles instead of 45 for w = 10.5 to 11; sampled |
| explore/search-mid11/prints/k12-14x5-near.json | bend-search-mid11 8d9c044 | candidate, k = 12 in 70 tiles; sampled |
| explore/search-mid16/prints/k16-12x8.json, k19-20x6.json | bend-search-mid16 403108b | candidates, 96 and 120 tiles; sampled, FAILED drift's strict rule at exact supply |
| explore/search-plane/modules/B-10x12.json, prints/k40-20x12.json, family.tsv | bend-search-plane 0cf6310 | module of 20 smelters at 6.00 tiles each, and the table of 708 prints; sampled |
| explore/search-copies/table.txt, limits.txt, evidence.txt, results/winners.txt, results/winners-accepted.txt | bend-search-copies bdad967 | winner for each request rate, with the status of every print used |
| explore/search-lim9/results/above/k8.txt, k8-7x6-survivors.txt, k8-7x6-rates.txt, explore/search-lim9/results/touch.txt | bend-search-lim9 4d89ff7 | limits for k = 8 and 9 |
| explore/search-lim10/results/above-13.5/ (whole folder) | bend-search-lim10 70c579a | limits for k = 10 with the certificate check |
| explore/search-thin/certs/h2.txt, h3.txt, h4.txt, h5.txt | bend-search-thin 07f3c89 | limits for low boxes, every k (the checker is explore/search-thin/check) |

Two corrections the snapshot needs (seen at c6458b0):
- **tests/fixtures/banks/tricks/k10-10x6.json there costs 999. A 10x6 of cost 999 was withdrawn: its pauses keep coming back.** Replace it. Two others,
  neither through drift: claude/bend-tricks c07d22f (same path, cost 994; real game and samples) or claude/bend-pattern2
  explore/pattern/json/k10-10x6-exact.json (cost 1092; real game and random orders).
- **`ends` in explore/sat/small/src/main.rs is wrong, also at claude/bend-sat2 9428f18:** it forgets that an open tile may become a bridge linked to an
  end, so the filter can drop good prints. The repair is `ends` in explore/search-lim9/small/src/bin/lim.rs. Exclusions made with the
  old filter count only where another program repeats them.

## 2. Least areas now

| k | best tiles | for w | least possible, by computation | open |
|---|---|---|---|---|
| 1 to 5 | 8, 12, 18, 24, 28 | whole step | the same, every rate (k = 4 in 11x2: from 4.55/s on) | - |
| 6 | 35; 32 up to 8.0/s (unconfirmed, claude/bend-small) | 7.5 to 9 | 32, every rate | 33 is excluded by height; 17x2 = 34; 8x4 above 8/s |
| 7 | 40 | 9 to 10.5 | 40, from 9.05/s on | 9x4 and 6x6 between 9 and 9.05/s; 19x2 rests on one node's reach |
| 8 | 45; 42 up to 11/s (candidate) | 10.5 to 12 | 42, every rate; above 11/s 44 | 11x4 = 44 with eight smelters |
| 9 | 50 | 12 to 13.5 | 48, every rate | 12x4, 8x6 (48), 7x7 (49) with nine smelters |
| 10 | 60 | 13.5 to 15 | 52, every rate | 13x4 (52), 9x6 (54, partly done), 27x2, 11x5, 14x4, 28x2, 8x7, 29x2 |
| 11 and up | see section 4 | | about 4.6 k only | everything |

The prints of 35, 40, 45, 50 and 60 tiles are older ones (claude/bend-tricks, bend-blocks, bend-pattern2). For k = 8 to 10 drift isn't complete.

## 3. Limits, per session

**bend-search-lim9 4d89ff7** (k = 8 and 9; own, repaired filter; any number of smelters)
- To the end, every rate: k = 8 nothing in 41 tiles or less, 21x2, 22x2. k = 9 nothing in 47 tiles or less, nor 24x2; most of it by a simple
  counting of touching tiles, 11x4 and 23x2 by the static filter. 7x6 for k = 8: 40 designs survive, none above 11/s.
- Partly by simulation (a print is out if it fails in one neighbour order and one placement order): 10x4 and 8x5 for k = 8, 22x2, 11x4 with nine.
- Open: see the table. Its comparison with the unfiltered search on 6x3 isn't settled.
- Next: `FEW=4 EVERY=1 ABOVE=1 lim 9 12 4 4 1e9 DIR` (12x4), then `9 8 6`, `8 11 4`, `9 7 7`.

**bend-search-lim10 70c579a** (k = 10; long-run flows, solver with certificates; 10 or more smelters)
- To the end, every rate above 13.5/s, certified by its separate check.py: 21x2, 7x6, 22x2, 11x4, 23x2, 24x2, 12x4, 8x6, 25x2, 10x5, 26x2.
- 13x4 (52): 15 of 1910 tilings keep a relaxed solution. Excluded only under two unproved assumptions: A, each store carries one item;
  B, an outlet that hands out in turn carries no coal or sand. 9x6 (54) under A and B: 1573 of 4545 tilings refuted, 3 given up.
- It also excludes for every rate, by a method of its own: k = 4 in 9x2, 10x2, 5x4; k = 5 in 11x2, 12x2, 6x4, 13x2; k = 6 in 14x2, 7x4, 15x2, 6x5, 16x2;
  k = 8 in 19x2, 20x2, 10x4, 8x5, 21x2.
- Next: `PURE=1 LEAK=1 MOST=3000 target/release/lim10 box 10 9 6 4 100 1576 4545 10`.

**bend-search-thin 07f3c89, finished** (low boxes, every k and every rate; reachability only)
- Area at least: height 2: 16/3 k - 4; height 3: 6k; height 4: 14/3 k - 8/3; height 5: 5k. The four certificates were rerun outside the session with
  its separate checker: all pass, and two damaged copies were refused.
- Rests on assumption B above; without it the limits are much weaker. Linked mass drivers aren't covered. Height 2 also uses the 6 tile reach of one node.

**bend-search-second e76d07a** (k = 6 and 7 again, plus 1 to 5; a program that shares no code with explore/sat/small)
- To the end, every rate: k = 6 nothing in 13x2, 14x2, 15x2, 16x2, 7x4, 6x5; k = 7 nothing in 15x2 to 18x2 and 8x4; k = 1 to 5 nothing below 8, 12, 18, 24, 28
  (11x2 for k = 4: every design fails from 4.55/s on). From 9.05/s on: k = 7 nothing in 9x4, 6x6.
- In part: 8x4 for k = 6: 53 of 54 tilings hold nothing from 7.55/s on; tiling 31 gave 342 designs, with 18 of its 64 parts done. So it found
  the 32-tile size by itself. 17x2: 218 of 236 tilings, nothing. 19x2 with seven smelters: open.
- Not done: the comparison with explore/sat/small; checked proofs of the final formulas. Placement orders were sampled (4).
- Next: `cargo run --release -- box 8 4 6 --from 31 --to 32 --out results`, then `box 17 2 6`, `box 19 2 7`.

**bend-search-cheap d87a6c6** (least cost at the least area; ONLY at full rate w = 1.5 k)
- To the end: no print below 127 (k = 2), 185 (k = 3), 277 (k = 4). k = 2 was repeated without any filter. k = 5: nothing up to 380 (one placement order).
- Its filter still has the `ends` fault of section 1. That can't matter below 185 and 277: the fault needs a linked pair of bridges or phase
  conveyors, and after smelters, node and (k = 4) the sand inlet's phase conveyor no money is left for one (by arithmetic, checked by hand).
  **For k = 5 it can matter, so treat "nothing up to 380" as open until rerun with the repaired `ends`.**
- Open: k = 5 from 381 to 439, all of k = 7 (known 667; four untested candidates of 618 and 664 in candidates/), and every lower rate.
- Next: repair `ends` in src/flood.rs, then `STAGES=3 cheap lazy 5 7 4 395` and upward.

**bend-search-copies bdad967** (how many copies win, by rate)
- Up to 7.5/s one print wins with the least possible score. From 7.5 to 15/s one print wins if the sampled prints for k = 6 to 10 work.
  From 15 to 4443/s it is open: copies win today only because no larger print is confirmed.
- On paper, not in Bend (COPIES.md): one print of at most 5.419 k + 0.17 tiles beats any number of copies, also of different sizes.
- Next: drift for the prints of k = 6 to 10; enter new prints in evidence.txt and limits in limits.txt; run `explore/search-copies/rebuild.sh`.

## 4. Prints

Passed drift: every order, 44 supply settings, direct and by belt, at the full rate (bend-search-cheap, explore/search-cheap/prints/):

| File | Tiles | Cost | Real game |
|---|---|---|---|
| k2-6x2-cost127-1.json | 12 | 127 | a print of this cost passed |
| k3-6x3-cost185-1.json | 18 | 185 | passed |
| k4-6x4-cost277-1.json | 24 | 277 | passed |
| k5-7x4-cost440-1.json | 28 | 440 | this file not tested |

Candidates: sampled only, no complete drift, none run in the real game.

| File (in the session's folder) | k | Tiles | Cost | What it passed | What went wrong or is missing |
|---|---|---|---|---|---|
| lim9: prints/k8-7x6-6.json, -1.json | 8 | 42 | 769 | w = 10.51 to 11, 960 runs each of 60 min, 16 orders per supply | backlog grew by more than 5 items in 10 and 5 runs, cause unknown; no belt, no drift |
| mid11: prints/k12-14x5-near.json | 12 | 70 | 1114 | 18/s, 60 orders at each of 14 supplies, direct and belt | short runs; lower rates untested |
| mid16: prints/k16-12x8.json | 16 | 96 | 1969 | 24/s, 120 random tests, none failed | drift's strict rule failed: pauses go on through 3 million ticks at exact supply |
| mid16: prints/k19-20x6.json | 19 | 120 | 2072 | 28.5/s, 120 random tests, none failed | the same; the loss gets slower but had not ended after 40 million ticks |
| plane: modules/B-10x12.json | 20 | 120 | 2626 | 28.53 to 30/s, 27 supplies, direct and belt, one order each | drift gave no verdict |
| plane: prints/k40-20x12.json | 40 | 240 | 5252 | exact supply, one order, 1 million ticks | other supplies, orders |
| plane: prints/k480-120x24.json, k880-121x48.json | 480, 880 | 2880, 5808 | 63024, 124982 | exact supply, one order, 300,000 and 100,000 ticks | nearly everything else |

Not good enough yet:
- strip: prints/k20-23x5-a, -b, -c.json (20 smelters, 115 tiles, 5.75 each; cost 2200, 1998, 2107): only 29.5 to 29.9 of 30/s in the worst sampled orders at
  full supply, and nothing else tried. In the worst orders the loss doesn't end.
- mid11: k11-13x5-near.json (65 tiles) fails 1 of 60 orders. k11-12x5-partial-near.json doesn't run.
- cheap: a k = 7 print of cost 612 fails at exact supply (failed/). A k = 2 print of cost 126 jams.
- k = 13, 14, 15, 17, 18: no print of their own size; the family of bend-search-plane has one for each k from 1 to 504 (family.tsv), most of them never run (k = 13 to 15 in 96 tiles, 17 in 132, 18 in 120).

## 5. Design sessions: where to go on

- **bend-search-mid11 8d9c044** (k = 11 to 15): no box excluded. Next: `accept prints/k12-14x5-near.json 20000 10000000000 results/k12.txt`; then join smaller prints
  with `mid11 grow` (k = 13 = 8x5 + 7x5, k = 14 = 8x5 + 8x5, k = 15 = 9x5 + 8x5). Its `range` command gives wrong answers: mend it first.
- **bend-search-mid16 403108b** (k = 16 to 20): no box excluded. results/capacities.txt has what each block carries (phase 30/s, bridge 11, plastanium 20).
  Next: `mid16 accept 1000000000 3000000 12 prints/k16-12x8.json`, `mid16 range 120 200 5 prints/k16-12x8.json`.
- **bend-search-strip 2ca5ff8** (one module repeated): only power crosses a seam, which makes the induction simple; WHY.md has it as numbered statements.
  Only k = 20, 40, .. 100. Next: go on from candidates/refined-73.txt (command in REPORT.md).
- **bend-search-plane 0cf6310** (up to 128 x 128): `plane K OUT.json` writes a print for 708 values of k up to 890, 6.00 to 6.60 tiles a smelter. Only power, and phase
  links with fixed ends, cross a seam. Next: `./accept.sh` on the pieces, B and the small rests first. If one piece fails, every print with it fails.

Most useful next steps, in this order: (1) replace the 10x6 on the snapshot; (2) drift and the real game for the 7x6, 14x5, and B-10x12;
(3) drift to the end for the prints of k = 6 to 10; (4) prove or refute assumption B, on which the low-box limits rest; (5) the open boxes of k = 8 and 9.

## 6. Questions about the rules, open

1. At exact supply, may a print lose a bounded amount that takes tens of millions of ticks to settle? The 12x8 and 20x6 depend on it.
2. "All inlets but one full": sand split as 30 + the rest (used here), or also evenly?
3. Must a print work in every placement and update order, also of the belts outside? Several exclusions take one failing placement order as enough.
4. May an outlet be a phase conveyor linked to one outside (up to 27/s)? If not, no print of bend-search-plane is legal as it stands.
5. May two supplies, or a supply and an outlet, use the same outer side of a tile? Taken as no; yes leaves 40 instead of 15 tilings of 13x4 open.
6. May copies differ in size? Taken as no. If yes, 15 to 16.5/s scores 74.4 instead of 84.
