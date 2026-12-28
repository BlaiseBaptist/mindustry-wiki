# Copies against size: the proof on paper

A request is a rate w (silicon/s), K = ceil(w / 1.5) smelters at least. c equal prints that each serve w/c for ever score
c B(w/c) 1.2^(c-1), where B(r) is the least area of a print that serves the rate r, with any number of smelters at any speed.
Fewer copies win a tie. B is not known; it is a step function that may jump inside a step of 1.5 (32 tiles up to 7.95/s, 35 above).

## 1. What is used about prints

For a print that serves w = 1.5 u, k = ceil(u) (bound/NEED.md):

- **(S)** B(w) >= s k + 1/14 with s = 4 + 4/9 + 1/14 = 569/126 = 4.51587 (Bend: `share_usable` and `best_law` of claude/bend-slope), no rates used.
- **(L)** B(w) >= 4 k + p u - q with p = 0.60742, q = 0.37310316 (paper, exact certificate).
- B(w) >= 6 (from S for k = 1).

## 2. One print wins when it is small enough

**Theorem.** If one print of area a serves w and

    a <= 1.2 s K + 2.4/14 = 5.41905 K + 0.1714      or      a <= 1.2 (4 K + p u - 2 q) = 4.8 K + 0.48594 w - 0.8954,

then no c >= 2 prints beat it, equal or of different sizes. At w = 1.5 K the second is 5.5289 K - 0.8954 and the better one from K = 10 on; just above a step, from K = 17 on.

Proof. Let c prints serve w_i with sum at least w, k_i = ceil(w_i / 1.5). Then the sum of the k_i is at least K: rounding up each part gives no
less than rounding up the whole. That is why no rounding term is left. By (S) their total is at least s K + c/14, and 1.2^(c-1) (s K + c/14)
rises with c, so it is least at c = 2, where it is the first bound. By (L) it is at least T - q c with T = 4 K + p u, and
f(c) = 1.2^(c-1) (T - q c) has f(c+1) >= f(c) as long as T >= q (c + 6). So for those c the score is at least f(2), the second bound. For a c with
T < q (c + 5), f(2) = 1.2 (T - 2 q) < 1.2 q (c + 3) < 0.45 (c + 3), but c prints have at least 6 c tiles, which is more. A tie goes to one print. []

model/Whole.bend, `fewer_copies_win_f`, is the case without constants: f k <= area. With (S) it could take f = s, if it takes fractions.

**Same for c copies against more** (needed where copies are forced): total T' <= 1.2 (s K + (c+1)/14) beats every larger number.

## 3. What follows

1. **w <= 15 (K <= 10): one print wins at every rate, whatever the open areas are.** By the program, with the limits of table.txt: two copies
   score at least 2.4 B(w/2), three at least 4.32 B(w/3).
2. **w > 4443 (K >= 2963): if one print can serve w at all, one print wins.** Its area is at most 128 * 128 = 16384, and the second bound reaches that (by itself from K = 2964; whole boxes give one more).
3. **15 < w <= 4443: decided by one number.** One print wins for certain once it has at most `sure` tiles (results/single.txt), and
   loses for now while no print of at most `single` tiles is known.
4. **A family of 6 tiles a smelter** at every size wins from K = 11 to K = 2730 but is certain only to w = 30: 6 > 5.53. 5.4 tiles a smelter
   is certain for every size; 5.5 but for a few spans where whole boxes cost too much (results/suppose.txt).
   For 6 to be certain everywhere B must be at least 5 tiles a smelter.
5. **Rates just above a step.** A print that stops inside a step changes the winner's score only on spans (lo, hi] with ends c R, R its highest rate.
   The 8x4 (R = 7.95) does so on (7.5, 7.95] with one copy and on (15, 15.9] with two (a newer 8x4 serves 8: 7.5 to 8 and 15 to 16). Three copies would be (22.5, 23.85]: 3 x 32 scores
   138.24, more than 2 x 45 = 108. No number of copies changes: 32 only makes the score of the same number lower.

## 4. Why copies can win at all

Two things only: rule P10 and the 128 x 128 limit. Two copies turned so that sides without ports face each other, with an empty column
between, are one print of 2 w h + h tiles (w >= 3), at most 2.4 w h. But it has twice the inlets, and P10 allows that only when both counts double.

- For w = 60 m, two copies of a print for 30 m with such a side never win, if it fits.
- That is how claude/bend-search-plane builds 6-tile prints for K = 40, 80 and 480 from one for 20.
- Otherwise the halves must share an inlet. For large K there is room for that, but I have no construction. **Not proved.**

## 5. Beyond the largest print

No print serves more than 5334/s (3556 smelters) by area. If every inlet and outlet needs a face of the box for itself (512 faces), less:
1782 smelters at 11 silicon/s a face, 2560 at 30/s, 2720 at 40/s. 6 tiles a smelter end at 2730. Above the
largest M at least ceil(K / M) copies are needed, and the least number wins if its total is within section 2's last bound.

## 6. Requests within a step

w needs c k >= w / 1.5, so K = ceil(w / 1.5), and the inlet budget is ceil(w/30) and ceil(2w/30). But which print is best depends on w
itself, not only on K. A print must also be tested for the low end of its rates: its supply may then be as low as w and 2 w
(results/rates.txt). w = 0 needs nothing.
