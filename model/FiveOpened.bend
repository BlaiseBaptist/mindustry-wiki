import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./FiveBoard.bend as P5
import ./FiveBook.bend as Bk
import ./FiveBooks.bend as Bs
import ./FiveDays.bend as Dy
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveIn.bend as In
import ./FiveKay.bend as Co
import ./FivePour.bend as Po
import ./FiveSandIn.bend as Sd
import ./FiveSeam.bend as Se
import ./FiveState.bend as F
import ./FiveTick.bend as Tk
import ./FiveTurn.bend as Tn
import ./FiveWalk.bend as Wa
import ./FiveWork.bend as Wk
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Stock.bend as St
import ./ThreeDebt.bend as De
import ./Timing.bend as T

# One tick of the print with five smelters with any arrivals: from what the tick
# does (FiveTick.day) and the supply to the closed books (FiveBooks).

def with_credits(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~bd: Se.Bounds(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat, +todo: +List<Nat>, +l1: Nat, +l2: Nat, +cx: Bool, +cy: Bool, +n: Nat, +p: Nat, +dc: Nat, +n2: Nat, +q: Nat, +ds: Nat,
  +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +lc: T.Le(c, 19n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo),
  +r8: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +r9: Nat, +k9: Nat, +ms: +List<Ff.Mark>, +z2: F.Z,
  +gw: In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k8, F.z_k(z), s, woke), +ke: Sd.Kept(k9, F.k_n(F.z_y(z))),
  +dn: Du.Dawn(f, F.after(b), B.later(c), z2, Tn.back(F.z_done(z2))), +fz: Ff.Facts(Du.env(f, b, c), Ff.core(z2), F.z_done(z2), Nil{}), +runs: Ff.Runs(Du.env(f, b, c), ms, Tk.z_in(z, s, k9), z2),
  +a: B.After, +e: {a == B.After{Tk.next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After},
  ready: @+h:Se.Feed -> @+fed:Dy.FedOf(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h) -> Wa.Both_hold(~Coal, ~Sand, Dy.begun(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h)),
  c1: Bs.Credit(gc, owed, Nat.mul(m, 40n), k8, n, p, dc, cx, r8, Se.CoalFull(f, b, c, z, s)), c2: Bs.Credit(gs, owed, Nat.mul(m, 20n), k9, n2, q, ds, cy, r9, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z)))))) ->
    Bs.Closed(~Coal, ~Sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, cx, cy, n, p, dc, n2, q, ds, B.live_state(Bs.live(f, cx, cy, a)), T.between(Du.f_t(f), T.Dial{False{}, L.clocks(F.cells(b, Du.clean(z)))}, L.dial(Bs.live(f, cx, cy, a))), M.silicon_in(B.report_of(a))):
  (+hc, d1) = c1
  (ca, vc) = d1
  (+hs, d2) = c2
  (sa, vs) = d2
  Bs.closed(~Coal, ~Sand, ~Fine, ~cv, ~sv, ~bd, f, m, owed, b, c, z, lag, gc, gs, todo, l1, l2, cx, cy, n, p, dc, n2, q, ds, fm, one, few, lc, fa, r8, k8, s, woke, r9, k9, ms, z2, hc, hs, ca, vc, sa, vs, gw, ke, dn, fz, runs, a, e, ready)

