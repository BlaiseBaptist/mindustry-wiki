import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./FourBoard.bend as F
import ./FourBooks.bend as Bo
import ./FourDawn.bend as Da
import ./FourDusk.bend as Du
import ./FourFacts.bend as Ff
import ./FourFeed.bend as Fe
import ./FourNight.bend as Fn
import ./FourPour.bend as Po
import ./FourRun.bend as Ru
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Ports.bend as P
import ./Rate.bend as R
import ./Stock.bend as St
import ./ThreeDebt.bend as De
import ./Timing.bend as T

# One tick of the 24-tile print with any arrivals, and its books: the law day.
# After model/ThreeTick.bend of claude/bend2-three 5a1cb2b.

def labour(+t: M.Timing, +z: B.Live) -> Nat:
  T.between(t, L.dial(z), L.dial(B.step(z)))

# Behind.Line and Behind.Reason, in a form that can be used more than once.
def Lined(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat) -> Data:
  St.OneOf(T.Le(Nat.add(a, owed), Nat.add(b, done)), T.Le(full, b))

def Cause(+owed: Nat, +done: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat) -> Data:
  St.OneOf(T.Le(owed, done), St.OneOf(T.Le(1n+coal, cf), T.Le(1n+sand, sf)))

def lined(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, x: Be.Line(a, b, owed, done, full)) -> Lined(a, b, owed, done, full):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      Inr{y}

def lined_is(+a: Nat, +b: Nat, +owed: Nat, +done: Nat, +full: Nat, x: Lined(a, b, owed, done, full)) -> Be.Line(a, b, owed, done, full):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      Inr{y}

def cause(+owed: Nat, +done: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, x: Be.Reason(owed, done, coal, cf, sand, sf)) -> Cause(owed, done, coal, cf, sand, sf):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{y}}
    case Inr{Inr{y}}:
      Inr{Inr{y}}

def cause_is(+owed: Nat, +done: Nat, +coal: Nat, +cf: Nat, +sand: Nat, +sf: Nat, x: Cause(owed, done, coal, cf, sand, sf)) -> Be.Reason(owed, done, coal, cf, sand, sf):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{y}}
    case Inr{Inr{y}}:
      Inr{Inr{y}}

def Nom(t: M.Timing, +a: Nat, +b: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(a, b)

def many_one(+m: Nat, +k: Nat, +h: T.Le(1n, m)) -> T.Le(1n, Nat.mul(m, 1n+k)):
  %Equal.sym(Nat, Nat.mul(m, 1n+k), Nat.add(m, Nat.mul(m, k)), A.mul_succ(m, k)) : T.Le(1n, _)
  A.le_trans(1n, m, Nat.add(m, Nat.mul(m, k)), h, A.le_add_r(m, Nat.mul(m, k)))

def nom_paid(t: M.Timing, +w: Nat, +wk: Nat, +h: Nat, +top: Nat, +is0: {t == t : M.Timing}, +le: T.Le(Nat.add(wk, h), top), less: {M.Nominal{} == t : M.Timing} -> T.Le(w, wk)) -> Nom(t, Nat.add(w, h), top):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_trans(Nat.add(w, h), Nat.add(wk, h), top, A.add_le_add_r(w, wk, h, less({==})), le)

def min_low(a: Nat, b: Nat) -> T.Le(Nat.min(a, b), b):
  match a b:
    case 0n +b:
      A.zero_le(b)
    case 1n+x 0n:
      {==}
    case 1n++x 1n++y:
      min_low(x, y)

# nx: the machine's state after the tick, y: the print then, l2 and m2: the items that
# wait then. work, si: the smelters' work in the tick and the silicon that leaves.
def Went(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +nx: B.State, +work: Nat, +si: Nat) -> Data:
  Sigma<&2, &2, Da.Past, +y => Sigma<&2, &2, Nat, +l2 => Sigma<&2, &2, Nat, +m2 =>
    M.Both({nx == Po.state(y, l2, m2) : B.State}, M.Both(M.Both(T.Le(l2, 5n), T.Le(m2, 5n)), M.Both(Da.Dawn(f, y),
    M.Both(Arr.Covered(Da.p_gc(y), Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(l2, 1n+p), S.owed(Nat.is_le(5n, l2), R.Rate{n, p}, c, dc))),
    M.Both(Arr.Covered(Da.p_gs(y), Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(m2, 1n+q), S.owed(Nat.is_le(5n, m2), R.Rate{b, q}, d, ds))),
    M.Both(Lined(Bo.coal_on(f, x), Bo.coal_on(f, y), Da.f_owed(f), Nat.mul(Da.f_m(f), work), Bo.coal_top(f)),
    M.Both(Lined(Bo.sand_on(f, x), Bo.sand_on(f, y), Da.f_owed(f), Nat.mul(Da.f_m(f), work), Bo.sand_top(f)),
    M.Both(Cause(Da.f_owed(f), Nat.mul(Da.f_m(f), work), Bo.coal_on(f, y), Bo.coal_top(f), Bo.sand_on(f, y), Bo.sand_top(f)),
      Nom(Da.f_t(f), Nat.add(work, Da.p_h0(x)), Nat.add(Nat.mul(40n, si), Da.p_h0(y)))))))))))>>>

