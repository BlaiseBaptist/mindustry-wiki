import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./GateBelt.bend as Gb
import ./GateDawn.bend as Da
import ./ThreeDebt.bend as De
import ./GateDusk.bend as Du
import ./GateIn.bend as In
import ./GatePour.bend as Po
import ./GateRuns.bend as Th
import ./GateStock.bend as St
import ./Timing.bend as T

# One tick of the 4x3 print with any arrivals, and its books: the law day.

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

def levels_after(+k: B.Plant, +f: Da.Fix, +x: Da.Past, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +w: B.Work) -> {S.levels_of(B.live_state(B.after(k, Po.shut_down(f, x, r8, k8, r9, k9, w)))) == [Nat.min(r8, 5n), Nat.min(r9, 5n)] : +List<Nat>}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def Nom(t: M.Timing, +a: Nat, +b: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(a, b)

# nx: the machine's state after the tick, y: the print then, l2 and m2: the items that wait then. work, si:
# the smelters' work in the tick and the silicon that leaves.
def Went(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +nx: B.State, +work: Nat, +si: Nat) -> Data:
  Sigma<&2, &2, Da.Past, +y => Sigma<&2, &2, Nat, +l2 => Sigma<&2, &2, Nat, +m2 =>
    M.Both({nx == Po.state(y, l2, m2) : B.State}, M.Both(Da.Dawn(f, y),
    M.Both(Arr.Covered(Da.x_gc(y), Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(l2, 1n+p), S.owed(Nat.is_le(5n, l2), R.Rate{n, p}, c, dc))),
    M.Both(Arr.Covered(Da.x_gs(y), Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(m2, 1n+q), S.owed(Nat.is_le(5n, m2), R.Rate{b, q}, d, ds))),
    M.Both(Lined(Du.coal_on(f, x), Du.coal_on(f, y), Da.f_owed(f), Nat.mul(Da.f_m(f), work), Du.coal_top(f)),
    M.Both(Lined(Du.sand_on(f, x), Du.sand_on(f, y), Da.f_owed(f), Nat.mul(Da.f_m(f), work), Du.sand_top(f)),
    M.Both(Cause(Da.f_owed(f), Nat.mul(Da.f_m(f), work), Du.coal_on(f, y), Du.coal_top(f), Du.sand_on(f, y), Du.sand_top(f)),
      Nom(Da.f_t(f), Nat.add(work, Da.x_h0(x)), Nat.add(Nat.mul(40n, si), Da.x_h0(y))))))))))>>>

# ---- Before the updates ----

def shut_levels(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +e: {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)))) : B.After}) -> {S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))) == [Nat.min(r8, 5n), Nat.min(r9, 5n)] : +List<Nat>}:
  Equal.trans(+List<Nat>, S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), S.levels_of(B.live_state(B.after(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9))))))), [Nat.min(r8, 5n), Nat.min(r9, 5n)],
    Equal.cong(B.After, +List<Nat>, a => S.levels_of(B.live_state(B.after(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), a))), B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Po.shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)))), e),
    levels_after(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)))))

def many_one(+m: Nat, +k: Nat, +h: T.Le(1n, m)) -> T.Le(1n, Nat.mul(m, 1n+k)):
  %Equal.sym(Nat, Nat.mul(m, 1n+k), Nat.add(m, Nat.mul(m, k)), A.mul_succ(m, k)) : T.Le(1n, _)
  A.le_trans(1n, m, Nat.add(m, Nat.mul(m, k)), h, A.le_add_r(m, Nat.mul(m, k)))

def coal_credit(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Nat.mul(Da.f_m(f), 40n), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Nat.mul(Da.f_m(f), 20n), b)),
  +v1: Arr.Covered(Da.x_gc(x), Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.x_gs(x), Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q), +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 0n)), R.Rate{n, p}, c, dc), p), +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 1n)), R.Rate{b, q}, d, ds), q), +e: {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)))) : B.After}, +sum: {Nat.add(r8, k8) == Nat.add(M.ones(c), l) : Nat}, sh: T.Le(1n+r8, 1n) | In.CoalShut(Po.d8(f, x), Th.s_load(s8))) -> De.Credited(Da.x_gc(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), k8, 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc)), In.CoalShut(Po.d8(f, x), Th.s_load(s8))):
  De.credit_on(Da.x_gc(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), k8, n, p, l, dc, c, r8, In.CoalShut(Po.d8(f, x), Th.s_load(s8)), many_one(Da.f_m(f), 39n, Da.firm_one(f, fm)), v1, u1, w1,
    (%shut_levels(f, x, l, m, c, d, r8, k8, s8, w8, r9, k9, s9, w9, e) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(_, 0n)), R.Rate{n, p}, c, dc), p)
      lo1), sum, sh)

