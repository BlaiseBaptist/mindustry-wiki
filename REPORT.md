FINISHED - Seed: a first blueprint (copies of Best.oven(), the 4x2 print). Best.Seed() is NOT fully proved.

Setup: both checksums matched (bend dd76436b..., lean caaa9835...). zstd came from apt.
Lean's bin/ has its own clang with no C headers. If it comes first on PATH, `bend file -o exe`
fails with "stdbool.h not found". Put /usr/bin first when compiling. Merged t3/bend-laws-snapshot
up to c9e2bd8 (Same.bend, Supply.bend, Best.bend).

Verdicts (`$BEND <file> --verdict`, exact output): model/Seed.bend -> ALL PROOFS CHECK (about 35 s);
tests/model/seed.bend -> ALL PROOFS CHECK; model/Runs.bend -> ALL PROOFS CHECK.
Running tests/model/seed.bend (compiled) printed: 1.5/1.5/3 n=1 runs: 1; 2/2/4 n=2 runs: 1;
3/3/6 n=2 runs: 1; 2/2/4 n=1 runs: 0.

Public signatures (model/Seed.bend):
- law seed_exact: for q: R.Request, wants: Best.Wants(q), fits: Supply.Fits(q), n: Nat,
  least: Best.Least(q, n), exact: Exact(q, n); Runs.runs(q, Best.oven(), n)
- def Exact(q: R.Request, n: Nat) -> Type: n = 1+k and each copy gets exactly 1.5 coal/s and 3 sand/s:
  &jc &js, cn == 3(1+jc), (1+k)(1+cp) == 2(1+jc), sn == 3(1+js), (1+k)(1+sp) == 1+js
- def seed(+q: R.Request, +n: Nat) -> Runs.runs(q, Best.oven(), n) | (Runs.runs(q, Best.oven(), n) -> Empty)
  (Runs.decide; runtime fallback for any rates)
- def start(+q, +n, pos: Best.Yes(0 < n), works: Runs.runs(q, Best.oven(), n)) ->
  Lift.possible(Game.Layout, R.Request, l => Msch.valid(l), r => l => k => Runs.runs(r, l, k), P.w, P.h,
  P.items, q, n*8, n*66)
- print_valid: Msch.valid(print()) == True; print_w: P.w == 4n; print_h: P.h == 2n; print_items: P.items == 66n;
  print_trial: M.trial == True. print() is Best.oven().
- canon_rate: one copy on 1.5 coal/3 sand per second sustains 1 silicon per 40 ticks (kernel-checked:
  the state at tick 108 repeats with period 40, 1 silicon per period).
- Reusable: fill_scale, tick_scale, made_after: multiplying a feed's num, den and backlog by k >= 1
  leaves every tick unchanged except the backlog, so the silicon made is the same at every horizon
  (any parts list, any state).

GAP: Best.Seed() (every rate allowed by Supply.Fits) is not proved. seed_exact is Best.Seed with the
extra hypothesis Exact(q, n). It covers every request where coal = 1.5 n and sand = 3 n exactly, n is
Best.Least and the wanted rate is any amount up to 1.5 n, in any rational representation. For other
rates, seed(q, n) decides at runtime. A parametric proof would need invariants about belt float
positions, belt sleep and update order through M.tick. I judged that out of reach and did not start it.

Counterexample search (compiled, Nominal timing, 4x2 print): NONE FOUND.
- Runs.decide on 334 random requests (n=1): all run. Decide gets very slow on some rates
  (e.g. 19/20, 57/40, 76/1 ran more than 10 minutes), so I switched to simulation.
- Simulation: 20k warm-up ticks, then 100k ticks counted, on 2000 random per-copy rates with
  w <= 1.5/s, coal >= w and sand >= 2w (denominators up to 1000, multipliers 1 to 40, and random extras).
  No case fell more than 3 silicon short of w*t.
- Edge cases over 400k ticks: tiny rates (1/100/s, where belts fall asleep), coal or sand at 1000/s
  (feed backlog capped, belt always full), 1499/1000, and n = 2, 3, 5 splits. All met w*t within 1 silicon.
So I believe Best.Seed() is true, but it is unproved.

Other assumptions and notes:
- Same.frugal (from the merged branch) supplies the coal and sand budgets. Seed proves only silicon delivery.
- Exact is stated with witnesses jc, js. Deriving them from "2 cn == 3 (1+cp) n" needs divisibility
  lemmas, which I did not write.
- Msch.generate_all needs area <= 128, i.e. n <= 16 copies of this print. Larger requests need another seed.
- Runs uses Nominal timing (40 ticks per craft), as MACHINE.md says; it is not the game's float timing.
- No @unsafe, no holes, no assumed lemmas. I did not edit Machine.bend.
