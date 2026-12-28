INTERIM (branch claude/bend-fable-flow, task: model/Flow.bend). Steps (d) and (e) are proved from the
tick model for any plant that passes a decidable check; the check is not yet proved for every design.

Verdicts seen (bend 2.0.41, lean 4.34.0, both sha256 as given):
  $BEND model/Runs.bend --verdict        -> ALL PROOFS CHECK
  $BEND model/Flow.bend --verdict        -> ALL PROOFS CHECK
  $BEND tests/model/flow.bend --verdict  -> ALL PROOFS CHECK

PROVED (kernel-checked, no @unsafe, no holes, no assumed lemma), in model/Flow.bend:
  Info = Lane{nocoal, nosand, open} | Core{nocoal, nosand, live, mine} | Rest   (one per part)
  sound(+infos: +List<Info>, m: P.Plant) -> Bool          decidable; reads only parts and feeds
  tick_paid(+m, s, +infos, +snd: M.Yes(sound(infos, m)), cl: Clean(infos, cells_of(s)))
      -> Paid(infos, pot(infos, s), awake(infos, s), P.tick(m, s))
    one tick keeps every cell clean, and pot' + 40 * delivered <= pot + awake, awake' <= awake.
  made_le(n, +x: P.Live, +infos, inv: Inv(infos, x))
      -> I.covers(Nat.mul(C.made(~P.Live, ~P.step, ~P.silicon, n, x), 40n),
                  Nat.add(lpot(infos, x), Nat.mul(n, lawake(infos, x))))
    (d) in n ticks at most one silicon per 40 ticks per counted smelter, plus the start potential.
  enough(+j: P.Job, +infos, +num, +den, +snd: M.Yes(sound(infos, P.compile(j))),
         s: C.sustained(~P.Live, ~P.step, ~P.silicon, num, den, P.init(j)))
      -> I.covers(Nat.mul(40n, num), Nat.mul(den, lawake(infos, P.init(j))))
    (e) a job sustaining num/den silicon a tick has >= 40 num / den counted smelters in its order.
What sound says (so what "counted" means; nothing dynamic is assumed):
  - a belt's exit takes every item the belt may hold, and silicon never moves from a belt that is
    not open to an open belt; outlets are open (this is (b): delivered silicon was on open belts);
  - a smelter is Nominal (gain 1, full 40); if not live it lacks power or has nocoal/nosand (then
    its buffer of that item is always empty: this is (a) for one smelter); a live smelter that is
    not counted unloads only onto belts that are not open;
  - a feed's belt may hold the feed's item.
  Smelters that run part of the time need no special care: the bound is on silicon delivered.
  No fault of the model is used. Side belts are covered: any belt may be handed silicon.
EXHAUSTIVELY COMPUTED: table (Flow.bend): the 40 progress values of Nominal timing, each stepped once.
tests/model/flow.bend: the 4x2 print with concrete infos is sound and has 1 counted smelter; two
  wrong info lists are rejected by sound.

NOT DONE (exact statements):
  S. For every legal design d there are infos with sound(infos, P.compile(P.job(d))) in which every
     counted smelter (mine) is powered, has an open belt among its outs, and has a coal inlet and a
     sand inlet whose belt chain ends in it. Plan: label each belt with the smelter its exit chain
     ends in (fuel = number of parts); open = no label. The open/powered part needs only that
     labels are monotone in fuel; the coal/sand part needs that n steps of fuel are enough.
  F. From S: Floor's facts for the counted smelters (one coal and one sand inlet tile each, a
     silicon belt shared by <= 3, a node shared by <= 14), hence
       runs(q, d, n) -> I.covers(Floor.floor(k), Nat.mul(Place.w(l), Place.h(l))),
     k = Floor.up(40 num, den n) for num/den = R.per_tick(wanted). (c) is not started.
P8 (Float timing): the bound is derived from the Nominal conjunct of runs alone, so it holds for
  every print that also passes Float timing. Nothing about Float timing is proved here.
No counterexample to the target was found.
