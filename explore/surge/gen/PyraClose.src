import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraCredit.bend as Cr
import ./PyraFeed.bend as Fe
import ./PyraFill.bend as Fi
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSteps.bend as Se
import ./PyraTick.bend as Tk
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./PyraWhole.bend as Wh
import ./PyraNext.bend as Ne
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./PyraRuns.bend as Ru
import ./PyraStart.bend as St
import ./PyraClock.bend as Ck
import ./Rate.bend as R
import ./Timing.bend as T

# For any tables of belt rows that pass the check of PyraTable.bend (PyraAny.bend
# puts them in): THE 4x2 FOR ONE PYRATITE MIXER (8 tiles, cost 89) KEEPS UP AT EVERY RATE UP TO
# 3/4 PYRATITE A SECOND, whatever pattern lead, sand and coal come in, for every
# neighbour order: under Nominal timing it delivers the pyratite, under Float the
# mixer does the work for it (AnyUp of GenUp.bend for the recipe pyratite).
# Written by explore/pyratite/gen_any.py and fill.py.

# ---- Numbers ----

def cancel(+k: Nat, +a: Nat, +b: Nat, +le: T.Le(Nat.mul(1n+k, a), Nat.mul(1n+k, b)), o: {Nat.is_lt(b, a) == True{} : Bool} | {Nat.is_le(a, b) == True{} : Bool}) -> T.Le(a, b):
  match o:
    case Inl{h}:
      Empty.absurd(T.Le(a, b), A.lt_not_le(Nat.mul(1n+k, b), Nat.mul(1n+k, a), A.mul_lt_mul_l(k, b, a, h), le))
    case Inr{h}:
      h

def cancel_by(u: Nat, +a: Nat, +b: Nat, +pos: T.Le(1n, u), +le: T.Le(Nat.mul(u, a), Nat.mul(u, b))) -> T.Le(a, b):
  match u:
    case 0n:
      Empty.absurd(T.Le(a, b), M.clash(pos))
    case 1n++k:
      cancel(k, a, b, le, A.lt_or_ge(b, a))

# The last field of a rate in items a tick: per_tick(Rate{n, d}) is Rate{n, sixty(d)}.
def sixty(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

def sixty_is(+d: Nat) -> {1n+sixty(d) == Nat.mul(60n, 1n+d) : Nat}:
  A.le_antisym(1n+sixty(d), Nat.mul(60n, 1n+d), @lin{{ 1 + (d + 59*(1+d)) <= 60*(1+d) }}, @lin{{ 60*(1+d) <= 1 + (d + 59*(1+d)) }})

# k (X (P B)) = P (k (X B))
def turn(+k: Nat, +X: Nat, +P: Nat, +B: Nat) -> {Nat.mul(k, Nat.mul(X, Nat.mul(P, B))) == Nat.mul(P, Nat.mul(k, Nat.mul(X, B))) : Nat}:
  Equal.trans(Nat, Nat.mul(k, Nat.mul(X, Nat.mul(P, B))), Nat.mul(k, Nat.mul(P, Nat.mul(X, B))), Nat.mul(P, Nat.mul(k, Nat.mul(X, B))),
    Equal.cong(Nat, Nat, z => Nat.mul(k, z), Nat.mul(X, Nat.mul(P, B)), Nat.mul(P, Nat.mul(X, B)), R.mul_left(X, P, B)), R.mul_left(k, P, Nat.mul(X, B)))

# What a maker needs of an item that goes in m at a time is guaranteed: k = 80 / m
# (the item's worth in work steps). m a (1 + d) <= e (1 + p).
def supply.at(+K: Nat, +m: Nat, +k: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p)), +c: {K == Nat.mul(k, m) : Nat}) ->
    T.Le(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), Nat.mul(e, Nat.mul(k, 1n+sixty(p)))):
  %Equal.sym(Nat, 1n+sixty(d), Nat.mul(60n, 1n+d), sixty_is(d)) : T.Le(Nat.mul(Nat.mul(K, a), _), Nat.mul(e, Nat.mul(k, 1n+sixty(p))))
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(Nat.mul(K, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(k, _)))
  %Equal.sym(Nat, K, Nat.mul(k, m), c) : T.Le(Nat.mul(Nat.mul(_, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))))
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)), Nat.mul(60n, Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d)), Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))),
    R.mul_left(Nat.mul(Nat.mul(k, m), a), 60n, 1n+d), Equal.cong(Nat, Nat, z => Nat.mul(60n, z), Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d), Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)),
      Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d), Nat.mul(Nat.mul(k, Nat.mul(m, a)), 1n+d), Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)), Equal.cong(Nat, Nat, z => Nat.mul(z, 1n+d), Nat.mul(Nat.mul(k, m), a), Nat.mul(k, Nat.mul(m, a)), A.mul_assoc(k, m, a)), A.mul_assoc(k, Nat.mul(m, a), 1n+d)))) :
    {Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)) == Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))) : Nat}}
  +l2 = {Equal.trans(Nat, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))), Nat.mul(e, Nat.mul(60n, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))),
    Equal.cong(Nat, Nat, z => Nat.mul(e, z), Nat.mul(k, Nat.mul(60n, 1n+p)), Nat.mul(60n, Nat.mul(k, 1n+p)), R.mul_left(k, 60n, 1n+p)),
    Equal.trans(Nat, Nat.mul(e, Nat.mul(60n, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(e, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))), R.mul_left(e, 60n, Nat.mul(k, 1n+p)), Equal.cong(Nat, Nat, z => Nat.mul(60n, z), Nat.mul(e, Nat.mul(k, 1n+p)), Nat.mul(k, Nat.mul(e, 1n+p)), R.mul_left(e, k, 1n+p)))) :
    {Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))) == Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))) : Nat}}
  %Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)), Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))), l1) : T.Le(_, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))))
  %Equal.sym(Nat, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))), l2) : T.Le(Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))), _)
  A.mul_le_mul_l(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)), Nat.mul(k, Nat.mul(e, 1n+p)), A.mul_le_mul_l(k, Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p), h))

