INTERIM. A law for any arrivals (model/AnySupply.bend)

Task: a second law next to `Law.keeps`, for arrivals of 0 or 1 item a tick with a guaranteed
rate; that it implies `Law.keeps` and `Law.runs`; that it can be decided; that it refutes k2-cost126.
The report of the first task (P8, quick conditions) is in this file at 3be396a.

Checked so far (`$BEND model/AnySupply.bend --verdict`: ALL PROOFS CHECK)
- `keeps_any(o, q, d, n)`: the statement.
- `any_keeps(o, q, d, n, ok: M.Yes(B.legal(d, share)), h: keeps_any(o, q, d, n)) -> L.keeps(o, q, d, n)`.
- `any_runs`, same hypotheses, `-> L.runs(o, q, d, n)`. The budgets for coal and sand come from legality.
- `settled_enough`, `enough_settled`: "at least floor(r t) in every stretch in which the inlet isn't
  full" is the same as a running count that never owes a whole item.

What the statement says
- Bring: in a tick an inlet's backlog (State.levels) grows by one item or none. Nothing else changes.
- Full: five items wait after the tick (Blocks.capped drops the rest).
- Guarantee: at r items a tick, at least floor(r t) items in every stretch of t ticks in none of which the
  inlet is full. Each inlet has its own arrivals.
- One constant c for all arrivals, for each supply, luck and timing.
- `rs`: the rates the print is connected for; `gs`: the rates that are guaranteed. Both range over
  `Law.offers`. They differ in one case only: a phase conveyor with a link gets a phase conveyor outside
  above 11/s, titanium below. With the phase conveyor at least 11/s are guaranteed.

Part 3 checks too: any_decided and any_or_fails decide keeps_any for every design. Missing: k2-cost126 (part 4).
