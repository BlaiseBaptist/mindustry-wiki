import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./BlastFeed.bend as Bf
import ./BlastLoop.bend as Bp
import ./BlastOne.bend as Bl
import ./BlastOrder.bend as Bo
import ./BlastSteps.bend as Se
import ./BlastRuns.bend as Ru
import ./BlastStart.bend as St
import ./BlastWhole.bend as Wh
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraClose.bend as C
import ./PyraCredit.bend as Cr
import ./PyraFeed.bend as Fe
import ./PyraFill.bend as Fi
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraNext.bend as Pn
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTick.bend as Tk
import ./PyraTurns.bend as Tu
import ./PyraWhole.bend as Pw
import ./Rate.bend as R
import ./Timing.bend as T

# For any tables of belt rows that pass the check of PyraTable.bend (BlastAny.bend puts
# them in): THE 4x2 FOR ONE BLAST MIXER (8 tiles, cost 61) KEEPS UP AT EVERY RATE UP TO 3/4
# BLAST COMPOUND A SECOND, whatever pattern spore pods and pyratite come in, for every
# neighbour order: under Nominal timing it delivers the blast compound, under Float the
# mixer does the work for it (AnyUp of GenUp.bend for the recipe blast_compound).
# Written by explore/blast/gen_any.py and fill.py.

# ---- The start ----

def quiet_order() -> Bo.Ord(32n, Nil{}, [0n, 1n, 2n, 3n, 5n, 6n, 7n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, {==}))))))

def quiet(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +t: M.Timing, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat) -> Wh.Quiet_id(t, rsS, rsO, N, D, Nat.mul(80n, D), 0n, Nat.mul(80n, D), Nat.mul(719n, D), ew0, ew1, 0n, 0n, St.fresh()):
  (quiet_order(), (C.quiet_belt(rsS, N, Nat.mul(80n, D), 0n, ew0, Nat.mul(79n, D), iS, jS), (C.quiet_belt(rsS, N, Nat.mul(80n, D), 0n, ew1, Nat.mul(79n, D), iS, jS), (C.quiet_craft(t), (({==}, {==}), (A.zero_le(Nat.mul(719n, D)), (C.quiet_sales(t, D, Nat.mul(80n, D)), (A.zero_le(Nat.mul(5n, Nat.mul(80n, D))), A.zero_le(Nat.mul(5n, Nat.mul(80n, D)))))))))))

# ---- For all arrivals ----

def all_sold(+w: +List<S.Haul>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +codes: +List<Nat>, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +gn0: Nat, +gp0: Nat, +gn1: Nat, +gp1: Nat, +r0: R.Rate, +r1: R.Rate, +fD: T.Le(N, D), +fq0: T.Le(Nat.mul(80n, D), Nat.mul(1n+gp0, ew0)), +fg0: T.Le(Nat.mul(1n+gp0, ew0), Nat.mul(80n, D)), +fn0: T.Le(N, Nat.mul(gn0, ew0)), +fq1: T.Le(Nat.mul(80n, D), Nat.mul(1n+gp1, ew1)), +fg1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(80n, D)), +fn1: T.Le(N, Nat.mul(gn1, ew1)), +e0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn0, gp0}, 0n)), +e1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(80n, D), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{}))), Nat.add(Nat.mul(719n, D), Nat.add(Nat.mul(3n, Nat.mul(80n, D)), Nat.mul(79n, D))))):
  Ru.sells(w, True{}, codes, rsS, rsO, N, D, Nat.mul(80n, D), 0n, Nat.mul(80n, D), Nat.mul(719n, D), ew0, ew1, gn0, gp0, gn1, gp1, r0, r1, 35n, 29n, okS, okO, iS, iO, jS, jO, fD, @lin{{ 35*N <= 5*(80*D) ||| N <= D :: fD }}, @lin{{ 719*D + (N + 35*N) <= 16*(80*D) + 0 ||| N <= D :: fD }}, @lin{{ 0*(80*D) + (8*(80*D) + (79*D + 0)) <= 719*D }}, @lin{{ 1*(80*D) <= 80*D }}, @lin{{ 80*D <= 80*D }}, {==}, fq0, fg0, fn0, fq1, fg1, fn1, @lin{{ N <= 80*D ||| N <= D :: fD }}, @lin{{ 35*N <= 80*D ||| N <= D :: fD }}, 0n, 0n, 0n, False{}, St.fresh(), quiet(rsS, rsO, okS, okO, iS, iO, jS, jO, M.Nominal{}, N, D, ew0, ew1), @lin{{ N <= 719*D ||| N <= D :: fD }}, e0, e1)

