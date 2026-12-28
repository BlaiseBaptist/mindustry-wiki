# Copies against size: the proof on paper

A request needs 1.5 K silicon/s. c equal prints that each make 1.5 k silicon/s for ever serve it when c k >= K, and score
c B(k) 1.2^(c-1), where B(k) is the least area of a print that makes 1.5 k silicon/s, with any
number of smelters: some may idle or run slower. So B(k) <= B(k + 1): a print for k + 1 serves k too. bound/NEED.md shows that the limit
below means this. Fewer copies win a tie.

## 1. What is used about prints

One fact, for every k >= 1: **B(k) >= p k - q** with p = 23187/5000 = 4.6374 and q = 45074983/50000000 =
0.90149966 (`bound/shared.cert`, `python3 bound/check.py bound/shared.cert`: exact arithmetic, the rows argued from the game's source).
It is the linear program of claude/bend-window2, changed because rule R2 lets one block be the coal and the sand inlet.
Before R2: p = 4.6722, q = 1.2724. If a shared block carries at most 30/s: p = 4.66041, q = 1.2461 (`shared30.cert`).
Any other pair with q >= 0 and p > q can be put in below. Nothing is used about layouts, or about A(k) rising.

## 2. One print wins when it has at most 1.2 p K - 2.4 q tiles

**Theorem.** Let K >= 2. If one print of area a serves K and a <= 1.2 (p K - 2 q), then no number c >= 2 of prints
beats it, whether the prints are equal or of different sizes. With today's limit: **a <= 5.56488 K - 2.1636**.

Proof. Let c >= 2 prints make 1.5 k_i silicon/s with k_1 + .. + k_c >= K. We may take c <= K: with more prints, one can be
left out and the rest still have K (if K prints with at least one smelter each are kept, they have K), which
lowers both the area and the factor. Their total area is at least the sum of p k_i - q, so at least
p K - q c, and their score at least f(c) = 1.2^(c-1) (p K - q c). For 2 <= c < K

    f(c+1) >= f(c)  <=>  1.2 (p K - q c - q) >= p K - q c  <=>  p K >= q (c + 6),

and c + 6 <= K + 5, so p K >= q (K + 5) is enough: (p - q) K >= 5 q, or 3.7359 K >= 4.5075, true from K = 2.
So every score is at least f(2) = 1.2 (p K - 2 q) >= a, the score of the one print, and a tie goes to it. []

model/Whole.bend, `fewer_copies_win_f`, is the case q = 0, checked by the kernel. It has no constant: for f k <= B(k)
at every k one must take f <= the least (p k - q)/k, which is 3.7 at k = 1, unless small k are given better floors.

**Same for c copies against more** (needed where copies are forced): if c prints of total area T serve K >= c + 1 and
T <= 1.2 (p K - (c+1) q), no larger number beats them. Same proof, starting at c + 1.

## 3. What follows for all K

1. **K >= 2945: if one print can serve K at all, one print wins.** Its area is at most 128 * 128 = 16384, and
   5.56488 * 2945 - 2.1636 = 16386.4. (2943 by the program, which rounds the limits up to real boxes.)
2. **K <= 9: one print wins, whatever the open areas are.** Section 2 is too weak for some of these; the program
   uses the L(k) of the table. Two copies score at least 2.4 L(ceil(K/2)), and no best known area is above that. K = 4 is a tie
   (24 = 2.4 * 10), which one print wins. K = 10 fails only if five smelters fit in 24 tiles (2 x 24 scores 57.6, one 10x6 60).
3. **10 <= K <= 2944: decided by one number.** One print wins for certain once it has at most sure(K) tiles
   (results/single.txt; section 2 gives nearly the same for large K), and loses for now while no print of at most
   single(K) tiles is known. Between the two it wins today and the matter stays open.
4. **A family of a K + b tiles** (all K from some K0) settles every K >= max(K0, (b + 2.1636)/(5.56488 - a)) if a < 5.56488.
   The 6-tile strip doesn't: 6 > 5.56488. It would with a limit B(k) >= 5 k + b/2.4 for k >= K0/2, because then
   2.4 B(ceil(K/2)) >= 6 K + b, and three or more score at least 1.44 * 5 K = 7.2 K.
   So 6 tiles a smelter and "at most two copies can never win" meet exactly at the limit 5.
5. **Among known prints only** one print wins as soon as its area is at most 1.2 d K, d the least known A(k)/k. Today
   d = 50/9, so 6.66 K; with 9x5 as the densest, 6.75 K. A 6-tile strip beats every number of copies of today's prints.

## 4. Why copies can win at all, and what would end the question

Two things only: rule P10 and the 128 x 128 limit. Put two copies of a w x h print side by side, turned so
that sides of length h without ports face each other, with an empty column between: a print with 2k smelters and
2 w h + h tiles (touching blocks interact, a gap of one stops that, and links go only where they are set; the grid
links to a node of each half). That is at most 2.4 w h when w >= 3, and then one print wins against two of k. But it has twice the inlets, and P10
allows only ceil(2k/20) for coal and ceil(2k/10) for sand. This is the same number exactly when both counts double,
for example for every k divisible by 20. So:

- For K = 40 m, two copies of a k = 20 m print with such a port-free side never win, if 2w + 1 <= 128.
- Otherwise the two halves must share an inlet of at most 30/s each for coal and sand. Splitting it and leading it round
  costs a border of fixed width, so a multiple of w + h, against 0.4 w h to spend. For large k that is enough, but I have
  no construction and give no number. **Not proved.**
- Without P10 (any number of inlets) one print would win for every K that fits, up to the port-free side.

## 5. Beyond the largest print

Let M be the largest k with a print. For K > M at least ceil(K/M) copies are forced. The number of copies then follows
section 2's second statement: the least possible number wins if its total is at most 1.2 (p K - (c+1) q), that is about
5.56 tiles a smelter. M <= 3533 by area. If every inlet and outlet needs a face of the box for itself (512 faces), M is lower:
1782 when a face lets out 11 silicon/s (titanium belt outside), 2560 at 30/s, 2720 at 40/s. A pattern of 6 tiles a smelter ends at 2730. The score grows by 1.2 for every further copy: K = 100 with ten 10x6 scores 3095.8.

## 6. Requests that aren't a multiple of 1.5

s silicon a second need c k >= s / 1.5, and c k is whole, so K = ceil(s / 1.5) and nothing else about s matters, as in
model/Best.bend (`Enough`: 40 num <= n den). The count of inlets agrees too: ceil(s/30) = ceil(K/20) and
ceil(2s/30) = ceil(K/10). s = 0 needs no smelter; model/Best.bend answers one conveyor.
But the smelters then can't all run at full speed on a supply of s coal and 2s sand (P3, P4 and P8 clash), exactly as
when c k > K. The print must share out a short supply without jamming. See RULE QUESTIONS in REPORT.md.
