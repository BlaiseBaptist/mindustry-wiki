import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./GenWetRecipes.bend as Ws
import ../Inventory.bend as I
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./MultiRuns.bend as Ru
import ./MultiStart.bend as St
import ./MultiTick.bend as Tk
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# From the sum over ticks to the official claim (GenUp.AnyUp) for the 3x4 with one
# multi-press; the three tables come in as arguments. cancel to sixty_is, quiet_belt, out_of and
# sum_out are PyraClose's (session bend2-pyratite). Written by explore/multi/fill.py.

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

# U is taken out of what the runs say, and 80 as well for the sales.
def out_of(+c: Nat, +X: Nat, +U: Nat, +g: Nat) -> {Nat.mul(Nat.mul(c, Nat.mul(X, U)), g) == Nat.mul(U, Nat.mul(c, Nat.mul(X, g))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(c, Nat.mul(X, U)), g), Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))),
    Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(c, Nat.mul(X, U)), Nat.mul(U, Nat.mul(c, X)), Equal.trans(Nat, Nat.mul(c, Nat.mul(X, U)), Nat.mul(Nat.mul(c, X), U), Nat.mul(U, Nat.mul(c, X)), Equal.sym(Nat, Nat.mul(Nat.mul(c, X), U), Nat.mul(c, Nat.mul(X, U)), A.mul_assoc(c, X, U)), A.mul_comm(Nat.mul(c, X), U))),
    Equal.trans(Nat, Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(Nat.mul(c, X), g)), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))), A.mul_assoc(U, Nat.mul(c, X), g), Equal.cong(Nat, Nat, z => Nat.mul(U, z), Nat.mul(Nat.mul(c, X), g), Nat.mul(c, Nat.mul(X, g)), A.mul_assoc(c, X, g))))

def sum_out(+U: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(U, x), Nat.mul(U, y)))) -> T.Le(l, Nat.mul(U, Nat.add(x, y))):
  %Equal.sym(Nat, Nat.mul(U, Nat.add(x, y)), Nat.add(Nat.mul(U, x), Nat.mul(U, y)), A.mul_add(U, x, y)) : T.Le(l, _)
  h


# (k a) (m y) = k (m (a y))
def pull(+k: Nat, +a: Nat, +m: Nat, +y: Nat) -> {Nat.mul(Nat.mul(k, a), Nat.mul(m, y)) == Nat.mul(k, Nat.mul(m, Nat.mul(a, y))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(k, a), Nat.mul(m, y)), Nat.mul(k, Nat.mul(a, Nat.mul(m, y))), Nat.mul(k, Nat.mul(m, Nat.mul(a, y))), A.mul_assoc(k, a, Nat.mul(m, y)), Equal.cong(Nat, Nat, z => Nat.mul(k, z), Nat.mul(a, Nat.mul(m, y)), Nat.mul(m, Nat.mul(a, y)), R.mul_left(a, m, y)))

# e (k (m x)) = k (m (e x))
def push(+e: Nat, +k: Nat, +m: Nat, +x: Nat) -> {Nat.mul(e, Nat.mul(k, Nat.mul(m, x))) == Nat.mul(k, Nat.mul(m, Nat.mul(e, x))) : Nat}:
  Equal.trans(Nat, Nat.mul(e, Nat.mul(k, Nat.mul(m, x))), Nat.mul(k, Nat.mul(e, Nat.mul(m, x))), Nat.mul(k, Nat.mul(m, Nat.mul(e, x))), R.mul_left(e, k, Nat.mul(m, x)), Equal.cong(Nat, Nat, z => Nat.mul(k, z), Nat.mul(e, Nat.mul(m, x)), Nat.mul(m, Nat.mul(e, x)), R.mul_left(e, m, x)))

