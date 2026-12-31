import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraCredit.bend as Cr
import ./WeaverFeed.bend as Fe
import ./WeaverFill.bend as Fi
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./WeaverLoop.bend as Lo
import ./WeaverOne.bend as On
import ./WeaverOrder.bend as Or
import ./WeaverSteps.bend as Se
import ./WeaverTick.bend as Tk
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./WeaverWhole.bend as Wh
import ./WeaverNext.bend as Ne
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./WeaverRuns.bend as Ru
import ./WeaverStart.bend as St
import ./WeaverStep.bend as Sp
import ./WeaverClock.bend as Ck
import ./Rate.bend as R
import ./Timing.bend as T

# For any tables of belt rows that pass the check of PyraTable.bend (WeaverAny.bend
# puts them in): THE 4x2 FOR ONE PHASE WEAVER (8 tiles, cost 338) KEEPS UP AT EVERY RATE UP TO
# 1/2 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in, for every
# neighbour order: under Nominal timing it delivers the phase fabric, under Float the
# weaver does the work for it (AnyUp of GenUp.bend for the recipe phase_fabric).
# Written by explore/phase/gen_any.py and fill.py.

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

# What a maker needs of an item that goes in m at a time is guaranteed: k = 120 / m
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

# At most 1/2 a second keeps the weaver busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n})) -> T.Le(Nat.mul(120n, a), 1n+sixty(p)):
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(120n, a), _)
  +l = {(%A.mul_comm(a, 2n) : T.Le(_, Nat.mul(1n, 1n+p)); le) : T.Le(Nat.mul(2n, a), Nat.mul(1n, 1n+p))}
  @lin{{ 120*a <= 60*(1+p) ||| 2*a <= 1*(1+p) :: l }}

# ---- The start ----

def quiet_belt(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +R: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}) ->
    In.In(rs, N, q, C, Cr.credit(0n, 0n, q, ew), R, 0n, 0n, 0n, Li.P0{}, M.one(), 0n):
  (0n, ((Ta.Ix{0n, 0n}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, j))), ((A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Cr.credit(0n, 0n, q, ew))), (A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Nat.add(Nat.mul(5n, q), 0n))), A.zero_le(Nat.mul(5n, q)))), ({==}, {==}))))

def quiet_craft(t: M.Timing) -> Be.Left(t, 119n, 0):
  match t:
    case M.Nominal{}:
      ({==}, {==})
    case M.Float{}:
      ({==}, {==})

def quiet_sales(t: M.Timing, +D: Nat, +V: Nat) -> Lo.Sell(t, 0n, 119n, D, 0n, 0n, V):
  match t:
    case M.Nominal{}:
      @lin{{ 119*D <= 0 + (0 + 119*D) }}
    case M.Float{}:
      Unit{}

def quiet_order() -> Or.Ord(32n, Nil{}, [0n, 1n, 2n, 3n, 5n, 6n, 7n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  ((({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, {==})))))))

def quiet(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +t: M.Timing, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat) -> Wh.Quiet_id(t, rsI, rsS, rsO, N, D, Nat.mul(12n, D), Nat.mul(30n, D), Nat.mul(60n, D), 0n, Nat.mul(120n, D), Nat.mul(449n, D), ew0, ew1, 0n, 0n, St.fresh()):
  (quiet_order(), (quiet_belt(rsI, N, Nat.mul(12n, D), Nat.mul(60n, D), ew0, Nat.mul(119n, D), iI, jI), (quiet_belt(rsS, N, Nat.mul(30n, D), 0n, ew1, Nat.mul(119n, D), iS, jS), (quiet_craft(t), (({==}, {==}), (A.zero_le(Nat.mul(449n, D)), (quiet_sales(t, D, Nat.mul(120n, D)), (A.zero_le(Nat.mul(5n, Nat.mul(12n, D))), A.zero_le(Nat.mul(5n, Nat.mul(30n, D)))))))))))

# ---- For all arrivals ----