# ---- Before the updates ----

def levels_after(+k: B.Plant, +x: Da.Past, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work) -> {S.levels_of(B.live_state(B.after(k, Po.shut_down(x, r8, k8, r9, k9, w)))) == [Nat.min(r8, 5n), Nat.min(r9, 5n)] : +List<Nat>}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def shut_levels(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +e: {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))) : B.After}) -> {S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))) == [Nat.min(r8, 5n), Nat.min(r9, 5n)] : +List<Nat>}:
  Equal.trans(+List<Nat>, S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), S.levels_of(B.live_state(B.after(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x))))))), [Nat.min(r8, 5n), Nat.min(r9, 5n)],
    Equal.cong(B.After, +List<Nat>, a => S.levels_of(B.live_state(B.after(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), a))), B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Po.shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))), e),
    levels_after(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))))

def coal_credit(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Da.coal_worth(f), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Da.sand_worth(f), b)),
  +v1: Arr.Covered(Da.p_gc(x), Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.p_gs(x), Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 0n)), R.Rate{n, p}, c, dc), p), +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 1n)), R.Rate{b, q}, d, ds), q), +e: {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))) : B.After}, +sum: {Nat.add(r8, k8) == Nat.add(M.ones(c), l) : Nat}, sh: T.Le(1n+r8, 1n) | T.Le(10n, Nat.add(k8, F.k_n(F.z_x(Da.p_z(x)))))) -> De.Credited(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc)), T.Le(10n, Nat.add(k8, F.k_n(F.z_x(Da.p_z(x)))))):
  De.credit_on(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, n, p, l, dc, c, r8, T.Le(10n, Nat.add(k8, F.k_n(F.z_x(Da.p_z(x))))), many_one(Da.f_m(f), 39n, Da.firm_some(f, fm)), v1, u1, w1,
    (%shut_levels(f, x, l, m, c, d, r8, k8, g1, g2, r9, k9, g3, g4, e) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(_, 0n)), R.Rate{n, p}, c, dc), p)
      lo1), sum, sh)

