# Feeds: Best.Seed for every feed that fits (interim, NOT finished)

Setup: bend 2.0.41 and lean 4.34.0 sha256 matched (lean resumed with curl -C -
after a reset). `$BEND model/Runs.bend --verdict`: ALL PROOFS CHECK.
Each file below: `$BEND <file> --verdict` printed ALL PROOFS CHECK.
No @unsafe, no holes, no assumed lemmas. tests/model/feeds.bend not written yet.

## Proved
model/Feeds.bend reduces Best.Seed() to one fact about one copy (Core):

    def live(cn: Nat, cp: Nat, sn: Nat, sp: Nat) -> M.Live
    def Core() -> Type:
      @cn:Nat -> @cp:Nat -> @sn:Nat -> @sp:Nat -> @a:Nat -> @d:Nat ->
        Best.Yes(Nat.is_le(Nat.mul(a, 1n+cp), Nat.mul(cn, d))) ->
        Best.Yes(Nat.is_le(Nat.mul(Nat.mul(2n, a), 1n+sp), Nat.mul(sn, d))) ->
        Best.Yes(Nat.is_le(Nat.mul(40n, a), d)) ->
        C.sustained(~M.Live, ~M.step, ~M.silicon, a, d, live(cn, cp, sn, sp))
    def seed_of(core: Core()) -> Best.Seed()

model/FeedsTick.bend (tick bridge, rate-free): on the full Work, the coal belt
(roll_c) and the sand belt (roll_s) change only the smelter's own count, and
the exit belt (roll_k) only the sold count; each equals the belt run on a
one-cell Work, lifted back. Belt loads use type CL (positions only).
model/FeedsEq.bend: sound Boolean equality on U32 (weq_ok, ueq_ok).

## Gap
Core is NOT proved, so no law of type Best.Seed() exists yet.

## Computed (scratch only, not committed)
- No failing rate found in random sweeps (coal and sand from about 1/100000 to
  20 per tick). The worst shortfall was about 3.4 silicon, a bounded constant.
- Belt into smelter: 1636 states, closed under one push and a roll with or
  without room. A check of the roll property on all of them as one proof term
  (nested ({==}, ...)) took 40 s on the fast checker.
- Free belt reopens within 34 ticks; at full feed it takes 1 item per 12 ticks.

## Plan for Core (what I was about to do)
1. Table file: generated belt table; All(P, 0, N) proofs for receive and roll
   (room True/False); a generic lemma taking All to each index.
2. Shift lemma: a roll on cmini(c) is the roll on cmini(0) or cmini(10) (room =
   c < 10), since no table state has a second item exit in the same roll.
3. Smelter visit and fill lemmas. Run over any order: visits commute. Asleep
   belts roll to themselves. Order invariant: 0 first, no duplicates.
4. FreeFlow, checked numerically: while the belt has room,
   G = P - b t - b max(h, (1 - l)/r - 1) never decreases, with b = min(r, 1/20),
   h the ticks until the belt reopens and l the feed level. So pushes are at
   least b (u - a) - 1.7.
5. Main induction: busy = 40 crafts + progress >= 40 rho t - K. At a starved
   tick, anchor at the last tick the smelter refused that item (it then holds
   10, plus at least 1 on the belt). FreeFlow plus conservation gives the
   bound with slack. Then sold >= crafts - 1, made stays 0, fault stays False.