def all_sold(+w: +List<S.Haul>, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +codes: +List<Nat>, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +gn0: Nat, +gp0: Nat, +gn1: Nat, +gp1: Nat, +r0: R.Rate, +r1: R.Rate, +fD: T.Le(N, D), +fq0: T.Le(Nat.mul(12n, D), Nat.mul(1n+gp0, ew0)), +fg0: T.Le(Nat.mul(1n+gp0, ew0), Nat.mul(12n, D)), +fn0: T.Le(N, Nat.mul(gn0, ew0)), +fq1: T.Le(Nat.mul(30n, D), Nat.mul(1n+gp1, ew1)), +fg1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(30n, D)), +fn1: T.Le(N, Nat.mul(gn1, ew1)), +e0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn0, gp0}, 0n)), +e1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(120n, D), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{}))), Nat.add(Nat.mul(449n, D), Nat.add(Nat.mul(3n, Nat.mul(120n, D)), Nat.mul(119n, D))))):
  Ru.sells(w, True{}, codes, rsI, rsS, rsO, N, D, Nat.mul(12n, D), Nat.mul(30n, D), Nat.mul(60n, D), 0n, Nat.mul(120n, D), Nat.mul(449n, D), ew0, ew1, gn0, gp0, gn1, gp1, r0, r1, 15n, 35n, 29n, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, @lin{{ 15*N <= 5*(12*D) ||| N <= D :: fD }}, @lin{{ 35*N <= 5*(30*D) ||| N <= D :: fD }}, @lin{{ 449*D + (N + 15*N) <= 36*(12*D) + 60*D ||| N <= D :: fD }}, @lin{{ 449*D + (N + 35*N) <= 36*(30*D) + 0 ||| N <= D :: fD }}, @lin{{ 9*(12*D) + (8*(12*D) + (119*D + 60*D)) <= 449*D }}, @lin{{ 3*(30*D) + (8*(30*D) + (119*D + 0)) <= 449*D }}, @lin{{ 10*(12*D) <= 120*D }}, @lin{{ 4*(30*D) <= 120*D }}, @lin{{ 120*D <= 120*D }}, {==}, fq0, fg0, fn0, fq1, fg1, fn1, 5n, 12n, skI, skS, @lin{{ N <= 12*D ||| N <= D :: fD }}, @lin{{ N <= 30*D ||| N <= D :: fD }}, @lin{{ 5*N <= 12*D ||| N <= D :: fD }}, @lin{{ 12*N <= 30*D ||| N <= D :: fD }}, 0n, 0n, 0n, False{}, St.fresh(), quiet(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, M.Nominal{}, N, D, ew0, ew1), @lin{{ N <= 449*D ||| N <= D :: fD }}, e0, e1)

def all_work(+w: +List<S.Haul>, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +codes: +List<Nat>, +N: Nat, +D: Nat, +ew0: Nat, +ew1: Nat, +gn0: Nat, +gp0: Nat, +gn1: Nat, +gp1: Nat, +r0: R.Rate, +r1: R.Rate, +fD: T.Le(N, D), +fq0: T.Le(Nat.mul(12n, D), Nat.mul(1n+gp0, ew0)), +fg0: T.Le(Nat.mul(1n+gp0, ew0), Nat.mul(12n, D)), +fn0: T.Le(N, Nat.mul(gn0, ew0)), +fq1: T.Le(Nat.mul(30n, D), Nat.mul(1n+gp1, ew1)), +fg1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(30n, D)), +fn1: T.Le(N, Nat.mul(gn1, ew1)), +e0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, r0, r1, 6n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn0, gp0}, 0n)), +e1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, r0, r1, 6n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(D, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, 6n), Wh.state_of(St.fresh(), 0n, False{}))), Nat.mul(449n, D))):
  Ru.works(w, True{}, codes, rsI, rsS, rsO, N, D, Nat.mul(12n, D), Nat.mul(30n, D), Nat.mul(60n, D), 0n, Nat.mul(120n, D), Nat.mul(449n, D), ew0, ew1, gn0, gp0, gn1, gp1, r0, r1, 15n, 35n, 29n, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, @lin{{ 15*N <= 5*(12*D) ||| N <= D :: fD }}, @lin{{ 35*N <= 5*(30*D) ||| N <= D :: fD }}, @lin{{ 449*D + (N + 15*N) <= 36*(12*D) + 60*D ||| N <= D :: fD }}, @lin{{ 449*D + (N + 35*N) <= 36*(30*D) + 0 ||| N <= D :: fD }}, @lin{{ 9*(12*D) + (8*(12*D) + (119*D + 60*D)) <= 449*D }}, @lin{{ 3*(30*D) + (8*(30*D) + (119*D + 0)) <= 449*D }}, @lin{{ 10*(12*D) <= 120*D }}, @lin{{ 4*(30*D) <= 120*D }}, @lin{{ 120*D <= 120*D }}, {==}, fq0, fg0, fn0, fq1, fg1, fn1, 5n, 12n, skI, skS, @lin{{ N <= 12*D ||| N <= D :: fD }}, @lin{{ N <= 30*D ||| N <= D :: fD }}, @lin{{ 5*N <= 12*D ||| N <= D :: fD }}, @lin{{ 12*N <= 30*D ||| N <= D :: fD }}, 0n, 0n, 0n, False{}, St.fresh(), quiet(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, M.Float{}, N, D, ew0, ew1), @lin{{ N <= 449*D ||| N <= D :: fD }}, e0, e1)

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

