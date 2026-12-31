import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./FiveBoard.bend as P5
import ./FiveBook.bend as Bk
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

# One tick of the print with five smelters, whatever comes: what holds between
# two ticks (FiveDays) holds again, and the books of supply, work and silicon close.

# ---- The invariants after the tick ----

# y: the print after the tick, w: the work done, o: the silicon sold.
def Spun(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +f: Du.Fix, +m: Nat, +owed: Nat, +x: Dy.Past, +y: Dy.Past, +w: Nat, +o: Nat) -> Data:
  M.Both(Dy.Kept(~Coal, ~Sand, f, m, owed, y), M.Both(T.Le(Dy.x_lag(y), Nat.mul(1230n, m)), M.Both(T.Le(Nat.add(Dy.x_lag(x), owed), Nat.add(Dy.x_lag(y), Nat.mul(m, w))),
    Dy.Nom(Du.f_t(f), Nat.add(w, Dy.held(Dy.x_z(x))), Nat.add(Nat.mul(40n, o), Dy.held(Dy.x_z(y)))))))

def lag_books(+m: Nat, +lag: Nat, +lag2: Nat, +w: Nat, +d: Nat, +a: T.Le(lag, Nat.add(lag2, Nat.mul(m, w))), +b: T.Le(w, d)) -> T.Le(lag, Nat.add(lag2, Nat.mul(m, d))):
  A.le_trans(lag, Nat.add(lag2, Nat.mul(m, w)), Nat.add(lag2, Nat.mul(m, d)), a, A.add_le_add_l(lag2, Nat.mul(m, w), Nat.mul(m, d), A.mul_le_mul_l(m, w, d, b)))

def spun(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~bd: Se.Bounds(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, +lag: Nat, +gc: Nat, +gs: Nat, +s: F.Strip, +k9: Nat, +hc: Nat, +hs: Nat, +ms: +List<Ff.Mark>, +z2: F.Z,
  +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +lc: T.Le(c, 19n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo),
  +ih: Wa.Both_hold(~Coal, ~Sand, Se.Spot{f, m, owed, b, c, Tk.z_in(z, s, k9), Nat.add(lag, owed), hc, hs}), +fz: Ff.Facts(Du.env(f, b, c), Ff.core(z2), F.z_done(z2), Nil{}), +runs: Ff.Runs(Du.env(f, b, c), ms, Tk.z_in(z, s, k9), z2)) ->
    Spun(~Coal, ~Sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, Dy.next(b, c, z2, Wa.lag_of(ms, m, Nat.add(lag, owed)), hc, hs), Wa.shows(Du.f_t(f), z, z2), F.z_sold(z2)):
  +l2 = {Wa.lag_of(ms, m, Nat.add(lag, owed)) : Nat}
  +v = {Se.Spot{f, m, owed, b, c, z2, l2, hc, hs} : Se.Spot}
  +pr = {(fm, (one, (few, lc))) : Se.Par(v)}
  +en = {Wa.walk(~Coal, ~Sand, ~Fine, ~cv, ~sv, ms, f, m, owed, b, c, Tk.z_in(z, s, k9), Nat.add(lag, owed), hc, hs, pr, ih, z2, runs) : Wa.Both_hold(~Coal, ~Sand, v)}
  (Inr{(b, (c, (z2, (l2, (hc, (hs, ({==}, (lc, (en, fz)))))))))}, (bd(v, pr, M.snd(Coal(v), Sand(v), en)),
    (lag_books(m, Nat.add(lag, owed), l2, Wk.works_of(ms), Wa.shows(Du.f_t(f), z, z2), Wa.lag_low(ms, m, Nat.add(lag, owed)), Wa.work_seen(ms, Du.env(f, b, c), Tk.z_in(z, s, k9), z2, runs)),
      Dy.sells(Du.f_t(f), ms, Du.env(f, b, c), z, s, k9, z2, {==}, runs, Dy.crafts_of(f, b, c, z, todo, fa)))))

# ---- The supply ----

def apart(-X: Data, -Y: Data, h: St.OneOf(X, Y)) -> X | Y:
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{a}:
      Inr{a}

# What a tick leaves at an inlet. l: the items that waited, d: the debt.
def Credit(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +n: Nat, +p: Nat, +d: Nat, +came: Bool, +rest: Nat, -Shut: Data) -> Data:
  Sigma<&2, &2, Nat, +h => M.Both(Se.Came(g, owed, q, k, h, Shut), Arr.Covered(h, q, 1n+p, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+p), De.debt(rest, n, p, came, d))))>

