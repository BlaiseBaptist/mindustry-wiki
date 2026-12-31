import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Oc
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ../Inventory.bend as Iy
import ./Rate.bend as R
import ./SurgeBeat.bend as Be
import ./SurgeFeed.bend as Fe
import ./SurgeFill.bend as Fi
import ./SurgeInv.bend as Iv
import ./SurgeLoop.bend as Lo
import ./SurgeNext.bend as Ne
import ./SurgeOne.bend as On
import ./SurgeOrder.bend as Or
import ./SurgeRuns.bend as Ru
import ./SurgeSoft.bend as Sf
import ./SurgeStart.bend as St
import ./SurgeSteps.bend as Se
import ./SurgeTick.bend as Tk
import ./SurgeWhole.bend as Wh
import ./Timing.bend as T

# For any tables of belt rows that pass the checks of PyraTable.bend and SurgeSoft.bend
# (SurgeAny.bend puts them in): THE 5x3 FOR ONE SURGE SMELTER (15 tiles, cost 243) KEEPS UP AT
# EVERY RATE UP TO 4/5 SURGE ALLOY A SECOND, whatever pattern copper, lead, titanium and
# silicon come in, for every neighbour order: under Nominal timing it delivers the alloy,
# under Float the smelter does the work for it (AnyUp of GenUp.bend for the recipe surge alloy).
# Written by explore/surge/gen/gen_any.py and fill.py.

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

# What a maker needs of an item that goes in m at a time is guaranteed: k = 300 / m
# (the item's worth in quarters of a work step). m a (1 + d) <= e (1 + p).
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

# At most 4/5 a second keeps the smelter busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n})) -> T.Le(Nat.mul(300n, a), Nat.mul(4n, 1n+sixty(p))):
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(300n, a), Nat.mul(4n, _))
  +l = {(%A.mul_comm(a, 5n) : T.Le(_, Nat.mul(4n, 1n+p)); le) : T.Le(Nat.mul(5n, a), Nat.mul(4n, 1n+p))}
  @lin{{ 300*a <= 4*(60*(1+p)) ||| 5*a <= 4*(1+p) :: l }}

# ---- The start ----

def quiet_belt(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +ew: Nat, +R: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}) ->
    In.In(rs, N, q, 0n, Cr.credit(0n, 0n, q, ew), R, 0n, 0n, 0n, Li.P0{}, M.one(), 0n):
  (0n, ((Ta.Ix{0n, 0n}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, j))), ((A.zero_le(Nat.add(Su.worth(q, 0n, R, 0n, 0n), Cr.credit(0n, 0n, q, ew))), (A.zero_le(Nat.add(Su.worth(q, 0n, R, 0n, 0n), Nat.add(Nat.mul(5n, q), 0n))), A.zero_le(Nat.mul(5n, q)))), ({==}, {==}))))

def quiet_craft(t: M.Timing) -> Be.Left(t, 74n, 0):
  match t:
    case M.Nominal{}:
      ({==}, {==})
    case M.Float{}:
      ({==}, {==})

def quiet_sales(t: M.Timing, +D: Nat, +V: Nat) -> Iv.Sell(t, 0n, 74n, D, 0n, 0n, V):
  match t:
    case M.Nominal{}:
      @lin{{ 74*D <= 0 + (0 + 74*D) }}
    case M.Float{}:
      Unit{}

def quiet_order() -> Or.Ord(48n, Nil{}, [0n, 1n, 2n, 3n, 4n, 5n, 7n, 8n, 9n, 10n, 11n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), ({==}, {==}))))))))

def quiet(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +t: M.Timing, +N: Nat, +d: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat) -> Wh.Quiet_id(t, rs, rsO, N, Nat.mul(4n, d), Nat.mul(100n, d), Nat.mul(75n, d), Nat.mul(150n, d), Nat.mul(100n, d), Nat.mul(300n, d), Nat.mul(1648n, d), ew1, ew2, ew3, ew4, 0n, 0n, 0n, 0n, St.fresh()):
  (quiet_order(), (quiet_belt(rs, N, Nat.mul(100n, d), ew1, Nat.mul(74n, Nat.mul(4n, d)), iI, jI), (quiet_belt(rs, N, Nat.mul(75n, d), ew2, Nat.mul(74n, Nat.mul(4n, d)), iI, jI), (quiet_belt(rs, N, Nat.mul(150n, d), ew3, Nat.mul(74n, Nat.mul(4n, d)), iI, jI), (quiet_belt(rs, N, Nat.mul(100n, d), ew4, Nat.mul(74n, Nat.mul(4n, d)), iI, jI), (quiet_craft(t), (({==}, {==}), (A.zero_le(Nat.mul(1648n, d)), (quiet_sales(t, Nat.mul(4n, d), Nat.mul(300n, d)), (A.zero_le(Nat.mul(5n, Nat.mul(100n, d))), (A.zero_le(Nat.mul(5n, Nat.mul(75n, d))), (A.zero_le(Nat.mul(5n, Nat.mul(150n, d))), A.zero_le(Nat.mul(5n, Nat.mul(100n, d)))))))))))))))

# ---- For all arrivals ----