def with_day(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~bd: Se.Bounds(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat, +todo: +List<Nat>, +l1: Nat, +l2: Nat, +cx: Bool, +cy: Bool, +n: Nat, +p: Nat, +dc: Nat, +n2: Nat, +q: Nat, +ds: Nat,
  +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +lc: T.Le(c, 19n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo),
  +in1: T.Le(Nat.mul(owed, 1n+p), Nat.mul(Nat.mul(m, 40n), n)), +in2: T.Le(Nat.mul(owed, 1n+q), Nat.mul(Nat.mul(m, 20n), n2)), +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l1, 1n+p), dc)), +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(l2, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +r8: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +r9: Nat, +k9: Nat, +ms: +List<Ff.Mark>, +z2: F.Z,
  +gw: In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k8, F.z_k(z), s, woke), +ke: Sd.Kept(k9, F.k_n(F.z_y(z))),
  +dn: Du.Dawn(f, F.after(b), B.later(c), z2, Tn.back(F.z_done(z2))), +fz: Ff.Facts(Du.env(f, b, c), Ff.core(z2), F.z_done(z2), Nil{}), +runs: Ff.Runs(Du.env(f, b, c), ms, Tk.z_in(z, s, k9), z2),
  +s8: {Nat.add(r8, k8) == Nat.add(M.ones(cx), l1) : Nat}, +sh8: St.OneOf(T.Le(1n+r8, 1n), In.CoalShut(Po.dock(f, b, c, z, todo), F.s_load(s))), +s9: {Nat.add(r9, k9) == Nat.add(M.ones(cy), l2) : Nat}, +sh9: St.OneOf(T.Le(1n+r9, 1n), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))),
  +a: B.After, +e: {a == B.After{Tk.next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After},
  ready: @+h:Se.Feed -> @+fed:Dy.FedOf(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h) -> Wa.Both_hold(~Coal, ~Sand, Dy.begun(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h)),
  +low1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(Bs.live(f, cx, cy, a))), 0n)), R.Rate{n, p}, cx, dc), p), +low2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(Bs.live(f, cx, cy, a))), 1n)), R.Rate{n2, q}, cy, ds), q)) ->
    Bs.Closed(~Coal, ~Sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, cx, cy, n, p, dc, n2, q, ds, B.live_state(Bs.live(f, cx, cy, a)), T.between(Du.f_t(f), T.Dial{False{}, L.clocks(F.cells(b, Du.clean(z)))}, L.dial(Bs.live(f, cx, cy, a))), M.silicon_in(B.report_of(a))):
  +o1 = {(%e : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(Bs.live(f, cx, cy, _))), 0n)), R.Rate{n, p}, cx, dc), p)
    low1) : T.Le(De.debt(r8, n, p, cx, dc), p)}
  +o2 = {(%e : T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(Bs.live(f, cx, cy, _))), 1n)), R.Rate{n2, q}, cy, ds), q)
    low2) : T.Le(De.debt(r9, n2, q, cy, ds), q)}
  with_credits(~Coal, ~Sand, ~Fine, ~cv, ~sv, ~bd, f, m, owed, b, c, z, lag, gc, gs, todo, l1, l2, cx, cy, n, p, dc, n2, q, ds, fm, one, few, lc, fa, r8, k8, s, woke, r9, k9, ms, z2, gw, ke, dn, fz, runs, a, e, ready,
    Bs.credit(gc, owed, Nat.mul(m, 40n), k8, n, p, l1, dc, cx, r8, Se.CoalFull(f, b, c, z, s), Bs.big(m, 39n, one), v1, in1, w1, o1, s8, sh8),
    Bs.credit(gs, owed, Nat.mul(m, 20n), k9, n2, q, l2, ds, cy, r9, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z)))), Bs.big(m, 19n, one), v2, in2, w2, o2, s9, sh9))

