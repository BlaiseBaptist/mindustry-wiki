import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./FiveBoard.bend as P5
import ./FiveBook.bend as Bk
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveIn.bend as In
import ./FiveKay.bend as Co
import ./FiveNew.bend as Nw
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

# One tick of the print with five smelters with any arrivals, and its books:
# the invariants for coal and sand (FiveSeam) go from one tick to the next.

# ---- Between two ticks ----

# b, c: the beat and the clock of the coming tick, z: the print, lag, gc, gs: as in FiveSeam.Spot.
type Past is Data:
  Past{b: F.Beat, c: Nat, z: F.Z, lag: Nat, gc: Nat, gs: Nat}

def first(+f: Du.Fix, +m: Nat) -> Past:
  Past{F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), 0n, 0n}

def next(+b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat) -> Past:
  Past{F.after(b), B.later(c), z, lag, gc, gs}

# The last tick ended with z.
def Ended(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +f: Du.Fix, +m: Nat, +owed: Nat, +x: Past, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat) -> Data:
  M.Both({x == next(b, c, z, lag, gc, gs) : Past}, M.Both(T.Le(c, 19n), M.Both(Wa.Both_hold(~Coal, ~Sand, Se.Spot{f, m, owed, b, c, z, lag, gc, gs}), Ff.Facts(Du.env(f, b, c), Ff.core(z), F.z_done(z), Nil{}))))

def Kept(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, +f: Du.Fix, +m: Nat, +owed: Nat, +x: Past) -> Data:
  St.OneOf({x == first(f, m) : Past},
    Sigma<&2, &2, F.Beat, +b => Sigma<&2, &2, Nat, +c => Sigma<&2, &2, F.Z, +z => Sigma<&2, &2, Nat, +lag => Sigma<&2, &2, Nat, +gc => Sigma<&2, &2, Nat, +gs => Ended(~Coal, ~Sand, f, m, owed, x, b, c, z, lag, gc, gs)>>>>>>)

def FedOf(+f: Du.Fix, +m: Nat, +owed: Nat, x: Past, +h: Se.Feed) -> Data:
  match x:
    case Past{+b, +c, +z, +lag, +gc, +gs}:
      Se.Fed(f, m, owed, b, c, z, gc, gs, h)

def begun(+f: Du.Fix, +m: Nat, +owed: Nat, x: Past, +h: Se.Feed) -> Se.Spot:
  match x:
    case Past{+b, +c, +z, +lag, +gc, +gs}:
      Se.begun(f, m, owed, b, c, z, lag, h)

def par_begun(+f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, h: Se.Feed, +p: Se.Par(Se.Spot{f, m, owed, b, c, z, lag, 0n, 0n})) -> Se.Par(Se.begun(f, m, owed, b, c, z, lag, h)):
  match h:
    case Se.Feed{k8, s, woke, k9, hc, hs}:
      p

# After the feeds of the coming tick both invariants hold.
def ready_new(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), +f: Du.Fix, +m: Nat, +owed: Nat, +x: Past, +h: Se.Feed, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +fed: FedOf(f, m, owed, x, h),
  +e: {x == first(f, m) : Past}) -> Wa.Both_hold(~Coal, ~Sand, begun(f, m, owed, x, h)):
  +fd = {(%e : FedOf(f, m, owed, _, h)
    fed) : FedOf(f, m, owed, first(f, m), h)}
  +pr = {par_begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h, (fm, (one, (few, {==})))) : Se.Par(begun(f, m, owed, first(f, m), h))}
  %Equal.sym(Past, x, first(f, m), e) : Wa.Both_hold(~Coal, ~Sand, begun(f, m, owed, _, h))
  (cs(f, m, owed, h, pr, fd), ss(f, m, owed, h, pr, fd))