def all_sold(+w: +List<S.Haul>, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +codes: +List<Nat>, +N: Nat, +d: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +gn3: Nat, +gp3: Nat, +gn4: Nat, +gp4: Nat, +ra1: R.Rate, +ra2: R.Rate, +ra3: R.Rate, +ra4: R.Rate, +fD: T.Le(N, Nat.mul(4n, d)), +fa1: T.Le(Nat.mul(100n, d), Nat.mul(1n+gp1, ew1)), +fb1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(100n, d)), +fc1: T.Le(N, Nat.mul(gn1, ew1)), +fa2: T.Le(Nat.mul(75n, d), Nat.mul(1n+gp2, ew2)), +fb2: T.Le(Nat.mul(1n+gp2, ew2), Nat.mul(75n, d)), +fc2: T.Le(N, Nat.mul(gn2, ew2)), +fa3: T.Le(Nat.mul(150n, d), Nat.mul(1n+gp3, ew3)), +fb3: T.Le(Nat.mul(1n+gp3, ew3), Nat.mul(150n, d)), +fc3: T.Le(N, Nat.mul(gn3, ew3)), +fa4: T.Le(Nat.mul(100n, d), Nat.mul(1n+gp4, ew4)), +fb4: T.Le(Nat.mul(1n+gp4, ew4), Nat.mul(100n, d)), +fc4: T.Le(N, Nat.mul(gn4, ew4)), +e1: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n)), +e2: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn2, gp2}, 0n)), +e3: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn3, gp3}, 0n)), +e4: M.Yes(S.settles(L.seen(w, 3n, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn4, gp4}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(300n, d), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{}))), Nat.add(Nat.mul(1648n, d), Nat.add(Nat.mul(3n, Nat.mul(300n, d)), Nat.mul(74n, Nat.mul(4n, d)))))):
  Ru.sells(w, True{}, codes, rs, rsO, N, Nat.mul(4n, d), Nat.mul(100n, d), Nat.mul(75n, d), Nat.mul(150n, d), Nat.mul(100n, d), Nat.mul(300n, d), Nat.mul(1648n, d), ew1, ew2, ew3, ew4, gn1, gp1, gn2, gp2, gn3, gp3, gn4, gp4, ra1, ra2, ra3, ra4, 35n, 29n, ok, okO, iI, iO, jI, jO, fD, @lin{{ 35*N <= 5*(100*d) ||| N <= 4*d :: fD }}, @lin{{ 35*N <= 5*(75*d) ||| N <= 4*d :: fD }}, @lin{{ 35*N <= 5*(150*d) ||| N <= 4*d :: fD }}, @lin{{ 35*N <= 5*(100*d) ||| N <= 4*d :: fD }}, @lin{{ 1648*d + (N + 35*N) <= 26*(100*d) + 0 ||| N <= 4*d :: fD }}, @lin{{ 1648*d + (N + 35*N) <= 26*(75*d) + 0 ||| N <= 4*d :: fD }}, @lin{{ 1648*d + (N + 35*N) <= 26*(150*d) + 0 ||| N <= 4*d :: fD }}, @lin{{ 1648*d + (N + 35*N) <= 26*(100*d) + 0 ||| N <= 4*d :: fD }}, @lin{{ 2*(100*d) + (8*(100*d) + (74*(4*d) + 0)) <= 1648*d }}, @lin{{ 3*(75*d) + (8*(75*d) + (74*(4*d) + 0)) <= 1648*d }}, @lin{{ 1*(150*d) + (8*(150*d) + (74*(4*d) + 0)) <= 1648*d }}, @lin{{ 2*(100*d) + (8*(100*d) + (74*(4*d) + 0)) <= 1648*d }}, @lin{{ 3*(100*d) <= 75*(4*d) }}, @lin{{ 4*(75*d) <= 75*(4*d) }}, @lin{{ 2*(150*d) <= 75*(4*d) }}, @lin{{ 3*(100*d) <= 75*(4*d) }}, @lin{{ 75*(4*d) <= 300*d }}, {==}, fa1, fb1, fc1, fa2, fb2, fc2, fa3, fb3, fc3, fa4, fb4, fc4, 12n, sf, @lin{{ N <= 100*d ||| N <= 4*d :: fD }}, @lin{{ 12*N <= 100*d ||| N <= 4*d :: fD }}, @lin{{ N <= 75*d ||| N <= 4*d :: fD }}, @lin{{ 12*N <= 75*d ||| N <= 4*d :: fD }}, @lin{{ N <= 150*d ||| N <= 4*d :: fD }}, @lin{{ 12*N <= 150*d ||| N <= 4*d :: fD }}, @lin{{ N <= 100*d ||| N <= 4*d :: fD }}, @lin{{ 12*N <= 100*d ||| N <= 4*d :: fD }}, 0n, 0n, 0n, 0n, 0n, False{}, St.fresh(), quiet(rs, rsO, ok, okO, iI, iO, jI, jO, sf, M.Nominal{}, N, d, ew1, ew2, ew3, ew4), @lin{{ N <= 1648*d ||| N <= 4*d :: fD }}, e1, e2, e3, e4)