def credit_as(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +n: Nat, +p: Nat, +d: Nat, +came: Bool, +rest: Nat, -Shut: Data, c: De.Credited(g, owed, q, k, 1n+p, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+p), De.debt(rest, n, p, came, d)), Shut)) -> Credit(g, owed, q, k, n, p, d, came, rest, Shut):
  (+h, c1) = c
  (a, cv) = c1
  (h, (Se.came(g, owed, q, k, h, Shut, a), cv))

def credit(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +n: Nat, +p: Nat, +l: Nat, +d: Nat, +came: Bool, +rest: Nat, -Shut: Data, +qp: T.Le(1n, q), +c: Arr.Covered(g, q, 1n+p, Nat.add(Nat.mul(l, 1n+p), d)), +in: T.Le(Nat.mul(owed, 1n+p), Nat.mul(q, n)), +was: T.Le(d, p),
  +low: T.Le(De.debt(rest, n, p, came, d), p), +sum: {Nat.add(rest, k) == Nat.add(M.ones(came), l) : Nat}, shut: St.OneOf(T.Le(1n+rest, 1n), Shut)) -> Credit(g, owed, q, k, n, p, d, came, rest, Shut):
  credit_as(g, owed, q, k, n, p, d, came, rest, Shut, De.credit_on(g, owed, q, k, n, p, l, d, came, rest, Shut, qp, c, in, was, low, sum, apart(T.Le(1n+rest, 1n), Shut, shut)))

# ---- The tick ----

def state(x: Dy.Past, +todo: +List<Nat>, +l: Nat, +m: Nat) -> B.State:
  match x:
    case Dy.Past{+b, +c, +z, lag, gc, gs}:
      Tk.state(b, c, z, todo, l, m)

def dawn(+f: Du.Fix, x: Dy.Past, +todo: +List<Nat>) -> Data:
  match x:
    case Dy.Past{+b, +c, +z, lag, gc, gs}:
      Du.Dawn(f, b, c, z, todo)

# a: the tick. y: the print after it, l2 and m2: what waits then.
def Closed(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +f: Du.Fix, +m: Nat, +owed: Nat, +x: Dy.Past, +cx: Bool, +cy: Bool, +n: Nat, +p: Nat, +dc: Nat, +b: Nat, +q: Nat, +ds: Nat, +nx: B.State, +w: Nat, +o: Nat) -> Data:
  Sigma<&2, &2, Dy.Past, +y => Sigma<&2, &2, +List<Nat>, +todo => Sigma<&2, &2, Nat, +l2 => Sigma<&2, &2, Nat, +m2 =>
    M.Both({nx == state(y, todo, l2, m2) : B.State}, M.Both(dawn(f, y, todo), M.Both(T.Le(m2, 5n), M.Both(Spun(~Coal, ~Sand, f, m, owed, x, y, w, o),
      M.Both(Arr.Covered(Dy.x_gc(y), Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(l2, 1n+p), S.owed(Nat.is_le(5n, l2), R.Rate{n, p}, cx, dc))),
        Arr.Covered(Dy.x_gs(y), Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(m2, 1n+q), S.owed(Nat.is_le(5n, m2), R.Rate{b, q}, cy, ds))))))))>>>>

def nominal_as(t: M.Timing, +a: Nat, +a2: Nat, +c: Nat, +ea: {a == a2 : Nat}, +h: Dy.Nom(t, a, c)) -> Dy.Nom(t, a2, c):
  %ea : Dy.Nom(t, _, c)
  h

def level_owed(+k: Nat, +n: Nat, +p: Nat, +came: Bool, +d: Nat, +rest: Nat, +lv: Nat, +e: {lv == Nat.min(rest, 5n) : Nat}, +h: T.Le(S.owed(Nat.is_le(5n, lv), R.Rate{n, p}, came, d), p)) -> T.Le(De.debt(rest, n, p, came, d), p):
  %e : T.Le(S.owed(Nat.is_le(5n, _), R.Rate{n, p}, came, d), p)
  h

def big(+m: Nat, +k: Nat, +one: T.Le(1n, m)) -> T.Le(1n, Nat.mul(m, 1n+k)):
  %Equal.sym(Nat, Nat.mul(m, 1n+k), Nat.add(m, Nat.mul(m, k)), A.mul_succ(m, k)) : T.Le(1n, _)
  A.le_trans(1n, m, Nat.add(m, Nat.mul(m, k)), one, A.le_add_r(m, Nat.mul(m, k)))