# The same times B, the last fields of the other inlets.
def supply(+K: Nat, +m: Nat, +k: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +B: Nat, +h: T.Le(Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p)), +c: {K == Nat.mul(k, m) : Nat}) ->
    T.Le(Nat.mul(Nat.mul(K, a), Nat.mul(1n+sixty(d), B)), Nat.mul(e, Nat.mul(k, Nat.mul(1n+sixty(p), B)))):
  %A.mul_assoc(Nat.mul(K, a), 1n+sixty(d), B) : T.Le(_, Nat.mul(e, Nat.mul(k, Nat.mul(1n+sixty(p), B))))
  %A.mul_assoc(k, 1n+sixty(p), B) : T.Le(Nat.mul(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), B), Nat.mul(e, _))
  %A.mul_assoc(e, Nat.mul(k, 1n+sixty(p)), B) : T.Le(Nat.mul(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), B), _)
  A.mul_le_mul_r(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), Nat.mul(e, Nat.mul(k, 1n+sixty(p))), B, supply.at(K, m, k, a, p, e, d, h, c))

# At most 3/4 a second keeps the mixer busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n})) -> T.Le(Nat.mul(80n, a), 1n+sixty(p)):
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(80n, a), _)
  +l = {(%A.mul_comm(a, 4n) : T.Le(_, Nat.mul(3n, 1n+p)); le) : T.Le(Nat.mul(4n, a), Nat.mul(3n, 1n+p))}
  @lin{{ 80*a <= 60*(1+p) ||| 4*a <= 3*(1+p) :: l }}

# ---- The start ----

def quiet_belt(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +R: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}) ->
    In.In(rs, N, q, C, Cr.credit(0n, 0n, q, ew), R, 0n, 0n, 0n, Li.P0{}, M.one(), 0n):
  (0n, ((Ta.Ix{0n, 0n}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, j))), ((A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Cr.credit(0n, 0n, q, ew))), (A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Nat.add(Nat.mul(5n, q), 0n))), A.zero_le(Nat.mul(5n, q)))), ({==}, {==}))))

def quiet_craft(t: M.Timing) -> Be.Left(t, 79n, 0):
  match t:
    case M.Nominal{}:
      ({==}, {==})
    case M.Float{}:
      ({==}, {==})

def quiet_sales(t: M.Timing, +D: Nat, +V: Nat) -> Lo.Sell(t, 0n, 79n, D, 0n, 0n, V):
  match t:
    case M.Nominal{}:
      @lin{{ 79*D <= 0 + (0 + 79*D) }}
    case M.Float{}:
      Unit{}

def quiet_order() -> Or.Ord(44n, Nil{}, [0n, 1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, {==})))))))