def all_work(+w: +List<S.Haul>, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +codes: +List<Nat>, +N: Nat, +d: Nat, +ew1: Nat, +ew2: Nat, +ew3: Nat, +ew4: Nat, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +gn3: Nat, +gp3: Nat, +gn4: Nat, +gp4: Nat, +ra1: R.Rate, +ra2: R.Rate, +ra3: R.Rate, +ra4: R.Rate, +fD: T.Le(N, Nat.mul(4n, d)), +fa1: T.Le(Nat.mul(100n, d), Nat.mul(1n+gp1, ew1)), +fb1: T.Le(Nat.mul(1n+gp1, ew1), Nat.mul(100n, d)), +fc1: T.Le(N, Nat.mul(gn1, ew1)), +fa2: T.Le(Nat.mul(75n, d), Nat.mul(1n+gp2, ew2)), +fb2: T.Le(Nat.mul(1n+gp2, ew2), Nat.mul(75n, d)), +fc2: T.Le(N, Nat.mul(gn2, ew2)), +fa3: T.Le(Nat.mul(150n, d), Nat.mul(1n+gp3, ew3)), +fb3: T.Le(Nat.mul(1n+gp3, ew3), Nat.mul(150n, d)), +fc3: T.Le(N, Nat.mul(gn3, ew3)), +fa4: T.Le(Nat.mul(100n, d), Nat.mul(1n+gp4, ew4)), +fb4: T.Le(Nat.mul(1n+gp4, ew4), Nat.mul(100n, d)), +fc4: T.Le(N, Nat.mul(gn4, ew4)), +e1: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn1, gp1}, 0n)), +e2: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn2, gp2}, 0n)), +e3: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn3, gp3}, 0n)), +e4: M.Yes(S.settles(L.seen(w, 3n, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{gn4, gp4}, 0n))) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(4n, d), L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{}))), Nat.mul(1648n, d))):
  Ru.works(w, True{}, codes, rs, rsO, N, Nat.mul(4n, d), Nat.mul(100n, d), Nat.mul(75n, d), Nat.mul(150n, d), Nat.mul(100n, d), Nat.mul(300n, d), Nat.mul(1648n, d), ew1, ew2, ew3, ew4, gn1, gp1, gn2, gp2, gn3, gp3, gn4, gp4, ra1, ra2, ra3, ra4, 35n, 29n, ok, okO, iI, iO, jI, jO, fD, @lin{{ 35*N <= 5*(100*d) ||| N <= 4*d :: fD }}, @lin{{ 35*N <= 5*(75*d) ||| N <= 4*d :: fD }}, @lin{{ 35*N <= 5*(150*d) ||| N <= 4*d :: fD }}, @lin{{ 35*N <= 5*(100*d) ||| N <= 4*d :: fD }}, @lin{{ 1648*d + (N + 35*N) <= 26*(100*d) + 0 ||| N <= 4*d :: fD }}, @lin{{ 1648*d + (N + 35*N) <= 26*(75*d) + 0 ||| N <= 4*d :: fD }}, @lin{{ 1648*d + (N + 35*N) <= 26*(150*d) + 0 ||| N <= 4*d :: fD }}, @lin{{ 1648*d + (N + 35*N) <= 26*(100*d) + 0 ||| N <= 4*d :: fD }}, @lin{{ 2*(100*d) + (8*(100*d) + (74*(4*d) + 0)) <= 1648*d }}, @lin{{ 3*(75*d) + (8*(75*d) + (74*(4*d) + 0)) <= 1648*d }}, @lin{{ 1*(150*d) + (8*(150*d) + (74*(4*d) + 0)) <= 1648*d }}, @lin{{ 2*(100*d) + (8*(100*d) + (74*(4*d) + 0)) <= 1648*d }}, @lin{{ 3*(100*d) <= 75*(4*d) }}, @lin{{ 4*(75*d) <= 75*(4*d) }}, @lin{{ 2*(150*d) <= 75*(4*d) }}, @lin{{ 3*(100*d) <= 75*(4*d) }}, @lin{{ 75*(4*d) <= 300*d }}, {==}, fa1, fb1, fc1, fa2, fb2, fc2, fa3, fb3, fc3, fa4, fb4, fc4, 12n, sf, @lin{{ N <= 100*d ||| N <= 4*d :: fD }}, @lin{{ 12*N <= 100*d ||| N <= 4*d :: fD }}, @lin{{ N <= 75*d ||| N <= 4*d :: fD }}, @lin{{ 12*N <= 75*d ||| N <= 4*d :: fD }}, @lin{{ N <= 150*d ||| N <= 4*d :: fD }}, @lin{{ 12*N <= 150*d ||| N <= 4*d :: fD }}, @lin{{ N <= 100*d ||| N <= 4*d :: fD }}, @lin{{ 12*N <= 100*d ||| N <= 4*d :: fD }}, 0n, 0n, 0n, 0n, 0n, False{}, St.fresh(), quiet(rs, rsO, ok, okO, iI, iO, jI, jO, sf, M.Float{}, N, d, ew1, ew2, ew3, ew4), @lin{{ N <= 1648*d ||| N <= 4*d :: fD }}, e1, e2, e3, e4)

# Fair can be used once only, so the four counts are read off it by cases.
def four_settle(b1: Bool, b2: Bool, b3: Bool, b4: Bool, +ra1: R.Rate, +ra2: R.Rate, +ra3: R.Rate, +ra4: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  +e1: {S.settles(L.seen(w, 0n, m, s), ra1, 0n) == b1 : Bool}, +e2: {S.settles(L.seen(w, 1n, m, s), ra2, 0n) == b2 : Bool}, +e3: {S.settles(L.seen(w, 2n, m, s), ra3, 0n) == b3 : Bool}, +e4: {S.settles(L.seen(w, 3n, m, s), ra4, 0n) == b4 : Bool}, fair: L.Fair([ra1, ra2, ra3, ra4], w, m, s)) -> M.Both(M.Yes(b1), M.Both(M.Yes(b2), M.Both(M.Yes(b3), M.Yes(b4)))):
  match b1 b2 b3 b4:
    case False{} b2 b3 b4:
      Empty.absurd(M.Both(M.Yes(False{}), M.Both(M.Yes(b2), M.Both(M.Yes(b3), M.Yes(b4)))), S.broke_never(ra1, L.seen(w, 0n, m, s), e1, fair(0n)))
    case True{} False{} b3 b4:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(False{}), M.Both(M.Yes(b3), M.Yes(b4)))), S.broke_never(ra2, L.seen(w, 1n, m, s), e2, fair(1n)))
    case True{} True{} False{} b4:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(True{}), M.Both(M.Yes(False{}), M.Yes(b4)))), S.broke_never(ra3, L.seen(w, 2n, m, s), e3, fair(2n)))
    case True{} True{} True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(True{}), M.Both(M.Yes(True{}), M.Yes(False{})))), S.broke_never(ra4, L.seen(w, 3n, m, s), e4, fair(3n)))
    case True{} True{} True{} True{}:
      ({==}, ({==}, ({==}, {==})))

# ---- The claim ----