# U is taken out of what the runs say, and 120 as well for the sales.
def out_of(+c: Nat, +X: Nat, +U: Nat, +g: Nat) -> {Nat.mul(Nat.mul(c, Nat.mul(X, U)), g) == Nat.mul(U, Nat.mul(c, Nat.mul(X, g))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(c, Nat.mul(X, U)), g), Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))),
    Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(c, Nat.mul(X, U)), Nat.mul(U, Nat.mul(c, X)), Equal.trans(Nat, Nat.mul(c, Nat.mul(X, U)), Nat.mul(Nat.mul(c, X), U), Nat.mul(U, Nat.mul(c, X)), Equal.sym(Nat, Nat.mul(Nat.mul(c, X), U), Nat.mul(c, Nat.mul(X, U)), A.mul_assoc(c, X, U)), A.mul_comm(Nat.mul(c, X), U))),
    Equal.trans(Nat, Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(Nat.mul(c, X), g)), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))), A.mul_assoc(U, Nat.mul(c, X), g), Equal.cong(Nat, Nat, z => Nat.mul(U, z), Nat.mul(Nat.mul(c, X), g), Nat.mul(c, Nat.mul(X, g)), A.mul_assoc(c, X, g))))

def left_side(+a: Nat, +U: Nat, +t: Nat) -> {Nat.mul(Nat.mul(Nat.mul(120n, a), U), t) == Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.mul(Nat.mul(120n, Nat.mul(a, U)), t), Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(120n, a), U), Nat.mul(120n, Nat.mul(a, U)), A.mul_assoc(120n, a, U)), out_of(120n, a, U, t))

def sum_out(+U: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(U, x), Nat.mul(U, y)))) -> T.Le(l, Nat.mul(U, Nat.add(x, y))):
  %Equal.sym(Nat, Nat.mul(U, Nat.add(x, y)), Nat.add(Nat.mul(U, x), Nat.mul(U, y)), A.mul_add(U, x, y)) : T.Le(l, _)
  h