def sand_credit(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Da.coal_worth(f), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Da.sand_worth(f), b)),
  +v1: Arr.Covered(Da.p_gc(x), Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.p_gs(x), Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 0n)), R.Rate{n, p}, c, dc), p), +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 1n)), R.Rate{b, q}, d, ds), q), +e: {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))) : B.After}, +sum: {Nat.add(r9, k9) == Nat.add(M.ones(d), m) : Nat}, sh: T.Le(1n+r9, 1n) | T.Le(10n, Nat.add(k9, F.k_n(F.z_y(Da.p_z(x)))))) -> De.Credited(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds)), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(Da.p_z(x)))))):
  De.credit_on(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, b, q, m, ds, d, r9, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(Da.p_z(x))))), many_one(Da.f_m(f), 19n, Da.firm_some(f, fm)), v2, u2, w2,
    (%shut_levels(f, x, l, m, c, d, r8, k8, g1, g2, r9, k9, g3, g4, e) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(_, 1n)), R.Rate{b, q}, d, ds), q)
      lo2), sum, sh)

# ---- After the updates ----

def books(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +hc: Nat, +hs: Nat, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, k8, k9), z, Nil{}), +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +cvc: Arr.Covered(hc, Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc))), +cvs: Arr.Covered(hs, Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds))), +tc: T.Le(hc, Nat.mul(5n, Da.coal_worth(f))), +ts: T.Le(hs, Nat.mul(5n, Da.sand_worth(f))), +gc: Bo.Gone(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, hc, F.k_n(F.z_x(Da.p_z(x)))), +gs: Bo.Gone(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, hs, F.k_n(F.z_y(Da.p_z(x)))), +es: {B.live_state(B.step(Po.live(f, x, l, m, c, d))) == Po.state(Du.dusk(x, z, hc, hs), Nat.min(r8, 5n), Nat.min(r9, 5n)) : B.State}) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), Bo.counted(Da.f_t(f), x, z), F.z_sold(z)):
  (Du.dusk(x, z, hc, hs), (Nat.min(r8, 5n), (Nat.min(r9, 5n), (es, ((min_low(r8, 5n), min_low(r9, 5n)), (Du.dusk_dawn(f, x, hc, hs, k8, k9, z, fa, tc, ts, Da.dawn_clock(f, x, dn)), (cvc, (cvs,
    (lined(Bo.coal_on(f, x), Bo.coal_on(f, Du.dusk(x, z, hc, hs)), Da.f_owed(f), Nat.mul(Da.f_m(f), Bo.counted(Da.f_t(f), x, z)), Bo.coal_top(f), Bo.line_coal(f, x, hc, hs, k8, k9, z, fa, fm, dn, Bo.counted(Da.f_t(f), x, z), Bo.work_shown(f, x, hc, hs, k8, k9, z, fa), gc)),
    (lined(Bo.sand_on(f, x), Bo.sand_on(f, Du.dusk(x, z, hc, hs)), Da.f_owed(f), Nat.mul(Da.f_m(f), Bo.counted(Da.f_t(f), x, z)), Bo.sand_top(f), Bo.line_sand(f, x, hc, hs, k8, k9, z, fa, fm, dn, Bo.counted(Da.f_t(f), x, z), Bo.work_shown(f, x, hc, hs, k8, k9, z, fa), gs)),
    (cause(Da.f_owed(f), Nat.mul(Da.f_m(f), Bo.counted(Da.f_t(f), x, z)), Bo.coal_on(f, Du.dusk(x, z, hc, hs)), Bo.coal_top(f), Bo.sand_on(f, Du.dusk(x, z, hc, hs)), Bo.sand_top(f), Bo.reason_end(f, x, hc, hs, k8, k9, z, fa, fm, Bo.counted(Da.f_t(f), x, z), Bo.work_shown(f, x, hc, hs, k8, k9, z, fa), tc, ts)),
      nom_paid(Da.f_t(f), Bo.counted(Da.f_t(f), x, z), Ff.dids(z), Da.p_h0(x), Nat.add(Nat.mul(40n, F.z_sold(z)), Da.p_h0(Du.dusk(x, z, hc, hs))), {==}, Bo.work_paid(x, z, hc, hs), nom => Bo.work_nom(f, x, hc, hs, k8, k9, z, fa, nom)))))))))))))