def all_work(+w: +List<S.Haul>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +codes: +List<Nat>, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +gn0: Nat, +gp0: Nat, +gn1: Nat, +gp1: Nat, +r0: R.Rate, +r1: R.Rate, +fD: T.Le(N, D), +fq0: T.Le(Nat.mul(80n, D), Nat.mul(1n+gp0, ew0)), +fg0: T.Le(Nat.mul(1n+gp0, ew0), Nat.mul(80n, D)), +fn0: T.Le(N, Nat.mul(gn0, ew0)), +fq1: T.Le(Nat.mul(80n, D), Nat.mul(1n+gp1, ew1)), +fg1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(80n, D)), +fn1: T.Le(N, Nat.mul(gn1, ew1)), +e0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, r0, r1, 10n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn0, gp0}, 0n)), +e1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, r0, r1, 10n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(D, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, 10n), Wh.state_of(St.fresh(), 0n, False{}))), Nat.mul(719n, D))):
  Ru.works(w, True{}, codes, rsS, rsO, N, D, Nat.mul(80n, D), 0n, Nat.mul(80n, D), Nat.mul(719n, D), ew0, ew1, gn0, gp0, gn1, gp1, r0, r1, 35n, 29n, okS, okO, iS, iO, jS, jO, fD, @lin{{ 35*N <= 5*(80*D) ||| N <= D :: fD }}, @lin{{ 719*D + (N + 35*N) <= 16*(80*D) + 0 ||| N <= D :: fD }}, @lin{{ 0*(80*D) + (8*(80*D) + (79*D + 0)) <= 719*D }}, @lin{{ 1*(80*D) <= 80*D }}, @lin{{ 80*D <= 80*D }}, {==}, fq0, fg0, fn0, fq1, fg1, fn1, @lin{{ N <= 80*D ||| N <= D :: fD }}, @lin{{ 35*N <= 80*D ||| N <= D :: fD }}, 0n, 0n, 0n, False{}, St.fresh(), quiet(rsS, rsO, okS, okO, iS, iO, jS, jO, M.Float{}, N, D, ew0, ew1), @lin{{ N <= 719*D ||| N <= D :: fD }}, e0, e1)

# Fair can be used once only, so the two counts are read off it by cases.
def two_settle(a: Bool, b: Bool, +r0: R.Rate, +r1: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  +e0: {S.settles(L.seen(w, 0n, m, s), r0, 0n) == a : Bool}, +e1: {S.settles(L.seen(w, 1n, m, s), r1, 0n) == b : Bool}, fair: L.Fair([r0, r1], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case False{} b:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), S.broke_never(r0, L.seen(w, 0n, m, s), e0, fair(0n)))
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), S.broke_never(r1, L.seen(w, 1n, m, s), e1, fair(1n)))
    case True{} True{}:
      ({==}, {==})

# ---- The claim ----

def above(+x: Nat, +y: Nat) -> T.Le(1n, Nat.mul(1n+x, 1n+y)):
  A.zero_le(Nat.add(y, Nat.mul(x, 1n+y)))

def sold_at(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +w: +List<S.Haul>, +codes: +List<Nat>, +r0: R.Rate, +r1: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n}), +s0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, C.sixty(d0)}, 0n)), +s1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, C.sixty(d1)}, 0n))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+C.sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(13n, 1n+C.sixty(p)))):
  +q0 = {C.turn(80n, 1n+C.sixty(p), 1n+C.sixty(d0), 1n+C.sixty(d1)) : {Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))) == Nat.mul(1n+C.sixty(d0), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1)))) : Nat}}
  +q1 = {(%Equal.sym(Nat, Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)), Nat.mul(1n+C.sixty(d1), 1n+C.sixty(d0)), A.mul_comm(1n+C.sixty(d0), 1n+C.sixty(d1))) : {Nat.mul(80n, Nat.mul(1n+C.sixty(p), _)) == Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))) : Nat}; C.turn(80n, 1n+C.sixty(p), 1n+C.sixty(d1), 1n+C.sixty(d0))) : {Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))) == Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))) : Nat}}
  +f = {A.mul_le_mul_r(Nat.mul(80n, a), 1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)), C.slack(a, p, le)) : T.Le(Nat.mul(Nat.mul(80n, a), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1))), Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1))))}
  C.end_sold(a, 1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)), S.ticks(w), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), above(C.sixty(d0), C.sixty(d1)),
    all_sold(w, rsS, rsO, okS, okO, iS, iO, jS, jO, codes, Nat.mul(Nat.mul(80n, a), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1))), Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1))), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1))), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0))), e0, C.sixty(d0), e1, C.sixty(d1), r0, r1, f, A.le_of_eq(Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Nat.mul(1n+C.sixty(d0), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1)))), q0), A.le_of_eq(Nat.mul(1n+C.sixty(d0), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1)))), Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Equal.sym(Nat, Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Nat.mul(1n+C.sixty(d0), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1)))), q0)), C.supply(80n, 1n, 80n, a, p, e0, d0, 1n+C.sixty(d1), h0, {==}), A.le_of_eq(Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))), q1), A.le_of_eq(Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))), Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Equal.sym(Nat, Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))), q1)), (%Equal.sym(Nat, Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)), Nat.mul(1n+C.sixty(d1), 1n+C.sixty(d0)), A.mul_comm(1n+C.sixty(d0), 1n+C.sixty(d1))) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e1, Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0))))); C.supply(80n, 1n, 80n, a, p, e1, d1, 1n+C.sixty(d0), h1, {==})), s0, s1))

