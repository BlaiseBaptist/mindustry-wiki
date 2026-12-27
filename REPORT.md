FINISHED

# Answer: Best.best without Best.Seed()

Branch claude/bend-answer, from t3/bend-laws-snapshot at 806e34c. New files only: model/Answer.bend,
tests/model/answer.bend, REPORT.md. Best.bend needed no change: everything used was already public.

## Public signatures (model/Answer.bend)

    def Stuck(+q: R.Request) -> Type:
      Supply.Fits(q) & (Runs.runs(q, Best.oven(), Best.copies(q)) -> Empty)
    law answer:   for one_oven: Best.OneOven(), bound: Best.TrialBound(), +q: R.Request
                  Best.Answer(q) | (Best.Unserved(q) | Stuck(q))
    def count(-q: R.Request, a: Best.Answer(q)) -> Nat          # the n of (x, n, ...)
    def Count(-q, r: Best.Answer(q) | (Best.Unserved(q) | Stuck(q))) -> Type
        # Inl{a} => {count(q, a) == Best.copies(q) : Nat};  otherwise Unit
    law counted:  for one_oven, bound, +q;  Count(q, answer(one_oven, bound, q))
    def exact(+q: R.Request, +n: Nat) -> Maybe<Seed.Exact(q, n)>
    def seeded(+a, +p, +c, +s, fits: Supply.Fits(Best.ask(a, p, c, s))) ->
        Runs.runs(Best.ask(a,p,c,s), Best.oven(), Best.copies(Best.ask(a,p,c,s))) | Stuck(Best.ask(a,p,c,s))

## How it works

- answer mirrors Best.best: wanted 0 gives Best.zero; Supply.Refuted gives Best.unserved.
- On Fits, seeded first runs `exact`. The only candidate witnesses are
  jc = cn/3 - 1 and js = n(1+sp) - 1, and each of Exact's four equations is
  checked with Nat.is_eq (soundness from M.nat_sound). If all four hold,
  Seed.seed_exact gives the run with no simulation (wants is {==}, and Least
  comes from Best.least). Otherwise Seed.seed (Runs.decide) is run at
  n = Best.copies(q): a refutation becomes Stuck(q) = (fits, refutation).
- When the print runs, `built` is Best.enough with the run in place of seed(...), reusing
  Best.answer, ceil_pos, rival_print and least_of; it pairs the answer with {==} for its count.
- counted: the answer is produced as Counted(q) = &a:Answer(q) ->
  {count(q,a) == copies(q)} and then projected, and forget_count proves that the
  count survives the projection. When wanted is 0 the count is 1 = copies(q) by {==}.

## Verdicts seen

    $BEND model/Answer.bend --verdict          -> ALL PROOFS CHECK   (35 s)
    $BEND tests/model/answer.bend --verdict    -> ALL PROOFS CHECK   (36 s)

Kernel-checked in the test: exact finds witnesses for 1.5/1.5/3 at n=1 and 3/3/6
at n=2, and rejects 2/2/4 at n=2 (1 coal/s per copy). Best.copies gives 1 and 2.
With OneOven and TrialBound abstract, answer reduces to an Answer for 1.5/1.5/3
and 3/3/6, so the exact path needs no simulation. It reduces to Unserved for
coal 1 < wanted 3, and to an Answer for wanted 0. counted is applied to 3/3/6.
The compiled main (simulated seeds) printed:

    1.5/1.5/3 (exact path): 1      2/2/4 (simulated): 1      1/1/2 (simulated): 1
    7/5 7/5 14/5 (simulated): 1    3/2 50 50 (simulated): 1  3 1 6 (short): 0

## Gaps and assumptions

- No @unsafe, holes or assumed lemmas. OneOven and TrialBound stay hypotheses, as in Best.best.
- Stuck is a real outcome of the type. That the 4x2 never gets stuck is exactly
  Best.Seed(), which is still unproved; no counterexample is known (see the Seed report).
- Runs.decide can be very slow on some rates (19/20, 57/40, 76/1 in the Seed report): correct, but slow.
- exact covers every form of the rates: 2cn = 3n(1+cp) forces 3 | cn and jc = cn/3 - 1, and
  sn = 3n(1+sp) forces js. Its completeness is argued here, not proved; only its soundness is proved.