def sand_credit(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Nat.mul(Da.f_m(f), 40n), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Nat.mul(Da.f_m(f), 20n), b)),
  +v1: Arr.Covered(Da.x_gc(x), Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.x_gs(x), Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q), +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 0n)), R.Rate{n, p}, c, dc), p), +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 1n)), R.Rate{b, q}, d, ds), q), +e: {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)))) : B.After}, +sum: {Nat.add(r9, k9) == Nat.add(M.ones(d), m) : Nat}, sh: T.Le(1n+r9, 1n) | In.SandShut(Po.d8(f, x), Th.s_load(s9))) -> De.Credited(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds)), In.SandShut(Po.d8(f, x), Th.s_load(s9))):
  De.credit_on(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, b, q, m, ds, d, r9, In.SandShut(Po.d8(f, x), Th.s_load(s9)), many_one(Da.f_m(f), 19n, Da.firm_one(f, fm)), v2, u2, w2,
    (%shut_levels(f, x, l, m, c, d, r8, k8, s8, w8, r9, k9, s9, w9, e) : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(_, 1n)), R.Rate{b, q}, d, ds), q)
      lo2), sum, sh)

# ---- After the updates ----

def nom_paid(t: M.Timing, +w: Nat, +wk: Nat, +h: Nat, +top: Nat, +is0: {t == t : M.Timing}, +le: T.Le(Nat.add(wk, h), top), less: {M.Nominal{} == t : M.Timing} -> T.Le(w, wk)) -> Nom(t, Nat.add(w, h), top):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_trans(Nat.add(w, h), Nat.add(wk, h), top, A.add_le_add_r(w, wk, h, less({==})), le)

def books(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +hc: Nat, +hs: Nat, +ag: Nat, +a18: T.Le(ag, 18n), +hp: T.Le(Nat.mul(ag, Da.f_owed(f)), hs), +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +nn: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), nn, z, Nil{}), +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +cvc: Arr.Covered(hc, Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc))), +cvs: Arr.Covered(hs, Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds))), +es: {B.live_state(B.step(Po.live(f, x, l, m, c, d))) == Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)) : B.State}) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), Du.counted(Da.f_t(f), x, z), Th.z_sold(z)):
  (Du.dusk(x, z, hc, hs, ag), (Nat.min(r8, 5n), (Nat.min(r9, 5n), (es, (Du.dusk_dawn(f, x, hc, hs, ag, nn, z, fa, fm, a18, hp), (cvc, (cvs,
    (lined(Du.coal_on(f, x), Du.coal_on(f, Du.dusk(x, z, hc, hs, ag)), Da.f_owed(f), Nat.mul(Da.f_m(f), Du.counted(Da.f_t(f), x, z)), Du.coal_top(f), Du.line_coal(f, x, hc, hs, ag, nn, z, fa, fm, Du.counted(Da.f_t(f), x, z), Du.work_shown(f, x, hc, hs, ag, nn, z, fa))),
    (lined(Du.sand_on(f, x), Du.sand_on(f, Du.dusk(x, z, hc, hs, ag)), Da.f_owed(f), Nat.mul(Da.f_m(f), Du.counted(Da.f_t(f), x, z)), Du.sand_top(f), Du.line_sand(f, x, hc, hs, ag, nn, z, fa, fm, Du.counted(Da.f_t(f), x, z), Du.work_shown(f, x, hc, hs, ag, nn, z, fa))),
    (cause(Da.f_owed(f), Nat.mul(Da.f_m(f), Du.counted(Da.f_t(f), x, z)), Du.coal_on(f, Du.dusk(x, z, hc, hs, ag)), Du.coal_top(f), Du.sand_on(f, Du.dusk(x, z, hc, hs, ag)), Du.sand_top(f), Du.reason_end(f, x, hc, hs, ag, nn, z, fa, fm, Du.counted(Da.f_t(f), x, z), Du.work_shown(f, x, hc, hs, ag, nn, z, fa))),
      nom_paid(Da.f_t(f), Du.counted(Da.f_t(f), x, z), Th.works(z), Da.x_h0(x), Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(Du.dusk(x, z, hc, hs, ag))), {==}, Du.work_paid(x, z, hc, hs, ag), nom => Du.work_nom(f, x, hc, hs, ag, nn, z, fa, dn, nom))))))))))))