def work_at(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +w: +List<S.Haul>, +codes: +List<Nat>, +r0: R.Rate, +r1: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n}), +s0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, r0, r1, 10n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, C.sixty(d0)}, 0n)), +s1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, r0, r1, 10n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, C.sixty(d1)}, 0n))) ->
    I.covers(Nat.mul(Nat.mul(80n, a), S.ticks(w)), Nat.add(Nat.mul(1n+C.sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, 10n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(719n, 1n+C.sixty(p)))):
  +q0 = {C.turn(80n, 1n+C.sixty(p), 1n+C.sixty(d0), 1n+C.sixty(d1)) : {Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))) == Nat.mul(1n+C.sixty(d0), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1)))) : Nat}}
  +q1 = {(%Equal.sym(Nat, Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)), Nat.mul(1n+C.sixty(d1), 1n+C.sixty(d0)), A.mul_comm(1n+C.sixty(d0), 1n+C.sixty(d1))) : {Nat.mul(80n, Nat.mul(1n+C.sixty(p), _)) == Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))) : Nat}; C.turn(80n, 1n+C.sixty(p), 1n+C.sixty(d1), 1n+C.sixty(d0))) : {Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))) == Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))) : Nat}}
  +f = {A.mul_le_mul_r(Nat.mul(80n, a), 1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)), C.slack(a, p, le)) : T.Le(Nat.mul(Nat.mul(80n, a), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1))), Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1))))}
  C.end_work(a, 1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)), S.ticks(w), L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, 10n), Wh.state_of(St.fresh(), 0n, False{})), above(C.sixty(d0), C.sixty(d1)),
    all_work(w, rsS, rsO, okS, okO, iS, iO, jS, jO, codes, Nat.mul(Nat.mul(80n, a), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1))), Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1))), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1))), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0))), e0, C.sixty(d0), e1, C.sixty(d1), r0, r1, f, A.le_of_eq(Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Nat.mul(1n+C.sixty(d0), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1)))), q0), A.le_of_eq(Nat.mul(1n+C.sixty(d0), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1)))), Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Equal.sym(Nat, Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Nat.mul(1n+C.sixty(d0), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d1)))), q0)), C.supply(80n, 1n, 80n, a, p, e0, d0, 1n+C.sixty(d1), h0, {==}), A.le_of_eq(Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))), q1), A.le_of_eq(Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))), Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Equal.sym(Nat, Nat.mul(80n, Nat.mul(1n+C.sixty(p), Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)))), Nat.mul(1n+C.sixty(d1), Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0)))), q1)), (%Equal.sym(Nat, Nat.mul(1n+C.sixty(d0), 1n+C.sixty(d1)), Nat.mul(1n+C.sixty(d1), 1n+C.sixty(d0)), A.mul_comm(1n+C.sixty(d0), 1n+C.sixty(d1))) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e1, Nat.mul(80n, Nat.mul(1n+C.sixty(p), 1n+C.sixty(d0))))); C.supply(80n, 1n, 80n, a, p, e1, d1, 1n+C.sixty(d0), h1, {==})), s0, s1))

def sales_by(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +w: +List<S.Haul>, +codes: +List<Nat>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, C.sixty(d0)}, 0n)), M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, C.sixty(d1)}, 0n)))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+C.sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(13n, 1n+C.sixty(p)))):
  (s0, s1) = z
  sold_at(rsS, rsO, okS, okO, iS, iO, jS, jO, w, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), a, p, e0, d0, e1, d1, h0, h1, le, s0, s1)

def sales(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n})) ->
    L.sure_from(~G.report, R.Rate{a, C.sixty(p)}, 1n, [R.Rate{e0, C.sixty(d0)}, R.Rate{e1, C.sixty(d1)}], G.Live{Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(13n, 1n+C.sixty(p)), +w => fair => sales_by(rsS, rsO, okS, okO, iS, iO, jS, jO, w, St.codes_of(l), c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le,
    two_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, C.sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, C.sixty(d1)}, 0n), R.Rate{e0, C.sixty(d0)}, R.Rate{e1, C.sixty(d1)}, w, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{}), {==}, {==}, fair)))

