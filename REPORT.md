FINISHED — model/Supply.bend and tests/model/supply.bend (branch claude/bend-supply)

Setup: sha256 of bend-2.0.41-linux-x64.tar.gz and lean-4.34.0-linux.tar.zst both matched.
Verdicts seen (`$BEND <file> --verdict`, last line of output):
  model/Supply.bend -> ALL PROOFS CHECK;  tests/model/supply.bend -> ALL PROOFS CHECK;
  model/Runs.bend -> ALL PROOFS CHECK (before and after). No @unsafe, holes or assumed lemmas.
  (The bend binary tried to reach bend-lang.com, which this sandbox blocks; verdicts were unaffected.)

Public signatures (model/Supply.bend; M = Machine, C = Cycle, R = Rate, Runs, Game):
  type Side is Data: OfCoal{} OfSand{}     # coal gauge: coal 1, silicon 1; sand gauge: sand 1, silicon 2
  def paid(g: Side, n: Nat) -> Nat          # OfCoal: n; OfSand: Nat.mul(2n, n)
  def held(+g: Side, x: M.Live) -> Nat      # weight of all items on belts and in smelters (stock + buffer)
  def take(g: Side, coal: Nat, sand: Nat) -> Nat;  def taken(g: Side, t: Nat, +x: M.Live) -> Nat
  law step_ledger: for +g: Side, for x: M.Live
    R.NatLe(Nat.add(paid(g, M.silicon(x)), held(g, M.step(x))), Nat.add(take(g, M.coal(x), M.sand(x)), held(g, x)))
  law ledger: for t: Nat, for +g: Side, for +x: M.Live
    R.NatLe(Nat.add(paid(g, C.made(~M.Live, ~M.step, ~M.silicon, t, x)), held(g, C.run(~M.Live, ~M.step, t, x))),
      Nat.add(taken(g, t, x), held(g, x)))
  law init_empty: for +g: Side, for +j: M.Job — {held(g, M.init(j)) == 0n : Nat}
  law silicon_le_coal: for +j: M.Job, for +t: Nat
    {Nat.is_le(C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(j)), C.made(~M.Live, ~M.step, ~M.coal, t, M.init(j))) == True{} : Bool}
  law silicon_le_sand: same, with Nat.mul(2n, <silicon made>) on the left and ~M.sand on the right.
  def Fits(q: R.Request) -> Type      # Request{w, c, s}: R.Le(w, c) & R.Le(R.scale(2n, w), s)
  def Short(q: R.Request) -> Type     # {R.is_le(w, c) == False{}} | {R.is_le(R.scale(2n, w), s) == False{}}
  def Refuted(+q: R.Request) -> Type  # @l:Game.Layout -> @n:Nat -> Runs.runs(q, l, n) -> Empty
  law within_supply: for +q: R.Request, for +l: Game.Layout, for +n: Nat, for ok: Runs.runs(q, l, n) — Fits(q)
  law starved: for +q: R.Request, for short: Short(q) — Refuted(q)
  def possible(+q: R.Request) -> Fits(q) | Refuted(q)   # runtime: two R.is_le tests

The invariant (step_ledger): on each gauge, weight delivered this tick + weight held after
<= weight the feeds placed this tick + weight held before. It is proved for EVERY Live state
(not only reachable or Safe ones), every layout, timing and feed rate. Cases covered:
crafts (inputs leave the stock only when the craft ends), unloading from smelter buffers,
feed items placed into any port cell (belt or smelter), wrong items at the exit (they vanish
and only lower the left side), refused offers, faults (deliver = 0), lost updates, and items
taken and delivered within the same tick. A belt may hand an item to its own index; the update
then overwrites it (a loss). The proof handles this with a "total except entry i" sum
rather than by ruling it out. No counterexample exists: conservation holds for every layout.

Tests (tests/model/supply.bend): 1.5 silicon/s from 1 coal/s + 3 sand/s is refuted for every
layout and n (`no_layout`), and applied to the 4x2 print with 3 copies; 1.5 from 2 coal + 2.9
sand is refuted on sand; 1.5/1.5/3 gets Fits (`enough`); `possible` answers False/False/True;
silicon_le_coal (Nominal) and silicon_le_sand (Float) instantiated on the 4x2 print at 900 ticks.

Gaps and assumptions:
- All of this is about the tick model in Machine.bend, not the game; MACHINE.md lists the known
  differences. Conservation itself does not depend on the timing or on any of those differences.
- Stronger than asked: within_supply and starved hold for every n, including n = 0 (where
  runs forces wanted = 0). Callers with n > 0 can use them unchanged.
- "coal < wanted" is stated as R.is_le(wanted, coal) == False{}, the exact negation of R.Le;
  likewise for sand < 2 * wanted with R.scale(2n, wanted).
- Fits(q) does NOT mean q can be served by any layout; nothing here claims that.
- Nothing depends on the body of M.trial. I checked this by editing trial's line locally:
  both files still printed ALL PROOFS CHECK. Machine.bend was then restored and is unchanged
  on this branch.
- The per-second to per-tick conversion is undone exactly (per_tick_back), so Fits compares
  the request's own rates.
