INTERIM - search-copies: which number of copies wins (branch claude/bend-search-copies, folder explore/search-copies)

Score c * A(k) * 1.2^(c-1) for c equal prints of k smelters, c k >= K. `./rebuild.sh` reads all branches again and rebuilds everything.

## Answer
- **K = 1 to 10: one print of k = K wins, whatever the open areas turn out to be.** Scores 8 12 18 24 28 35 40 45 50 60; final for K = 1 to 5
  and 7, still improvable for 6, 8, 9, 10. A(9) = 50, 52 or 54 changes no winner; only the scores of K = 17, 18 (120, 124.8, 129.6), 25-27, 33-36 ..
- **K = 11 to 2922: open, and one number decides each.** Today two or more copies win from K = 11, only because no print with k > 10 is known.
  One print for K takes over with at most (tiles), and is certain to stay with at most (tiles):

  | K | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 24 | 30 | 40 |
  |---|---|---|---|---|---|---|---|---|---|---|---|---|---|
  | wins today with | 84 | 84 | 96 | 96 | 108 | 108 | 120 | 120 | 144 | 144 | 194 | 259 | 414 |
  | certain with | 81 | 81 | 96 | 96 | 100 | 100 | 100 | 100 | 110 | 110 | 134 | 168 | 225 |
  | limit L(K) | 52 | 56 | 60 | 66 | 70 | 74 | 80 | 84 | 88 | 94 | 112 | 140 | 186 |

- **K >= 2923: if a single print can serve K, it wins** (its area is at most 16384). Above the largest k that fits copies are forced.
- **For every K >= 2** (paper proof, COPIES.md): one print of at most 5.60664 K - 3.0538 tiles beats any number of copies, also of different sizes.
  So prints of 5.6 tiles a smelter end the question for good. The 6-tile strip would win at every K from 11 that it fits (to 2730), but be certain only
  to K = 16: for the rest the limit must rise from 4.6722 to 5 tiles a smelter. For K = 17, 18 L(9) >= 45 is enough, for 19, 20 L(10) >= 50 (both with 6 tiles).
- **Why copies can win at all:** only P10 (one inlet can't be doubled) and 128 x 128. If both inlet counts double (k divisible by 20) and a side
  has no ports, two copies joined with a gap of one column always beat two separate ones.

## What kind of claim
- **Proved on paper, not in Bend:** the theorem above and its corollaries, given area >= 4.6722 k - 1.2724 (bend-window2, itself argued from the source).
- **Exhaustively computed, exact integers:** the winner for every K to 3380, given table.txt; certainty over all values L(k) <= B(k) <= A(k).
  It takes over the limits of others: k = 4, 5, 7 and L(6) = 34, L(8) = 42 (bend-sat2, bend-blocks), k = 1, 2, 3 (bend-fable-floor), the LP for the rest,
  rounded up to a box with two sides <= 128, room for k smelters, and an edge for the ports.
- **Tested:** `cargo test --release`, 5 tests pass: a separately written brute force agrees on 6,000 random tables (all c, k and all open values), on the
  real table to K = 40, on different sizes, and on every box for the limits.
- **Drift run here** (10 settings, all orders, no returning pause): 4x2, 6x2, and a 6x3 of cost 191 (gate-inlet.json on bend-tricks; 1 less than the known one).
  k = 8, 9 and 10 are sampled only. Drift on 10x5 and 13x4 is running; nothing finished yet.
- **Failed / not shown:** a construction that joins two halves behind shared inlets, which would settle all large K. No number given.

## Largest print, forced copies
- By area and edge no print holds more than 3380 smelters: 169 coal inlets, 338 sand inlets and an outlet fill all 508 edge tiles. If silicon leaves at 11/s a tile: 1770; at 40/s: 2700. 6 tiles a smelter end at 2730.
- For K above the largest M at least ceil(K/M) copies are needed. The least number wins if its prints have about 5.6 tiles a smelter or fewer, by the same proof.

## Differences between the rules given and the files (3ae7401)
1. Objective.bend and LAWS.bend state this score, tie rule and total cost exactly. model/Best.bend, model/Scores.bend, model/Search.bend and the comment of
   model/Silicon.bend still use the old order: least TOTAL area, then cost, no 1.2 (4 arguments to no_worse where Objective has 6). I did not run Bend.
2. All of them have one print and a count: copies are EQUAL. Different sizes can't be stated there.
3. model/Whole.bend agrees with my theorem, but has no constant, assumes `floor` for every k, and its first half uses 6 tiles a smelter (old blocks only).
   With f = 4 it needs 4.8 tiles a smelter, which no print has. My version needs 5.6 K - 3.05.
4. Service and Runs ask only for the total silicon; P4 and P8 ask full speed of every running smelter. Runs splits the supply equally over the copies.
5. Runs uses Nominal timing. Under Float a smelter makes 1.4999995/s, so K = ceil(s/1.5) is right only at the nominal rate, not for s = 1.5 K exactly.
6. Best.bend answers s = 0 with one conveyor; here K starts at 1. Game.bend has four blocks and Ports.bend belt-only ports.

## RULE QUESTIONS (I worked under the first reading of each)
1. **May a deployment hold spare smelters (c k > K)?** Yes: K = 11 scores 84 (2 x 6). No: 544.9 (11 x 1), and every prime K > 10 gets one-smelter prints.
2. **s not a multiple of 1.5, or spare smelters: the supply then can't run every smelter at full speed.** I count the print by its full speed and let it share the
   short supply. The ten prints do: 145 runs in sim2 (just over k-1 smelters' supply, five orders each) made 0.9999 or more of what the supply allows.
   If full speed were required, no such request could be served at all. Should 'drift' get a short-supply setting?
3. **May copies differ in size, scored on total area?** No here. Yes changes only K >= 11: K = 11 as 9 + 2 scores 74.4 instead of 84, K = 13 as 8 + 5 87.6
   instead of 96 (results/mixed.txt). One print then needs a little less; the theorem and K <= 10 stay.
4. **How fast can one edge tile give silicon away?** It decides the largest print (1770, 2700 or up to 3380), so where copies are forced.