def pos_mul(+x: Nat, +y: Nat, +h: T.Le(1n, x), +g: T.Le(1n, y)) -> T.Le(1n, Nat.mul(x, y)):
  A.le_trans(1n, x, Nat.mul(x, y), h, (%A.mul_one(x) : T.Le(_, Nat.mul(x, y)); A.mul_le_mul_l(x, 1n, y, g)))

def above(+x: Nat, +y: Nat, +z: Nat, +v: Nat) -> T.Le(1n, Nat.mul(1n+x, Nat.mul(1n+y, Nat.mul(1n+z, 1n+v)))):
  pos_mul(1n+x, Nat.mul(1n+y, Nat.mul(1n+z, 1n+v)), A.zero_le(x), pos_mul(1n+y, Nat.mul(1n+z, 1n+v), A.zero_le(y), pos_mul(1n+z, 1n+v, A.zero_le(z), A.zero_le(v))))

def swap(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  R.mul_left(a, b, c)

def last(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(c, Nat.mul(a, b)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Nat.mul(c, Nat.mul(a, b)), Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)), A.mul_comm(Nat.mul(a, b), c))

# The product of four, with any one of them in front.
def spin2(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(b, Nat.mul(a, Nat.mul(c, d))) : Nat}:
  swap(a, b, Nat.mul(c, d))

def spin3(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(c, Nat.mul(a, Nat.mul(b, d))) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, Nat.mul(c, d))), Nat.mul(a, Nat.mul(c, Nat.mul(b, d))), Nat.mul(c, Nat.mul(a, Nat.mul(b, d))),
    Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(b, Nat.mul(c, d)), Nat.mul(c, Nat.mul(b, d)), swap(b, c, d)), swap(a, c, Nat.mul(b, d)))

def spin4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(d, Nat.mul(a, Nat.mul(b, c))) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, Nat.mul(c, d))), Nat.mul(a, Nat.mul(d, Nat.mul(b, c))), Nat.mul(d, Nat.mul(a, Nat.mul(b, c))),
    Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(b, Nat.mul(c, d)), Nat.mul(d, Nat.mul(b, c)), last(b, c, d)), swap(a, d, Nat.mul(b, c)))

# U is taken out of what the runs say, and the common factor as well.
def out_of(+c: Nat, +X: Nat, +U: Nat, +g: Nat) -> {Nat.mul(Nat.mul(c, Nat.mul(X, U)), g) == Nat.mul(U, Nat.mul(c, Nat.mul(X, g))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(c, Nat.mul(X, U)), g), Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))),
    Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(c, Nat.mul(X, U)), Nat.mul(U, Nat.mul(c, X)), Equal.trans(Nat, Nat.mul(c, Nat.mul(X, U)), Nat.mul(Nat.mul(c, X), U), Nat.mul(U, Nat.mul(c, X)), Equal.sym(Nat, Nat.mul(Nat.mul(c, X), U), Nat.mul(c, Nat.mul(X, U)), A.mul_assoc(c, X, U)), A.mul_comm(Nat.mul(c, X), U))),
    Equal.trans(Nat, Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(Nat.mul(c, X), g)), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))), A.mul_assoc(U, Nat.mul(c, X), g), Equal.cong(Nat, Nat, z => Nat.mul(U, z), Nat.mul(Nat.mul(c, X), g), Nat.mul(c, Nat.mul(X, g)), A.mul_assoc(c, X, g))))

def left_side(+a: Nat, +U: Nat, +t: Nat) -> {Nat.mul(Nat.mul(Nat.mul(300n, a), U), t) == Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.mul(Nat.mul(300n, Nat.mul(a, U)), t), Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(300n, a), U), Nat.mul(300n, Nat.mul(a, U)), A.mul_assoc(300n, a, U)), out_of(300n, a, U, t))

def sum_out(+U: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(U, x), Nat.mul(U, y)))) -> T.Le(l, Nat.mul(U, Nat.add(x, y))):
  %Equal.sym(Nat, Nat.mul(U, Nat.add(x, y)), Nat.add(Nat.mul(U, x), Nat.mul(U, y)), A.mul_add(U, x, y)) : T.Le(l, _)
  h