def quiet(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +t: M.Timing, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat) -> Wh.Quiet_id(t, rsI, rsS, rsO, N, D, Nat.mul(40n, D), Nat.mul(80n, D), Nat.mul(150n, D), 0n, Nat.mul(80n, D), Nat.mul(719n, D), ew0, ew1, ew2, 0n, 0n, 0n, St.fresh()):
  (quiet_order(), (quiet_belt(rsI, N, Nat.mul(40n, D), Nat.mul(150n, D), ew0, Nat.mul(79n, D), iI, jI), (quiet_belt(rsS, N, Nat.mul(40n, D), Nat.mul(150n, D), ew1, Nat.mul(79n, D), iS, jS), (quiet_belt(rsI, N, Nat.mul(80n, D), 0n, ew2, Nat.mul(79n, D), iI, jI), (quiet_craft(t), (({==}, {==}), (A.zero_le(Nat.mul(719n, D)), (quiet_sales(t, D, Nat.mul(80n, D)), (A.zero_le(Nat.mul(5n, Nat.mul(40n, D))), (A.zero_le(Nat.mul(5n, Nat.mul(40n, D))), A.zero_le(Nat.mul(5n, Nat.mul(80n, D)))))))))))))

# ---- For all arrivals ----

def all_sold(+w: +List<S.Haul>, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +codes: +List<Nat>, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +gn0: Nat, +gp0: Nat, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +fD: T.Le(N, D), +fq0: T.Le(Nat.mul(40n, D), Nat.mul(1n+gp0, ew0)), +fg0: T.Le(Nat.mul(1n+gp0, ew0), Nat.mul(40n, D)), +fn0: T.Le(N, Nat.mul(gn0, ew0)), +fq1: T.Le(Nat.mul(40n, D), Nat.mul(1n+gp1, ew1)), +fg1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(40n, D)), +fn1: T.Le(N, Nat.mul(gn1, ew1)), +fq2: T.Le(Nat.mul(80n, D), Nat.mul(1n+gp2, ew2)), +fg2: T.Le(Nat.mul(1n+gp2, ew2), Nat.mul(80n, D)), +fn2: T.Le(N, Nat.mul(gn2, ew2)), +e0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn0, gp0}, 0n)), +e1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n)), +e2: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn2, gp2}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(80n, D), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{}))), Nat.add(Nat.mul(719n, D), Nat.add(Nat.mul(3n, Nat.mul(80n, D)), Nat.mul(79n, D))))):
  Ru.sells(w, True{}, codes, rsI, rsS, rsO, N, D, Nat.mul(40n, D), Nat.mul(80n, D), Nat.mul(150n, D), 0n, Nat.mul(80n, D), Nat.mul(719n, D), ew0, ew1, ew2, gn0, gp0, gn1, gp1, gn2, gp2, r0, r1, r2, 15n, 35n, 29n, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, @lin{{ 15*N <= 5*(40*D) ||| N <= D :: fD }}, @lin{{ 35*N <= 5*(40*D) ||| N <= D :: fD }}, @lin{{ 15*N <= 5*(80*D) ||| N <= D :: fD }}, @lin{{ 719*D + (N + 15*N) <= 16*(40*D) + 150*D ||| N <= D :: fD }}, @lin{{ 719*D + (N + 35*N) <= 16*(40*D) + 150*D ||| N <= D :: fD }}, @lin{{ 719*D + (N + 15*N) <= 16*(80*D) + 0 ||| N <= D :: fD }}, @lin{{ 1*(40*D) + (8*(40*D) + (79*D + 150*D)) <= 719*D }}, @lin{{ 0*(80*D) + (8*(80*D) + (79*D + 0)) <= 719*D }}, @lin{{ 2*(40*D) <= 80*D }}, @lin{{ 1*(80*D) <= 80*D }}, @lin{{ 80*D <= 80*D }}, {==}, fq0, fg0, fn0, fq1, fg1, fn1, fq2, fg2, fn2, @lin{{ N <= 40*D ||| N <= D :: fD }}, @lin{{ N <= 80*D ||| N <= D :: fD }}, @lin{{ 15*N <= 40*D ||| N <= D :: fD }}, @lin{{ 35*N <= 40*D ||| N <= D :: fD }}, @lin{{ 15*N <= 80*D ||| N <= D :: fD }}, 0n, 0n, 0n, 0n, False{}, St.fresh(), quiet(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, M.Nominal{}, N, D, ew0, ew1, ew2), @lin{{ N <= 719*D ||| N <= D :: fD }}, e0, e1, e2)

