INTERIM

# Session two: p_k2_cost127 runs for every request (Table.Runs for k = 2)

Print being proved: p_k2_cost127 (2x6), the table's coming row for k = 2. It is as easy as k2_6x2: the
same machine turned by a quarter, only its outlet belt is slower. The invariant and its test cover both,
and no Bend proof had been started for k2_6x2, so switching costs nothing.

## Proved in Bend: model/TwoRuns.bend (--verdict prints ALL PROOFS CHECK, 17 s)
The short machine and that it is the model on this print, for every luck, timing (P8's Float too), supply,
update order and state. Run holds what is fixed (Env: gain, full mark, the two neighbour orders, the two
supplies per tick) and the state U.
- compiled(+t, +l, +c, +s) -> B.compile(Job{two_fed(c, s), t, l}) == Plant{parts(..), feeds2(..)}
- run_eq(fuel, st, g, fu, e1, e2, t) -> B.run(fuel, parts, t, wk(st)) == wk(mrun(fuel, .., st))
- step_eq(+x: Run) -> B.step(emb(x)) == emb(mstep(x))
- init_eq(+t, +l, +c, +s) -> B.init(Job{two_fed(c, s), t, l}) == emb(run0(t, l, c, s))
- silicon_eq, coal_eq, sand_eq (x) -> B.silicon(emb(x)) == msold(mreport(x)), and so on
- dial_eq, work_eq (x) for L.dial and T.work_on; made_eq: any per-tick count, totals over n ticks
For another print with gates or two smelters on one belt: scan2 and emit_pick (a smelter's search over two
neighbours) hold for any print. givec, gives (a supply belt through one or two gates), ok_ and go_ with
sorter, both, side (silicon through one gate, two gates, from the side) are generated from a small table.

Also proved there, the parts of the invariant (written by explore/two/tail.py):
- at_, len_, go1..3_ok, ogo1..3_ok: how far the items are from the end; what a visit of a supply belt
  (one item given, or a jam) and of the outlet belt does to that, for 1 to 3 items.
- feed_c, feed_s: a tick's feed keeps the credit, the belt's travel times and the coal (sand) line, for any
  number and distance of items and any supply that is at least the use. No list of rates.
- smelt_ok: a smelter's whole update, both timings. visit_ok, run_ok: the invariant Loop holds after any
  update and after mrun, for every update order and fuel at least the visits left.
Not proved yet: the step from one tick to the next, so neither runs nor keeps.

About model/Behind.bend (session three): counted_by fits this print as it stands, with the whole print's
stock and work in one count. My proof goes through it; nothing in it needs to change.
About a stricter supply rule: feed_c and feed_s use of the supply only `use`: it adds at least what is
asked. Their core, feed_x.if, takes any backlog after the tick's arrivals, so arrivals of 0 or 1 item
that keep up with the use would fit; the five-item cap of Law's feed is used in cut_x only.

## For the session that waits: does gen.py carry over to a second print?

The method does, the script does not: explore/two/gen.py is written anew on its pattern.
- Kept: a short state Z, one closed form per block visit with a proof that B.visit equals it, then the
  update loop for any order, the feeds, the tick, step_eq and init_eq. The outlet belt, the feed rounds
  and the empty belts keep their text with other indices. The lemmas on Which, perm and mscan carry over.
- Hard-wired to the 4x2 and to be rewritten: one smelter at index 0, both inlet belts facing it, a
  silicon that always enters the outlet belt at its start, four neighbours of which one takes silicon.
- New here: gates (a give goes through one or two of them and may turn a flip bit), two smelters that share
  the outlet belt, and a side entrance to that belt besides the one from behind.
- The invariant is a new one, with no deadlines. It covers every request at or below the full rate and
  every supply at or above the use: explore/two/INVARIANT.md. It may well fit the 4x2 too (not tried).

## Why this print is easy
State: two smelters, two flip bits, the outlet belt, two supply belts outside, their backlogs. The gates
hold nothing. Coal and sand never share a belt; silicon passes the gates only to the outlet and turns no
flip bit. Neighbour orders: 2 for S1 (outlet belt from behind or from the side), 2 for S2 (no effect but
its counter); the other orders change nothing. The 4x3 has an armored belt and an overflow gate in a row,
so one item can hold up another there.

## Tested, not proved (explore/two)
- compare.sh: the Python machine equals model/Blocks.bend in 24 runs of 3,000 ticks.
- ghost.py: the invariant holds after every block update in 100 runs of 2,500 ticks on both prints and in
  160 more on this one: random requests from 1/36 of the full rate up, supply at the use, just above it
  and up to 11 a second, both timings, all neighbour orders.
- whole.py: the form being proved (one count for the whole print): 170 runs, and 100 more at rates within
  5 % above the use in steps of 1 / 20000 (2,000 ticks each), no violation. Two broken versions fail.