def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.add(Nat.mul(Nat.mul(300n, Nat.mul(X, U)), g), Nat.add(Nat.mul(1648n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(300n, Nat.mul(X, U))), Nat.mul(74n, Nat.mul(4n, Nat.mul(X, U)))))))) ->
    Iy.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(10n, X))):
  +h1 = {(%left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(300n, Nat.mul(X, g))), Nat.add(Nat.mul(1648n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(300n, Nat.mul(X, U))), Nat.mul(74n, Nat.mul(4n, Nat.mul(X, U))))))); %out_of(300n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.add(_, Nat.add(Nat.mul(1648n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(300n, Nat.mul(X, U))), Nat.mul(74n, Nat.mul(4n, Nat.mul(X, U))))))); h) : T.Le(Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(300n, Nat.mul(X, g))), Nat.add(Nat.mul(1648n, Nat.mul(X, U)), Nat.add(Nat.mul(3n, Nat.mul(300n, Nat.mul(X, U))), Nat.mul(74n, Nat.mul(4n, Nat.mul(X, U)))))))}
  +h2 = {A.le_of_eq(Nat.mul(3000n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(3000n, X)), Equal.trans(Nat, Nat.mul(3000n, Nat.mul(X, U)), Nat.mul(3000n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(3000n, X)), Equal.cong(Nat, Nat, z => Nat.mul(3000n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(3000n, U, X))) : T.Le(Nat.mul(3000n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(3000n, X)))}
  +h3 = {cancel_by(U, Nat.mul(300n, Nat.mul(a, t)), Nat.add(Nat.mul(300n, Nat.mul(X, g)), Nat.mul(3000n, X)), pos, sum_out(U, Nat.mul(300n, Nat.mul(X, g)), Nat.mul(3000n, X), Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))),
    @lin{{ l <= m + k ||| l <= m + (1648*xu + (3*(300*xu) + 74*(4*xu))) :: h1 ||| 3000*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(300n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(3000n, X)) ||| xu := Nat.mul(X, U) }})) : T.Le(Nat.mul(300n, Nat.mul(a, t)), Nat.add(Nat.mul(300n, Nat.mul(X, g)), Nat.mul(3000n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : Iy.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(10n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(10n, X)), cancel(299n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(10n, X)), @lin{{ 300*z <= 300*(y + 10*X) ||| 300*z <= 300*y + 3000*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(10n, X)), Nat.mul(a, t))))

def end_work(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.add(Nat.mul(Nat.mul(4n, Nat.mul(X, U)), g), Nat.mul(1648n, Nat.mul(X, U))))) ->
    Iy.covers(Nat.mul(Nat.mul(75n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(412n, X))):
  +h1 = {(%left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(4n, Nat.mul(X, g))), Nat.mul(1648n, Nat.mul(X, U)))); %out_of(4n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.add(_, Nat.mul(1648n, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(4n, Nat.mul(X, g))), Nat.mul(1648n, Nat.mul(X, U))))}
  +h2 = {A.le_of_eq(Nat.mul(1648n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1648n, X)), Equal.trans(Nat, Nat.mul(1648n, Nat.mul(X, U)), Nat.mul(1648n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(1648n, X)), Equal.cong(Nat, Nat, z => Nat.mul(1648n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(1648n, U, X))) : T.Le(Nat.mul(1648n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1648n, X)))}
  +h3 = {cancel_by(U, Nat.mul(300n, Nat.mul(a, t)), Nat.add(Nat.mul(4n, Nat.mul(X, g)), Nat.mul(1648n, X)), pos, sum_out(U, Nat.mul(4n, Nat.mul(X, g)), Nat.mul(1648n, X), Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))),
    @lin{{ l <= m + k ||| l <= m + 1648*xu :: h1 ||| 1648*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(4n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(1648n, X)) ||| xu := Nat.mul(X, U) }})) : T.Le(Nat.mul(300n, Nat.mul(a, t)), Nat.add(Nat.mul(4n, Nat.mul(X, g)), Nat.mul(1648n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : Iy.covers(Nat.mul(Nat.mul(75n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(412n, X)))
  A.covers_of_le(Nat.mul(Nat.mul(75n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(412n, X)), cancel(3n, Nat.mul(Nat.mul(75n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(412n, X)), (%Equal.sym(Nat, Nat.mul(Nat.mul(75n, a), t), Nat.mul(75n, Nat.mul(a, t)), A.mul_assoc(75n, a, t)) : T.Le(Nat.mul(4n, _), Nat.mul(4n, Nat.add(Nat.mul(X, g), Nat.mul(412n, X)))); @lin{{ 4*(75*z) <= 4*(y + 412*X) ||| 300*z <= 4*y + 1648*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}), A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(412n, X)), Nat.mul(Nat.mul(75n, a), t))))

def sold_at(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +w: +List<S.Haul>, +codes: +List<Nat>, +ra1: R.Rate, +ra2: R.Rate, +ra3: R.Rate, +ra4: R.Rate, +a: Nat, +p: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +e3: Nat, +d3: Nat, +e4: Nat, +d4: Nat, +h1: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d2), Nat.mul(e2, 1n+p)), +h3: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d3), Nat.mul(e3, 1n+p)), +h4: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d4), Nat.mul(e4, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n}), +s1: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)), +s2: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n)), +s3: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e3, sixty(d3)}, 0n)), +s4: M.Yes(S.settles(L.seen(w, 3n, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e4, sixty(d4)}, 0n))) ->
    Iy.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(10n, 1n+sixty(p)))):
  +q1 = {turn(100n, 1n+sixty(p), 1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))) : {Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) == Nat.mul(1n+sixty(d1), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) : Nat}}
  +q2 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), spin2(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : {Nat.mul(75n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) : Nat}; turn(75n, 1n+sixty(p), 1n+sixty(d2), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))) : {Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) == Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) : Nat}}
  +q3 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d3), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))), spin3(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : {Nat.mul(150n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))) : Nat}; turn(150n, 1n+sixty(p), 1n+sixty(d3), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4))))) : {Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) == Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))) : Nat}}
  +q4 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d4), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))), spin4(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : {Nat.mul(100n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))) : Nat}; turn(100n, 1n+sixty(p), 1n+sixty(d4), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3))))) : {Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) == Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))) : Nat}}
  +f = {(%A.mul_assoc(4n, 1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))) : T.Le(Nat.mul(Nat.mul(300n, a), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), _); A.mul_le_mul_r(Nat.mul(300n, a), Nat.mul(4n, 1n+sixty(p)), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), slack(a, p, le))) : T.Le(Nat.mul(Nat.mul(300n, a), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(4n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))))}
  end_sold(a, 1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), S.ticks(w), L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, ra1, ra2, ra3, ra4, 0n), Wh.state_of(St.fresh(), 0n, False{})), above(sixty(d1), sixty(d2), sixty(d3), sixty(d4)),
    all_sold(w, rs, rsO, ok, okO, iI, iO, jI, jO, sf, codes, Nat.mul(Nat.mul(300n, a), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4))))), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3))))), e1, sixty(d1), e2, sixty(d2), e3, sixty(d3), e4, sixty(d4), ra1, ra2, ra3, ra4, f, A.le_of_eq(Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d1), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), q1), A.le_of_eq(Nat.mul(1n+sixty(d1), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Equal.sym(Nat, Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d1), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), q1)), supply(300n, 3n, 100n, a, p, e1, d1, Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))), h1, {==}), A.le_of_eq(Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), q2), A.le_of_eq(Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Equal.sym(Nat, Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), q2)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), spin2(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : T.Le(Nat.mul(Nat.mul(300n, a), _), Nat.mul(e2, Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))))); supply(300n, 4n, 75n, a, p, e2, d2, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4))), h2, {==})), A.le_of_eq(Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))), q3), A.le_of_eq(Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Equal.sym(Nat, Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))), q3)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d3), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))), spin3(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : T.Le(Nat.mul(Nat.mul(300n, a), _), Nat.mul(e3, Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4))))))); supply(300n, 2n, 150n, a, p, e3, d3, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4))), h3, {==})), A.le_of_eq(Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))), q4), A.le_of_eq(Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Equal.sym(Nat, Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))), q4)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d4), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))), spin4(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : T.Le(Nat.mul(Nat.mul(300n, a), _), Nat.mul(e4, Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3))))))); supply(300n, 3n, 100n, a, p, e4, d4, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3))), h4, {==})), s1, s2, s3, s4))

