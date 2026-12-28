# Why the 6x4 without an unloader keeps up with every request (model/SixByFour.bend)

Four smelters: A (part 0) and D (3) put silicon on belts 6 and 9 from the side, C (7) and E (8) from behind. Coal comes up
armored belt 1 into gate 4. Sand goes over the link 11 -> 2 and from end 2 into D or gate 5. Every waiting coal and every sand
in end 2 can go to all four smelters, coal and sand share no belt, and the gates hold nothing. So counts are enough, as in the
k3_6x3 of explore/three/INVARIANT.md. The two halves (A, C, belt 6) and (D, E, belt 9) are mirror images.

One copy owes l / m ticks of work a tick, l = 2a, m = 3 (1 + p) for a / (1 + p) silicon a second; l <= 4m.
Ghosts: a, per smelter: at least a more steps before the one that ends its craft (39 after a craft). g, per line: credit of
the feed; a tick adds l, an item takes 40m (coal) or 20m (sand), not below 0. e_j: visits until item j of a belt is at the end.

    coal  x1 = 40 (coal in the smelters + on belt 1) + sum a       full at x1 m + g1 = 1677 m
    sand  x2 = 20 (sand in the smelters + in 2 + in 11) + sum a     full at x2 m + g2 = 1277 m

Between two ticks:
- coal: g1 <= 200m; r = max(0, e_last - 7) <= 16;  g1 + l r <= 200m  or  x1 >= 1477 + 4r
- sand: g2 <= 100m; w = 1 or 2, the ticks until 11 sends;  11 holds < 10  or  g2 + l w <= 100m  or  x2 >= 1177 + 4w
        2 holds < 10  or  w = 2  or  x2 >= 20 (50 + sand in 11) - 4
- silicon, for a half with side smelter A and back smelter C, R the deadline of the last item on their belt (0: none):
  C never keeps silicon, A at most one.
  the last item is C's: R <= 29 and R + 10 <= a_C;   or A's: R <= 41, R <= a_A + 2, and (R <= 15 or R <= a_C + 2)
  A keeps one: the last item is C's or R = 0, R + 10 <= a_A, and for some k >= 1 with the 5-tick timer firing in k ticks
  R <= k + 7, 13 + k <= a_A and k <= a_C.

Why: credit is lost only if g passes its cap; then the belt (or 11) was shut and all four smelters held 10 a few ticks ago, so
the line is full. A smelter that lacks coal leaves x1 m + g1 <= 1676 m, one that lacks sand x2 m + g2 <= 1276 m.
A belt's `low` is that of its last visit, so three items may enter an empty belt in one tick and A may enter behind C at once
(R = 41).