def five_most(+r: Nat) -> T.Le(Nat.min(r, 5n), 5n):
  De.min_b(r, 5n)

# a: the tick, put in at the end so that nothing has to work it out.
def live(+f: Du.Fix, +cx: Bool, +cy: Bool, a: B.After) -> B.Live:
  B.after(Tk.plant(f, cx, cy), a)

# The books are closed once the tick is known.
def closed(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~Fine: Ff.Ev -> Se.Spot -> Data, ~cv: Se.CoalVisits(~Coal, ~Sand, ~Fine), ~sv: Se.SandVisits(~Sand, ~Fine), ~bd: Se.Bounds(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat, +todo: +List<Nat>, +l1: Nat, +l2: Nat, +cx: Bool, +cy: Bool, +n: Nat, +p: Nat, +dc: Nat, +n2: Nat, +q: Nat, +ds: Nat,
  +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +lc: T.Le(c, 19n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo),
  +r8: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +r9: Nat, +k9: Nat, +ms: +List<Ff.Mark>, +z2: F.Z, +hc: Nat, +hs: Nat,
  +ca: Se.Came(gc, owed, Nat.mul(m, 40n), k8, hc, Se.CoalFull(f, b, c, z, s)), +vc: Arr.Covered(hc, Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, cx, dc))),
  +sa: Se.Came(gs, owed, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))), +vs: Arr.Covered(hs, Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, n2, q, cy, ds))),
  +gw: In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k8, F.z_k(z), s, woke), +ke: Sd.Kept(k9, F.k_n(F.z_y(z))),
  +dn: Du.Dawn(f, F.after(b), B.later(c), z2, Tn.back(F.z_done(z2))), +fz: Ff.Facts(Du.env(f, b, c), Ff.core(z2), F.z_done(z2), Nil{}), +runs: Ff.Runs(Du.env(f, b, c), ms, Tk.z_in(z, s, k9), z2),
  +a: B.After, +e: {a == B.After{Tk.next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After},
  ready: @+h:Se.Feed -> @+fed:Dy.FedOf(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h) -> Wa.Both_hold(~Coal, ~Sand, Dy.begun(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h))) ->
    Closed(~Coal, ~Sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, cx, cy, n, p, dc, n2, q, ds, B.live_state(live(f, cx, cy, a)), T.between(Du.f_t(f), T.Dial{False{}, L.clocks(F.cells(b, Du.clean(z)))}, L.dial(live(f, cx, cy, a))), M.silicon_in(B.report_of(a))):
  %Equal.sym(B.After, a, B.After{Tk.next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}}, e) :
    Closed(~Coal, ~Sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, cx, cy, n, p, dc, n2, q, ds, B.live_state(live(f, cx, cy, _)), T.between(Du.f_t(f), T.Dial{False{}, L.clocks(F.cells(b, Du.clean(z)))}, L.dial(live(f, cx, cy, _))), M.silicon_in(B.report_of(_)))
  %Equal.sym(Nat, T.paced(Du.f_t(f), Wa.dials(z), Wa.dials(z2)), Wa.shows(Du.f_t(f), z, z2), Wa.counted(Du.f_t(f), z, z2)) :
    Closed(~Coal, ~Sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, cx, cy, n, p, dc, n2, q, ds, Tk.next_state(b, c, z2, r8, r9), _, F.z_sold(z2))
  (Dy.next(b, c, z2, Wa.lag_of(ms, m, Nat.add(lag, owed)), hc, hs), (Tn.back(F.z_done(z2)), (Nat.min(r8, 5n), (Nat.min(r9, 5n), ({==}, (dn, (five_most(r9),
    (spun(~Coal, ~Sand, ~Fine, ~cv, ~sv, ~bd, f, m, owed, b, c, z, todo, lag, gc, gs, s, k9, hc, hs, ms, z2, fm, one, few, lc, fa, ready(Se.Feed{k8, s, woke, k9, hc, hs}, (gw, (ke, (ca, sa)))), fz, runs), (vc, vs)))))))))

# ---- With the easiest halves ----
#
# The kernel looks at a law with ~ only where it is used. So the laws above are
# used here once, with halves that say almost nothing. No claim rests on this.

def easy_coal(x: Se.Spot) -> Data:
  Unit

def easy_sand(x: Se.Spot) -> Data:
  match x:
    case Se.Spot{f, m, owed, b, c, z, lag, gc, gs}:
      T.Le(lag, Nat.mul(1230n, m))