def told(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +nx: B.State, +w: Nat, +w2: Nat, +s: Nat, +s2: Nat, +ew: {w == w2 : Nat}, +es: {s == s2 : Nat}, +g: Went(f, x, l, m, c, d, n, p, dc, b, q, ds, nx, w, s)) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, nx, w2, s2):
  %ew : Went(f, x, l, m, c, d, n, p, dc, b, q, ds, nx, _, s2)
  %es : Went(f, x, l, m, c, d, n, p, dc, b, q, ds, nx, w, _)
  g

def closed(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +hc: Nat, +hs: Nat, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +z: F.Z, +fa: Ff.Facts(Da.env(f, x, hc, hs, k8, k9), z, Nil{}), +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +cvc: Arr.Covered(hc, Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc))), +cvs: Arr.Covered(hs, Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds))), +tc: T.Le(hc, Nat.mul(5n, Da.coal_worth(f))), +ts: T.Le(hs, Nat.mul(5n, Da.sand_worth(f))), +gc: Bo.Gone(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, hc, F.k_n(F.z_x(Da.p_z(x)))), +gs: Bo.Gone(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, hs, F.k_n(F.z_y(Da.p_z(x)))), +e: {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.left_of(x, hc, hs, z, r8, k8, r9, k9) : B.After}) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  told(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), Bo.counted(Da.f_t(f), x, z), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), F.z_sold(z), B.silicon(Po.live(f, x, l, m, c, d)),
    Equal.cong(B.After, Nat, a => T.between(Da.f_t(f), L.dial(Po.live(f, x, l, m, c, d)), L.dial(B.after(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), a))), Po.left_of(x, hc, hs, z, r8, k8, r9, k9), B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Equal.sym(B.After, B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Po.left_of(x, hc, hs, z, r8, k8, r9, k9), e)),
    Equal.cong(B.After, Nat, a => M.silicon_in(B.report_of(a)), Po.left_of(x, hc, hs, z, r8, k8, r9, k9), B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Equal.sym(B.After, B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Po.left_of(x, hc, hs, z, r8, k8, r9, k9), e)),
    books(f, x, l, m, c, d, n, p, dc, b, q, ds, hc, hs, r8, k8, g1, g2, r9, k9, g3, g4, z, fa, dn, fm, cvc, cvs, tc, ts, gc, gs, Equal.cong(B.After, B.State, a => B.live_state(B.after(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), a)), B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Po.left_of(x, hc, hs, z, r8, k8, r9, k9), e)))

# What is known of a tick is opened towards any goal G: the goals below would be
# computed in full otherwise, all updates of a tick included.
def open_over(+e0: Ff.Env, +v: B.Work, -G: Type, ov: Ru.Over(e0, v), go: @+z:F.Z -> @+ez:{v == F.work_at(Ff.e_b(e0), z, Nil{}) : B.Work} -> @+fa:Ff.Facts(e0, z, Nil{}) -> G) -> G:
  (+z, o1) = ov
  (ez, fa) = o1
  go(z, ez, fa)

def both_lost(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, +a: {h == Nat.mul(5n, q) : Nat}, +b: T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)), +d: T.Le(10n, Nat.add(k, x))) -> M.Both(Fn.Came(g, w, q, k, Nat.mul(k, q), h, x), Bo.Gone(g, w, q, k, h, x)):
  (Inr{Inr{(a, (b, d))}}, Inr{(a, (b, d))})

def both_or(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, c: (T.Le(Nat.add(g, w), Nat.add(h, Nat.mul(k, q))) & (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, w))) & (T.Le(1n+h, q) | T.Le(10n, Nat.add(k, x))))) |
  ({h == Nat.mul(5n, q) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, w)) & T.Le(10n, Nat.add(k, x))))) -> M.Both(Fn.Came(g, w, q, k, Nat.mul(k, q), h, x), Bo.Gone(g, w, q, k, h, x)):
  match c:
    case Inl{y}:
      (+a, y1) = y
      (b, d) = y1
      (Da.came_some(g, w, q, k, h, x, b), Inl{a})
    case Inr{y}:
      (+a, y1) = y
      (+b, d) = y1
      both_lost(g, w, q, k, h, x, a, b, d)