def ready_old(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand), +f: Du.Fix, +m: Nat, +owed: Nat, +x: Past, +h: Se.Feed, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +fed: FedOf(f, m, owed, x, h),
  +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, +gc: Nat, +gs: Nat, +e: {x == next(b, c, z, lag, gc, gs) : Past}, +hc: T.Le(c, 19n), +bo: Wa.Both_hold(~Coal, ~Sand, Se.Spot{f, m, owed, b, c, z, lag, gc, gs}), +fa: Ff.Facts(Du.env(f, b, c), Ff.core(z), F.z_done(z), Nil{})) ->
    Wa.Both_hold(~Coal, ~Sand, begun(f, m, owed, x, h)):
  +fd = {(%e : FedOf(f, m, owed, _, h)
    fed) : FedOf(f, m, owed, next(b, c, z, lag, gc, gs), h)}
  +v = {Se.Spot{f, m, owed, b, c, z, lag, gc, gs} : Se.Spot}
  +pr = {(fm, (one, (few, hc))) : Se.Par(Se.Spot{f, m, owed, b, c, z, lag, gc, gs})}
  %Equal.sym(Past, x, next(b, c, z, lag, gc, gs), e) : Wa.Both_hold(~Coal, ~Sand, begun(f, m, owed, _, h))
  (ct(v, h, pr, M.fst(Coal(v), Sand(v), bo), (fa, fd)), st(v, h, pr, M.snd(Coal(v), Sand(v), bo), (fa, fd)))

def ready(~Coal: Se.Spot -> Data, ~Sand: Se.Spot -> Data, ~cs: Se.Starts(~Coal), ~ss: Se.Starts(~Sand), ~ct: Se.Turns(~Coal), ~st: Se.Turns(~Sand),
  +f: Du.Fix, +m: Nat, +owed: Nat, +x: Past, +h: Se.Feed, +fm: Du.Firm(f), +one: T.Le(1n, m), +few: T.Le(owed, Nat.mul(5n, m)), +fed: FedOf(f, m, owed, x, h), k: Kept(~Coal, ~Sand, f, m, owed, x)) -> Wa.Both_hold(~Coal, ~Sand, begun(f, m, owed, x, h)):
  match k:
    case Inl{e}:
      ready_new(~Coal, ~Sand, ~cs, ~ss, f, m, owed, x, h, fm, one, few, fed, e)
    case Inr{g}:
      (+b, g1) = g
      (+c, g2) = g1
      (+z, g3) = g2
      (+lag, g4) = g3
      (+gc, g5) = g4
      (+gs, g6) = g5
      (e, g7) = g6
      (hc, g8) = g7
      (bo, fa) = g8
      ready_old(~Coal, ~Sand, ~ct, ~st, f, m, owed, x, h, fm, one, few, fed, b, c, z, lag, gc, gs, e, hc, bo, fa)

# ---- What the tick did ----

# Only nominal time keeps an exact count of the silicon.
def Nom(t: M.Timing, +a: Nat, +b: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(a, b)

# Work whose silicon has not left yet: 40 for each piece in the print, and the steps done since.
def held(+z: F.Z) -> Nat:
  Nat.add(Nat.mul(40n, Bk.t_s(Bk.till(Du.clean(z)))), Nat.sub(195n, Bk.t_n(Bk.till(z))))

def x_z(x: Past) -> F.Z:
  match x:
    case Past{b, c, z, lag, gc, gs}:
      z

def x_lag(x: Past) -> Nat:
  match x:
    case Past{b, c, z, lag, gc, gs}:
      lag

def x_gc(x: Past) -> Nat:
  match x:
    case Past{b, c, z, lag, gc, gs}:
      gc

def x_gs(x: Past) -> Nat:
  match x:
    case Past{b, c, z, lag, gc, gs}:
      gs

def crafts_of(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +todo: +List<Nat>, h: Ff.Facts(Du.env(f, b, c), Ff.core(Du.clean(z)), Nil{}, todo)) -> Wa.Crafts(Du.f_t(f), z):
  (o, h1) = h
  (n, h2) = h1
  (sa, r) = h2
  (c1, s1) = sa
  (c2, s2) = s1
  (c3, s3) = s2
  (c4, s4) = s3
  (c5, s5) = s4
  (c1, (c2, (c3, (c4, c5))))

def five_low(+a: Nat, +r: Nat, +h: Nat, +l: Nat, +e: Nat, +qa: T.Le(a, 39n), +qr: T.Le(r, 39n), +qh: T.Le(h, 39n), +ql: T.Le(l, 39n), +qe: T.Le(e, 39n)) -> T.Le(Bk.lefts(a, r, h, l, e), 195n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.K{195n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.V{3n}, T.K{39n}}, T.Claim{T.V{4n}, T.K{39n}}], [a, r, h, l, e], (qa, (qr, (qh, (ql, (qe, Unit{}))))), {==})