def all_work(+w: +List<S.Haul>, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +codes: +List<Nat>, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +ew2: Nat, +gn0: Nat, +gp0: Nat, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +fD: T.Le(N, D), +fq0: T.Le(Nat.mul(40n, D), Nat.mul(1n+gp0, ew0)), +fg0: T.Le(Nat.mul(1n+gp0, ew0), Nat.mul(40n, D)), +fn0: T.Le(N, Nat.mul(gn0, ew0)), +fq1: T.Le(Nat.mul(40n, D), Nat.mul(1n+gp1, ew1)), +fg1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(40n, D)), +fn1: T.Le(N, Nat.mul(gn1, ew1)), +fq2: T.Le(Nat.mul(80n, D), Nat.mul(1n+gp2, ew2)), +fg2: T.Le(Nat.mul(1n+gp2, ew2), Nat.mul(80n, D)), +fn2: T.Le(N, Nat.mul(gn2, ew2)), +e0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn0, gp0}, 0n)), +e1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n)), +e2: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn2, gp2}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(D, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{}))), Nat.mul(719n, D))):
  Ru.works(w, True{}, codes, rsI, rsS, rsO, N, D, Nat.mul(40n, D), Nat.mul(80n, D), Nat.mul(150n, D), 0n, Nat.mul(80n, D), Nat.mul(719n, D), ew0, ew1, ew2, gn0, gp0, gn1, gp1, gn2, gp2, r0, r1, r2, 15n, 35n, 29n, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, @lin{{ 15*N <= 5*(40*D) ||| N <= D :: fD }}, @lin{{ 35*N <= 5*(40*D) ||| N <= D :: fD }}, @lin{{ 15*N <= 5*(80*D) ||| N <= D :: fD }}, @lin{{ 719*D + (N + 15*N) <= 16*(40*D) + 150*D ||| N <= D :: fD }}, @lin{{ 719*D + (N + 35*N) <= 16*(40*D) + 150*D ||| N <= D :: fD }}, @lin{{ 719*D + (N + 15*N) <= 16*(80*D) + 0 ||| N <= D :: fD }}, @lin{{ 1*(40*D) + (8*(40*D) + (79*D + 150*D)) <= 719*D }}, @lin{{ 0*(80*D) + (8*(80*D) + (79*D + 0)) <= 719*D }}, @lin{{ 2*(40*D) <= 80*D }}, @lin{{ 1*(80*D) <= 80*D }}, @lin{{ 80*D <= 80*D }}, {==}, fq0, fg0, fn0, fq1, fg1, fn1, fq2, fg2, fn2, @lin{{ N <= 40*D ||| N <= D :: fD }}, @lin{{ N <= 80*D ||| N <= D :: fD }}, @lin{{ 15*N <= 40*D ||| N <= D :: fD }}, @lin{{ 35*N <= 40*D ||| N <= D :: fD }}, @lin{{ 15*N <= 80*D ||| N <= D :: fD }}, 0n, 0n, 0n, 0n, False{}, St.fresh(), quiet(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, M.Float{}, N, D, ew0, ew1, ew2), @lin{{ N <= 719*D ||| N <= D :: fD }}, e0, e1, e2)

# Fair can be used once only, so the three counts are read off it by cases.
def three_settle(a: Bool, b: Bool, c: Bool, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  +e0: {S.settles(L.seen(w, 0n, m, s), r0, 0n) == a : Bool}, +e1: {S.settles(L.seen(w, 1n, m, s), r1, 0n) == b : Bool}, +e2: {S.settles(L.seen(w, 2n, m, s), r2, 0n) == c : Bool}, fair: L.Fair([r0, r1, r2], w, m, s)) -> M.Both(M.Yes(a), M.Both(M.Yes(b), M.Yes(c))):
  match a b c:
    case False{} b c:
      Empty.absurd(M.Both(M.Yes(False{}), M.Both(M.Yes(b), M.Yes(c))), S.broke_never(r0, L.seen(w, 0n, m, s), e0, fair(0n)))
    case True{} False{} c:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(False{}), M.Yes(c))), S.broke_never(r1, L.seen(w, 1n, m, s), e1, fair(1n)))
    case True{} True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(True{}), M.Yes(False{}))), S.broke_never(r2, L.seen(w, 2n, m, s), e2, fair(2n)))
    case True{} True{} True{}:
      ({==}, ({==}, {==}))

# ---- The claim ----