def told(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +nx: B.State, +w: Nat, +w2: Nat, +s: Nat, +s2: Nat, +ew: {w == w2 : Nat}, +es: {s == s2 : Nat}, +g: Went(f, x, l, m, c, d, n, p, dc, b, q, ds, nx, w, s)) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, nx, w2, s2):
  %ew : Went(f, x, l, m, c, d, n, p, dc, b, q, ds, nx, _, s2)
  %es : Went(f, x, l, m, c, d, n, p, dc, b, q, ds, nx, w, _)
  g

def closed(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +hc: Nat, +hs: Nat, +ag: Nat, +a18: T.Le(ag, 18n), +hp: T.Le(Nat.mul(ag, Da.f_owed(f)), hs), +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +nn: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs, ag), nn, z, Nil{}), +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +cvc: Arr.Covered(hc, Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc))), +cvs: Arr.Covered(hs, Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds))), +e: {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == B.After{Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After}) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  told(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), Du.counted(Da.f_t(f), x, z), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), Th.z_sold(z), B.silicon(Po.live(f, x, l, m, c, d)),
    Equal.cong(B.After, Nat, a => T.between(Da.f_t(f), L.dial(Po.live(f, x, l, m, c, d)), L.dial(B.after(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), a))), B.After{Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}}, B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Equal.sym(B.After, B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), B.After{Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}}, e)),
    Equal.cong(B.After, Nat, a => M.silicon_in(B.report_of(a)), B.After{Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}}, B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Equal.sym(B.After, B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), B.After{Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}}, e)),
    books(f, x, l, m, c, d, n, p, dc, b, q, ds, hc, hs, ag, a18, hp, r8, k8, s8, w8, r9, k9, s9, w9, nn, z, fa, dn, fm, cvc, cvs, Equal.cong(B.After, B.State, a => B.live_state(B.after(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), a)), B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), B.After{Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}}, e)))

def over_end(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +r8: Nat, +k8: Nat, +r9: Nat, +k9: Nat, +v: B.Work, +z: Th.Z, +hc: Nat, +hs: Nat, +ag: Nat, +ez: {v == Th.work_at(z, Nil{}) : B.Work}) -> {Po.shut_down(f, x, r8, k8, r9, k9, v) == B.After{Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After}:
  Equal.cong(B.Work, B.After, y => Po.shut_down(f, x, r8, k8, r9, k9, y), v, Th.work_at(z, Nil{}), ez)

def facts_as(+a: Th.Env, +b: Th.Env, +e: {a == b : Th.Env}, +nn: Nat, +z: Th.Z, +fa: Th.Facts(a, nn, z, Nil{})) -> Th.Facts(b, nn, z, Nil{}):
  %e : Th.Facts(_, nn, z, Nil{})
  fa

# What is known of a tick is opened towards any goal G: the goals below would
# be computed in full otherwise, all updates of a tick included.
def open_over(+e0: Th.Env, +v: B.Work, -G: Type, ov: Th.Over(e0, v), go: @+nn:Nat -> @+z:Th.Z -> @+ez:{v == Th.work_at(z, Nil{}) : B.Work} -> @+fa:Th.Facts(e0, nn, z, Nil{}) -> G) -> G:
  (+nn, o1) = ov
  (+z, o2) = o1
  (ez, o3) = o2
  (gr, fa) = o3
  go(nn, z, ez, fa)

def open_credit(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +unit: Nat, +level: Nat, -Shut: Data, -G: Type, c: De.Credited(g, owed, q, k, unit, level, Shut), go: @+h:Nat -> Arr.Arrival(g, owed, q, k, h, Shut) -> @+cv:Arr.Covered(h, q, unit, level) -> G) -> G:
  (+h, c1) = c
  (a, +cv) = c1
  go(h, a, cv)

def open_coal(+f: Da.Fix, +x: Da.Past, +a: Nat, -G: Type, h: Po.Coals(f, x, a),
  go: @+r8:Nat -> @+k8:Nat -> @+s8:Th.Strip -> @+w8:Bool -> @+e8:{Po.fill8(f, x, a) == B.Fill{r8, k8, In.coal_work(Po.d8(f, x), s8, w8)} : B.Fill} -> @+g8:In.CoalGrew(Po.d8(f, x), k8, s8, w8) -> @+sum:{Nat.add(r8, k8) == a : Nat} -> (T.Le(1n+r8, 1n) | In.CoalShut(Po.d8(f, x), Th.s_load(s8))) -> G) -> G:
  (+r8, h1) = h
  (+k8, h2) = h1
  (+s8, h3) = h2
  (+w8, h4) = h3
  (c8, sh) = h4
  (e8, c1) = c8
  (g8, sum) = c1
  go(r8, k8, s8, w8, e8, g8, sum, sh)

def open_sand(+f: Da.Fix, +x: Da.Past, +a: Nat, +s8: Th.Strip, +w8: Bool, -G: Type, h: Po.Sands(f, x, a, s8, w8),
  go: @+r9:Nat -> @+k9:Nat -> @+s9:Th.Strip -> @+w9:Bool -> @+e9:{Po.fill9(f, x, a, In.coal_work(Po.d8(f, x), s8, w8)) == B.Fill{r9, k9, Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9))} : B.Fill} -> @+g9:In.SandGrew(Po.d8(f, x), k9, s9, w9) -> @+sum:{Nat.add(r9, k9) == a : Nat} -> (T.Le(1n+r9, 1n) | In.SandShut(Po.d8(f, x), Th.s_load(s9))) -> G) -> G:
  (+r9, h1) = h
  (+k9, h2) = h1
  (+s9, h3) = h2
  (+w9, h4) = h3
  (c9, sh) = h4
  (e9, c1) = c9
  (g9, sum) = c1
  go(r9, k9, s9, w9, e9, g9, sum, sh)

