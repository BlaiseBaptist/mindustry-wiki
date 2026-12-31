# Class 1*: prints laid out simply for which the sums fail

**Nothing here is proved.** "Searched" is every reachable state of a small model, "tested" is random runs. No print of the class falls behind.

| print | why the sum fails today | does it keep up? | with the sharper sum |
| --- | --- | --- | --- |
| fluids/coal-k2-6x2, coal-k6-7x5 | outlet 30 of 30, short crafts | yes: searched, tested | covered (S) |
| metaglass/k2-2x6 | the same | yes: searched, tested, proved by metaglass | covered (S) |
| multi/press-k1-3x4 | the same, 2 items a craft | yes: searched, tested, proved by multi | covered (S) |
| fluids/coal-k2-4x3, k3-6x3, k4-6x4, k4-8x3 | outlet 40 of 30 | yes: searched, tested | prove the print with titanium outlets |
| fluids/coal-k5-6x5 | 40 and 30 of 30, one maker at two outlets | yes: tested as a whole | titanium outlets, and two outlets a maker |
| metaglass/k3-6x3, k4-6x4 | outlet 40 of 30 | yes: searched, tested | prove the print with titanium outlets |
| multi/crucible-k1-3x4 | outlet 120 of 90 | up to 4.5/s, not more: searched, tested | 4/s by (S); 4.5/s needs the fixed order |
| multi/crucible-k2-6x4-one-out | outlet 200 of 90 | 10.67/s: tested only | open |
| phase/k2-4x3-proved, k2-6x2 | sand -10 | yes: tested | sand +60 (L), 160 runs |
| phase/k4-6x4 | sand -240 | yes: tested | sand +24 (L), 160 runs |

Files: `outlets.txt` (capacity.cpp, busy.cpp), `stock.txt` (stock.py), `whole.txt` (whole.py: all 16 prints as a whole, 32 runs each), ratchet.cpp.

## (S) Outlets: count what is sold, not what waits

With floats a craft of 30 is now and then a tick short, so 2 items come in a little less than 30 ticks. If both makers end in the same tick, one item
waits each time, and over very many crafts the stores do fill. So "few items wait" is false. But a belt that never lacks an item takes one
in 15 ticks, and that is all that is owed. What to keep, for an outlet b with k makers, an item worth T / c steps:

    F = min(U, K - k w)      U: made items and steps in the makers of b, w: ticks until b has to take an item (phase + 5 i)
    each tick:  (T / c) * (items onto b) + change of F  >=  makers of b that work or are full

U pays for a tick of work exactly (a short craft gives one more). K - k w pays while something waits, if **k 5 g <= T / c** for every entry
(today: the sum of all 5 g c is at most the shortest craft).
At a rate below the makers' own, T / c is the time in which one item is owed: 15 ticks for the crucible at 4/s. When nothing waits U is small, so the other one isn't the least; when a maker is full U
is large, so U isn't. A full maker is then a third reason to stand still, beside "no power yet" and "little stock".

Not in the small search: stores of full size (tested), and coal-k5, where one maker has two outlets (tested as a whole).

## (B) 40 of 30: only when nobody lacks supply

**Left alone. The prints to prove are the ones with titanium outlets**: the same tiles and score, 2 dearer for each such outlet, and covered by today's sums
(coal k2-4x3, k3-6x3, k4-6x4, k4-8x3, k5-6x5; for metaglass k3-6x3-fast and k4-6x4-fast, which are proved). What follows is only for the record.

One maker comes in from behind, one at the side. After an item from behind the side waits up to 25 ticks, after one at the side the other
waits 5. If the maker behind keeps pausing for 5 ticks, the side gets in only once in 35 ticks: capacity without BUSY finds that loop. But a maker
lacks supply only while the stock is low, and then the debt is at most LOW. So: debt of sales <= LOW + full stores + V(state), where V is only asked to
hold in ticks in which every maker works or is full. capacity finds that V exists (never more than 80 ticks). I have no short formula: it has to know who came
in last and how far the craft of the maker behind is. Titanium outlets (2 dearer each) are covered today.

The crucible at 4.5/s has a loop of 110 ticks that loses if the order of the updates changes from tick to tick. With one order, which a busy belt
can't change since it never sleeps, 4.5 holds for both.

## (L) Stock: a starved maker's line is nearly empty

`brim` counts a full line and full credit beside a maker that lacks the item. But that maker takes the next item it can get. M: stock in the makers
in steps, R_i: ticks maker i can work, E: items at the end of a phase conveyor, s = q (items a tick of the line) - k, G: one item, two for a belt.

    for every maker i:  debt <= M + q E + q (1 + H)                                       H = 1 for a phase conveyor, 3 for a belt
                   or   M + q E + s R_i >= [all full] - T k + s (T (C / n - 1)) - G       the line never ran empty since all was full
    and for a phase conveyor:  E <= 2  or  R_i >= T (C / n - 1) - 24

H = 2 for a belt is too little: it failed by 1 to 3 steps when a full belt was about to hand an item over, and somebody waited outside.
R_i = 0 when i starves, and then the second line asks for more than the makers can hold. So the debt is at most
LOW = q (n - 1 + C (k - 1)) + q (1 + H) (+ 2 q), and what counts is LOW < FULL, what full stock with line and credit pays for.

**What the proof by hand for two weavers has that the general one lacks:** the belt's own wait (`lead` in WeaverPace: 0 to 5 ticks) instead of a full
line, and that filling up takes 5 ticks an item (5 a + r <= 225 for each weaver, or the debt is small). (L) is the first of the two. The second isn't needed up
to four weavers; by my estimate it would give 20 to 45 steps more for each further maker.

## Where it goes in GenAuto

- (L): `Cert.brim`, `plenty`, `line_ok`; the two lines above are new facts between ticks (`Inv.Stocks`), R_i comes from `Spot.Make`.
- (S): `Cert.out_ok`, `limit`, `Tally.Outlet`; "full" joins the reasons to stand still, and the count is of items onto the outlet.