# Three coal go into two graphite: what is guaranteed is enough.
def enough(+a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p)))) -> T.Le(Nat.mul(Nat.mul(15n, a), 1n+sixty(d)), Nat.mul(e, Nat.mul(10n, 1n+sixty(p)))):
  %Equal.sym(Nat, 1n+sixty(d), Nat.mul(60n, 1n+d), sixty_is(d)) : T.Le(Nat.mul(Nat.mul(15n, a), _), Nat.mul(e, Nat.mul(10n, 1n+sixty(p))))
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(Nat.mul(15n, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(10n, _)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(15n, a), Nat.mul(60n, 1n+d)), Nat.mul(15n, Nat.mul(60n, Nat.mul(a, 1n+d))), pull(15n, a, 60n, 1n+d)) : T.Le(_, Nat.mul(e, Nat.mul(10n, Nat.mul(60n, 1n+p))))
  %Equal.sym(Nat, Nat.mul(e, Nat.mul(10n, Nat.mul(60n, 1n+p))), Nat.mul(10n, Nat.mul(60n, Nat.mul(e, 1n+p))), push(e, 10n, 60n, 1n+p)) : T.Le(Nat.mul(15n, Nat.mul(60n, Nat.mul(a, 1n+d))), _)
  +l = {(%A.mul_assoc(3n, a, 1n+d) : T.Le(_, Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p))); h) : T.Le(Nat.mul(3n, Nat.mul(a, 1n+d)), Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p)))}
  +m = {A.mul_le_mul_l(e, 2n+Nat.add(Nat.add(p, 0n), p), Nat.add(1n+p, 1n+p), @lin{{ 2 + ((p + 0) + p) <= (1+p) + (1+p) }}) : T.Le(Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p)), Nat.mul(e, Nat.add(1n+p, 1n+p)))}
  +n = {A.le_of_eq(Nat.mul(e, Nat.add(1n+p, 1n+p)), Nat.add(Nat.mul(e, 1n+p), Nat.mul(e, 1n+p)), A.mul_add(e, 1n+p, 1n+p)) : T.Le(Nat.mul(e, Nat.add(1n+p, 1n+p)), Nat.add(Nat.mul(e, 1n+p), Nat.mul(e, 1n+p)))}
  @lin{{ 15*(60*y) <= 10*(60*x) ||| 3*y <= w :: l ||| w <= v :: m ||| v <= x + x :: n ||| y := Nat.mul(a, 1n+d) ||| x := Nat.mul(e, 1n+p) ||| w := Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p)) ||| v := Nat.mul(e, Nat.add(1n+p, 1n+p)) }}

# At most 4 a second keeps the press busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) -> T.Le(Nat.mul(15n, a), 1n+sixty(p)):
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(15n, a), _)
  +l = {(%A.mul_comm(a, 1n) : T.Le(_, Nat.mul(4n, 1n+p)); le) : T.Le(Nat.mul(1n, a), Nat.mul(4n, 1n+p))}
  @lin{{ 15*a <= 60*(1+p) ||| 1*a <= 4*(1+p) :: l }}

# ---- The start ----

def quiet_belt(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +R: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +j: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}) ->
    In.In(rs, N, q, C, Cr.credit(0n, 0n, q, ew), R, 0n, 0n, 0n, Li.P0{}, M.one(), 0n):
  (0n, ((Ta.Ix{0n, 0n}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, j))), ((A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Cr.credit(0n, 0n, q, ew))), (A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Nat.add(Nat.mul(5n, q), 0n))), A.zero_le(Nat.mul(5n, q)))), ({==}, {==}))))


def quiet(+tm: M.Timing, +codes: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +N: Nat, +D: Nat, +V: Nat, +ew: Nat, +gn: Nat, +gp: Nat) -> Tk.Quiet(St.fresh(), tm, True{}, codes, 0n, rs, ro, N, D, Nat.mul(10n, D), V, Nat.mul(130n, D), ew, gn, gp, 0n):
  (quiet_belt(rs, N, Nat.mul(10n, D), 0n, ew, Nat.mul(30n, D), iI, jI), ((0n, ((Ta.Ix{0n, 0n}, (iO, A.le_of_eq(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, jO))), ({==}, ({==}, {==})))), (Ck.wound_start(tm), ({==}, (({==}, ({==}, ({==}, ({==}, {==})))), (A.zero_le(Nat.mul(130n, D)), A.zero_le(Nat.mul(5n, Nat.mul(10n, D)))))))))