def work_at(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +w: +List<S.Haul>, +codes: +List<Nat>, +ra1: R.Rate, +ra2: R.Rate, +ra3: R.Rate, +ra4: R.Rate, +a: Nat, +p: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +e3: Nat, +d3: Nat, +e4: Nat, +d4: Nat, +h1: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d2), Nat.mul(e2, 1n+p)), +h3: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d3), Nat.mul(e3, 1n+p)), +h4: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d4), Nat.mul(e4, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n}), +s1: M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)), +s2: M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n)), +s3: M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e3, sixty(d3)}, 0n)), +s4: M.Yes(S.settles(L.seen(w, 3n, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e4, sixty(d4)}, 0n))) ->
    Iy.covers(Nat.mul(Nat.mul(75n, a), S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(412n, 1n+sixty(p)))):
  +q1 = {turn(100n, 1n+sixty(p), 1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))) : {Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) == Nat.mul(1n+sixty(d1), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) : Nat}}
  +q2 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), spin2(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : {Nat.mul(75n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) : Nat}; turn(75n, 1n+sixty(p), 1n+sixty(d2), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))) : {Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) == Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) : Nat}}
  +q3 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d3), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))), spin3(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : {Nat.mul(150n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))) : Nat}; turn(150n, 1n+sixty(p), 1n+sixty(d3), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4))))) : {Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) == Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))) : Nat}}
  +q4 = {(%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d4), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))), spin4(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : {Nat.mul(100n, Nat.mul(1n+sixty(p), _)) == Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))) : Nat}; turn(100n, 1n+sixty(p), 1n+sixty(d4), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3))))) : {Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))) == Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))) : Nat}}
  +f = {(%A.mul_assoc(4n, 1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))) : T.Le(Nat.mul(Nat.mul(300n, a), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), _); A.mul_le_mul_r(Nat.mul(300n, a), Nat.mul(4n, 1n+sixty(p)), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), slack(a, p, le))) : T.Le(Nat.mul(Nat.mul(300n, a), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(4n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))))}
  end_work(a, 1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), S.ticks(w), L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, ra1, ra2, ra3, ra4, 7n), Wh.state_of(St.fresh(), 0n, False{})), above(sixty(d1), sixty(d2), sixty(d3), sixty(d4)),
    all_work(w, rs, rsO, ok, okO, iI, iO, jI, jO, sf, codes, Nat.mul(Nat.mul(300n, a), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4))))), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3))))), e1, sixty(d1), e2, sixty(d2), e3, sixty(d3), e4, sixty(d4), ra1, ra2, ra3, ra4, f, A.le_of_eq(Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d1), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), q1), A.le_of_eq(Nat.mul(1n+sixty(d1), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Equal.sym(Nat, Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d1), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), q1)), supply(300n, 3n, 100n, a, p, e1, d1, Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4))), h1, {==}), A.le_of_eq(Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), q2), A.le_of_eq(Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Equal.sym(Nat, Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d2), Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), q2)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), spin2(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : T.Le(Nat.mul(Nat.mul(300n, a), _), Nat.mul(e2, Nat.mul(75n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4))))))); supply(300n, 4n, 75n, a, p, e2, d2, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d3), 1n+sixty(d4))), h2, {==})), A.le_of_eq(Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))), q3), A.le_of_eq(Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Equal.sym(Nat, Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d3), Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))))), q3)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d3), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4)))), spin3(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : T.Le(Nat.mul(Nat.mul(300n, a), _), Nat.mul(e3, Nat.mul(150n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4))))))); supply(300n, 2n, 150n, a, p, e3, d3, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d4))), h3, {==})), A.le_of_eq(Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))), q4), A.le_of_eq(Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Equal.sym(Nat, Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))))), Nat.mul(1n+sixty(d4), Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))))), q4)), (%Equal.sym(Nat, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), Nat.mul(1n+sixty(d3), 1n+sixty(d4)))), Nat.mul(1n+sixty(d4), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3)))), spin4(1n+sixty(d1), 1n+sixty(d2), 1n+sixty(d3), 1n+sixty(d4))) : T.Le(Nat.mul(Nat.mul(300n, a), _), Nat.mul(e4, Nat.mul(100n, Nat.mul(1n+sixty(p), Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3))))))); supply(300n, 3n, 100n, a, p, e4, d4, Nat.mul(1n+sixty(d1), Nat.mul(1n+sixty(d2), 1n+sixty(d3))), h4, {==})), s1, s2, s3, s4))