def easy_fine(ev: Ff.Ev, x: Se.Spot) -> Data:
  Unit

def easy_cv(+x: Se.Spot, +ev: Ff.Ev, +p: Se.Par(x), +c: easy_coal(x), +s: easy_sand(x), +v: Se.Visit(ev, x)) -> M.Both(easy_coal(Se.visited(ev, x)), easy_fine(ev, x)):
  (Unit{}, Unit{})

def sub_less(+a: Nat, +b: Nat) -> T.Le(Nat.sub(a, b), a):
  match a b:
    case 0n +y:
      {==}
    case 1n++x 0n:
      A.le_refl(1n+x)
    case 1n++x 1n++y:
      A.le_trans(Nat.sub(x, y), x, 1n+x, sub_less(x, y), A.le_succ(x))

def easy_sv(+x: Se.Spot, +ev: Ff.Ev, +p: Se.Par(x), +s: easy_sand(x), +v: Se.Visit(ev, x), +g: easy_fine(ev, x)) -> easy_sand(Se.visited(ev, x)):
  match x:
    case Se.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      A.le_trans(Nat.sub(lag, Nat.mul(m, Se.works(ev))), lag, Nat.mul(1230n, m), sub_less(lag, Nat.mul(m, Se.works(ev))), s)

def easy_bd(+x: Se.Spot, +p: Se.Par(x), +s: easy_sand(x)) -> T.Le(Se.s_lag(x), Nat.mul(1230n, Se.s_m(x))):
  match x:
    case Se.Spot{f, m, owed, b, c, z, lag, gc, gs}:
      s

def closed_easy(  +f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat, +todo: +List<Nat>, +l1: Nat, +l2: Nat, +cx: Bool, +cy: Bool, +n: Nat, +p: Nat, +dc: Nat, +n2: Nat, +q: Nat, +ds: Nat,
  +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +lc: T.Le(c, 19n), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo),
  +r8: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +r9: Nat, +k9: Nat, +ms: +List<Ff.Mark>, +z2: F.Z, +hc: Nat, +hs: Nat,
  +ca: Se.Came(gc, owed, Nat.mul(m, 40n), k8, hc, Se.CoalFull(f, b, c, z, s)), +vc: Arr.Covered(hc, Nat.mul(m, 40n), 1n+p, Nat.add(Nat.mul(Nat.min(r8, 5n), 1n+p), De.debt(r8, n, p, cx, dc))),
  +sa: Se.Came(gs, owed, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))), +vs: Arr.Covered(hs, Nat.mul(m, 20n), 1n+q, Nat.add(Nat.mul(Nat.min(r9, 5n), 1n+q), De.debt(r9, n2, q, cy, ds))),
  +gw: In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k8, F.z_k(z), s, woke), +ke: Sd.Kept(k9, F.k_n(F.z_y(z))),
  +dn: Du.Dawn(f, F.after(b), B.later(c), z2, Tn.back(F.z_done(z2))), +fz: Ff.Facts(Du.env(f, b, c), Ff.core(z2), F.z_done(z2), Nil{}), +runs: Ff.Runs(Du.env(f, b, c), ms, Tk.z_in(z, s, k9), z2),
  +a: B.After, +e: {a == B.After{Tk.next_state(b, c, z2, r8, r9), M.Report{F.z_sold(z2), P.plus(k8, 0n), P.plus(k9, 0n)}} : B.After},
  ready: @+h:Se.Feed -> @+fed:Dy.FedOf(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h) -> Wa.Both_hold(~easy_coal, ~easy_sand, Dy.begun(f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, h))) ->
    Closed(~easy_coal, ~easy_sand, f, m, owed, Dy.Past{b, c, z, lag, gc, gs}, cx, cy, n, p, dc, n2, q, ds, B.live_state(live(f, cx, cy, a)), T.between(Du.f_t(f), T.Dial{False{}, L.clocks(F.cells(b, Du.clean(z)))}, L.dial(live(f, cx, cy, a))), M.silicon_in(B.report_of(a))):
  closed(~easy_coal, ~easy_sand, ~easy_fine, ~easy_cv, ~easy_sv, ~easy_bd, f, m, owed, b, c, z, lag, gc, gs, todo, l1, l2, cx, cy, n, p, dc, n2, q, ds, fm, one, few, lc, fa, r8, k8, s, woke, r9, k9, ms, z2, hc, hs, ca, vc, sa, vs, gw, ke, dn, fz, runs, a, e, ready)