# An arrival in the three forms the proof uses.
def arrived(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, a: Arr.Arrival(g, w, q, k, h, T.Le(10n, Nat.add(k, x)))) -> M.Both(T.Le(h, Nat.mul(5n, q)), M.Both(Fn.Came(g, w, q, k, Nat.mul(k, q), h, x), Bo.Gone(g, w, q, k, h, x))):
  (+top, c) = a
  (top, both_or(g, w, q, k, h, x, c))

def open_arrived(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +h: Nat, +x: Nat, -G: Type, a: M.Both(T.Le(h, Nat.mul(5n, q)), M.Both(Fn.Came(g, w, q, k, Nat.mul(k, q), h, x), Bo.Gone(g, w, q, k, h, x))),
  go: @+t:T.Le(h, Nat.mul(5n, q)) -> @+cm:Fn.Came(g, w, q, k, Nat.mul(k, q), h, x) -> @+gn:Bo.Gone(g, w, q, k, h, x) -> G) -> G:
  (t, a1) = a
  (cm, gn) = a1
  go(t, cm, gn)

def open_credit(+g: Nat, +w: Nat, +q: Nat, +k: Nat, +unit: Nat, +level: Nat, +x: Nat, -G: Type, c: De.Credited(g, w, q, k, unit, level, T.Le(10n, Nat.add(k, x))),
  go: @+h:Nat -> @+t:T.Le(h, Nat.mul(5n, q)) -> @+cm:Fn.Came(g, w, q, k, Nat.mul(k, q), h, x) -> @+gn:Bo.Gone(g, w, q, k, h, x) -> @+cv:Arr.Covered(h, q, unit, level) -> G) -> G:
  (+h, c1) = c
  (a, +cv) = c1
  open_arrived(g, w, q, k, h, x, G, arrived(g, w, q, k, h, x, a), +t => +cm => +gn => go(h, t, cm, gn, cv))

def open_fill(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +tot: Nat, +f: B.Fill, -G: Type, h: Fe.Grown(o, b, z, todo, tot, f),
  go: @+r:Nat -> @+k:Nat -> @+g1:B.Sides -> @+g2:B.Sides -> @+e:{f == B.Fill{r, k, F.work_at(b, Fe.grow(o, k, g1, g2, z), todo)} : B.Fill} -> @+sum:{Nat.add(r, k) == tot : Nat} -> @+t:T.Le(Nat.add(k, F.k_n(F.head(o, z))), 10n) -> (T.Le(1n+r, 1n) | T.Le(10n, Nat.add(k, F.k_n(F.head(o, z))))) -> G) -> G:
  (+r, h1) = h
  (+k, h2) = h1
  (+g1, h3) = h2
  (+g2, h4) = h3
  (+e, h5) = h4
  (+sum, h6) = h5
  (+t, sh) = h6
  go(r, k, g1, g2, e, sum, t, sh)

def holds_in(+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +cc: Fn.Came(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, Nat.mul(k8, Da.coal_worth(f)), hc, F.k_n(F.z_x(Da.p_z(x)))), +cs: Fn.Came(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, Nat.mul(k9, Da.sand_worth(f)), hs, F.k_n(F.z_y(Da.p_z(x)))), +t8: T.Le(Nat.add(k8, F.k_n(F.z_x(Da.p_z(x)))), 10n), +t9: T.Le(Nat.add(k9, F.k_n(F.z_y(Da.p_z(x)))), 10n)) -> Ff.Holds(Da.env(f, x, hc, hs, k8, k9), 68n, F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x))):
  Po.facts_hold(Da.env(f, x, hc, hs, k8, k9), 68n, Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x), {==}, Da.gear_dawn(f, x, hc, hs, k8, k9, fm), Da.fed_facts(f, x, hc, hs, k8, k9, g1, g2, g3, g4, dn, fm, cc, cs, t8, t9), Da.fed_fuel(f, x, k8, k9, g1, g2, g3, g4, dn))