# ---- For all arrivals ----

@def PL = Ru.plant(tm, True{}, codes, 0n, r0)
@def S0 = Tk.state_of(St.fresh(), 0n, False{})
@def GA = L.gained(~G.report, w, @PL, @S0)
def all_sold(+w: +List<S.Haul>, +tm: M.Timing, +codes: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +N: Nat, +D: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +r0: R.Rate, +fq: T.Le(Nat.mul(10n, D), Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), Nat.mul(10n, D)), +fn: T.Le(N, Nat.mul(gn, ew)), +hN: T.Le(N, D),
  +y: M.Yes(S.settles(L.seen(w, 0n, @PL, @S0), R.Rate{gn, gp}, 0n))) -> T.Le(Nat.add(Nat.mul(N, S.ticks(w)), Nat.mul(0n, Nat.mul(15n, D))), Nat.add(Nat.mul(Nat.mul(15n, D), @GA), Nat.add(Nat.mul(30n, D), Nat.add(Nat.mul(130n, D), Nat.mul(3n, Nat.mul(15n, D)))))):
  Ru.sells(w, tm, True{}, codes, 0n, rs, ro, N, D, Nat.mul(10n, D), Nat.mul(15n, D), Nat.mul(130n, D), ew, gn, gp, okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, hN, {==}, {==}, {==}, r0, 0n, St.fresh(), 0n, False{}, @lin{{ 0 + N <= 130*D ||| N <= D :: hN }}, y, quiet(tm, codes, rs, ro, okI, okN, iI, jI, okO, iO, jO, N, D, Nat.mul(15n, D), ew, gn, gp))

# Fair can be used once only, so the count is read off it by cases.
def one_settles(a: Bool, +r0: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State, +e0: {S.settles(L.seen(w, 0n, m, s), r0, 0n) == a : Bool}, fair: L.Fair([r0], w, m, s)) -> M.Yes(a):
  match a:
    case False{}:
      Empty.absurd(M.Yes(False{}), S.broke_never(r0, L.seen(w, 0n, m, s), e0, fair(0n)))
    case True{}:
      {==}

# ---- The claim ----

# U = 1 + sixty(d) and 15 are taken out of what the sum says.
def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.add(Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Nat.mul(0n, Nat.mul(15n, Nat.mul(X, U)))), Nat.add(Nat.mul(Nat.mul(15n, Nat.mul(X, U)), g), Nat.add(Nat.mul(30n, Nat.mul(X, U)), Nat.add(Nat.mul(130n, Nat.mul(X, U)), Nat.mul(3n, Nat.mul(15n, Nat.mul(X, U)))))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(14n, X))):
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Nat.mul(Nat.mul(15n, Nat.mul(a, U)), t), Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(15n, a), U), Nat.mul(15n, Nat.mul(a, U)), A.mul_assoc(15n, a, U)), out_of(15n, a, U, t)) : {Nat.mul(Nat.mul(Nat.mul(15n, a), U), t) == Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))) : Nat}}
  +k1 = {A.le_of_eq(Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(15n, a), U), t), Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), l1)) : T.Le(Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))), Nat.mul(Nat.mul(Nat.mul(15n, a), U), t))}
  +k2 = {A.le_of_eq(Nat.mul(Nat.mul(15n, Nat.mul(X, U)), g), Nat.mul(U, Nat.mul(15n, Nat.mul(X, g))), out_of(15n, X, U, g)) : T.Le(Nat.mul(Nat.mul(15n, Nat.mul(X, U)), g), Nat.mul(U, Nat.mul(15n, Nat.mul(X, g))))}
  +k3 = {A.le_of_eq(Nat.mul(210n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(210n, X)), Equal.trans(Nat, Nat.mul(210n, Nat.mul(X, U)), Nat.mul(210n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(210n, X)), Equal.cong(Nat, Nat, z => Nat.mul(210n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(210n, U, X))) : T.Le(Nat.mul(210n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(210n, X)))}
  +h3 = {cancel_by(U, Nat.mul(15n, Nat.mul(a, t)), Nat.add(Nat.mul(15n, Nat.mul(X, g)), Nat.mul(210n, X)), pos, sum_out(U, Nat.mul(15n, Nat.mul(X, g)), Nat.mul(210n, X), Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))),
    @lin{{ l <= m + k ||| n + 0 <= v + (30*xu + (130*xu + 3*(15*xu))) :: h ||| l <= n :: k1 ||| v <= m :: k2 ||| 210*xu <= k :: k3 ||| l := Nat.mul(U, Nat.mul(15n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(15n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(210n, X)) ||| xu := Nat.mul(X, U) ||| n := Nat.mul(Nat.mul(Nat.mul(15n, a), U), t) ||| v := Nat.mul(Nat.mul(15n, Nat.mul(X, U)), g) }})) : T.Le(Nat.mul(15n, Nat.mul(a, t)), Nat.add(Nat.mul(15n, Nat.mul(X, g)), Nat.mul(210n, X)))}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(14n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(14n, X)), cancel(14n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(14n, X)), @lin{{ 15*z <= 15*(y + 14*X) ||| 15*z <= 15*y + 210*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(14n, X)), Nat.mul(a, t))))