def sales_by(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +w: +List<S.Haul>, +codes: +List<Nat>, +c1: Nat, +b1: Nat, +c2: Nat, +b2: Nat, +c3: Nat, +b3: Nat, +c4: Nat, +b4: Nat, +a: Nat, +p: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +e3: Nat, +d3: Nat, +e4: Nat, +d4: Nat, +h1: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d2), Nat.mul(e2, 1n+p)), +h3: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d3), Nat.mul(e3, 1n+p)), +h4: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d4), Nat.mul(e4, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)), M.Both(M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n)), M.Both(M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e3, sixty(d3)}, 0n)), M.Yes(S.settles(L.seen(w, 3n, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e4, sixty(d4)}, 0n)))))) ->
    Iy.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~G.report, w, Ru.plant(M.Nominal{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(10n, 1n+sixty(p)))):
  (s1, z1) = z
  (s2, z2) = z1
  (s3, s4) = z2
  sold_at(rs, rsO, ok, okO, iI, iO, jI, jO, sf, w, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), a, p, e1, d1, e2, d2, e3, d3, e4, d4, h1, h2, h3, h4, le, s1, s2, s3, s4)

def sales(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +l: B.Luck, +c1: Nat, +b1: Nat, +c2: Nat, +b2: Nat, +c3: Nat, +b3: Nat, +c4: Nat, +b4: Nat, +a: Nat, +p: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +e3: Nat, +d3: Nat, +e4: Nat, +d4: Nat, +h1: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d2), Nat.mul(e2, 1n+p)), +h3: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d3), Nat.mul(e3, 1n+p)), +h4: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d4), Nat.mul(e4, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n})) ->
    L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}, R.Rate{e3, sixty(d3)}, R.Rate{e4, sixty(d4)}], G.Live{Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(10n, 1n+sixty(p)), +w => fair => sales_by(rs, rsO, ok, okO, iI, iO, jI, jO, sf, w, St.codes_of(l), c1, b1, c2, b2, c3, b3, c4, b4, a, p, e1, d1, e2, d2, e3, d3, e4, d4, h1, h2, h3, h4, le,
    four_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n), S.settles(L.seen(w, 2n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e3, sixty(d3)}, 0n), S.settles(L.seen(w, 3n, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e4, sixty(d4)}, 0n),
      R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}, R.Rate{e3, sixty(d3)}, R.Rate{e4, sixty(d4)}, w, Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{}), {==}, {==}, {==}, {==}, fair)))

def toil_by(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +w: +List<S.Haul>, +codes: +List<Nat>, +c1: Nat, +b1: Nat, +c2: Nat, +b2: Nat, +c3: Nat, +b3: Nat, +c4: Nat, +b4: Nat, +a: Nat, +p: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +e3: Nat, +d3: Nat, +e4: Nat, +d4: Nat, +h1: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d2), Nat.mul(e2, 1n+p)), +h3: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d3), Nat.mul(e3, 1n+p)), +h4: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d4), Nat.mul(e4, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n}), z: M.Both(M.Yes(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n)), M.Both(M.Yes(S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n)), M.Both(M.Yes(S.settles(L.seen(w, 2n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e3, sixty(d3)}, 0n)), M.Yes(S.settles(L.seen(w, 3n, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e4, sixty(d4)}, 0n)))))) ->
    Iy.covers(Nat.mul(Nat.mul(75n, a), S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, L.gained(~(q => L.work(q)), w, Ru.plant(M.Float{}, True{}, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})))), Nat.mul(412n, 1n+sixty(p)))):
  (s1, z1) = z
  (s2, z2) = z1
  (s3, s4) = z2
  work_at(rs, rsO, ok, okO, iI, iO, jI, jO, sf, w, codes, R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), a, p, e1, d1, e2, d2, e3, d3, e4, d4, h1, h2, h3, h4, le, s1, s2, s3, s4)

def toil(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +l: B.Luck, +c1: Nat, +b1: Nat, +c2: Nat, +b2: Nat, +c3: Nat, +b3: Nat, +c4: Nat, +b4: Nat, +a: Nat, +p: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat, +e3: Nat, +d3: Nat, +e4: Nat, +d4: Nat, +h1: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d2), Nat.mul(e2, 1n+p)), +h3: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d3), Nat.mul(e3, 1n+p)), +h4: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d4), Nat.mul(e4, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n})) ->
    L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(75n, a), sixty(p)}, 1n, [R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}, R.Rate{e3, sixty(d3)}, R.Rate{e4, sixty(d4)}], G.Live{Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})}):
  (Nat.mul(412n, 1n+sixty(p)), +w => fair => toil_by(rs, rsO, ok, okO, iI, iO, jI, jO, sf, w, St.codes_of(l), c1, b1, c2, b2, c3, b3, c4, b4, a, p, e1, d1, e2, d2, e3, d3, e4, d4, h1, h2, h3, h4, le,
    four_settle(S.settles(L.seen(w, 0n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e1, sixty(d1)}, 0n), S.settles(L.seen(w, 1n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e2, sixty(d2)}, 0n), S.settles(L.seen(w, 2n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e3, sixty(d3)}, 0n), S.settles(L.seen(w, 3n, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{})), R.Rate{e4, sixty(d4)}, 0n),
      R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}, R.Rate{e3, sixty(d3)}, R.Rate{e4, sixty(d4)}, w, Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 7n), Wh.state_of(St.fresh(), 0n, False{}), {==}, {==}, {==}, {==}, fair)))

# The 5x3: 15 tiles, cost 243. The rates are what one smelter needs a second.
def chosen() -> U.Print:
  U.Print{15n, 243n, St.p5x3(R.Rate{12n, 4n}, R.Rate{16n, 4n}, R.Rate{8n, 4n}, R.Rate{12n, 4n})}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.surge_alloy(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.surge_alloy(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.surge_alloy(), chosen(), rs, M.Nominal{}, l), U.begin(Rs.surge_alloy(), chosen(), rs, M.Float{}, l))