# v: the work after the updates.
def day_over(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +hc: Nat, +hs: Nat, +ag: Nat, +a18: T.Le(ag, 18n), +hp: T.Le(Nat.mul(ag, Da.f_owed(f)), hs), +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +v: B.Work, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +cvc: Arr.Covered(hc, Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc))), +cvs: Arr.Covered(hs, Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds))), +e: {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(f, x, r8, k8, r9, k9, v) : B.After}, ov: Th.Over(Da.env(f, x, hc, hs, ag), v)) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  open_over(Da.env(f, x, hc, hs, ag), v, Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), ov, +nn => +z => +ez => +fa => closed(f, x, l, m, c, d, n, p, dc, b, q, ds, hc, hs, ag, a18, hp, r8, k8, s8, w8, r9, k9, s9, w9, nn, z, fa, dn, fm, cvc, cvs,
    Equal.trans(B.After, B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)), Po.shut_down(f, x, r8, k8, r9, k9, v), B.After{Po.state(Du.dusk(x, z, hc, hs, ag), Nat.min(r8, 5n), Nat.min(r9, 5n)), M.Report{Th.z_sold(z), P.plus(k8, 0n), P.plus(k9, 0n)}}, e, over_end(f, x, l, m, c, d, r8, k8, r9, k9, v, z, hc, hs, ag, ez))))

# An arrival, in a form that can be used more than once.
def Came(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, -Shut: Data) -> Data:
  M.Both(T.Le(h, Nat.mul(5n, q)), St.OneOf(M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), M.Both(St.OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))), St.OneOf(T.Le(1n+h, q), Shut))),
    M.Both({h == Nat.mul(5n, q) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)), Shut))))

def data_of(-A: Data, -B: Data, x: A | B) -> St.OneOf(A, B):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      Inr{y}

def type_of(-A: Data, -B: Data, x: St.OneOf(A, B)) -> A | B:
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      Inr{y}

def came(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, -Shut: Data, x: Arr.Arrival(g, owed, q, k, h, Shut)) -> Came(g, owed, q, k, h, Shut):
  (a, y) = x
  match y:
    case Inl{z}:
      (b, z2) = z
      (c, d) = z2
      (a, Inl{(b, (data_of({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed)), c), data_of(T.Le(1n+h, q), Shut, d)))})
    case Inr{z}:
      (b, z2) = z
      (c, d) = z2
      (a, Inr{(b, (c, d))})