def sold_at(+w: +List<S.Haul>, +tm: M.Timing, +codes: +List<Nat>, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +r0: R.Rate, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p))), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n}), +y: M.Yes(S.settles(L.seen(w, 0n, @PL, @S0), R.Rate{e, sixty(d)}, 0n))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(1n+sixty(p), Nat.mul(1n, @GA)), Nat.mul(14n, 1n+sixty(p)))):
  +q = {Equal.trans(Nat, Nat.mul(10n, Nat.mul(1n+sixty(p), 1n+sixty(d))), Nat.mul(10n, Nat.mul(1n+sixty(d), 1n+sixty(p))), Nat.mul(1n+sixty(d), Nat.mul(10n, 1n+sixty(p))), Equal.cong(Nat, Nat, z => Nat.mul(10n, z), Nat.mul(1n+sixty(p), 1n+sixty(d)), Nat.mul(1n+sixty(d), 1n+sixty(p)), A.mul_comm(1n+sixty(p), 1n+sixty(d))), R.mul_left(10n, 1n+sixty(d), 1n+sixty(p))) :
    {Nat.mul(10n, Nat.mul(1n+sixty(p), 1n+sixty(d))) == Nat.mul(1n+sixty(d), Nat.mul(10n, 1n+sixty(p))) : Nat}}
  end_sold(a, 1n+sixty(p), 1n+sixty(d), S.ticks(w), @GA, A.zero_le(sixty(d)),
    all_sold(w, tm, codes, rs, ro, okI, okN, iI, jI, okO, iO, jO, Nat.mul(Nat.mul(15n, a), 1n+sixty(d)), Nat.mul(1n+sixty(p), 1n+sixty(d)), Nat.mul(10n, 1n+sixty(p)), e, sixty(d), r0,
      A.le_of_eq(Nat.mul(10n, Nat.mul(1n+sixty(p), 1n+sixty(d))), Nat.mul(1n+sixty(d), Nat.mul(10n, 1n+sixty(p))), q),
      A.le_of_eq(Nat.mul(1n+sixty(d), Nat.mul(10n, 1n+sixty(p))), Nat.mul(10n, Nat.mul(1n+sixty(p), 1n+sixty(d))), Equal.sym(Nat, Nat.mul(10n, Nat.mul(1n+sixty(p), 1n+sixty(d))), Nat.mul(1n+sixty(d), Nat.mul(10n, 1n+sixty(p))), q)),
      enough(a, p, e, d, h), A.mul_le_mul_r(Nat.mul(15n, a), 1n+sixty(p), 1n+sixty(d), slack(a, p, le)), y))