# tick: what the tick is, kept as a name so that nothing has to work it out.
def opened(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~bd: Se.Bounds(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat, +todo: +List<Nat>, +l1: Nat, +l2: Nat, +cx: Bool, +cy: Bool, +n: Nat, +p: Nat, +dc: Nat, +n2: Nat, +q: Nat, +ds: Nat,
  +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +lc: T.Le(c, 19n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo),
  +in1: T.Le(Nat.mul(owed, 1n+p), Nat.mul(Nat.mul(m, 40n), n)), +in2: T.Le(Nat.mul(owed, 1n+q), Nat.mul(Nat.mul(m, 20n), n2)), +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l1, 1n+p), dc)), +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(l2, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +a: B.After, +ea: {B.tick(Tk.plant(f, cx, cy), Tk.state(b, c, z, todo, l1, l2)) == a : B.After},
  ready: @+h:Se.Feed -> @+fed:Dy.FedOf(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h) -> Wa.Both_hold(~Coal, ~Sand, Dy.begun(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h)),
  +low1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(Bs.live(f, cx, cy, a))), 0n)), R.Rate{n, p}, cx, dc), p), +low2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(Bs.live(f, cx, cy, a))), 1n)), R.Rate{n2, q}, cy, ds), q), d: Tk.Day(f, b, c, z, todo, l1, l2, cx, cy)) ->
    Bs.Closed(~Coal, ~Sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, cx, cy, n, p, dc, n2, q, ds, B.live_state(Bs.live(f, cx, cy, a)), T.between(Du.f_t(f), T.Dial{False{}, L.clocks(F.cells(b, Du.clean(z)))}, L.dial(Bs.live(f, cx, cy, a))), M.silicon_in(B.report_of(a))):
  (+r8, d1) = d
  (+k8, d2) = d1
  (+s, d3) = d2
  (+woke, d4) = d3
  (+r9, d5) = d4
  (+k9, d6) = d5
  (+ms, d7) = d6
  (+z2, d8) = d7
  (e, e1) = d8
  (c13, e2) = e1
  (e8, g1) = c13
  (gw, g2) = g1
  (s8, sh8) = g2
  (sand, e3) = e2
  (s9, g3) = sand
  (ke, sh9) = g3
  (dn, e4) = e3
  (fz, runs) = e4
  with_day(~Coal, ~Sand, ~Fine, ~cv, ~sv, ~bd, f, m, owed, b, c, z, lag, gc, gs, todo, l1, l2, cx, cy, n, p, dc, n2, q, ds, fm, one, few, lc, fa, in1, in2, v1, v2, w1, w2, r8, k8, s, woke, r9, k9, ms, z2, gw, ke, dn, fz, runs, s8, sh8, s9, sh9, a,
    Equal.trans(B.After, a, B.tick(Tk.plant(f, cx, cy), Tk.state(b, c, z, todo, l1, l2)), B.After{Tk.next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}}, Equal.sym(B.After, B.tick(Tk.plant(f, cx, cy), Tk.state(b, c, z, todo, l1, l2)), a, ea), e), ready, low1, low2)

# Used once, see FiveBooks.
def opened_easy(+f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat, +todo: +List<Nat>, +l1: Nat, +l2: Nat, +cx: Bool, +cy: Bool, +n: Nat, +p: Nat, +dc: Nat, +n2: Nat, +q: Nat, +ds: Nat,
  +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +lc: T.Le(c, 19n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo),
  +in1: T.Le(Nat.mul(owed, 1n+p), Nat.mul(Nat.mul(m, 40n), n)), +in2: T.Le(Nat.mul(owed, 1n+q), Nat.mul(Nat.mul(m, 20n), n2)), +v1: Arr.Covered(gc, Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l1, 1n+p), dc)), +v2: Arr.Covered(gs, Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(l2, 1n+q), ds)), +w1: T.Le(dc, p), +w2: T.Le(ds, q),
  +a: B.After, +ea: {B.tick(Tk.plant(f, cx, cy), Tk.state(b, c, z, todo, l1, l2)) == a : B.After},
  ready: @+h:Se.Feed -> @+fed:Dy.FedOf(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h) -> Wa.Both_hold(~Bs.easy_coal, ~Bs.easy_sand, Dy.begun(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h)),
  +low1: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(Bs.live(f, cx, cy, a))), 0n)), R.Rate{n, p}, cx, dc), p), +low2: T.Le(S.owed(Nat.is_le(5n, S.nth_nat(S.levels_of(B.live_state(Bs.live(f, cx, cy, a))), 1n)), R.Rate{n2, q}, cy, ds), q), d: Tk.Day(f, b, c, z, todo, l1, l2, cx, cy)) ->
    Bs.Closed(~Bs.easy_coal, ~Bs.easy_sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, cx, cy, n, p, dc, n2, q, ds, B.live_state(Bs.live(f, cx, cy, a)), T.between(Du.f_t(f), T.Dial{False{}, L.clocks(F.cells(b, Du.clean(z)))}, L.dial(Bs.live(f, cx, cy, a))), M.silicon_in(B.report_of(a))):
  opened(~Bs.easy_coal, ~Bs.easy_sand, ~Bs.easy_fine, ~Bs.easy_cv, ~Bs.easy_sv, ~Bs.easy_bd, f, m, owed, b, c, z, lag, gc, gs, todo, l1, l2, cx, cy, n, p, dc, n2, q, ds, fm, one, few, lc, fa, in1, in2, v1, v2, w1, w2, a, ea, ready, low1, low2, d)