def above(+x: Nat, +y: Nat, +z: Nat) -> T.Le(1n, Nat.mul(1n+x, Nat.mul(1n+y, 1n+z))):
  A.zero_le(Nat.add(Nat.add(z, Nat.mul(y, 1n+z)), Nat.mul(x, 1n+Nat.add(z, Nat.mul(y, 1n+z)))))

def spin1(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  R.mul_left(a, b, c)

def spin2(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(c, Nat.mul(a, b)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Nat.mul(c, Nat.mul(a, b)), Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)), A.mul_comm(Nat.mul(a, b), c))

# U is taken out of what the runs say, and 80 as well for the sales.
def out_of(+c: Nat, +X: Nat, +U: Nat, +g: Nat) -> {Nat.mul(Nat.mul(c, Nat.mul(X, U)), g) == Nat.mul(U, Nat.mul(c, Nat.mul(X, g))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(c, Nat.mul(X, U)), g), Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))),
    Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(c, Nat.mul(X, U)), Nat.mul(U, Nat.mul(c, X)), Equal.trans(Nat, Nat.mul(c, Nat.mul(X, U)), Nat.mul(Nat.mul(c, X), U), Nat.mul(U, Nat.mul(c, X)), Equal.sym(Nat, Nat.mul(Nat.mul(c, X), U), Nat.mul(c, Nat.mul(X, U)), A.mul_assoc(c, X, U)), A.mul_comm(Nat.mul(c, X), U))),
    Equal.trans(Nat, Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(Nat.mul(c, X), g)), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))), A.mul_assoc(U, Nat.mul(c, X), g), Equal.cong(Nat, Nat, z => Nat.mul(U, z), Nat.mul(Nat.mul(c, X), g), Nat.mul(c, Nat.mul(X, g)), A.mul_assoc(c, X, g))))

def left_side(+a: Nat, +U: Nat, +t: Nat) -> {Nat.mul(Nat.mul(Nat.mul(80n, a), U), t) == Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.mul(Nat.mul(80n, Nat.mul(a, U)), t), Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(80n, a), U), Nat.mul(80n, Nat.mul(a, U)), A.mul_assoc(80n, a, U)), out_of(80n, a, U, t))

def sum_out(+U: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(U, x), Nat.mul(U, y)))) -> T.Le(l, Nat.mul(U, Nat.add(x, y))):
  %Equal.sym(Nat, Nat.mul(U, Nat.add(x, y)), Nat.add(Nat.mul(U, x), Nat.mul(U, y)), A.mul_add(U, x, y)) : T.Le(l, _)
  h

def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(Nat.mul(Nat.mul(80n, Nat.mul(X, U)), g), Nat.add(Nat.mul(719n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(80n, Nat.mul(X, U))), Nat.mul(79n, Nat.mul(X, U))))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(13n, X))):
  +h1 = {(%left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))), Nat.add(Nat.mul(719n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(80n, Nat.mul(X, U))), Nat.mul(79n, Nat.mul(X, U)))))); %out_of(80n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(_, Nat.add(Nat.mul(719n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(80n, Nat.mul(X, U))), Nat.mul(79n, Nat.mul(X, U)))))); h) : T.Le(Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))), Nat.add(Nat.mul(719n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(80n, Nat.mul(X, U))), Nat.mul(79n, Nat.mul(X, U))))))}
  +h2 = {A.le_of_eq(Nat.mul(1040n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1040n, X)), Equal.trans(Nat, Nat.mul(1040n, Nat.mul(X, U)), Nat.mul(1040n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(1040n, X)), Equal.cong(Nat, Nat, z => Nat.mul(1040n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(1040n, U, X))) : T.Le(Nat.mul(1040n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1040n, X)))}
  +h3 = {cancel_by(U, Nat.mul(80n, Nat.mul(a, t)), Nat.add(Nat.mul(80n, Nat.mul(X, g)), Nat.mul(1040n, X)), pos, sum_out(U, Nat.mul(80n, Nat.mul(X, g)), Nat.mul(1040n, X), Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))),
    @lin{{ l <= m + k ||| l <= m + (719*xu + (3*(80*xu) + 79*xu)) :: h1 ||| 1040*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(1040n, X)) ||| xu := Nat.mul(X, U) }})) : T.Le(Nat.mul(80n, Nat.mul(a, t)), Nat.add(Nat.mul(80n, Nat.mul(X, g)), Nat.mul(1040n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(13n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(13n, X)), cancel(79n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(13n, X)), @lin{{ 80*z <= 80*(y + 13*X) ||| 80*z <= 80*y + 1040*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(13n, X)), Nat.mul(a, t))))

def end_work(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(Nat.mul(Nat.mul(X, U), g), Nat.mul(719n, Nat.mul(X, U))))) ->
    I.covers(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(719n, X))):
  +g1 = {Equal.trans(Nat, Nat.mul(Nat.mul(X, U), g), Nat.mul(Nat.mul(U, X), g), Nat.mul(U, Nat.mul(X, g)), Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), A.mul_assoc(U, X, g)) : {Nat.mul(Nat.mul(X, U), g) == Nat.mul(U, Nat.mul(X, g)) : Nat}}
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.mul(Nat.mul(U, Nat.mul(80n, a)), t), Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(80n, a), U), Nat.mul(U, Nat.mul(80n, a)), A.mul_comm(Nat.mul(80n, a), U)), A.mul_assoc(U, Nat.mul(80n, a), t)) : {Nat.mul(Nat.mul(Nat.mul(80n, a), U), t) == Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)) : Nat}}
  +h1 = {(%l1 : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(719n, Nat.mul(X, U)))); %g1 : T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(_, Nat.mul(719n, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)), Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(719n, Nat.mul(X, U))))}
  +h2 = {A.le_of_eq(Nat.mul(719n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(719n, X)), Equal.trans(Nat, Nat.mul(719n, Nat.mul(X, U)), Nat.mul(719n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(719n, X)), Equal.cong(Nat, Nat, z => Nat.mul(719n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(719n, U, X))) : T.Le(Nat.mul(719n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(719n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(719n, X)))
  A.covers_of_le(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(719n, X)), cancel_by(U, Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(719n, X)), pos, sum_out(U, Nat.mul(X, g), Nat.mul(719n, X), Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)),
    @lin{{ l <= m + k ||| l <= m + v :: h1 ||| v <= k :: h2 ||| l := Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)) ||| m := Nat.mul(U, Nat.mul(X, g)) ||| k := Nat.mul(U, Nat.mul(719n, X)) ||| v := Nat.mul(719n, Nat.mul(X, U)) }})))