@def PR = Ru.plant(tm, True{}, St.codes_of(l), 0n, R.per_tick(R.Rate{c0, b0}))
def sales(+tm: M.Timing, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +l: B.Luck, +c0: Nat, +b0: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p))), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) ->
    L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e, sixty(d)}], G.Live{@PR, @S0}):
  (Nat.mul(14n, 1n+sixty(p)), +w => fair => sold_at(w, tm, St.codes_of(l), rs, ro, okI, okN, iI, jI, okO, iO, jO, R.per_tick(R.Rate{c0, b0}), a, p, e, d, h, le,
    one_settles(S.settles(L.seen(w, 0n, @PR, @S0), R.Rate{e, sixty(d)}, 0n), R.Rate{e, sixty(d)}, w, @PR, @S0, {==}, fair)))

# The 3x4 without its conduit: 12 tiles, cost 287.
def chosen() -> U.Print:
  U.Print{12n, 287n, St.p3x4(R.Rate{6n, 0n})}

def Fits(+cs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), cs, Ws.graphite_with_water(), r, G.tiles_of(U.base_of(chosen())))

def Held(+cs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Ws.graphite_with_water(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Ws.graphite_with_water(), chosen(), cs, M.Nominal{}, l), U.begin(Ws.graphite_with_water(), chosen(), cs, M.Float{}, l))

def begins(+tm: M.Timing, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +l: B.Luck, +c0: Nat, +b0: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(3n, a), 1n+d), Nat.mul(e, 2n+Nat.add(Nat.add(p, 0n), p))), +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) ->
    L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e, sixty(d)}], G.init(G.Job{Ws.graphite_with_water(), St.p3x4(R.Rate{c0, b0}), tm, l})):
  %Equal.sym(G.Live, G.init(G.Job{Ws.graphite_with_water(), St.p3x4(R.Rate{c0, b0}), tm, l}), G.Live{@PR, @S0}, St.begin_eq(tm, l, c0, b0)) : L.sure_from(~G.report, R.Rate{a, sixty(p)}, 1n, [R.Rate{e, sixty(d)}], _)
  sales(tm, rs, ro, okI, okN, iI, jI, okO, iO, jO, l, c0, b0, a, p, e, d, h, le)

def held1(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, r: R.Rate, x0: R.Rate, y0: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 0n}), g: Fits([y0], r)) -> Held([x0], [y0], r, l):
  match r x0 y0:
    case R.Rate{+a, +p} R.Rate{+c0, +b0} R.Rate{+e, +d}:
      (g1, g2) = g
      (+h, k) = g1
      (begins(M.Nominal{}, rs, ro, okI, okN, iI, jI, okO, iO, jO, l, c0, b0, a, p, e, d, h, le), begins(M.Float{}, rs, ro, okI, okN, iI, jI, okO, iO, jO, l, c0, b0, a, p, e, d, h, le))

def no_way(-X: Type, e: {True{} == False{} : Bool}) -> X:
  Empty.absurd(X, A.true_false(e))

def held.gs(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +x0: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 0n}), g: Fits(gs, r)) -> Held([x0], gs, r, l):
  match gs:
    case Nil{}:
      no_way(Held([x0], Nil{}, r, l), g)
    case Con{+y0, Con{+z, +more}}:
      (g1, g2) = g
      no_way(Held([x0], Con{y0, Con{z, more}}, r, l), g2)
    case Con{+y0, Nil{}}:
      held1(rs, ro, okI, okN, iI, jI, okO, iO, jO, r, x0, y0, l, le, g)

def held(+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, cs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{4n, 0n}), h: Fits(cs, r), g: Fits(gs, r)) -> Held(cs, gs, r, l):
  match cs:
    case Nil{}:
      no_way(Held(Nil{}, gs, r, l), h)
    case Con{+x0, Con{+z, +more}}:
      (h1, h2) = h
      no_way(Held(Con{x0, Con{z, more}}, gs, r, l), h2)
    case Con{+x0, Nil{}}:
      held.gs(rs, ro, okI, okN, iI, jI, okO, iO, jO, x0, gs, r, l, le, g)