def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(Nat.mul(Nat.mul(120n, Nat.mul(X, U)), g), Nat.add(Nat.mul(449n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(120n, Nat.mul(X, U))), Nat.mul(119n, Nat.mul(X, U))))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(8n, X))):
  +h1 = {(%left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))), Nat.add(Nat.mul(449n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(120n, Nat.mul(X, U))), Nat.mul(119n, Nat.mul(X, U)))))); %out_of(120n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(_, Nat.add(Nat.mul(449n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(120n, Nat.mul(X, U))), Nat.mul(119n, Nat.mul(X, U)))))); h) : T.Le(Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))), Nat.add(Nat.mul(449n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(120n, Nat.mul(X, U))), Nat.mul(119n, Nat.mul(X, U))))))}
  +h2 = {A.le_of_eq(Nat.mul(960n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(960n, X)), Equal.trans(Nat, Nat.mul(960n, Nat.mul(X, U)), Nat.mul(960n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(960n, X)), Equal.cong(Nat, Nat, z => Nat.mul(960n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(960n, U, X))) : T.Le(Nat.mul(960n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(960n, X)))}
  +h3 = {cancel_by(U, Nat.mul(120n, Nat.mul(a, t)), Nat.add(Nat.mul(120n, Nat.mul(X, g)), Nat.mul(960n, X)), pos, sum_out(U, Nat.mul(120n, Nat.mul(X, g)), Nat.mul(960n, X), Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))),
    @lin{{ l <= m + k ||| l <= m + (449*xu + (3*(120*xu) + 119*xu)) :: h1 ||| 960*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(960n, X)) ||| xu := Nat.mul(X, U) }})) : T.Le(Nat.mul(120n, Nat.mul(a, t)), Nat.add(Nat.mul(120n, Nat.mul(X, g)), Nat.mul(960n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(8n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(8n, X)), cancel(119n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(8n, X)), @lin{{ 120*z <= 120*(y + 8*X) ||| 120*z <= 120*y + 960*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(8n, X)), Nat.mul(a, t))))

def end_work(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(Nat.mul(Nat.mul(X, U), g), Nat.mul(449n, Nat.mul(X, U))))) ->
    I.covers(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(449n, X))):
  +g1 = {Equal.trans(Nat, Nat.mul(Nat.mul(X, U), g), Nat.mul(Nat.mul(U, X), g), Nat.mul(U, Nat.mul(X, g)), Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), A.mul_assoc(U, X, g)) : {Nat.mul(Nat.mul(X, U), g) == Nat.mul(U, Nat.mul(X, g)) : Nat}}
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.mul(Nat.mul(U, Nat.mul(120n, a)), t), Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(120n, a), U), Nat.mul(U, Nat.mul(120n, a)), A.mul_comm(Nat.mul(120n, a), U)), A.mul_assoc(U, Nat.mul(120n, a), t)) : {Nat.mul(Nat.mul(Nat.mul(120n, a), U), t) == Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)) : Nat}}
  +h1 = {(%l1 : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(449n, Nat.mul(X, U)))); %g1 : T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(_, Nat.mul(449n, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)), Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(449n, Nat.mul(X, U))))}
  +h2 = {A.le_of_eq(Nat.mul(449n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(449n, X)), Equal.trans(Nat, Nat.mul(449n, Nat.mul(X, U)), Nat.mul(449n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(449n, X)), Equal.cong(Nat, Nat, z => Nat.mul(449n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(449n, U, X))) : T.Le(Nat.mul(449n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(449n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(449n, X)))
  A.covers_of_le(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(449n, X)), cancel_by(U, Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(449n, X)), pos, sum_out(U, Nat.mul(X, g), Nat.mul(449n, X), Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)),
    @lin{{ l <= m + k ||| l <= m + v :: h1 ||| v <= k :: h2 ||| l := Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)) ||| m := Nat.mul(U, Nat.mul(X, g)) ||| k := Nat.mul(U, Nat.mul(449n, X)) ||| v := Nat.mul(449n, Nat.mul(X, U)) }})))

def sold_at(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +w: +List<S.Haul>, +codes: +List<Nat>, +r0: R.Rate, +r1: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n}), +s0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n)), +s1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(8n, 1n+sixty(p)))):
  +q0 = {turn(12n, 1n+sixty(p), 1n+sixty(d0), 1n+sixty(d1)) : {Nat.mul(12n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))) == Nat.mul(1n+sixty(d0), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1)))) : Nat}}
  +q1 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d0), 1n+sixty(d1)), Nat.mul(1n+sixty(d1), 1n+sixty(d0)), A.mul_comm(1n+sixty(d0), 1n+sixty(d1))) : {Nat.mul(30n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))) : Nat}; turn(30n, 1n+sixty(p), 1n+sixty(d1), 1n+sixty(d0))) : {Nat.mul(30n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))) == Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))) : Nat}}
  +f = {A.mul_le_mul_r(Nat.mul(120n, a), 1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)), slack(a, p, le)) : T.Le(Nat.mul(Nat.mul(120n, a), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))}
  end_sold(a, 1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)), S.ticks(w), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, r0, r1, 0n), Wh.state_of(St.fresh(), 0n, False{})), above(sixty(d0), sixty(d1)),
    all_sold(w, rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, codes, Nat.mul(Nat.mul(120n, a), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1))), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0))), e0, sixty(d0), e1, sixty(d1), r0, r1, f, A.le_of_eq(Nat.mul(12n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Nat.mul(1n+sixty(d0), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1)))), q0), A.le_of_eq(Nat.mul(1n+sixty(d0), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1)))), Nat.mul(12n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Equal.sym(Nat, Nat.mul(12n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Nat.mul(1n+sixty(d0), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1)))), q0)), supply(120n, 10n, 12n, a, p, e0, d0, 1n+sixty(d1), h0, {==}), A.le_of_eq(Nat.mul(30n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))), q1), A.le_of_eq(Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))), Nat.mul(30n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Equal.sym(Nat, Nat.mul(30n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))), q1)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d0), 1n+sixty(d1)), Nat.mul(1n+sixty(d1), 1n+sixty(d0)), A.mul_comm(1n+sixty(d0), 1n+sixty(d1))) : T.Le(Nat.mul(Nat.mul(120n, a), _), Nat.mul(e1, Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0))))); supply(120n, 4n, 30n, a, p, e1, d1, 1n+sixty(d0), h1, {==})), s0, s1))