def held4(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), r: R.Rate, m1: R.Rate, m2: R.Rate, m3: R.Rate, m4: R.Rate, y1: R.Rate, y2: R.Rate, y3: R.Rate, y4: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 4n}), +h: Fits([m1, m2, m3, m4], r), +g: Fits([y1, y2, y3, y4], r)) -> Held([m1, m2, m3, m4], [y1, y2, y3, y4], r, l):
  match r m1 m2 m3 m4 y1 y2 y3 y4:
    case R.Rate{+a, +p} R.Rate{+c1, +b1} R.Rate{+c2, +b2} R.Rate{+c3, +b3} R.Rate{+c4, +b4} R.Rate{+e1, +d1} R.Rate{+e2, +d2} R.Rate{+e3, +d3} R.Rate{+e4, +d4}:
      (+f1, +g1) = g
      (+h1, +k1) = f1
      (+f2, +g2) = g1
      (+h2, +k2) = f2
      (+f3, +g3) = g2
      (+h3, +k3) = f3
      (+f4, +g4) = g3
      (+h4, +k4) = f4
      ((%Equal.sym(G.Live, G.init(G.Job{Rs.surge_alloy(), St.p5x3(R.Rate{c1, b1}, R.Rate{c2, b2}, R.Rate{c3, b3}, R.Rate{c4, b4}), M.Nominal{}, l}), G.Live{Ru.plant(M.Nominal{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})}, St.begin_eq(M.Nominal{}, l, c1, b1, c2, b2, c3, b3, c4, b4)) : L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}, R.Rate{e3, sixty(d3)}, R.Rate{e4, sixty(d4)}], _)
        sales(rs, rsO, ok, okO, iI, iO, jI, jO, sf, l, c1, b1, c2, b2, c3, b3, c4, b4, a, p, e1, d1, e2, d2, e3, d3, e4, d4, h1, h2, h3, h4, le)),
       ((%Equal.sym(G.Live, G.init(G.Job{Rs.surge_alloy(), St.p5x3(R.Rate{c1, b1}, R.Rate{c2, b2}, R.Rate{c3, b3}, R.Rate{c4, b4}), M.Float{}, l}), G.Live{Ru.plant(M.Float{}, True{}, St.codes_of(l), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2}), R.per_tick(R.Rate{c3, b3}), R.per_tick(R.Rate{c4, b4}), 0n), Wh.state_of(St.fresh(), 0n, False{})}, St.begin_eq(M.Float{}, l, c1, b1, c2, b2, c3, b3, c4, b4)) : L.sure_from(~(q => L.work(q)), R.Rate{Nat.mul(75n, a), sixty(p)}, 1n, [R.Rate{e1, sixty(d1)}, R.Rate{e2, sixty(d2)}, R.Rate{e3, sixty(d3)}, R.Rate{e4, sixty(d4)}], G.aim(7n, _))
        toil(rs, rsO, ok, okO, iI, iO, jI, jO, sf, l, c1, b1, c2, b2, c3, b3, c4, b4, a, p, e1, d1, e2, d2, e3, d3, e4, d4, h1, h2, h3, h4, le)), Unit{}))

def no_way(-X: Type, e: {True{} == False{} : Bool}) -> X:
  Empty.absurd(X, A.true_false(e))

def held.gs(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), +m1: R.Rate, +m2: R.Rate, +m3: R.Rate, +m4: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 4n}), +h: Fits([m1, m2, m3, m4], r), +g: Fits(gs, r)) -> Held([m1, m2, m3, m4], gs, r, l):
  match gs:
    case Nil{}:
      no_way(Held([m1, m2, m3, m4], Nil{}, r, l), g)
    case Con{y1, Nil{}}:
      (+g1, +g2) = g
      no_way(Held([m1, m2, m3, m4], [y1], r, l), g2)
    case Con{y1, Con{y2, Nil{}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      no_way(Held([m1, m2, m3, m4], [y1, y2], r, l), g4)
    case Con{y1, Con{y2, Con{y3, Nil{}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      (+g5, +g6) = g4
      no_way(Held([m1, m2, m3, m4], [y1, y2, y3], r, l), g6)
    case Con{y1, Con{y2, Con{y3, Con{y4, Con{z, more}}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      (+g5, +g6) = g4
      (+g7, +g8) = g6
      no_way(Held([m1, m2, m3, m4], Con{y1, Con{y2, Con{y3, Con{y4, Con{z, more}}}}}, r, l), g8)
    case Con{y1, Con{y2, Con{y3, Con{y4, Nil{}}}}}:
      held4(rs, rsO, ok, okO, iI, iO, jI, jO, sf, r, m1, m2, m3, m4, y1, y2, y3, y4, l, le, h, g)

def held(+rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), 35n, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), 29n, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +sf: M.Yes(Sf.pages_soft(rs, rs, 12n)), rs_: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 4n}), +h: Fits(rs_, r), +g: Fits(gs, r)) -> Held(rs_, gs, r, l):
  match rs_:
    case Nil{}:
      no_way(Held(Nil{}, gs, r, l), h)
    case Con{m1, Nil{}}:
      (+h1, +h2) = h
      no_way(Held([m1], gs, r, l), h2)
    case Con{m1, Con{m2, Nil{}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      no_way(Held([m1, m2], gs, r, l), h4)
    case Con{m1, Con{m2, Con{m3, Nil{}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      (+h5, +h6) = h4
      no_way(Held([m1, m2, m3], gs, r, l), h6)
    case Con{m1, Con{m2, Con{m3, Con{m4, Con{z, more}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      (+h5, +h6) = h4
      (+h7, +h8) = h6
      no_way(Held(Con{m1, Con{m2, Con{m3, Con{m4, Con{z, more}}}}}, gs, r, l), h8)
    case Con{m1, Con{m2, Con{m3, Con{m4, Nil{}}}}}:
      held.gs(rs, rsO, ok, okO, iI, iO, jI, jO, sf, m1, m2, m3, m4, gs, r, l, le, h, g)
