FINISHED. A law for any arrivals next to `Law.keeps`: it implies `Law.keeps` and `Law.runs`, it is decided for every design, and k2-cost126 fails it.

Files: `model/AnySupply.bend`, `tests/model/anysupply.bend`. `Law.bend` and `Blocks.bend` are unchanged by this task.
The report of the first task (P8, the quick conditions) is in this file at commit 3be396a and still holds.

**Verdicts seen** (`$BEND <file> --verdict`)
- `model/AnySupply.bend`: ALL PROOFS CHECK (about 30 s).
- `tests/model/anysupply.bend`: ALL PROOFS CHECK (just under 4 minutes).
- `tests/model/timing.bend` (first task), again after the merge of t3/bend-laws-snapshot: ALL PROOFS CHECK (14 minutes).

**Proved in Bend** (no @unsafe, no holes, no assumed lemmas)
- `keeps_any(o: L.Order, q: Rate.Request, d: B.Design, n: Nat) -> Type`: the statement, see below.
- `any_keeps(o, q, d, n, ok: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), h: keeps_any(o, q, d, n)) : L.keeps(o, q, d, n)`.
- `any_runs`, same arguments, `: L.runs(o, q, d, n)`.
- `any_decided(q, d, n) : keeps_any(L.Filed{}, q, d, n) | (keeps_any(L.Filed{}, q, d, n) -> Empty)`, for every design. It needs
  none of the three hypotheses of `Keeps_test` in Home.bend (fits, settled, legal), so it gives that form with `keeps_any`.
- `any_or_fails(q, d, n) : keeps_any(L.Filed{}, q, d, n) | Fails(q, d, n)` and
  `fails_not(q, d, n, w: Fails(q, d, n), h: keeps_any(L.Filed{}, q, d, n)) : Empty`. So a design fails exactly if a loop does too little.
  `Fails`: rates on offer, a luck, arrivals u that keep the guarantee, and a loop v after them with less silicon
  (Nominal) or less smelter work (Float) than asked.
- `settled_enough`, `enough_settled`: the guarantee is the same as a running count for each inlet that never owes a whole item.
- To refute a print: `gets`, `quiet`, `starves`, `starves_from` build a loop from stretches short enough for the kernel.
- In the tests: `cost126_fails() : Fails(p_k2_cost126_ask, p_k2_cost126, 1n)` and
  `cost126_refuted(h: keeps_any(L.Filed{}, p_k2_cost126_ask(), p_k2_cost126(), 1n)) : Empty`.

**What the statement says**
- Bring: in a tick an inlet's backlog (`State.levels`) grows by one item or by none. The rest of the tick is `Blocks.step`.
- Full: five items wait after the tick (`Blocks.capped` drops the rest).
- Guarantee: at r items a tick, at least floor(r t) items in every stretch of t ticks in none of which the inlet is full.
- Every inlet has arrivals of its own; nothing ties two inlets together.
- `rs` are the rates the print is connected for, `gs` the rates that are guaranteed. Both range over `Law.offers`, each on its own.
  They are tied in one case (`suits`): a linked phase conveyor gets a phase conveyor outside above 11 a second, titanium
  below. With the phase conveyor at least 11 a second are guaranteed.
- For each choice of rates, luck and timing one constant bounds the shortfall for all arrivals of any length.

**How k2-cost126 fails.** Both inlets are guaranteed exactly what the print uses, 3 coal and 6 sand a second. Sand comes
every 10 ticks, coal every 17 to 20. After 845 ticks of this both inlets are kept full. At tick 905 both smelters
hold ten sand and no coal, and 20 ticks lead back to the same state without a silicon. Evenly spaced coal 2% above its rate stops it too (computed).

**Computed only, not proved**
- Coal every i ticks and sand every j ticks, i up to 20 and j up to 10, did not stop k2-cost126 within 900 ticks. Neither did full inlets
  within 3,600. A test with regular arrivals would miss this failure; it needs coal that drifts against sand.
- No other print was tried against `keeps_any` here.

**Gaps**
1. The decision goes through all states and all arrivals up to a bound of 2^(bits of a state). It is a proof that
   the question is decidable, not a program to run. A usable check for one print is missing. To pick up: replace the
   search in `keeps_or_loop` by a list of reached states that is closed under all arrivals.
2. No print is proved to keep `keeps_any`. `any_or_fails` says only that one of the two holds.
3. The decision is for the file's build order (`L.Filed`). For `L.Built` the same steps should work with `Calm.begin_ok`
   and `L.is_order` as a hypothesis; not done.
4. `any_keeps` and `any_runs` need legality: no inlet's own rate may exceed 30 a second, and `Law.runs` has budgets.
5. All timers start together, and the tick is as given in Blocks.bend. The game's source was not read.
6. `Law.keeps` itself stays undecided for all rates (see 3be396a).