def came_is(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, -Shut: Data, x: Came(g, owed, q, k, h, Shut)) -> Arr.Arrival(g, owed, q, k, h, Shut):
  (a, y) = x
  match y:
    case Inl{z}:
      (b, z2) = z
      (c, d) = z2
      (a, Inl{(b, (type_of({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed)), c), type_of(T.Le(1n+h, q), Shut, d)))})
    case Inr{z}:
      (b, z2) = z
      (c, d) = z2
      (a, Inr{(b, (c, d))})

def open_age(+f: Da.Fix, +x: Da.Past, +s: Th.Strip, +hs: Nat, -G: Type, h: Sigma<&2, &2, Nat, +ag => Da.Young2(f, x, s, hs, ag)>, go: @+ag:Nat -> @+yg:Da.Young2(f, x, s, hs, ag) -> @+a18:T.Le(ag, 18n) -> @+hp:T.Le(Nat.mul(ag, Da.f_owed(f)), hs) -> G) -> G:
  (+ag, y) = h
  +yg = y
  go(ag, yg, M.fst(T.Le(ag, 18n), M.Both(T.Le(Nat.mul(ag, Da.f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, Gb.Young(Da.ladder(ag), Th.s_load(s)))), yg), M.fst(T.Le(Nat.mul(ag, Da.f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, Gb.Young(Da.ladder(ag), Th.s_load(s))), M.snd(T.Le(ag, 18n), M.Both(T.Le(Nat.mul(ag, Da.f_owed(f)), hs), St.OneOf({Dr.many(Th.s_due(s)) == 0n : Nat}, Gb.Young(Da.ladder(ag), Th.s_load(s)))), yg)))

def day_aged(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +hc: Nat, +hs: Nat, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +e: {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)))) : B.After}, +g8: In.CoalGrew(Po.d8(f, x), k8, s8, w8), +g9: In.SandGrew(Po.d8(f, x), k9, s9, w9), ac: Arr.Arrival(Da.x_gc(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), k8, hc, In.CoalShut(Po.d8(f, x), Th.s_load(s8))), +bc: Came(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, hs, In.SandShut(Po.d8(f, x), Th.s_load(s9))), +cvc: Arr.Covered(hc, Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc))), +cvs: Arr.Covered(hs, Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds)))) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  open_age(f, x, s9, hs, Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), Da.age_on(k9, f, x, hs, s9, w9, fm, Da.dawn_age(f, x, dn), g9, came_is(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, hs, In.SandShut(Po.d8(f, x), Th.s_load(s9)), bc)), +ag => +yg => +a18 => +hp =>
    day_over(f, x, l, m, c, d, n, p, dc, b, q, ds, hc, hs, ag, a18, hp, r8, k8, s8, w8, r9, k9, s9, w9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9))), dn, fm, cvc, cvs, e, Po.over_in(40n, f, x, hc, hs, ag, Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)), Po.holds_in(f, x, hc, hs, ag, r8, k8, s8, w8, r9, k9, s9, w9, yg, dn, fm, g8, g9, ac, came_is(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, hs, In.SandShut(Po.d8(f, x), Th.s_load(s9)), bc)))))

def day_run(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +e: {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)))) : B.After}, +g8: In.CoalGrew(Po.d8(f, x), k8, s8, w8), +g9: In.SandGrew(Po.d8(f, x), k9, s9, w9), cc: De.Credited(Da.x_gc(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), k8, 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc)), In.CoalShut(Po.d8(f, x), Th.s_load(s8))), cs: De.Credited(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds)), In.SandShut(Po.d8(f, x), Th.s_load(s9)))) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  open_credit(Da.x_gc(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 40n), k8, 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, c, dc)), In.CoalShut(Po.d8(f, x), Th.s_load(s8)), Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), cc, +hc => ac => +cvc => open_credit(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, b, q, d, ds)), In.SandShut(Po.d8(f, x), Th.s_load(s9)), Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), cs, +hs => bc => +cvs =>
    day_aged(f, x, l, m, c, d, n, p, dc, b, q, ds, hc, hs, r8, k8, s8, w8, r9, k9, s9, w9, dn, fm, e, g8, g9, ac, came(Da.x_gs(x), Da.f_owed(f), Nat.mul(Da.f_m(f), 20n), k9, hs, In.SandShut(Po.d8(f, x), Th.s_load(s9)), bc), cvc, cvs)))