def sold_at(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +w: +List<S.Haul>, +codes: +List<Nat>, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n}), +s0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n)), +s1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)), +s2: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(13n, 1n+sixty(p)))):
  +q0 = {turn(40n, 1n+sixty(p), 1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))) : {Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))) == Nat.mul(1n+sixty(d0), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))) : Nat}}
  +q1 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d0), 1n+sixty(d2))), spin1(1n+sixty(d0), 1n+sixty(d1), 1n+sixty(d2))) : {Nat.mul(40n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))) : Nat}; turn(40n, 1n+sixty(p), 1n+sixty(d1), Nat.mul(1n+sixty(d0), 1n+sixty(d2)))) : {Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))) == Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))) : Nat}}
  +q2 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), spin2(1n+sixty(d0), 1n+sixty(d1), 1n+sixty(d2))) : {Nat.mul(80n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))) : Nat}; turn(80n, 1n+sixty(p), 1n+sixty(d2), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))) : {Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))) == Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))) : Nat}}
  +f = {A.mul_le_mul_r(Nat.mul(80n, a), 1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), slack(a, p, le)) : T.Le(Nat.mul(Nat.mul(80n, a), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))))}
  end_sold(a, 1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), S.ticks(w), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, r2, 0n), Wh.state_of(St.fresh(), 0n, False{})), above(sixty(d0), sixty(d1), sixty(d2)),
    all_sold(w, rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, codes, Nat.mul(Nat.mul(80n, a), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2)))), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), e0, sixty(d0), e1, sixty(d1), e2, sixty(d2), r0, r1, r2, f, A.le_of_eq(Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d0), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), q0), A.le_of_eq(Nat.mul(1n+sixty(d0), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Equal.sym(Nat, Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d0), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), q0)), supply(80n, 2n, 40n, a, p, e0, d0, Nat.mul(1n+sixty(d1), 1n+sixty(d2)), h0, {==}), A.le_of_eq(Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))), q1), A.le_of_eq(Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Equal.sym(Nat, Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))), q1)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d0), 1n+sixty(d2))), spin1(1n+sixty(d0), 1n+sixty(d1), 1n+sixty(d2))) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e1, Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2)))))); supply(80n, 2n, 40n, a, p, e1, d1, Nat.mul(1n+sixty(d0), 1n+sixty(d2)), h1, {==})), A.le_of_eq(Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))), q2), A.le_of_eq(Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Equal.sym(Nat, Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))), q2)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), spin2(1n+sixty(d0), 1n+sixty(d1), 1n+sixty(d2))) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e2, Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))))); supply(80n, 1n, 80n, a, p, e2, d2, Nat.mul(1n+sixty(d0), 1n+sixty(d1)), h2, {==})), s0, s1, s2))