# v: the work after the updates.
def day_over(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +hc: Nat, +hs: Nat, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +v: B.Work, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +cvc: Arr.Covered(hc, Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc))), +cvs: Arr.Covered(hs, Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds))), +tc: T.Le(hc, Nat.mul(5n, Da.coal_worth(f))), +ts: T.Le(hs, Nat.mul(5n, Da.sand_worth(f))), +gc: Bo.Gone(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, hc, F.k_n(F.z_x(Da.p_z(x)))), +gs: Bo.Gone(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, hs, F.k_n(F.z_y(Da.p_z(x)))), +e: {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(x, r8, k8, r9, k9, v) : B.After}, ov: Ru.Over(Da.env(f, x, hc, hs, k8, k9), v)) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  open_over(Da.env(f, x, hc, hs, k8, k9), v, Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), ov, +z => +ez => +fa => closed(f, x, l, m, c, d, n, p, dc, b, q, ds, hc, hs, r8, k8, g1, g2, r9, k9, g3, g4, z, fa, dn, fm, cvc, cvs, tc, ts, gc, gs,
    Equal.trans(B.After, B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Po.shut_down(x, r8, k8, r9, k9, v), Po.left_of(x, hc, hs, z, r8, k8, r9, k9), e, Po.over_end(x, hc, hs, v, z, r8, k8, r9, k9, ez, Du.seen_x(f, x, hc, hs, k8, k9, z, fa), Du.seen_y(f, x, hc, hs, k8, k9, z, fa)))))

def day_run(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +e: {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))) : B.After}, +t8: T.Le(Nat.add(k8, F.k_n(F.z_x(Da.p_z(x)))), 10n), +t9: T.Le(Nat.add(k9, F.k_n(F.z_y(Da.p_z(x)))), 10n), c8: De.Credited(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc)), T.Le(10n, Nat.add(k8, F.k_n(F.z_x(Da.p_z(x)))))), c9: De.Credited(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds)), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(Da.p_z(x))))))) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  open_credit(Da.p_gc(x), Da.f_owed(f), Da.coal_worth(f), k8, 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc)), F.k_n(F.z_x(Da.p_z(x))), Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), c8, +hc => +tc => +cc => +gc => +cvc =>
    open_credit(Da.p_gs(x), Da.f_owed(f), Da.sand_worth(f), k9, 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds)), F.k_n(F.z_y(Da.p_z(x))), Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), c9, +hs => +ts => +cs => +gs => +cvs =>
      day_over(f, x, l, m, c, d, n, p, dc, b, q, ds, hc, hs, r8, k8, g1, g2, r9, k9, g3, g4, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x))), dn, fm, cvc, cvs, tc, ts, gc, gs, e, Po.over_in(68n, f, x, hc, hs, k8, k9, F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)), holds_in(f, x, hc, hs, r8, k8, g1, g2, r9, k9, g3, g4, dn, fm, cc, cs, t8, t9)))))