def day_fed(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Nat.mul(Da.f_m(f), 40n), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Nat.mul(Da.f_m(f), 20n), b)),
  +v1: Arr.Covered(Da.x_gc(x), Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.x_gs(x), Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q), +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 0n)), R.Rate{n, p}, c, dc), p), +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 1n)), R.Rate{b, q}, d, ds), q), +r8: Nat, +k8: Nat, +s8: Th.Strip, +w8: Bool, +r9: Nat, +k9: Nat, +s9: Th.Strip, +w9: Bool, +g8: In.CoalGrew(Po.d8(f, x), k8, s8, w8), +sum8: {Nat.add(r8, k8) == Nat.add(M.ones(c), l) : Nat}, sh8: T.Le(1n+r8, 1n) | In.CoalShut(Po.d8(f, x), Th.s_load(s8)), +g9: In.SandGrew(Po.d8(f, x), k9, s9, w9), +sum9: {Nat.add(r9, k9) == Nat.add(M.ones(d), m) : Nat}, sh9: T.Le(1n+r9, 1n) | In.SandShut(Po.d8(f, x), Th.s_load(s9)), +e: {B.tick(Th.plant(Da.f_t(f), Da.f_l(f), R.Rate{M.ones(c), 0n}, R.Rate{M.ones(d), 0n}), Po.state(x, l, m)) == Po.shut_down(f, x, r8, k8, r9, k9, B.run(40n, Th.parts(Da.f_t(f), Da.f_l(f)), Da.tick(x), Th.work_at(Po.z_in(x, s8, s9), Po.todo_in(x, w8, w9)))) : B.After}) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  day_run(f, x, l, m, c, d, n, p, dc, b, q, ds, r8, k8, s8, w8, r9, k9, s9, w9, dn, fm, e, g8, g9,
    coal_credit(f, x, l, m, c, d, n, p, dc, b, q, ds, r8, k8, s8, w8, r9, k9, s9, w9, dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2, e, sum8, sh8), sand_credit(f, x, l, m, c, d, n, p, dc, b, q, ds, r8, k8, s8, w8, r9, k9, s9, w9, dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2, e, sum9, sh9))

# n / (1 + p) and b / (1 + q): what the inlets guarantee a tick, dc and ds: what
# they owe before it. u1, u2: that is enough. lo1, lo2: the debt after the tick
# is below an item.
def day(+f: Da.Fix, +x: Da.Past, +l: Nat, +m: Nat, +c: Bool, +d: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +dn: Da.Dawn(f, x), +fm: Da.Firm(f), +u1: T.Le(Nat.mul(Da.f_owed(f), 1n+p), Nat.mul(Nat.mul(Da.f_m(f), 40n), n)), +u2: T.Le(Nat.mul(Da.f_owed(f), 1n+q), Nat.mul(Nat.mul(Da.f_m(f), 20n), b)),
  +v1: Arr.Covered(Da.x_gc(x), Nat.mul(Da.f_m(f), 40n), 1n+p, Nat.add(Nat.mul(l, 1n+p), dc)), +v2: Arr.Covered(Da.x_gs(x), Nat.mul(Da.f_m(f), 20n), 1n+q, Nat.add(Nat.mul(m, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q), +lo1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 0n)), R.Rate{n, p}, c, dc), p), +lo2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(B.step(Po.live(f, x, l, m, c, d)))), 1n)), R.Rate{b, q}, d, ds), q)) -> Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))):
  open_coal(f, x, Nat.add(M.ones(c), l), Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), Po.coals(f, x, Nat.add(M.ones(c), l), dn, fm), +r8 => +k8 => +s8 => +w8 => +e8 => +g8 => +sum8 => sh8 =>
    open_sand(f, x, Nat.add(M.ones(d), m), s8, w8, Went(f, x, l, m, c, d, n, p, dc, b, q, ds, B.live_state(B.step(Po.live(f, x, l, m, c, d))), labour(Da.f_t(f), Po.live(f, x, l, m, c, d)), B.silicon(Po.live(f, x, l, m, c, d))), Po.sands(f, x, Nat.add(M.ones(d), m), s8, w8, dn, fm), +r9 => +k9 => +s9 => +w9 => +e9 => +g9 => +sum9 => sh9 =>
      day_fed(f, x, l, m, c, d, n, p, dc, b, q, ds, dn, fm, u1, u2, v1, v2, w1, w2, lo1, lo2, r8, k8, s8, w8, r9, k9, s9, w9, g8, sum8, sh8, g9, sum9, sh9, Po.fed_tick(f, x, l, m, c, d, r8, k8, s8, w8, r9, k9, s9, w9, e8, e9))))
