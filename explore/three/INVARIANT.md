# Why k3_6x3 keeps up with every request (tested, not proved)

Ovens A (left), B (top middle), C (right). Coal comes up the outside belt 8 into underflow gate 1, sand up belt 9 into
gate 2. The gates hold nothing: an item at the end of a belt goes into an oven in that tick, and it waits only if all
three ovens hold 10 of it. A and B put silicon on belt 6, C through the inverted sorter on a belt of its own.

So the way an item takes, the neighbour orders, the flip bits and the update order don't matter. It is enough to count
what is in the print. An oven has a deadline only for its silicon.

## Units and ghosts
One copy is asked for a / (1 + p) silicon a second. Its smelters owe L / m ticks of work a tick, L = 2a, m = 3 (1 + p),
L <= 3m. Supply is at least the use: coal a / (1 + p), sand twice that. Nothing else about the supply is used.
- D: how far the three ovens are behind, in m-ths of a tick. D' = max(0, D + L - m w), w the ovens that worked.
- cc, per oven: Timing.Ahead, at least cc more steps before the one that ends the craft. After a craft 39.
- g, per line: credit of the feed. g unit <= P m level, P = 40 for coal, 20 for sand. A tick adds L, an item takes P m
  (not below 0), and g <= 5 P m.
- e_1..e_n, per belt, lead first: at most e_j more updates to the end. An update: e_1' = e_1 - 1, e_j' =
  max(e_j - 1, e_(j-1)' + 5), none below 0. A new item: max(13, e + 5). If the entrance is open, item j is at
  0.4 (1 + n - j) or further, so e_j <= 8 - 5 (n - j) may be taken first.
- r, per line: max(0, max_j (e_j + 5 (n - j)) - 7), the updates until the entrance is open for sure.
- E, per line: m (P (items in the three ovens + n) - sum (39 - cc)) + g. What the print holds, in work.

## Coal and sand, at the end of every tick
With cap = 1121 (coal), 581 (sand) and M = 1121:

    J:  D <= E + m (M - cap)        and   D <= m M
    K:  g + L r <= 5 P m            or    E >= m (cap + 3 r)
    range: 5 (j - 1) <= e_j <= 23 - 5 (n - j)

- E grows by L and falls by m w, as D does the other way, so J stays, as long as the feed throws nothing away.
- It throws away only when g passes 5 P m. Then r > 0, so K says E >= m (cap + 3 r), and J follows from D <= m M.
- If the lead waits at the end, all three ovens held 10: E >= m (P (30 + n) - 120) + g, which gives K.
- D grows only if an oven stalls. For want of coal: at most 20 are in the ovens, so E <= m (40 * 23 + 200) = 1120 m. For
  want of sand: at most 21, E <= m (20 * 24 + 100) = 580 m. Both are below m cap, so D < m M.

So D <= 1121 m for ever. The worst seen is 824.

## Silicon
a, b: deadline of A's, B's item on belt 6 (there is at most one of each); N: the ticks to the first tick of the 5-tick
timer that finds a <= 3.

    a + 16 <= cc A.    b <= 18 and b + 1 <= cc B.    lead >= 1, the rear at least 5 behind it
    B's silicon waits in the oven (at most one): no b, N + 10 <= cc B, N + 1 <= cc A
    A's and C's never wait. C's item: c + 10 <= cc C.

No oven ever holds more than one silicon, so none waits for room.

## For Bend
One line lemma serves coal and sand (P is its argument), one belt lemma belts 8 and 9. Under Nominal, silicon = crafts - what
is still on belts or in ovens, and 40 crafts + progress = work, so `delivers` follows from D. The draw is at most the feed's
rate because a level is never below 0. `runs` and `keeps` are one statement: supply at least the use.

## k3_9x2: harder
Only A and B get items from the belts. C lives off an unset unloader, which also has to carry B's and C's silicon. Its state is
a timer, the last item and an order of three neighbours. It offers coal and sand to the silicon sorter too, which hands them
to C or back to B, so some moves do nothing. A waiting belt then says nothing about C, and one needs a bound on how long the
unloader leaves C short. No such bound was looked for.