def day_fed(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +r8: Nat, +k8: Nat, +g1: B.Sides, +g2: B.Sides, +r9: Nat, +k9: Nat, +g3: B.Sides, +g4: B.Sides, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Da.coal_worth(f), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Da.sand_worth(f), b)),
  +v1: Arr.Covered(Da.p_gc(x), Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.p_gs(x), Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q), +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 0n)), R.Rate{n, p}, c, dc), p), +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 1n)), R.Rate{b, q}, d, ds), q), +e: {B.tick(F.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(x, r8, k8, r9, k9, B.run(68n, F.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), F.work_at(Da.p_b(x), Da.fed(x, k8, g1, g2, k9, g3, g4), Da.p_todo(x)))) : B.After},
  +sum8: {Nat.add(r8, k8) == Nat.add(M.ones(c), l) : Nat}, +t8: T.Le(Nat.add(k8, F.k_n(F.z_x(Da.p_z(x)))), 10n), sh8: T.Le(1n+r8, 1n) | T.Le(10n, Nat.add(k8, F.k_n(F.z_x(Da.p_z(x))))), +sum9: {Nat.add(r9, k9) == Nat.add(M.ones(d), m) : Nat}, +t9: T.Le(Nat.add(k9, F.k_n(F.z_y(Da.p_z(x)))), 10n), sh9: T.Le(1n+r9, 1n) | T.Le(10n, Nat.add(k9, F.k_n(F.z_y(Da.p_z(x)))))) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  day_run(f, x, l, m, c, d, n, p, dc, b, q, ds, r8, k8, g1, g2, r9, k9, g3, g4, dn, fm, e, t8, t9,
    coal_credit(f, x, l, m, c, d, n, p, dc, b, q, ds, r8, k8, g1, g2, r9, k9, g3, g4, dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2, e, sum8, sh8), sand_credit(f, x, l, m, c, d, n, p, dc, b, q, ds, r8, k8, g1, g2, r9, k9, g3, g4, dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2, e, sum9, sh9))

# n / (1 + p) and b / (1 + q): what the inlets guarantee a tick, dc and ds: what
# they owe before it. u1, u2: that is enough. lo1, lo2: the debt after the tick is
# below an item. l5, m5: at most five items wait.
law day:
  for +f: Da.Fix
  for +x: Da.Past
  for +l: Nat
  for +m: Nat
  for +c: Bool
  for +d: Bool
  for +n: Nat
  for +p: Nat
  for +dc: Nat
  for +b: Nat
  for +q: Nat
  for +ds: Nat
  for +dn: Da.Dawn(f, x)
  for +fm: Da.Firm(f)
  for +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Da.coal_worth(f), n))
  for +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Da.sand_worth(f), b))
  for +v1: Arr.Covered(Da.p_gc(x), Da.coal_worth(f), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc))
  for +v2: Arr.Covered(Da.p_gs(x), Da.sand_worth(f), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds))
  for +w1: T.Le(dc, p)
  for +w2: T.Le(ds, q)
  for +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 0n)), R.Rate{n, p}, c, dc), p)
  for +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 1n)), R.Rate{b, q}, d, ds), q)
  for +l5: T.Le(l, 5n)
  for +m5: T.Le(m, 5n)
  Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d)))

def day(f, x, l, m, c, d, n, p, dc, b, q, ds, dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2, l5, m5):
  open_fill(En.Coal{}, Da.p_b(x), Da.dawn(x), Da.p_todo(x), Nat.add(M.ones(c), l), Po.fill8(f, x, Nat.add(M.ones(c), l)), Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), Po.coals(f, x, Nat.add(M.ones(c), l), dn, Po.six(c, l, l5)), +r8 => +k8 => +g1 => +g2 => +e8 => +sum8 => +t8 => sh8 =>
    open_fill(En.Sand{}, Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x), Nat.add(M.ones(d), m), Po.fill9(f, x, Nat.add(M.ones(d), m), F.work_at(Da.p_b(x), Fe.grow(En.Coal{}, k8, g1, g2, Da.dawn(x)), Da.p_todo(x))), Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), Po.sands(f, x, Nat.add(M.ones(d), m), k8, g1, g2, dn, Po.six(d, m, m5)), +r9 => +k9 => +g3 => +g4 => +e9 => +sum9 => +t9 => sh9 =>
      day_fed(f, x, l, m, c, d, n, p, dc, b, q, ds, r8, k8, g1, g2, r9, k9, g3, g4, dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2, Po.fed_tick(f, x, l, m, c, d, r8, k8, g1, g2, r9, k9, g3, g4, e8, e9), sum8, t8, sh8, sum9, t9, sh9)))
