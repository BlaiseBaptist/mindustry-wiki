INTERIM - search-copies: which number of copies wins (branch claude/bend-search-copies, folder explore/search-copies)
Score c * A(k) * 1.2^(c-1) for c equal prints, c k >= K. A(k) and L(k) are for a print that makes k x 1.5 silicon/s for ever, with ANY number of
smelters, so a print for k+1 also serves k; "a print of k" below means this. `./rebuild.sh` reads all branches again and rebuilds everything.
## Answer (with rules R1 to R4)
- **K = 1 to 9: one print of k = K wins, whatever the open areas turn out to be.** Best known scores 8 12 18 24 28 35 40 45 50, K = 10: 60.
  K = 10 stays with one print unless a print of 24 tiles makes 7.5 silicon/s. A(9) = 50, 52 or 54 changes no winner; only scores such as K = 17, 18 (120, 124.8, 129.6).
- **K = 11 to 2942: open, and one number decides each.** Today two or more copies win from K = 11, only because no print with k > 10 is known.
  One print for K takes over with at most (tiles), and is certain to stay with at most (tiles):

  | K | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 24 | 30 | 40 |
  |---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
  | wins today with | 67 | 84 | 84 | 96 | 96 | 108 | 108 | 120 | 120 | 144 | 144 | 194 | 259 | 414 |
  | certain with | 57 | 67 | 67 | 81 | 81 | 91 | 91 | 100 | 100 | 110 | 110 | 134 | 172 | 225 |
  | limit L(K) | 46 | 52 | 56 | 62 | 66 | 72 | 76 | 80 | 84 | 90 | 94 | 112 | 140 | 186 |

- **K >= 2943: if a single print can serve K, it wins** (its area is at most 16384). Above the largest k that fits, copies are forced.
- **For every K >= 2** (paper proof, COPIES.md): one print of at most 5.56488 K - 2.1636 tiles beats any number of copies, also of different sizes.
  Prints of 5.5 tiles a smelter would end the question. A 6-tile strip would win at every K from 11 to 2730, but be certain only for K = 11, 13 and 15;
  the rest needs a limit of 5 tiles a smelter instead of 4.64.
- **Why copies can win at all:** only P10/R4 (one inlet can't be doubled) and the 128 x 128 border.
## What rule R2 (one block, two ports) changed
- 4k + 4 and the edge count rested on three port tiles; every exhaustive search so far (bend-sat2, bend-fable-floor, bend-blocks) and FloorSmall.bend too. None is used now.
- The LP limit has no outlet tile, but separate coal and sand inlets. With shared ones: 4.6374 k - 0.9015 (bound/shared.cert, exact check) instead of
  4.6722 k - 1.2724; if a shared block carries 30/s at most, 4.6604 k - 1.2461. For k <= 40 its whole-number version (floating point, no certificate).
- L(k) for k = 1 to 8: 6 10 16 20 24 28 34 38, before 8 12 18 24 28 34 40 42. Certain K: 1-9, before 1-10. No single score is proved least now, before 1-5 and 7.
  If the searches are redone with shared ports and L(5) >= 25 holds, K = 10 is certain again.
## Does every limit mean k x 1.5 silicon/s, not k smelters?
- **Used, yes:** the LP limit and plain counting. Every row holds when more than k smelters share the work or idle (bound/NEED.md, paper). In whole numbers
  a print with a spare smelter needs 4 tiles or more above one without, for every k <= 40 (floating point), so no number and no certain case changes.
- **Not used (R2 already took them out), and only for exactly k smelters:** bend-sat2, and the 136 candidates of bend-blocks. By the same program a spare smelter
  could only matter in 16x2 and 8x4 for k = 6 and 19x2 for k = 7. If those fall away, the old L(6), L(7) = 34, 40 become 32, 38: K = 1 to 10 stay certain
  under the old port reading, but the score 40 for K = 7 is no longer proved least. FloorSmall.bend asks for k running smelters among any others.
## What kind of claim
- **Proved on paper, not in Bend:** the theorem above and its corollaries, given area >= 4.6374 k - 0.9015 (argued from the source, by bend-window2 and my change).
- **Exhaustively computed, exact integers:** the winner for every K to 3533, given table.txt (limits rounded up to real boxes); certainty over all values L(k) <= B(k) <= A(k).
- **Tested:** `cargo test --release`, 5 tests pass: a separately written brute force agrees on 6,000 random tables (all c, k and all open values), on the
  real table to K = 40, on different sizes, and on every box for the limits.
- **Rule R1, tested at these rates** (30 settings: 1.01, 1.02, 1.05, 1.1 and full, both items or one, direct and by belt; results/supply-range.txt): drift passes for
  k = 1, 2 (6x2, 4x3), 3 (both 6x3), 4 (6x4), 5 (7x4), no order open. k = 6, 7: 100 random orders each, all at full speed. k = 8, 9 (all three), 10: full output, but
  many orders pause, 60 orders over 12,000 s never short; whether the pauses end is not settled. I stopped drift on the k = 9 prints: no setting done in 35 minutes.
- **Failed:** joining two halves behind shared inlets, which would settle all large K.
## Largest print, forced copies
- By area no print makes more than 3533 x 1.5 silicon/s. If every port needs a face of the box for itself: 1782 at 11 silicon/s a face, 2720 at 40/s. 6 tiles a smelter end at 2730.
- For K above the largest M at least ceil(K/M) copies are needed. The least number wins if its prints have about 5.56 tiles a smelter or fewer, by the same proof.
## Differences between the rules given and the files (3ae7401)
1. Objective.bend and LAWS.bend state this score, tie rule and total cost exactly. Best, Scores, Search and Silicon's comment (model/) keep
   the old order: least TOTAL area, then cost, no 1.2 (no_worse with 4 arguments, not 6). I did not run Bend.
2. All of them have one print and a count: copies are EQUAL. Different sizes can't be stated there.
3. model/Whole.bend agrees with my theorem, but has no constant, assumes `floor` for every k, and its first half uses 6 tiles a smelter (old blocks only).
   With f = 4 it needs 4.8 tiles a smelter, which no print has. My version needs 5.56 K - 2.16.
4. Service and Runs ask only for the total silicon, as the thread now confirms. Runs splits the supply equally over the copies,
   and uses Nominal timing. Under Float a smelter makes 1.4999995/s, so K = ceil(s/1.5) is right only at the nominal rate. Best.bend answers s = 0 with a conveyor.
## RULE QUESTIONS (I worked under the first reading of each)
1. **May a deployment hold spare smelters (c k > K)?** Yes: K = 11 scores 84 (2 x 6). No: 544.9 (11 x 1), and every prime K > 10 gets one-smelter prints.
2. **s not a multiple of 1.5, or spare smelters: the supply then can't run every smelter at full speed.** Settled: only the silicon counts. A copy must then share a
   short supply. The ten prints do: 145 runs in sim2 (just over k-1 smelters' supply, five orders each) made 0.9999 or more of it (sampled).
3. **May copies differ in size, scored on total area?** No here. Yes changes only K >= 11: K = 11 as 9 + 2 scores 74.4 instead of 84, K = 13 as 8 + 5 87.6
   instead of 96 (results/mixed.txt). One print then needs a little less; the theorem and K <= 9 stay (K = 9 not if A(9) = 54).
4. **How fast can one edge tile give silicon away, and may two ports share a face?** It decides the largest print (1782, 2720 or up to 3533), so where copies are forced.
