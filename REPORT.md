PAUSED (not finished): search-second, small prints for k = 6 (area 26 to 34) and k = 7 (30 to 39), second program

k: smelters the request w needs. A box is asked for any w above (k-1) x 1.5/s, with k or more smelters in it.
Program: explore/search-second (Rust): SAT over blocks per tiling, long-run flow cuts, sim2 for what passes.
It shares no code with explore/sat/small; neither that nor port_search.py was read.

PROVED (Bend): nothing by this session.

COMPUTER-CHECKED, whole box, under the assumptions below. "Every rate" = every w above (k-1) x 1.5.
- k = 6, nothing at every rate, cuts alone: 13x2, 14x2, 15x2, 16x2, 7x4, 6x5.
- k = 7, nothing at every rate, cuts alone: 15x2, 16x2, 17x2, 18x2, 8x4.
- k = 7, nothing from 9.05/s on: 9x4 (1699 layouts pass the cuts, all fail in sim2), 6x6 (16, all fail).
  From 9 to 9.05/s these layouts are open, since sim2 was asked for 9.05/s and more.
- k = 1 to 5, nothing below 8, 12, 18, 24, 28, at every rate, cuts alone; except 11x2 for k = 4: 3792 layouts pass
  the cuts and all fail from 4.55/s on. That 8, 12, 18, 24, 28 are reached: the fixture prints pass (full speed).
- More than k smelters (k = 4 to 7, 13 boxes, 19x2 with 8 and 9 among them): nothing at every rate, cuts alone.
- Other areas have no box that holds k smelters and a free cell.

UNFINISHED
- k = 6, 8x4 = 32: 53 of 54 tilings hold nothing from 7.55/s on. Tiling 31: 18 of its 64 parts done, 342 layouts found,
  by the search itself. Of the 125 measured (results/8x4k6.range), each passes 7.55 to 7.80/s in all 6 orders
  sampled; 108 have gaps at 7.85 or 7.90 and pass 7.95 and 8.00 in all 6; 17 pass up to 7.95 in all 6.
  R is about 8.0/s; passes at 8.05 are within the error (0.06/s). Tests: 6 sampled placement orders, 16 supplies
  (exact to full, coal and sand separately), 24000 ticks, sim2 Float, bridge or phase inlets as drawn. NOT done: all orders,
  drift, the other kind of inlet, real game, cost, JSON files. So none is "accepted".
  108 more pass 7.55 and 7.65/s in one order but, in the 9 sampled, only 2 of 6 orders.
- k = 6, 17x2 = 34: 218 of 236 tilings, nothing so far (2004 layouts pass the cuts, all fail from 7.55/s). 18 open.
- k = 7, 19x2 = 38 with exactly 7 smelters: open. Only searched for full speed, with a leak rule since narrowed.
- DRAT proofs: 8 formulas checked by dratify, all verified; those were from older runs. The final ones aren't checked.
- Outlets by bridge or phase out of the print (--link-out): not run for low rates (see RULE QUESTIONS).
- Comparison with explore/sat/small: not started; nothing of it was read.

ASSUMPTIONS
- sim2 is right. Failing layouts fail in each of 4 placement orders (sampled), 24000 ticks, 200000 if only slow.
- Coal or sand is lost if it is offered to an outlet directly or through sorters and gates. Average flows and caps hold.
- One coal and one sand inlet (R4); titanium belts outside at pushes and outlets. No mass driver (too big).
- Any empty cell may be a node; the 10-link limit isn't enforced. A block nothing can enter counts as empty.
- F1, F2, F3: none assumed; a print that breaks each one passes the cuts and runs in sim2 (cargo test).

TESTED: fixture prints up to k = 9 pass cuts and runs; k10-10x6 is cut for a useless gate and is slow in one order at
exact coal. Changed prints that run: about 6200 at full speed or low rates with the last leak rule, 0 excluded wrongly.

FAILED, and corrected: a cut that dropped a print when one smelter stood still; full speed asked of all; a leak rule that
ignored belts kept full by another item; "a useless block can be left out" (18 changed prints stop without it).

RULE QUESTIONS: may an outlet be a bridge or phase conveyor that links out of the print? Read here as no. No numbers for yes.

RUNNING at the pause: 8x4, tiling 31. NEXT (resumes from the saved parts; about 2 hours or more on 4 cores), in explore/search-second:
  cargo run --release -- box 8 4 6 --from 31 --to 32 --out results      then   box 17 2 6 --out results,  box 19 2 7 --out results