def work_at(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +w: +List<S.Haul>, +codes: +List<Nat>, +r0: R.Rate, +r1: R.Rate, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n}), +s0: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, r0, r1, 6n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n)), +s1: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, r0, r1, 6n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n))) ->
    I.covers(Nat.mul(Nat.mul(120n, a), S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, 6n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(449n, 1n+sixty(p)))):
  +q0 = {turn(12n, 1n+sixty(p), 1n+sixty(d0), 1n+sixty(d1)) : {Nat.mul(12n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))) == Nat.mul(1n+sixty(d0), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1)))) : Nat}}
  +q1 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d0), 1n+sixty(d1)), Nat.mul(1n+sixty(d1), 1n+sixty(d0)), A.mul_comm(1n+sixty(d0), 1n+sixty(d1))) : {Nat.mul(30n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))) : Nat}; turn(30n, 1n+sixty(p), 1n+sixty(d1), 1n+sixty(d0))) : {Nat.mul(30n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))) == Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))) : Nat}}
  +f = {A.mul_le_mul_r(Nat.mul(120n, a), 1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)), slack(a, p, le)) : T.Le(Nat.mul(Nat.mul(120n, a), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))))}
  end_work(a, 1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)), S.ticks(w), L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, r0, r1, 6n), Wh.state_of(St.fresh(), 0n, False{})), above(sixty(d0), sixty(d1)),
    all_work(w, rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, codes, Nat.mul(Nat.mul(120n, a), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1))), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1))), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0))), e0, sixty(d0), e1, sixty(d1), r0, r1, f, A.le_of_eq(Nat.mul(12n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Nat.mul(1n+sixty(d0), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1)))), q0), A.le_of_eq(Nat.mul(1n+sixty(d0), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1)))), Nat.mul(12n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Equal.sym(Nat, Nat.mul(12n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Nat.mul(1n+sixty(d0), Nat.mul(12n, Nat.mul(1n+sixty(p), 1n+sixty(d1)))), q0)), supply(120n, 10n, 12n, a, p, e0, d0, 1n+sixty(d1), h0, {==}), A.le_of_eq(Nat.mul(30n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))), q1), A.le_of_eq(Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))), Nat.mul(30n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Equal.sym(Nat, Nat.mul(30n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d0), 1n+sixty(d1)))), Nat.mul(1n+sixty(d1), Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0)))), q1)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d0), 1n+sixty(d1)), Nat.mul(1n+sixty(d1), 1n+sixty(d0)), A.mul_comm(1n+sixty(d0), 1n+sixty(d1))) : T.Le(Nat.mul(Nat.mul(120n, a), _), Nat.mul(e1, Nat.mul(30n, Nat.mul(1n+sixty(p), 1n+sixty(d0))))); supply(120n, 4n, 30n, a, p, e1, d1, 1n+sixty(d0), h1, {==})), s0, s1))

def sales_by(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +w: +List<S.Haul>, +codes: +List<Nat>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n)), M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(8n, 1n+sixty(p)))):
  (s0, s1) = z
  sold_at(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, w, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), a, p, e0, d0, e1, d1, h0, h1, le, s0, s1)

def sales(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n})) ->
    L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}], G.Live{Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(8n, 1n+sixty(p)), +w => fair => sales_by(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, w, St.codes_of(l), c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le,
    two_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n),
      R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}, w, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{}), {==}, {==}, fair)))