def toil_by(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +w: +List<S.Haul>, +codes: +List<Nat>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 10n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, C.sixty(d0)}, 0n)), M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 10n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, C.sixty(d1)}, 0n)))) ->
    I.covers(Nat.mul(Nat.mul(80n, a), S.ticks(w)), Nat.add(Nat.mul(1n+C.sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 10n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(719n, 1n+C.sixty(p)))):
  (s0, s1) = z
  work_at(rsS, rsO, okS, okO, iS, iO, jS, jO, w, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), a, p, e0, d0, e1, d1, h0, h1, le, s0, s1)

def toil(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n})) ->
    L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(80n, a), C.sixty(p)}, 1n, [R.Rate{e0, C.sixty(d0)}, R.Rate{e1, C.sixty(d1)}], G.Live{Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 10n), Wh.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(719n, 1n+C.sixty(p)), +w => fair => toil_by(rsS, rsO, okS, okO, iS, iO, jS, jO, w, St.codes_of(l), c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le,
    two_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 10n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, C.sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 10n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, C.sixty(d1)}, 0n), R.Rate{e0, C.sixty(d0)}, R.Rate{e1, C.sixty(d1)}, w, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 10n), Wh.state_of(St.fresh(), 0n, False{}), {==}, {==}, fair)))

# The 4x2: 8 tiles, cost 61.
def chosen() -> U.Print:
  U.Print{8n, 61n, St.p4x2(R.Rate{3n, 3n}, R.Rate{3n, 3n})}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.blast_compound(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.blast_compound(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.blast_compound(), chosen(), rs, M.Nominal{}, l), U.begin(Rs.blast_compound(), chosen(), rs, M.Float{}, l))

def held2(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, r: R.Rate, x0: R.Rate, x1: R.Rate, y0: R.Rate, y1: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{3n, 3n}), +h: Fits([x0, x1], r), +g: Fits([y0, y1], r)) -> Held([x0, x1], [y0, y1], r, l):
  match r x0 x1 y0 y1:
    case R.Rate{+a, +p} R.Rate{+c0, +b0} R.Rate{+c1, +b1} R.Rate{+e0, +d0} R.Rate{+e1, +d1}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      ((%Equal.sym(G.Live, G.init(G.Job{Rs.blast_compound(), St.p4x2(R.Rate{c0, b0}, R.Rate{c1, b1}), M.Nominal{}, l}), G.Live{Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})}, St.begin_eq(M.Nominal{}, l, c0, b0, c1, b1)) : L.sure_from(~G.report, R.Rate{a, C.sixty(p)}, 1n, [R.Rate{e0, C.sixty(d0)}, R.Rate{e1, C.sixty(d1)}], _)
        sales(rsS, rsO, okS, okO, iS, iO, jS, jO, l, c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le)),
       ((%Equal.sym(G.Live, G.init(G.Job{Rs.blast_compound(), St.p4x2(R.Rate{c0, b0}, R.Rate{c1, b1}), M.Float{}, l}), G.Live{Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})}, St.begin_eq(M.Float{}, l, c0, b0, c1, b1)) : L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(80n, a), C.sixty(p)}, 1n, [R.Rate{e0, C.sixty(d0)}, R.Rate{e1, C.sixty(d1)}], G.aim(10n, _))
        toil(rsS, rsO, okS, okO, iS, iO, jS, jO, l, c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le)), Unit{}))

def held.gs(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +x0: R.Rate, +x1: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{3n, 3n}), +h: Fits([x0, x1], r), +g: Fits(gs, r)) -> Held([x0, x1], gs, r, l):
  match gs:
    case Nil{}:
      C.no_way(Held([x0, x1], Nil{}, r, l), g)
    case Con{y0, Nil{}}:
      (+g1, +g2) = g
      C.no_way(Held([x0, x1], [y0], r, l), g2)
    case Con{y0, Con{y1, Con{z, more}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      C.no_way(Held([x0, x1], Con{y0, Con{y1, Con{z, more}}}, r, l), g4)
    case Con{y0, Con{y1, Nil{}}}:
      held2(rsS, rsO, okS, okO, iS, iO, jS, jO, r, x0, x1, y0, y1, l, le, h, g)

def held(+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{3n, 3n}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{}:
      C.no_way(Held(Nil{}, gs, r, l), h)
    case Con{x0, Nil{}}:
      (+h1, +h2) = h
      C.no_way(Held([x0], gs, r, l), h2)
    case Con{x0, Con{x1, Con{z, more}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      C.no_way(Held(Con{x0, Con{x1, Con{z, more}}}, gs, r, l), h4)
    case Con{x0, Con{x1, Nil{}}}:
      held.gs(rsS, rsO, okS, okO, iS, iO, jS, jO, x0, x1, gs, r, l, le, h, g)
