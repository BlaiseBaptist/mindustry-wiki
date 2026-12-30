# Five smelters in 28 tiles: which print, and why it keeps up

Status: a plan. The runs named here are tests, nothing here is proved.

## Why not the first print (five-smelters.json, candidate 159)
Its unset unloader U feeds two smelters (C, D) from a third: 4 sand and 2 coal of its 7.33 moves in 40 ticks. A coal turn is
wasted when it only swaps the last missing coal between two smelters. race/ (the race as a game): counted in moves, with coal at
the guaranteed rate, no prices exist, so no simple potential does. tools/fine.rs (short legs of supply): the sand of C and D is
pushed down at the start and then held there for ever, never lower: U just breaks even. No failure is known, but no margin
either. The table's 7x4 has the same shape.

## The print to prove: candidate k5-7x4-16 (cost 494; with a belt for the exit it is k5-7x4-18, cost 440)
Found by EASY=5 (a smelter without a direct way to sand needs an unset unloader of its own).

    L  L  i  g  P  E  E      g underflow gate(3,3): coal from the north to L first, then H; sand from P to H first, then L.
    L  L  H  H  8  E  E      P phase end(4,3): sand from the north to E and to g.
    A  A  H  H  R  R  w      i inverted sorter(2,3): between g and L; L's silicon out to the north.
    A  A  j  6  R  R  N      j inverted sorter(2,0): between 6 and A; A's (and 6's) silicon out to the south.
                             w unloader set to silicon(6,1): from R and E, out to the east.
    6 unset unloader(3,0): H, R, and A through j. A counts as empty for it, so A is served first while it takes the item.
    8 unset unloader(4,2): H, R, E. It has no way for silicon: coal and sand get every second turn, 3.67 in 40 ticks.
    6 gives each of its three items at least every third turn, 2.44 in 40 ticks.
tools/gaps.rs: after tick 6000 no smelter held less than 8 coal or 7 sand (hostile beams, Nominal). No loss in tools/fine.rs.

## The invariant to try (units: ticks of work of one smelter; a coal is 40, a sand 20; full rate asks 5 a tick)
L+ : smelter-ticks behind, never below 0. p: a craft's progress. For coal:
- V = all coal, belt and waiting items and debt too, less the progress. L+ <= V + cap. Exact, but for items that are forgiven.
- Coal is forgiven only with 5 waiting, a full belt and L = H = 10. So a second kind of count, without the supply side Q
  (L, H, belt, waiting: at most 29 items): J = G + (stock of A, R, E less progress) + credit for the time since the last coal
  turn of 6 and of 8. J grows by 2.44 + 3.67 a tick less the work of A, R, E, so it keeps up on its own as long as 6 and 8
  find something to do. When coal is forgiven, V is not the stricter one (V + cap >= J), and when H is empty J is not.
- When A is full use J_RE = G_RE + (R, E), when R and E are level with H use J_A = G_A + A. When all are, V is so large
  that L+ <= Lmax is enough. A smelter that stands still for want of coal makes one of these small, below Lmax.
- A smelter that stands still for want of sand: L+ is small by the sand counts, which allows a small fault in the coal ones.
For sand the same with L, H, E, P and the outside phase conveyor as the supply side, and A (by 6) and R (by 8) behind them.

## Another easy print, not used (candidate k5-7x4-4, found by EASY=5)
    i  B  B  P  D  D  s      P phase end: sand from the north to B and D. s sorter(coal): coal from the east to D,
    1  B  B  2  D  D  N      D's silicon out to the north. i inverted sorter(silicon): 1's silicon out to the west.
    A  A  C  C  3  E  E      1, 2, 3 unset unloaders. w unloader set to silicon, from C and E, out to the south.
    A  A  C  C  w  E  E      1 touches A, B; 2 touches B, C, D; 3 touches C, D, E.
2 and 3 can only move coal and sand, so each gets every second turn: 3.67 in 40 ticks. 1 gives each item every third: 2.44.
An unloader moves from the fullest to the emptiest of its smelters, so the levels stay close.
tools/gaps.rs: after tick 6000 no smelter ever held less than 7 coal or 7 sand, 1813 hostile beams, random orders, Nominal.

## An invariant for it, not needed
L: smelter-ticks behind. For each item and each set S of smelters a line
    L <= k_S * (stock of S in ticks of work, less the crafts' progress, plus what the unloaders owe S) + K_S
k_S bigger and K_S bigger for smaller sets. A line can only fail to grow if no unloader gives to S, and then a bigger set, with
levels no higher, has the stricter line. For all five smelters it is the count of all items (Behind.counted_by).
A smelter stands still only at stock 0 (sand 1): then its own line says that L is small.
What enters a set in 40 ticks and what it uses:
    coal  A 2.44/1, B 3.67/2 (with A), C 7.3/1, E 3.67/1, {A,B} 3.67/2, {A,B,C,E} 7.33/4
    sand  A 2.44/2, C 7.3/2, E 3.67/2, {C,E} 7.33/4; B and D are fed by P
    silicon out: {A,B} 2.44/2 by 1; C, E by w; D by itself

## Measured on candidate 16 (tools/lines.rs, Nominal, hostile runs)
L+ <= V holds with cap 0 for coal and for sand in every tick: the smelters are never further behind than what the print holds of
either item. L+ was at most 1003. With a full supply side (Q) L+ was at least 250 below V. Most held while a smelter lacks the item:
35 coal, 56 sand. So Lmax about 1200 (30 coal, 60 sand) should do. Then coal has much room: with L = H = 10 and 8 on the way it
is enough to look at A + R + E <= 4, where 6 and 8 both have something to do.
Order of stock, by the rules of the unloaders: r > h: 6 takes from R, not from H, and 8 lowers r - h at each coal turn.

## The coal lines, checked by Z3 (smt/coal.py, constants from smt/tune.py; result in results/coal-lines.txt)
smt/coal.py is a coarse model of the coal half, written by hand and not compared with sim2: any arrivals, any order of updates in a tick,
a smelter may lack sand only while L <= 1000 (assumed: it is what the sand half has to give), a coal turn of 6 at least every 17
ticks and of 8 at least every 11, never two within 5. y = 40 * coal - progress. For each event and each line: is the line kept?
Kept by every event: V, JB (coal of A, R, E and the credit of 6 and 8: this covers the jam), JA, JL, J2, L <= Lmax, and
how level the smelters are (BE: E against H, R, A; BR: R against H). A smelter that stands still for coal has L <= Lmax - 5.
Not kept, three cases:
- JS when the belt is stuck (L = H = 10, first item at the end): a few units short. GS = 279 with GB = 928 cures it, but then
  JB fails at 6 and 8 with H at 7, L about 1170. So the two constants pull against each other.
- JC when 6 takes the last coal of R (or H) for A while A holds 6 to 9 and E is full: up to 40 short. H gets coal from the belt every
  5 to 9 ticks then, which JC doesn't count. A line over L, H, R, A with the belt's credit was tried: 8 breaks it when it moves H to E.
- JC when 8 serves one of two smelters with the same number of items and the other one's craft is nearly done: up to 33 short. JC gives
  credit for three low smelters even if one is low; a ghost that counts the low ones since the last turn should do.