def toil_by(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +w: +List<S.Haul>, +codes: +List<Nat>, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n)), M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)))) ->
    I.covers(Nat.mul(Nat.mul(120n, a), S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(449n, 1n+sixty(p)))):
  (s0, s1) = z
  work_at(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, w, codes, R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), a, p, e0, d0, e1, d1, h0, h1, le, s0, s1)

def toil(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +l: B.Luck, +c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat, +a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n})) ->
    L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(120n, a), sixty(p)}, 1n, [R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}], G.Live{Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Wh.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(449n, 1n+sixty(p)), +w => fair => toil_by(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, w, St.codes_of(l), c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le,
    two_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e0, sixty(d0)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n),
      R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}, w, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 6n), Wh.state_of(St.fresh(), 0n, False{}), {==}, {==}, fair)))

# The 4x2: 8 tiles, cost 338.
def chosen() -> U.Print:
  U.Print{8n, 338n, St.p4x2(R.Rate{5n, 0n}, R.Rate{2n, 0n})}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.phase_fabric(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.phase_fabric(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.phase_fabric(), chosen(), rs, M.Nominal{}, l), U.begin(Rs.phase_fabric(), chosen(), rs, M.Float{}, l))

def held2(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), r: R.Rate, x0: R.Rate, x1: R.Rate, y0: R.Rate, y1: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{1n, 1n}), +h: Fits([x0, x1], r), +g: Fits([y0, y1], r)) -> Held([x0, x1], [y0, y1], r, l):
  match r x0 x1 y0 y1:
    case R.Rate{+a, +p} R.Rate{+c0, +b0} R.Rate{+c1, +b1} R.Rate{+e0, +d0} R.Rate{+e1, +d1}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      ((%Equal.sym(G.Live, G.init(G.Job{Rs.phase_fabric(), St.p4x2(R.Rate{c0, b0}, R.Rate{c1, b1}), M.Nominal{}, l}), G.Live{Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})}, St.begin_eq(M.Nominal{}, l, c0, b0, c1, b1)) : L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}], _)
        sales(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, l, c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le)),
       ((%Equal.sym(G.Live, G.init(G.Job{Rs.phase_fabric(), St.p4x2(R.Rate{c0, b0}, R.Rate{c1, b1}), M.Float{}, l}), G.Live{Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), 0n), Wh.state_of(St.fresh(), 0n, False{})}, St.begin_eq(M.Float{}, l, c0, b0, c1, b1)) : L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(120n, a), sixty(p)}, 1n, [R.Rate{e0, sixty(d0)}, R.Rate{e1, sixty(d1)}], G.aim(6n, _))
        toil(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, l, c0, b0, c1, b1, a, p, e0, d0, e1, d1, h0, h1, le)), Unit{}))

def no_way(-X: Type, e: {True{} == False{} : Bool}) -> X:
  Empty.absurd(X, A.true_false(e))

def held.gs(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), +x0: R.Rate, +x1: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{1n, 1n}), +h: Fits([x0, x1], r), +g: Fits(gs, r)) -> Held([x0, x1], gs, r, l):
  match gs:
    case Nil{}:
      no_way(Held([x0, x1], Nil{}, r, l), g)
    case Con{y0, Nil{}}:
      (+g1, +g2) = g
      no_way(Held([x0, x1], [y0], r, l), g2)
    case Con{y0, Con{y1, Con{z, more}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      no_way(Held([x0, x1], Con{y0, Con{y1, Con{z, more}}}, r, l), g4)
    case Con{y0, Con{y1, Nil{}}}:
      held2(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, r, x0, x1, y0, y1, l, le, h, g)

def held(+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), 15n, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n)), rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{1n, 1n}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{}:
      no_way(Held(Nil{}, gs, r, l), h)
    case Con{x0, Nil{}}:
      (+h1, +h2) = h
      no_way(Held([x0], gs, r, l), h2)
    case Con{x0, Con{x1, Con{z, more}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      no_way(Held(Con{x0, Con{x1, Con{z, more}}}, gs, r, l), h4)
    case Con{x0, Con{x1, Nil{}}}:
      held.gs(rsI, rsS, rsO, okI, okS, okO, iI, iS, iO, jI, jS, jO, skI, skS, x0, x1, gs, r, l, le, h, g)