def work_at(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +w: +List<S.Haul>, +codes: +List<Nat>, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n}), +s0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n)), +s1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)), +s2: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n))) ->
    I.covers(Nat.mul(Nat.mul(80n, a), S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(719n, 1n+sixty(p)))):
  +q0 = {turn(40n, 1n+sixty(p), 1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))) : {Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))) == Nat.mul(1n+sixty(d0), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))) : Nat}}
  +q1 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d0), 1n+sixty(d2))), spin1(1n+sixty(d0), 1n+sixty(d1), 1n+sixty(d2))) : {Nat.mul(40n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))) : Nat}; turn(40n, 1n+sixty(p), 1n+sixty(d1), Nat.mul(1n+sixty(d0), 1n+sixty(d2)))) : {Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))) == Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))) : Nat}}
  +q2 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), spin2(1n+sixty(d0), 1n+sixty(d1), 1n+sixty(d2))) : {Nat.mul(80n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))) : Nat}; turn(80n, 1n+sixty(p), 1n+sixty(d2), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))) : {Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))) == Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))) : Nat}}
  +f = {A.mul_le_mul_r(Nat.mul(80n, a), 1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), slack(a, p, le)) : T.Le(Nat.mul(Nat.mul(80n, a), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))))}
  end_work(a, 1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), S.ticks(w), L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, r2, 9n), Wh.state_of(St.fresh(), 0n, False{})), above(sixty(d0), sixty(d1), sixty(d2)),
    all_work(w, rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, codes, Nat.mul(Nat.mul(80n, a), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2)))), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2)))), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), e0, sixty(d0), e1, sixty(d1), e2, sixty(d2), r0, r1, r2, f, A.le_of_eq(Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d0), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), q0), A.le_of_eq(Nat.mul(1n+sixty(d0), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Equal.sym(Nat, Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d0), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), q0)), supply(80n, 2n, 40n, a, p, e0, d0, Nat.mul(1n+sixty(d1), 1n+sixty(d2)), h0, {==}), A.le_of_eq(Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))), q1), A.le_of_eq(Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Equal.sym(Nat, Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d1), Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2))))), q1)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d0), 1n+sixty(d2))), spin1(1n+sixty(d0), 1n+sixty(d1), 1n+sixty(d2))) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e1, Nat.mul(40n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d2)))))); supply(80n, 2n, 40n, a, p, e1, d1, Nat.mul(1n+sixty(d0), 1n+sixty(d2)), h1, {==})), A.le_of_eq(Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))), q2), A.le_of_eq(Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Equal.sym(Nat, Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))))), Nat.mul(1n+sixty(d2), Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))), q2)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d0), Nat.mul(1n+sixty(d1), 1n+sixty(d2))), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), spin2(1n+sixty(d0), 1n+sixty(d1), 1n+sixty(d2))) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e2, Nat.mul(80n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))))); supply(80n, 1n, 80n, a, p, e2, d2, Nat.mul(1n+sixty(d0), 1n+sixty(d1)), h2, {==})), s0, s1, s2))

def sales_by(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +w: +List<S.Haul>, +codes: +List<Nat>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +c2: Nat, +b2: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n)), M.Both(M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)), M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n))))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(13n, 1n+sixty(p)))):
  (s0, z1) = z
  (s1, s2) = z1
  sold_at(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, w, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le, s0, s1, s2)

def sales(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +c2: Nat, +b2: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n})) ->
    L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}], G.Live{Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(13n, 1n+sixty(p)), +w => fair => sales_by(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, w, St.codes_of(l), c0, b0, c1, b1, c2, b2, a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le,
    three_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n), S.settles(L.seen(w, 2n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n),
      R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}, w, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{}), {==}, {==}, {==}, fair)))

def toil_by(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +w: +List<S.Haul>, +codes: +List<Nat>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +c2: Nat, +b2: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n)), M.Both(M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)), M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n))))) ->
    I.covers(Nat.mul(Nat.mul(80n, a), S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(719n, 1n+sixty(p)))):
  (s0, z1) = z
  (s1, s2) = z1
  work_at(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, w, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le, s0, s1, s2)