def left_low(+t: M.Timing, +z: F.Z, h: Wa.Crafts(t, z)) -> T.Le(Bk.t_n(Bk.till(z)), 195n):
  (c1, h1) = h
  (c2, h2) = h1
  (c3, h3) = h2
  (c4, c5) = h3
  five_low(F.p_left(F.z_a(z)), F.p_left(F.z_r(z)), F.p_left(F.z_h(z)), F.p_left(F.z_l(z)), F.p_left(F.z_e(z)), Cr.craft_most(t, F.p_left(F.z_a(z)), F.p_prog(F.z_a(z)), c1), Cr.craft_most(t, F.p_left(F.z_r(z)), F.p_prog(F.z_r(z)), c2), Cr.craft_most(t, F.p_left(F.z_h(z)), F.p_prog(F.z_h(z)), c3), Cr.craft_most(t, F.p_left(F.z_l(z)), F.p_prog(F.z_l(z)), c4), Cr.craft_most(t, F.p_left(F.z_e(z)), F.p_prog(F.z_e(z)), c5))

# w: the work, a and b: silicon in the print before and after, n1 and n2: steps left, o: silicon sold.
def sums(+d: Nat, +w: Nat, +a: Nat, +b: Nat, +o: Nat, +n1: Nat, +n2: Nat, +u1: Nat, +u2: Nat, +dw: T.Le(d, w), +pa: T.Le(Nat.add(w, Nat.add(Nat.mul(40n, a), n2)), Nat.add(Nat.mul(40n, Nat.add(o, b)), n1)), +e1: T.Le(Nat.add(n1, u1), 195n), +e2: T.Le(195n, Nat.add(u2, n2))) ->
    T.Le(Nat.add(d, Nat.add(Nat.mul(40n, a), u1)), Nat.add(Nat.mul(40n, o), Nat.add(Nat.mul(40n, b), u2))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{40n, T.V{2n}}, T.V{7n}}}, T.Plus{T.Times{40n, T.V{4n}}, T.Plus{T.Times{40n, T.V{3n}}, T.V{8n}}}},
    [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.Times{40n, T.V{2n}}, T.V{6n}}}, T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.V{3n}}}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{7n}}, T.K{195n}}, T.Claim{T.K{195n}, T.Plus{T.V{8n}, T.V{6n}}}],
    [d, w, a, b, o, n1, n2, u1, u2], (dw, (pa, (e1, (e2, Unit{})))), {==})

def sells_nom(+ms: +List<Ff.Mark>, +e: Ff.Env, +z: F.Z, +s: F.Strip, +k9: Nat, +z2: F.Z, +nm: {Ff.e_t(e) == M.Nominal{} : M.Timing}, +runs: Ff.Runs(e, ms, Tk.z_in(z, s, k9), z2), +cs: Wa.Crafts(M.Nominal{}, z)) ->
    T.Le(Nat.add(Wa.shows(M.Nominal{}, z, z2), held(z)), Nat.add(Nat.mul(40n, F.z_sold(z2)), held(z2))):
  sums(Wa.shows(M.Nominal{}, z, z2), Wk.works_of(ms), Bk.t_s(Bk.till(Du.clean(z))), Bk.t_s(Bk.till(Du.clean(z2))), F.z_sold(z2), Bk.t_n(Bk.till(z)), Bk.t_n(Bk.till(z2)), Nat.sub(195n, Bk.t_n(Bk.till(z))), Nat.sub(195n, Bk.t_n(Bk.till(z2))),
    Wa.work_most(ms, e, Tk.z_in(z, s, k9), z2, nm, runs, cs), Wk.paid(ms, e, Tk.z_in(z, s, k9), z2, nm, runs),
    A.le_of_eq(Nat.add(Bk.t_n(Bk.till(z)), Nat.sub(195n, Bk.t_n(Bk.till(z)))), 195n, A.add_sub_of_le(Bk.t_n(Bk.till(z)), 195n, left_low(M.Nominal{}, z, cs))),
    Wa.sub_back(Nat.is_le(Bk.t_n(Bk.till(z2)), 195n), 195n, Bk.t_n(Bk.till(z2)), {==}))

def sells(t: M.Timing, +ms: +List<Ff.Mark>, +e: Ff.Env, +z: F.Z, +s: F.Strip, +k9: Nat, +z2: F.Z, +nm: {Ff.e_t(e) == t : M.Timing}, +runs: Ff.Runs(e, ms, Tk.z_in(z, s, k9), z2), +cs: Wa.Crafts(t, z)) ->
    Nom(t, Nat.add(Wa.shows(t, z, z2), held(z)), Nat.add(Nat.mul(40n, F.z_sold(z2)), held(z2))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      sells_nom(ms, e, z, s, k9, z2, nm, runs, cs)
