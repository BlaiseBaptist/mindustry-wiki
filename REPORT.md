INTERIM - search-copies: which number of copies wins (branch claude/bend-search-copies, folder explore/search-copies)
Score c * area * 1.2^(c-1) for c equal prints that each serve w/c silicon/s for ever; w is the request, K = ceil(w/1.5). A(w) is the least
known area that serves w, read from a table of (tiles, rates served, cost). `./rebuild.sh` reads all branches again. Spans below are "above - up to" of w.
## Answer
- **w up to 15 (K = 1 to 10): one print wins at every rate, whatever the open areas turn out to be.**

  | w | 0-1.5 | -3 | -4.5 | -6 | -7.5 | -7.95 | -9 | -10.5 | -12 | -13.5 | -15 |
  |---|---|---|---|---|---|---|---|---|---|---|---|
  | A(w), cost | 8, 66 | 12, 127 | 18, 185 | 24, 277 | 28, 440 | 35, 502 (**32, 497** unconfirmed) | 35, 502 | 40, 667 | 45, 802 | 50, 868 | 60, 999 |
  | no print has fewer than | 8 | 12 | 18 | 22 | 28 | 32 | 32 | 36 | 42 | 44 | 46 |

- **The 8x4 (32 tiles, up to 7.95/s, not yet confirmed) changes scores, not copies:** w = 7.5-7.95 one copy, 32 for 35, then the least possible; w = 15-15.9
  two copies, 76.8 for 84. Three copies of it (22.5-23.85) score 138.24, more than 2 x 45 = 108. Nothing else changes (results/unconfirmed.txt).
- **w = 15 to 4443: open, one number decides each.** Among confirmed prints two or more copies win, only because none serves more than 15/s:

  | w | 15-16.5 | 16.5-18 | 18-19.5 | 19.5-21 | 21-22.5 | 22.5-24 | 24-25.5 | 25.5-27 | 27-28.5 | 28.5-30 |
  |---|---|---|---|---|---|---|---|---|---|---|
  | wins now | 2x35 = 84 | 2x35 = 84 | 2x40 = 96 | 2x40 = 96 | 2x45 = 108 | 2x45 = 108 | 2x50 = 120 | 2x50 = 120 | 2x60 = 144 | 2x60 = 144 |
  | one print wins with at most | 84 | 84 | 96 | 96 | 108 | 108 | 120 | 120 | 144 | 144 |
  | certain with at most | 76 | 76 | 86 | 86 | 100 | 100 | 105 | 105 | 110 | 110 |
  | no print has fewer than | 50 | 56 | 60 | 66 | 70 | 74 | 78 | 82 | 88 | 92 |

- **Unconfirmed prints of bend-search-plane** (6 tiles a smelter: 240 for 60/s, 480 for 120/s, 2880 for 720/s): one print then wins for w = 45-60 (240 for
  311 to 415) and 118.5-120, 2 x 240 for 90-118.5. The first served all 8 rates I tried from 45.05 to 60, at every supply, but in 3 random orders only.
- **w above 4443 (K >= 2963): if a single print can serve w, it wins.** Above 5334/s no print can; copies are forced.
- **For every w** (paper proof, COPIES.md): one print of at most 5.419 K + 0.17 or 4.8 K + 0.486 w - 0.89 tiles beats any number of copies, also of different
  sizes. No rounding term is needed: the shares, each rounded up to smelters, add up to at least K.
  5.4 tiles a smelter would end the question; 6 is certain only up to w = 25.5. That needs a limit of 5 tiles a smelter; 4.61 is known.
## Limits: at which rates they hold
- **All limits in use hold for every rate above 1.5 (K-1).** Up to K = 8: bend-sat2's static filter. K = 9: 44 by touch alone (bend-search-lim9). Above: 4K + ceil(4K/9)
  + ceil((K+1)/14), no rates in it (bend-slope), and the LP limit, taken at the start of the step; both rounded up to a real box.
- **Extra smelters:** by bend-slope's law a print with a smelter that never works needs at least the tiles listed for each K <= 8, so they don't break bend-sat2's result.
- **Left out:** full speed only: 8x4, 17x2 (K = 6), 36-38 (K = 7), 42-44 (K = 8), 48 (K = 9), 52 (K = 10). Sampled only: 11x2 for K = 4, rate 0; with it 24 is least.
- **Correction:** the LP limit I used (4.6374 a smelter) had a false row, found by bend-slope. Now 4.6074 (bound/shared.cert). Shared ports (R2) are allowed for everywhere.
## What kind of claim
- **Proved on paper, not in Bend:** the theorem, given bend-slope's law (Bend, but "enough smelters can work" is open there) and the LP rows (argued from the source).
- **Exhaustively computed, exact integers:** winners and certainty for every real w up to 5334, given table.txt and that a print serves all rates between those tested.
- **Tested:** `cargo test --release`: a separate brute force agrees on 3,000 random tables (all copies, all values of open areas, 58,000 requests) and on the real table.
- **Rates, sim2, Nominal, 32 supplies each** (new tool `rates`, results/rates.txt): just above the step, in the middle, at the top. Every order: K = 1 to 5 and the 8x4 at
  7.55, 7.75, 7.95 and 8: all served exactly. Sampled orders: K = 6 to 10 all served, 6 or more orders a supply; most runs below full speed don't repeat exactly and were counted over 1 to 3 hours.
- **Drift (Float, full request, 30 supplies), every order:** K = 1 to 5, also the new cheap prints for K = 2, 3, 4. K = 6 to 10 sampled. The 8x4 has no drift run or game run.
- **Failed:** 12x8 for K = 16 (19.9 of 22.55/s) and 20x6 for K = 19 of bend-search-mid16. Joining two halves behind shared inlets: no construction.
## Differences between the rules and the files
1. Objective and LAWS state this score. Best, Scores, Search and Silicon's comment (model/) keep the old order (total area, no 1.2) as I read them at 3ae7401.
2. One print and a count: copies are EQUAL there; different sizes can't be stated. Whole.bend has no constant.
3. **sim2 is not the law for an unlinked phase end fed at 11/s or less:** `--via direct` puts a belt there, which it never accepts; Blocks.bend always uses an outside
   phase conveyor. The cost-277 print for K = 4 seems to stop below 5.5/s for that reason only; by belt it serves every rate tried.
## RULE QUESTIONS
1. **May copies differ in size, scored on total area?** No here. Yes changes much of w above 15: 15-16.5 as 50 + 12 scores 74.4 for 84 (results/mixed.txt). The theorem holds for both.
2. **How fast can an edge tile give silicon away, and may ports share a face?** It moves the largest print between 1782 and 3556 smelters.