def toil(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +c2: Nat, +b2: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +h0: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n})) ->
    L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(80n, a), sixty(p)}, 1n, [R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}], G.Live{Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(719n, 1n+sixty(p)), +w => fair => toil_by(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, w, St.codes_of(l), c0, b0, c1, b1, c2, b2, a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le,
    three_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n), S.settles(L.seen(w, 2n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n),
      R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}, w, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 9n), Wh.state_of(St.fresh(), 0n, False{}), {==}, {==}, {==}, fair)))

# The 4x2: 8 tiles, cost 89.
def chosen() -> U.Print:
  U.Print{8n, 89n, St.p4x2(R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 3n})}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.pyratite(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.pyratite(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.pyratite(), chosen(), rs, M.Nominal{}, l), U.begin(Rs.pyratite(), chosen(), rs, M.Float{}, l))

def held3(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, r: R.Rate, x0: R.Rate, x1: R.Rate, x2: R.Rate, y0: R.Rate, y1: R.Rate, y2: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{3n, 3n}), +h: Fits([x0, x1, x2], r), +g: Fits([y0, y1, y2], r)) -> Held([x0, x1, x2], [y0, y1, y2], r, l):
  match r x0 x1 x2 y0 y1 y2:
    case R.Rate{+a, +p} R.Rate{+c0, +b0} R.Rate{+c1, +b1} R.Rate{+c2, +b2} R.Rate{+e0, +d0} R.Rate{+e1, +d1} R.Rate{+e2, +d2}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      (+g5, +g6) = g4
      (+h2, +k2) = g5
      ((%Equal.sym(G.Live, G.init(G.Job{Rs.pyratite(), St.p4x2(R.Rate{c0, b0}, R.Rate{c1, b1}, R.Rate{c2, b2}), M.Nominal{}, l}), G.Live{Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})}, St.begin_eq(M.Nominal{}, l, c0, b0, c1, b1, c2, b2)) : L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}], _)
        sales(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, l, c0, b0, c1, b1, c2, b2, a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le)),
       ((%Equal.sym(G.Live, G.init(G.Job{Rs.pyratite(), St.p4x2(R.Rate{c0, b0}, R.Rate{c1, b1}, R.Rate{c2, b2}), M.Float{}, l}), G.Live{Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), 0n), Wh.state_of(St.fresh(), 0n, False{})}, St.begin_eq(M.Float{}, l, c0, b0, c1, b1, c2, b2)) : L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(80n, a), sixty(p)}, 1n, [R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}], G.aim(9n, _))
        toil(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, l, c0, b0, c1, b1, c2, b2, a, p, e0, d0, e1, d1, e2, d2, h0, h1, h2, le)), Unit{}))

def no_way(-X: Type, e: {True{} == False{} : Bool}) -> X:
  Empty.absurd(X, A.true_false(e))

def held.gs(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +x0: R.Rate, +x1: R.Rate, +x2: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{3n, 3n}), +h: Fits([x0, x1, x2], r), +g: Fits(gs, r)) -> Held([x0, x1, x2], gs, r, l):
  match gs:
    case Nil{}:
      no_way(Held([x0, x1, x2], Nil{}, r, l), g)
    case Con{y0, Nil{}}:
      (+g1, +g2) = g
      no_way(Held([x0, x1, x2], [y0], r, l), g2)
    case Con{y0, Con{y1, Nil{}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      no_way(Held([x0, x1, x2], [y0, y1], r, l), g4)
    case Con{y0, Con{y1, Con{y2, Con{z, more}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      (+g5, +g6) = g4
      no_way(Held([x0, x1, x2], Con{y0, Con{y1, Con{y2, Con{z, more}}}}, r, l), g6)
    case Con{y0, Con{y1, Con{y2, Nil{}}}}:
      held3(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, r, x0, x1, x2, y0, y1, y2, l, le, h, g)

def held(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{3n, 3n}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{}:
      no_way(Held(Nil{}, gs, r, l), h)
    case Con{x0, Nil{}}:
      (+h1, +h2) = h
      no_way(Held([x0], gs, r, l), h2)
    case Con{x0, Con{x1, Nil{}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      no_way(Held([x0, x1], gs, r, l), h4)
    case Con{x0, Con{x1, Con{x2, Con{z, more}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      (+h5, +h6) = h4
      no_way(Held(Con{x0, Con{x1, Con{x2, Con{z, more}}}}, gs, r, l), h6)
    case Con{x0, Con{x1, Con{x2, Nil{}}}}:
      held.gs(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, x0, x1, x2, gs, r, l, le, h, g)
